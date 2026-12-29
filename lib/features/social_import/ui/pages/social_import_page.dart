import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:lotti/classes/social_post_data.dart';
import 'package:lotti/features/design_system/components/callouts/design_system_inline_callout.dart';
import 'package:lotti/features/design_system/components/chips/design_system_chip.dart';
import 'package:lotti/features/design_system/components/layout/detail_content_width.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/features/journal/state/journal_page_controller.dart';
import 'package:lotti/features/social_import/service/social_export_reader.dart';
import 'package:lotti/features/social_import/service/social_import_service.dart';
import 'package:lotti/features/social_import/state/social_import_controller.dart';
import 'package:lotti/features/social_import/ui/widgets/import_sections.dart';
import 'package:lotti/features/social_import/ui/widgets/posts_per_year_chart.dart';
import 'package:lotti/l10n/app_localizations_context.dart';
import 'package:lotti/providers/service_providers.dart';
import 'package:lotti/services/nav_service.dart';
import 'package:lotti/utils/category_color.dart';
import 'package:lotti/widgets/pages/sliver_box_adapter_page.dart';
import 'package:material_ui/material_ui.dart';

/// Brings the posts of a social media export into the journal: choose the
/// ZIPs, see what they hold, import.
class SocialImportPage extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) => SliverBoxAdapterPage(
    title: context.messages.socialImportTitle,
    subtitle: context.messages.socialImportSubtitle,
    showBackButton: true,
    child: const SocialImportBody(),
  );
}

/// [SocialImportPage] without its chrome, for the settings pane on desktop.
class SocialImportBody extends ConsumerWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tokens = context.designTokens;
    return Padding(
      padding: EdgeInsets.symmetric(vertical: tokens.spacing.step4),
      child: DetailContentWidth(
        child: switch (ref.watch(socialImportControllerProvider)) {
          final SocialImportStart state => _Start(state),
          SocialImportReading() => const ImportReading(),
          final SocialImportPreview state => _Preview(state),
          final SocialImportRunning state => _Running(state),
          final SocialImportFinished state => _Finished(state),
        },
      ),
    );
  }
}

class _Start extends ConsumerWidget {
  const new(this.state);

  final SocialImportStart state;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final messages = context.messages;
    final problem = switch (state.problem) {
      null => null,
      SocialExportProblem.html => (
        messages.socialImportHtmlTitle,
        messages.socialImportHtmlBody,
      ),
      SocialExportProblem.unknown => (
        messages.socialImportUnknownTitle,
        messages.socialImportUnknownBody,
      ),
      SocialExportProblem.damaged => (
        messages.socialImportDamagedTitle,
        messages.socialImportDamagedBody,
      ),
    };
    return ImportSections([
      if (problem case (final title, final text)) ...[
        ImportProblem(title: title, text: text),
        if (state.files.isNotEmpty) ImportFiles(state.files),
      ],
      // Meta's two share one way to their export. X has its own.
      ImportSteps(
        title: messages.socialImportStepsTitle,
        steps: [
          (messages.socialImportStep1Title, messages.socialImportStep1Body),
          (messages.socialImportStep2Title, messages.socialImportStep2Body),
          (messages.socialImportStep3Title, messages.socialImportStep3Body),
        ],
      ),
      ImportSteps(
        title: messages.socialImportXStepsTitle,
        steps: [
          (messages.socialImportXStep1Title, messages.socialImportXStep1Body),
          (messages.socialImportXStep2Title, messages.socialImportXStep2Body),
          (messages.socialImportXStep3Title, messages.socialImportXStep3Body),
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
      ImportNote(
        '${messages.socialImportPrivacy}\n\n${messages.socialImportCityCredit}',
      ),
    ]);
  }
}

class _Preview extends ConsumerWidget {
  const new(this.state);

