import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/database/conversions.dart';
import 'package:lotti/database/database.dart';
import 'package:lotti/database/logging_types.dart';
import 'package:lotti/logic/persistence_logic.dart';
import 'package:lotti/logic/repositories/relationship_cascade.dart';
import 'package:lotti/services/domain_logging.dart';

/// Clears references to a deleted image from the entities that point at it,
/// so nothing is left rendering an id whose file and entry are gone.
///
/// Covers a task's cover art and a relationship's avatar and banner. The
/// avatar's crop goes with the avatar: a framing for an image that no longer
/// exists is not a value worth keeping, and leaving it behind would make a
/// later photo inherit the old photo's framing.
Future<void> clearImageReferences(
  String imageId, {
  required JournalDb journalDb,
  required PersistenceLogic persistenceLogic,
  required RelationshipCascade relationships,
  required DomainLogger domainLogger,
}) async {
  // Entities that link TO this image — the ones able to reference it.
  final linkedFromEntities = await journalDb.getLinkedToEntities(imageId);

  for (final dbEntity in linkedFromEntities) {
    final entity = fromDbEntity(dbEntity);
    if (entity is Task && entity.data.coverArtId == imageId) {
      await persistenceLogic.updateTask(
        journalEntityId: entity.id,
        change: (stored) => stored.coverArtId == imageId
            ? stored.copyWith(coverArtId: null)
            : stored,
      );
    }
    if (entity is RelationshipEntry) {
      final data = entity.data;
      final clearsAvatar = data.avatarImageId == imageId;
      final clearsBanner = data.bannerImageId == imageId;
      if (!clearsAvatar && !clearsBanner) continue;
      final cleared = await relationships.updateRelationship(
        entity.copyWith(
          data: data.copyWith(
            avatarImageId: clearsAvatar ? null : data.avatarImageId,
            avatarCrop: clearsAvatar ? null : data.avatarCrop,
            bannerImageId: clearsBanner ? null : data.bannerImageId,
          ),
        ),
      );
      // A refused write leaves the person pointing at an image that is
      // about to be tombstoned. The renderer tolerates that — the avatar's
      // "id known, nothing to show" face, the hero's plain wash — so the
      // deletion the user asked for goes ahead; the miss is recorded so it
      // can be found rather than silently outliving the image.
      if (!cleared) {
        domainLogger.log(
          LogDomain.persistence,
          'Could not clear image $imageId from relationship ${entity.id} '
          'before tombstoning it',
          subDomain: 'deleteJournalEntity',
          level: InsightLevel.warn,
        );
      }
    }
  }
}
