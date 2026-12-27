import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/classes/social_post_data.dart';
import 'package:lotti/features/design_system/components/chips/ds_pill.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/features/design_system/theme/photo_chrome_tokens.dart';
import 'package:lotti/features/journal/state/linked_entries_controller.dart';
import 'package:lotti/features/journal/ui/widgets/cover_art_thumbnail.dart';
import 'package:lotti/features/journal/ui/widgets/entry_image_widget.dart';
import 'package:lotti/features/journal/ui/widgets/entry_video_widget.dart';
import 'package:lotti/l10n/app_localizations_context.dart';
import 'package:lotti/utils/entry_tools.dart';
import 'package:lotti/utils/image_utils.dart';
import 'package:lotti/widgets/markdown_link_utils.dart';
import 'package:material_ui/material_ui.dart';

/// What an imported post says about itself above its text: the platform, the
/// place, who was tagged, and the album it was in.
class SocialPostHeading extends StatelessWidget {
  const new(this.post, {super.key});

  final SocialPostEntry post;

  @override
  Widget build(BuildContext context) {
    final tokens = context.designTokens;
    final messages = context.messages;
    final data = post.data;
    final title = data.kind == SocialPostKind.joined
        ? messages.socialPostJoined(data.platform.label)
        : data.title;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: tokens.spacing.step3,
      children: [
        Wrap(
          spacing: tokens.spacing.step2,
          runSpacing: tokens.spacing.step2,
          children: [
            _Fact(LottiIcons.chat, data.platform.label),
            if (data.place case final place?) _Fact(LottiIcons.location, place),
          ],
        ),
        if (title != null)
          Text(
            title,
            style: tokens.typography.styles.subtitle.subtitle1.copyWith(
              color: tokens.colors.text.highEmphasis,
            ),
          ),
        if (data.people.isNotEmpty)
          _Quiet(messages.socialPostWith(data.people.join(', '))),
      ],
    );
  }
}

/// What came with an imported post below its text: photos, videos, links,
/// likes and comments.
class SocialPostAttachments extends ConsumerWidget {
  const new(this.post, {super.key});

  final SocialPostEntry post;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tokens = context.designTokens;
    final data = post.data;
    final linked = {
      for (final entry in ref.watch(
        resolvedOutgoingLinkedEntriesProvider(post.meta.id),
      ))
        if (entry.meta.deletedAt == null) entry.meta.id: entry,
    };
    final media = [for (final id in data.mediaIds) ?linked[id]];
    final images = media.whereType<JournalImage>().toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: tokens.spacing.step4,
      children: [
        if (images.length == 1)
          EntryImageWidget(images.single)
        else if (images.isNotEmpty)
          SocialPostPhotos(images),
        for (final video in media.whereType<JournalVideo>())
          EntryVideoWidget(video, key: ValueKey(video.meta.id)),
        for (final link in data.links)
          InkWell(
            onTap: () => handleMarkdownLinkTap(link, link),
            child: Text(
              link,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: tokens.typography.styles.body.bodySmall.copyWith(
                color: tokens.colors.interactive.enabled,
              ),
            ),
          ),
        if (data.likes case final likes?)
          _Fact(
            LottiIcons.favorite,
            context.messages.socialPostLikes(likes),
          ),
        for (final comment in data.comments) _Comment(comment),
      ],
    );
  }
}

/// The photos of one post as squares, each of which opens large with the
/// others beside it. Of a long album the last square says how many more there
/// are.
class SocialPostPhotos extends StatelessWidget {
  const new(this.images, {super.key});

  final List<JournalImage> images;

  static const _columns = 3;
  static const _shown = 12;

  @override
  Widget build(BuildContext context) {
    final tokens = context.designTokens;
    final gap = tokens.spacing.step2;
    final shown = images.take(_shown).toList();
    final more = images.length - shown.length;
    return LayoutBuilder(
      builder: (context, constraints) {
        final columns = images.length == 2 ? 2 : _columns;
        final size = (constraints.maxWidth - gap * (columns - 1)) / columns;
        return Wrap(
          spacing: gap,
          runSpacing: gap,
          children: [
            for (final (index, image) in shown.indexed)
              Semantics(
                button: true,
                label: context.messages.entryTypeLabelJournalImage,
                child: GestureDetector(
                  onTap: () => _open(context, index),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(tokens.radii.s),
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        CoverArtThumbnail(imageId: image.meta.id, size: size),
                        if (more > 0 && index == shown.length - 1) ...[
                          const Positioned.fill(
                            child: ColoredBox(color: PhotoNeutralGlass.fill),
                          ),
                          Text(
                            '+$more',
                            style: tokens.typography.styles.heading.heading3
                                .copyWith(color: PhotoNeutralGlass.glyph),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ),
          ],
        );
      },
    );
  }

  void _open(BuildContext context, int index) {
    final files = [for (final it in images) File(getFullImagePath(it))];
    showFullscreenImageViewer(
      context,
      file: files[index],
      heroTag: 'social_post_${images[index].meta.id}',
      gallery: files,
      galleryDates: [for (final it in images) it.data.capturedAt],
      initialIndex: index,
    );
  }
}

class _Fact extends StatelessWidget {
  const new(this.icon, this.label);

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    final tokens = context.designTokens;
    return DsPill(
      variant: DsPillVariant.filled,
      shape: DsPillShape.tag,
      leading: Icon(
        icon,
        size: tokens.spacing.step4,
        color: tokens.colors.text.mediumEmphasis,
      ),
      label: label,
    );
  }
}

class _Comment extends StatelessWidget {
  const new(this.comment);

  final SocialComment comment;

  @override
  Widget build(BuildContext context) {
    final tokens = context.designTokens;
    final at = comment.at;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _Quiet(
          [
            ?comment.author,
            if (at != null) entryDateLabel(context, at),
          ].join(' · '),
        ),
        Text(
          comment.text,
          style: tokens.typography.styles.body.bodySmall.copyWith(
            color: tokens.colors.text.highEmphasis,
          ),
        ),
      ],
    );
  }
}

class _Quiet extends StatelessWidget {
  const new(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    final tokens = context.designTokens;
    return Text(
      text,
      style: tokens.typography.styles.others.caption.copyWith(
        color: tokens.colors.text.mediumEmphasis,
      ),
    );
  }
}