  final SocialImportPreview state;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final messages = context.messages;
    final (:export, :plan, :files, :categoryId) = (
      export: state.export,
      plan: state.plan,
      files: state.files,
      categoryId: state.categoryId,
    );
    final joined = export.posts
        .where((it) => it.data.kind == SocialPostKind.joined)
        .firstOrNull;
    final places = export.posts.where((it) => it.data.place != null).length;
    final stories = export.posts
        .where((it) => it.data.kind == SocialPostKind.story)
        .length;
    final likes = export.posts.where((it) => it.data.likes != null).length;
    final missing = export.missingPhotos + export.missingVideos;
    final isFirstImport = plan.known == 0 && plan.deleted == 0;
    final hasNews = plan.newPosts + plan.newPhotos + plan.newVideos > 0;
    final categories =
        ref.watch(entitiesCacheServiceProvider)?.sortedCategories ?? const [];

    return ImportSections([
      if (missing > 0)
        ImportProblem(
          title: messages.socialImportPartTitle(missing),
          text: messages.socialImportPartBody,
          tone: context.designTokens.colors.alert.warning.defaultColor,
        ),
      ImportSummary(
        title: isFirstImport
            ? messages.socialImportPostCount(plan.newPosts)
            : messages.socialImportNewPostCount(plan.newPosts),
        text: _mediaCounts(context, plan.newPhotos, plan.newVideos),
        chart: isFirstImport ? PostsPerYearChart(dates: _dates(export)) : null,
        facts: [
          if (joined != null && isFirstImport)
            (
              LottiIcons.personAdd,
              messages.socialImportJoined(
                DateFormat.yMMMMd(messages.localeName).format(joined.at),
              ),
            ),
          if (stories > 0)
            (LottiIcons.image, messages.socialImportStoryCount(stories)),
          if (places > 0 && isFirstImport)
            (LottiIcons.location, messages.socialImportPlaceCount(places)),
          if (likes > 0 && isFirstImport)
            (LottiIcons.favorite, messages.socialImportLikeCount(likes)),
          if (export.undated > 0)
            (LottiIcons.help, messages.socialImportUndated(export.undated)),
          if (plan.known > 0)
            (
              LottiIcons.confirmCircled,
              messages.socialImportKnownCount(plan.known),
            ),
          if (plan.deleted > 0)
            (
              LottiIcons.close,
              messages.socialImportDeletedCount(plan.deleted),
            ),
        ],
      ),
      ImportFiles(
        files,
        onAdd: () => _controller(ref).chooseFiles(adding: true),
      ),
      if (categories.isNotEmpty && plan.newPosts > 0)
        ImportSection(
          title: messages.socialImportCategory,
          child: Wrap(
            spacing: context.designTokens.spacing.step3,
            children: [
              for (final category in categories)
                DesignSystemChip(
                  label: category.name,
                  size: DesignSystemChipSize.pillTouch,
                  avatar: _Dot(categoryColorFromHex(category.color ?? '')),
                  selected: category.id == categoryId,
                  onPressed: () => _controller(ref).selectCategory(
                    category.id == categoryId ? null : category.id,
                  ),
                ),
            ],
          ),
        ),
      if (hasNews)
        ImportButton(
          label: plan.newPosts > 0
              ? messages.socialImportStart(plan.newPosts)
              : messages.socialImportGoOn,
          icon: LottiIcons.download,
          onPressed: _controller(ref).run,
        )
      else ...[
        ImportNote(messages.socialImportNothingNew),
        const _LogbookButton(),
      ],
    ]);
  }
}

class _Running extends ConsumerWidget {
  const new(this.state);

  final SocialImportRunning state;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final messages = context.messages;
    final dates = _dates(state.preview.export);
    final now = dates[state.done.clamp(0, dates.length - 1)];
    return ImportSections([
      ImportSummary(
        title: messages.socialImportPostCount(state.done),
        text: messages.socialImportProgress(dates.length, '${now.year}'),
        chart: PostsPerYearChart(dates: dates, done: state.done),
      ),
      ImportNote(messages.socialImportCanLeave),
      ImportButton(
        label: state.isStopping
            ? messages.socialImportStopping
            : messages.socialImportStop,
        icon: LottiIcons.close,
        isPrimary: false,
        onPressed: state.isStopping ? null : _controller(ref).stop,
      ),
    ]);
  }
}

