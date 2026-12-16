import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:lotti/classes/vector_clock.dart';

part 'entry_link.g.dart';
part 'entry_link.freezed.dart';

@Freezed(fallbackUnion: 'basic')
abstract class EntryLink with _$EntryLink {
  const factory basic({
    required String id,
    required String fromId,
    required String toId,
    required DateTime createdAt,
    required DateTime updatedAt,
    required VectorClock? vectorClock,
    bool? hidden,
    bool? collapsed,
    DateTime? deletedAt,
  }) = BasicLink;

  const factory rating({
    required String id,
    required String fromId,
    required String toId,
    required DateTime createdAt,
    required DateTime updatedAt,
    required VectorClock? vectorClock,
    bool? hidden,
    bool? collapsed,
    DateTime? deletedAt,
  }) = RatingLink;

  const factory project({
    required String id,
    required String fromId,
    required String toId,
    required DateTime createdAt,
    required DateTime updatedAt,
    required VectorClock? vectorClock,
    bool? hidden,
    bool? collapsed,
    DateTime? deletedAt,
  }) = ProjectLink;

  /// `fromId` blocks `toId`; rendered as "is blocked by" from `toId`'s side.
  /// See ADR 0042 decision 1.
  const factory blocks({
    required String id,
    required String fromId,
    required String toId,
    required DateTime createdAt,
    required DateTime updatedAt,
    required VectorClock? vectorClock,
    bool? hidden,
    bool? collapsed,
    DateTime? deletedAt,
  }) = BlocksLink;

  /// `fromId` follows up on `toId`; rendered as "has follow-up" from
  /// `toId`'s side. See ADR 0042 decision 1.
  const factory followsUp({
    required String id,
    required String fromId,
    required String toId,
    required DateTime createdAt,
    required DateTime updatedAt,
    required VectorClock? vectorClock,
    bool? hidden,
    bool? collapsed,
    DateTime? deletedAt,
  }) = FollowsUpLink;

  /// `fromId` duplicates `toId` (`toId` is canonical); rendered as
  /// "is duplicated by" from `toId`'s side. See ADR 0042 decision 1.
  const factory duplicates({
    required String id,
    required String fromId,
    required String toId,
    required DateTime createdAt,
    required DateTime updatedAt,
    required VectorClock? vectorClock,
    bool? hidden,
    bool? collapsed,
    DateTime? deletedAt,
  }) = DuplicatesLink;

  /// `fromId` fixes the defect tracked by `toId`; rendered as "is fixed by"
  /// from `toId`'s side. See ADR 0042 decision 1.
  const factory fixes({
    required String id,
    required String fromId,
    required String toId,
    required DateTime createdAt,
    required DateTime updatedAt,
    required VectorClock? vectorClock,
    bool? hidden,
    bool? collapsed,
    DateTime? deletedAt,
  }) = FixesLink;

  /// `fromId` supersedes `toId` (`toId` is obsolete); rendered as
  /// "is superseded by" from `toId`'s side. See ADR 0042 decision 1.
  const factory supersedes({
    required String id,
    required String fromId,
    required String toId,
    required DateTime createdAt,
    required DateTime updatedAt,
    required VectorClock? vectorClock,
    bool? hidden,
    bool? collapsed,
    DateTime? deletedAt,
  }) = SupersedesLink;

  /// `fromId` is a relationship; `toId` is something on the person's
  /// timeline — a check-in or task (ADR 0038 decision 3), or a note, voice
  /// note, photo or meeting (ADR 0138) — mirroring [ProjectLink]'s
  /// direction. Readers resolve the kind from the target's journal `type`.
  const factory relationship({
    required String id,
    required String fromId,
    required String toId,
    required DateTime createdAt,
    required DateTime updatedAt,
    required VectorClock? vectorClock,
    bool? hidden,
    bool? collapsed,
    DateTime? deletedAt,
  }) = RelationshipLink;

  /// `fromId` constitutes `toId`: `fromId` is a charter entry — what the
  /// user wrote about what a goal is for and how its agent should coach —
  /// and `toId` is the goal's journal row. Deliberately the reverse of a
  /// check-in's link, so no reader of the goal's outgoing links can take a
  /// charter entry for a check-in, on this build or an older one. See
  /// ADR 0140.
  const factory charter({
    required String id,
    required String fromId,
    required String toId,
    required DateTime createdAt,
    required DateTime updatedAt,
    required VectorClock? vectorClock,
    bool? hidden,
    bool? collapsed,
    DateTime? deletedAt,
  }) = CharterLink;

