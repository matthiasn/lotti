import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:lotti/classes/social_post_data.dart';
import 'package:lotti/features/design_system/components/buttons/design_system_button.dart';
import 'package:lotti/features/design_system/components/callouts/design_system_inline_callout.dart';
import 'package:lotti/features/design_system/components/cards/design_system_section_card.dart';
import 'package:lotti/features/design_system/components/chips/design_system_chip.dart';
import 'package:lotti/features/design_system/components/layout/detail_content_width.dart';
import 'package:lotti/features/design_system/components/lists/design_system_grouped_list.dart';
import 'package:lotti/features/design_system/components/lists/design_system_list_item.dart';
import 'package:lotti/features/design_system/components/spinners/design_system_spinner.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/features/journal/state/journal_page_controller.dart';
import 'package:lotti/features/social_import/service/social_export_reader.dart';
import 'package:lotti/features/social_import/service/social_import_service.dart';
import 'package:lotti/features/social_import/service/zip_picker.dart';
import 'package:lotti/features/social_import/state/social_import_controller.dart';
import 'package:lotti/features/social_import/ui/widgets/posts_per_year_chart.dart';
import 'package:lotti/l10n/app_localizations_context.dart';
import 'package:lotti/providers/service_providers.dart';
import 'package:lotti/services/nav_service.dart';
import 'package:lotti/utils/category_color.dart';
import 'package:lotti/utils/download_size.dart';
import 'package:lotti/widgets/pages/sliver_box_adapter_page.dart';
import 'package:lotti/widgets/settings/settings_icon.dart';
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
          SocialImportReading() => const _Reading(),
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
    return _Sections([
      if (problem case (final title, final text)) ...[
        _Problem(title: title, text: text),
        if (state.files.isNotEmpty) _Files(state.files),
      ],
      // Meta's two share one way to their export. X has its own.
      _Steps(
        title: messages.socialImportStepsTitle,
        steps: [
          (messages.socialImportStep1Title, messages.socialImportStep1Body),
          (messages.socialImportStep2Title, messages.socialImportStep2Body),
          (messages.socialImportStep3Title, messages.socialImportStep3Body),
        ],
      ),
      _Steps(
        title: messages.socialImportXStepsTitle,
        steps: [
          (messages.socialImportXStep1Title, messages.socialImportXStep1Body),
          (messages.socialImportXStep2Title, messages.socialImportXStep2Body),
          (messages.socialImportXStep3Title, messages.socialImportXStep3Body),
        ],
      ),
      _Section(
        title: messages.socialImportFilesTitle,
        child: _WideButton(
          label: problem == null
              ? messages.socialImportChooseFiles
              : messages.socialImportChooseOther,
          icon: LottiIcons.folderOpen,
          onPressed: _controller(ref).chooseFiles,
        ),
      ),
      _Note(
        '${messages.socialImportPrivacy}\n\n${messages.socialImportCityCredit}',
      ),
    ]);
  }
}

/// How to get the export of a platform, a step with what it means per row.
class _Steps extends StatelessWidget {
  const new({required this.title, required this.steps});

  final String title;
  final List<(String, String)> steps;

  @override
  Widget build(BuildContext context) => _Section(
    title: title,
    child: DesignSystemGroupedList(
      padding: EdgeInsets.zero,
      children: [
        for (final (index, (step, text)) in steps.indexed)
          DesignSystemListItem(
            title: step,
            titleMaxLines: 3,
            subtitle: text,
            subtitleMaxLines: 5,
            // Nothing to tap, which is not the same as switched off.
            forcedState: DesignSystemListItemVisualState.idle,
            showDivider: index < steps.length - 1,
          ),
      ],
    ),
  );
}

