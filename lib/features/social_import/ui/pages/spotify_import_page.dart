import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lotti/features/design_system/components/chips/design_system_chip.dart';
import 'package:lotti/features/design_system/components/layout/detail_content_width.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/features/journal/state/journal_page_controller.dart';
import 'package:lotti/features/social_import/logic/spotify_history_parser.dart';
import 'package:lotti/features/social_import/service/spotify_import_service.dart';
import 'package:lotti/features/social_import/state/social_import_controller.dart';
import 'package:lotti/features/social_import/state/spotify_import_controller.dart';
import 'package:lotti/features/social_import/ui/widgets/import_sections.dart';
import 'package:lotti/features/social_import/ui/widgets/posts_per_year_chart.dart';
import 'package:lotti/l10n/app_localizations_context.dart';
import 'package:lotti/services/nav_service.dart';
import 'package:lotti/widgets/pages/sliver_box_adapter_page.dart';
import 'package:material_ui/material_ui.dart';

/// Brings what the user listened to on Spotify into the journal: choose the
/// ZIPs, see what they hold, import.
class SpotifyImportPage extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) => SliverBoxAdapterPage(
    title: context.messages.spotifyImportTitle,
    subtitle: context.messages.spotifyImportSubtitle,
    showBackButton: true,
    child: const SpotifyImportBody(),
  );
}

/// [SpotifyImportPage] without its chrome, for the settings pane on desktop.
class SpotifyImportBody extends ConsumerWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) => Padding(
    padding: EdgeInsets.symmetric(
      vertical: context.designTokens.spacing.step4,
    ),
    child: DetailContentWidth(
      child: switch (ref.watch(spotifyImportControllerProvider)) {
        final SpotifyImportStart state => _Start(state),
        SpotifyImportReading() => const ImportReading(),
        final SpotifyImportPreview state => _Preview(state),
        final SpotifyImportRunning state => _Running(state),
        final SpotifyImportFinished state => _Finished(state),
      },
    ),
  );
}

class _Start extends ConsumerWidget {
  const new(this.state);

  final SpotifyImportStart state;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final messages = context.messages;
    final problem = switch (state.problem) {
      null => null,
      SpotifyHistoryProblem.accountData => (
        messages.spotifyImportAccountDataTitle,
        messages.spotifyImportAccountDataBody,
      ),
      SpotifyHistoryProblem.unknown => (
        messages.spotifyImportUnknownTitle,
        messages.spotifyImportUnknownBody,
      ),
      SpotifyHistoryProblem.damaged => (
        messages.socialImportDamagedTitle,
        messages.socialImportDamagedBody,
      ),
    };
    return ImportSections([
      if (problem case (final title, final text)) ...[
        ImportProblem(title: title, text: text),
        if (state.files.isNotEmpty) ImportFiles(state.files),
      ],
      ImportSteps(
        title: messages.spotifyImportStepsTitle,
        steps: [
          (messages.spotifyImportStep1Title, messages.spotifyImportStep1Body),
          (messages.spotifyImportStep2Title, messages.spotifyImportStep2Body),
          (messages.socialImportStep3Title, messages.socialImportStep3Body),
        ],
      ),
      ImportSection(
        title: messages.socialImportFilesTitle,
        child: ImportButton(
          label: problem == null
              ? messages.socialImportChooseFiles
              : messages.socialImportChooseOther,
          icon: LottiIcons.folderOpen,
          onPressed: _controller(ref).chooseFiles,
        ),
      ),
      ImportNote(messages.spotifyImportPrivacy),
    ]);
  }
}

class _Preview extends ConsumerWidget {
  const new(this.state);