  /// `fromId` is a goal's journal row; `toId` is a task that serves the
  /// goal — a step toward it, such as the next step a coaching session
  /// ends on — mirroring [ProjectLink]'s direction. A goal's other outgoing
  /// links are its check-ins, which are notes and recordings, so readers
  /// tell the two apart by the target's journal `type`, on this build and
  /// on an older one that reads this link as a basic link. See ADR 0194.
  const factory goal({
    required String id,
    required String fromId,
    required String toId,
    required DateTime createdAt,
    required DateTime updatedAt,
    required VectorClock? vectorClock,
    bool? hidden,
    bool? collapsed,
    DateTime? deletedAt,
  }) = GoalLink;

  factory fromJson(Map<String, dynamic> json) => _$EntryLinkFromJson(json);
}

/// The closed vocabulary of task-relationship semantics an [EntryLink] can
/// carry, plus the pre-existing untyped variants, the goal charter role
/// (ADR 0140) and the goal's tasks (ADR 0194). Growing this enum requires an ADR 0042 amendment (see "the
/// typed vocabulary is closed by design").
enum EntryLinkType {
  basic,
  rating,
  project,
  blocks,
  followsUp,
  duplicates,
  fixes,
  supersedes,
  relationship,
  charter,
  goal,
}

/// Builds the [EntryLink] union member matching this [EntryLinkType], so
/// creation call sites can select the relationship semantics through one
/// parameter instead of naming the factory constructor directly.
extension EntryLinkTypeFactory on EntryLinkType {
  EntryLink buildLink({
    required String id,
    required String fromId,
    required String toId,
    required DateTime createdAt,
    required DateTime updatedAt,
    required VectorClock? vectorClock,
    bool? hidden,
    bool? collapsed,
    DateTime? deletedAt,
  }) {
    switch (this) {
      case EntryLinkType.basic:
        return EntryLink.basic(
          id: id,
          fromId: fromId,
          toId: toId,
          createdAt: createdAt,
          updatedAt: updatedAt,
          vectorClock: vectorClock,
          hidden: hidden,
          collapsed: collapsed,
          deletedAt: deletedAt,
        );
      case EntryLinkType.rating:
        return EntryLink.rating(
          id: id,
          fromId: fromId,
          toId: toId,
          createdAt: createdAt,
          updatedAt: updatedAt,
          vectorClock: vectorClock,
          hidden: hidden,
          collapsed: collapsed,
          deletedAt: deletedAt,
        );
      case EntryLinkType.project:
        return EntryLink.project(
          id: id,
          fromId: fromId,
          toId: toId,
          createdAt: createdAt,
          updatedAt: updatedAt,
          vectorClock: vectorClock,
          hidden: hidden,
          collapsed: collapsed,
          deletedAt: deletedAt,
        );
      case EntryLinkType.blocks:
        return EntryLink.blocks(
          id: id,
          fromId: fromId,
          toId: toId,
          createdAt: createdAt,
          updatedAt: updatedAt,
          vectorClock: vectorClock,
          hidden: hidden,
          collapsed: collapsed,
          deletedAt: deletedAt,
        );
      case EntryLinkType.followsUp:
        return EntryLink.followsUp(
          id: id,
          fromId: fromId,
          toId: toId,
          createdAt: createdAt,
          updatedAt: updatedAt,
          vectorClock: vectorClock,
          hidden: hidden,
          collapsed: collapsed,
          deletedAt: deletedAt,
        );
      case EntryLinkType.duplicates:
        return EntryLink.duplicates(
          id: id,
          fromId: fromId,
          toId: toId,
          createdAt: createdAt,
          updatedAt: updatedAt,
          vectorClock: vectorClock,
          hidden: hidden,
          collapsed: collapsed,
          deletedAt: deletedAt,
        );
      case EntryLinkType.fixes:
        return EntryLink.fixes(
          id: id,
          fromId: fromId,
          toId: toId,
          createdAt: createdAt,
          updatedAt: updatedAt,
          vectorClock: vectorClock,
          hidden: hidden,
          collapsed: collapsed,
          deletedAt: deletedAt,
        );
      case EntryLinkType.supersedes:
        return EntryLink.supersedes(
          id: id,
          fromId: fromId,
          toId: toId,
          createdAt: createdAt,
          updatedAt: updatedAt,
          vectorClock: vectorClock,
          hidden: hidden,
          collapsed: collapsed,
          deletedAt: deletedAt,
        );
      case EntryLinkType.relationship:
        return EntryLink.relationship(
          id: id,
          fromId: fromId,
          toId: toId,
          createdAt: createdAt,
          updatedAt: updatedAt,
          vectorClock: vectorClock,
          hidden: hidden,
          collapsed: collapsed,
          deletedAt: deletedAt,
        );
      case EntryLinkType.charter:
        return EntryLink.charter(
          id: id,
          fromId: fromId,
          toId: toId,
          createdAt: createdAt,
          updatedAt: updatedAt,
          vectorClock: vectorClock,
          hidden: hidden,
          collapsed: collapsed,
          deletedAt: deletedAt,
        );
      case EntryLinkType.goal:
        return EntryLink.goal(
          id: id,
          fromId: fromId,
          toId: toId,
          createdAt: createdAt,
          updatedAt: updatedAt,
          vectorClock: vectorClock,
          hidden: hidden,
          collapsed: collapsed,
          deletedAt: deletedAt,
        );
    }
  }
}