class _Finished extends ConsumerWidget {
  const new(this.state);

  final SocialImportFinished state;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final messages = context.messages;
    final export = state.preview.export;
    final result = state.result;
    final isComplete = state.end == SocialImportEnd.complete;
    final leftOut = [
      if (result.missing > 0) messages.socialImportMissing(result.missing),
      if (result.unreadable > 0)
        messages.socialImportUnreadable(result.unreadable),
      if (export.undated > 0) messages.socialImportUndated(export.undated),
      if (result.failed > 0) messages.socialImportFailed(result.failed),
    ];
    return ImportSections([
      if (state.end == SocialImportEnd.broken)
        ImportProblem(
          title: messages.socialImportBrokenTitle,
          text: messages.socialImportBrokenBody,
        ),
      ImportSummary(
        title: messages.socialImportPostCount(result.posts),
        text: [
          _mediaCounts(context, result.photos, result.videos),
          messages.socialImportDoneBody,
          if (!isComplete)
            messages.socialImportStoppedBody(export.posts.length - state.done),
        ].nonNulls.join('\n'),
        chart: PostsPerYearChart(
          dates: _dates(export),
          done: isComplete ? null : state.done,
        ),
      ),
      if (isComplete && leftOut.isNotEmpty)
        DesignSystemInlineCallout(
          icon: LottiIcons.help,
          title: messages.socialImportLeftOut(
            result.missing + result.unreadable + export.undated + result.failed,
          ),
          text: leftOut.join('\n'),
        ),
      if (!isComplete)
        ImportButton(
          label: messages.socialImportGoOn,
          icon: LottiIcons.download,
          onPressed: _controller(ref).run,
        )
      // The first post may be one the user deleted or that was not saved.
      else if (state.preview.plan.deleted == 0 && result.failed == 0)
        ImportButton(
          label: messages.socialImportGoToBeginning,
          icon: LottiIcons.calendar,
          onPressed: () => beamToNamed(
            '/journal/'
            '${SocialImportService.postIdOf(export.posts.first)}',
          ),
        ),
      const _LogbookButton(),
      if (isComplete) ...[
        // Whoever wants what is missing still needs the files.
        if (result.unreadable == 0 && result.failed == 0)
          ImportNote(messages.socialImportDeleteZips),
        ImportButton(
          label: messages.socialImportAnother,
          icon: LottiIcons.add,
          isPrimary: false,
          onPressed: _controller(ref).startOver,
        ),
      ],
    ]);
  }
}

SocialImportController _controller(WidgetRef ref) =>
    ref.read(socialImportControllerProvider.notifier);

List<DateTime> _dates(SocialExport export) => [
  for (final post in export.posts) post.at,
];

/// "12 photos · 1 video", or null for none.
String? _mediaCounts(BuildContext context, int photos, int videos) {
  final counts = [
    if (photos > 0) context.messages.socialImportPhotoCount(photos),
    if (videos > 0) context.messages.socialImportVideoCount(videos),
  ];
  return counts.isEmpty ? null : counts.join(' · ');
}

/// Opens the Logbook with nothing but the imported posts in it.
class _LogbookButton extends ConsumerWidget {
  const new();

  @override
  Widget build(BuildContext context, WidgetRef ref) => ImportButton(
    label: context.messages.socialImportShowInLogbook,
    icon: LottiIcons.chat,
    isPrimary: false,
    onPressed: () {
      ref
          .read(journalPageControllerProvider(false).notifier)
          .selectSingleEntryType('SocialPost');
      beamToNamed('/journal');
    },
  );
}

class _Dot extends StatelessWidget {
  const new(this.color);

  final Color color;

  @override
  Widget build(BuildContext context) => SizedBox.square(
    dimension: context.designTokens.spacing.step3,
    child: DecoratedBox(
      decoration: BoxDecoration(color: color, shape: BoxShape.circle),
    ),
  );
}