class _Reading extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) => DesignSystemSectionCard(
    child: Row(
      spacing: context.designTokens.spacing.step4,
      children: [
        const DesignSystemSpinner(),
        Expanded(child: _Note(context.messages.socialImportReading)),
      ],
    ),
  );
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

    return _Sections([
      if (missing > 0)
        _Problem(
          title: messages.socialImportPartTitle(missing),
          text: messages.socialImportPartBody,
          tone: context.designTokens.colors.alert.warning.defaultColor,
        ),
      _Summary(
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
      _Files(
        files,
        onAdd: () => _controller(ref).chooseFiles(adding: true),
      ),
      if (categories.isNotEmpty && plan.newPosts > 0)
        _Section(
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
        _WideButton(
          label: plan.newPosts > 0
              ? messages.socialImportStart(plan.newPosts)
              : messages.socialImportGoOn,
          icon: LottiIcons.download,
          onPressed: _controller(ref).run,
        )
      else ...[
        _Note(messages.socialImportNothingNew),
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
    return _Sections([
      _Summary(
        title: messages.socialImportPostCount(state.done),
        text: messages.socialImportProgress(dates.length, '${now.year}'),
        chart: PostsPerYearChart(dates: dates, done: state.done),
      ),
      _Note(messages.socialImportCanLeave),
      _WideButton(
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
    return _Sections([
      if (state.end == SocialImportEnd.broken)
        _Problem(
          title: messages.socialImportBrokenTitle,
          text: messages.socialImportBrokenBody,
        ),
      _Summary(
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
        _WideButton(
          label: messages.socialImportGoOn,
          icon: LottiIcons.download,
          onPressed: _controller(ref).run,
        )
      // The first post may be one the user deleted or that was not saved.
      else if (state.preview.plan.deleted == 0 && result.failed == 0)
        _WideButton(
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
          _Note(messages.socialImportDeleteZips),
        _WideButton(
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

class _Sections extends StatelessWidget {
  const new(this.children);

  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: context.designTokens.spacing.sectionGap,
    children: children,
  );
}

class _Section extends StatelessWidget {
  const new({required this.title, required this.child});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final tokens = context.designTokens;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: tokens.spacing.step3,
      children: [
        Semantics(
          header: true,
          child: Text(
            title,
            style: tokens.typography.styles.subtitle.subtitle2.copyWith(
              color: tokens.colors.text.mediumEmphasis,
            ),
          ),
        ),
        child,
      ],
    );
  }
}

/// The count that matters now, with the years it spreads over.
class _Summary extends StatelessWidget {
  const new({
    required this.title,
    this.text,
    this.chart,
    this.facts = const [],
  });

  final String title;
  final String? text;
  final Widget? chart;
  final List<(IconData, String)> facts;

  @override
  Widget build(BuildContext context) {
    final tokens = context.designTokens;
    return DesignSystemSectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: tokens.spacing.step4,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                title,
                style: tokens.typography.styles.heading.heading2.copyWith(
                  color: tokens.colors.text.highEmphasis,
                ),
              ),
              if (text case final text?) _Note(text),
            ],
          ),
          ?chart,
          for (final (icon, fact) in facts)
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: tokens.spacing.step3,
              children: [
                Padding(
                  // Level with the first line of the text beside it.
                  padding: EdgeInsets.only(top: tokens.spacing.step2),
                  child: Icon(
                    icon,
                    size: tokens.spacing.step5,
                    color: tokens.colors.text.mediumEmphasis,
                  ),
                ),
                Expanded(child: _Note(fact)),
              ],
            ),
        ],
      ),
    );
  }
}

class _Files extends StatelessWidget {
  const new(this.files, {this.onAdd});

  final List<PickedZip> files;
  final VoidCallback? onAdd;

  @override
  Widget build(BuildContext context) {
    final messages = context.messages;
    return _Section(
      title: messages.socialImportYourFiles,
      child: DesignSystemGroupedList(
        padding: EdgeInsets.zero,
        children: [
          for (final (index, file) in files.indexed)
            DesignSystemListItem(
              title: file.name,
              titleMaxLines: 2,
              subtitle: formatDownloadMegabytes(messages, file.bytes),
              leading: const SettingsIcon(icon: LottiIcons.archive),
              showDivider: onAdd != null || index < files.length - 1,
              forcedState: DesignSystemListItemVisualState.idle,
            ),
          if (onAdd != null)
            DesignSystemListItem(
              title: messages.socialImportAddFile,
              leading: const SettingsIcon(icon: LottiIcons.add),
              onTap: onAdd,
            ),
        ],
      ),
    );
  }
}

class _Problem extends StatelessWidget {
  const new({required this.title, required this.text, this.tone});

  final String title;
  final String text;

  /// The error colour when null.
  final Color? tone;

  @override
  Widget build(BuildContext context) => DesignSystemInlineCallout(
    icon: LottiIcons.warning,
    title: title,
    text: text,
    tone: tone ?? context.designTokens.colors.alert.error.defaultColor,
    announce: true,
  );
}

class _Note extends StatelessWidget {
  const new(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    final tokens = context.designTokens;
    return Text(
      text,
      style: tokens.typography.styles.body.bodyMedium.copyWith(
        color: tokens.colors.text.mediumEmphasis,
      ),
    );
  }
}

class _WideButton extends StatelessWidget {
  const new({
    required this.label,
    required this.icon,
    required this.onPressed,
    this.isPrimary = true,
  });

  final String label;
  final IconData icon;
  final VoidCallback? onPressed;
  final bool isPrimary;

  @override
  Widget build(BuildContext context) => DesignSystemButton(
    label: label,
    leadingIcon: icon,
    size: DesignSystemButtonSize.large,
    variant: isPrimary
        ? DesignSystemButtonVariant.primary
        : DesignSystemButtonVariant.secondary,
    fullWidth: true,
    onPressed: onPressed,
  );
}

/// Opens the Logbook with nothing but the imported posts in it.
class _LogbookButton extends ConsumerWidget {
  const new();

  @override
  Widget build(BuildContext context, WidgetRef ref) => _WideButton(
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
