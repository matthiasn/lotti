import 'package:lotti/classes/entry_text.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/classes/social_post_data.dart';

/// An imported post by an invented penguin.
SocialPostEntry socialPostEntry({
  String id = 'post-1',
  DateTime? at,
  String? text = 'First day on the ice.',
  SocialPostData data = const SocialPostData(platform: SocialPlatform.facebook),
}) {
  final date = at ?? DateTime(2012, 3, 15, 10);
  return SocialPostEntry(
    meta: Metadata(
      id: id,
      createdAt: date,
      updatedAt: date,
      dateFrom: date,
      dateTo: date,
    ),
    data: data,
    entryText: text == null ? null : EntryText(plainText: text),
  );
}