/// The `linked_entries.type` column value for an [EntryLinkType], without
/// needing an [EntryLink] instance — used when removing a link the caller
/// only knows the type of (e.g. undoing a link it just created). Must agree
/// with [entryLinkTypeName] for every variant.
String entryLinkTypeDbName(EntryLinkType type) => switch (type) {
  EntryLinkType.basic => 'BasicLink',
  EntryLinkType.rating => 'RatingLink',
  EntryLinkType.project => 'ProjectLink',
  EntryLinkType.blocks => 'BlocksLink',
  EntryLinkType.followsUp => 'FollowsUpLink',
  EntryLinkType.duplicates => 'DuplicatesLink',
  EntryLinkType.fixes => 'FixesLink',
  EntryLinkType.supersedes => 'SupersedesLink',
  EntryLinkType.relationship => 'RelationshipLink',
  EntryLinkType.charter => 'CharterLink',
  EntryLinkType.goal => 'GoalLink',
};

/// The [EntryLinkType] of [link]'s union variant — the inverse of
/// [EntryLinkTypeFactory.buildLink], for callers that need to reason about a
/// loaded link's semantics (e.g. rendering its directed phrase) without
/// switching over the union themselves.
EntryLinkType entryLinkTypeOf(EntryLink link) => link.map(
  basic: (_) => EntryLinkType.basic,
  rating: (_) => EntryLinkType.rating,
  project: (_) => EntryLinkType.project,
  blocks: (_) => EntryLinkType.blocks,
  followsUp: (_) => EntryLinkType.followsUp,
  duplicates: (_) => EntryLinkType.duplicates,
  fixes: (_) => EntryLinkType.fixes,
  supersedes: (_) => EntryLinkType.supersedes,
  relationship: (_) => EntryLinkType.relationship,
  charter: (_) => EntryLinkType.charter,
  goal: (_) => EntryLinkType.goal,
);

/// The `linked_entries.type` column value for [link]'s union variant. Shared
/// by `linkedDbEntity` (the write path) and `JournalRepository`'s
/// `updateLink` change-detection so a variant change is never missed.
String entryLinkTypeName(EntryLink link) => link.map(
  basic: (_) => 'BasicLink',
  rating: (_) => 'RatingLink',
  project: (_) => 'ProjectLink',
  blocks: (_) => 'BlocksLink',
  followsUp: (_) => 'FollowsUpLink',
  duplicates: (_) => 'DuplicatesLink',
  fixes: (_) => 'FixesLink',
  supersedes: (_) => 'SupersedesLink',
  relationship: (_) => 'RelationshipLink',
  charter: (_) => 'CharterLink',
  goal: (_) => 'GoalLink',
);

/// The `updatedAt` for a local edit of a link whose stored version is
/// [replaced]: [now], or [replaced]'s own stamp when a device whose clock
/// runs ahead wrote that version.
///
/// An edit reserves its vector clock with the replaced version's as
/// `previous`, so it dominates that version; it must not rank below it on
/// `updatedAt` either. Links that are concurrent are ordered by `updatedAt`
/// (`JournalDb.upsertEntryLink`), and that order only agrees with the clocks
/// — so every device keeps the same version — when no successor is stamped
/// earlier than the version it succeeds.
DateTime linkEditTimestamp(EntryLink? replaced, DateTime now) {
  final stamp = replaced?.updatedAt;
  return stamp != null && stamp.isAfter(now) ? stamp : now;
}