  final SpotifyImportPreview state;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final messages = context.messages;
    final (:fresh, :known, :deleted) = state.plan;
    final SpotifyImportPreview(:history, :plays, :fromYear) = state;
    final years = {for (final play in fresh) play.from.year}.toList();
    return ImportSections([
      ImportSummary(
        title: messages.spotifyImportCount(plays.length),
        chart: _chart(context, plays),
        facts: [
          if (history.short > 0)
            (LottiIcons.close, messages.spotifyImportShort(history.short)),
          if (history.unnamed > 0)
            (LottiIcons.help, messages.spotifyImportUnnamed(history.unnamed)),
          if (known > 0)
            (LottiIcons.confirmCircled, messages.spotifyImportKnown(known)),
          if (deleted > 0)
            (LottiIcons.close, messages.spotifyImportDeleted(deleted)),
        ],
      ),
      ImportFiles(state.files),
      if (years.length > 1)
        ImportSection(
          title: messages.spotifyImportFrom,
          child: Wrap(
            spacing: context.designTokens.spacing.step3,
            children: [
              // The first year is all of it.
              for (final (index, year) in years.indexed)
                DesignSystemChip(
                  label: '$year',
                  size: DesignSystemChipSize.pillTouch,
                  selected: index == 0 ? fromYear == null : year == fromYear,
                  onPressed: () =>
                      _controller(ref).importFrom(index == 0 ? null : year),
                ),
            ],
          ),
        ),
      if (plays.isNotEmpty)
        ImportButton(
          label: messages.spotifyImportStart(plays.length),
          icon: LottiIcons.download,
          onPressed: _controller(ref).run,
        )
      else if (known + deleted > 0) ...[
        ImportNote(messages.socialImportNothingNew),
        const _LogbookButton(),
      ],
      ImportButton(
        label: messages.socialImportChooseOther,
        icon: LottiIcons.folderOpen,
        isPrimary: false,
        onPressed: _controller(ref).chooseFiles,
      ),
    ]);
  }
}

class _Running extends ConsumerWidget {
  const new(this.state);

  final SpotifyImportRunning state;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final messages = context.messages;
    final SpotifyImportRunning(:preview, :done, :isStopping) = state;
    final plays = preview.plays;
    final now = plays[done.clamp(0, plays.length - 1)].from;
    return ImportSections([
      ImportSummary(
        title: messages.spotifyImportCount(done),
        text: messages.socialImportProgress(plays.length, '${now.year}'),
        chart: _chart(context, plays, done: done),
      ),
      ImportNote(messages.socialImportCanLeave),
      ImportButton(
        label: isStopping
            ? messages.socialImportStopping
            : messages.socialImportStop,
        icon: LottiIcons.close,
        isPrimary: false,
        onPressed: isStopping ? null : _controller(ref).stop,
      ),
    ]);
  }
}

class _Finished extends ConsumerWidget {
  const new(this.state);

  final SpotifyImportFinished state;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final messages = context.messages;
    final SpotifyImportFinished(:preview, :added, :failed, :done, :end) = state;
    final isComplete = end == SocialImportEnd.complete;
    return ImportSections([
      if (end == SocialImportEnd.broken)
        ImportProblem(
          title: messages.socialImportBrokenTitle,
          text: messages.socialImportBrokenBody,
        ),
      ImportSummary(
        title: messages.spotifyImportCount(added),
        text: isComplete
            ? messages.spotifyImportDone
            : messages.socialImportStoppedBody(preview.plays.length - done),
        chart: _chart(context, preview.plays, done: isComplete ? null : done),
        facts: [
          if (failed > 0)
            (LottiIcons.help, messages.socialImportFailed(failed)),
        ],
      ),
      if (!isComplete || failed > 0)
        ImportButton(
          label: messages.socialImportGoOn,
          icon: LottiIcons.download,
          onPressed: _controller(ref).run,
        ),
      const _LogbookButton(),
      if (isComplete)
        ImportButton(
          label: messages.socialImportAnother,
          icon: LottiIcons.add,
          isPrimary: false,
          onPressed: _controller(ref).startOver,
        ),
    ]);
  }
}

SpotifyImportController _controller(WidgetRef ref) =>
    ref.read(spotifyImportControllerProvider.notifier);

Widget _chart(BuildContext context, List<SpotifyPlay> plays, {int? done}) =>
    PostsPerYearChart(
      dates: [for (final play in plays) play.from],
      done: done,
      label: context.messages.spotifyImportChartLabel,
    );

/// Opens the Logbook with nothing but music in it.
class _LogbookButton extends ConsumerWidget {
  const new();

  @override
  Widget build(BuildContext context, WidgetRef ref) => ImportButton(
    label: context.messages.socialImportShowInLogbook,
    icon: LottiIcons.music,
    isPrimary: false,
    onPressed: () {
      ref
          .read(journalPageControllerProvider(false).notifier)
          .selectSingleEntryType('Listen');
      beamToNamed('/journal');
    },
  );
}
