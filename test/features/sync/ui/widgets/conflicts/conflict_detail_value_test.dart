import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/relationship_data.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/features/journal/ui/widgets/avatar_crop_picture.dart';
import 'package:lotti/features/journal/ui/widgets/cover_art_thumbnail.dart';
import 'package:lotti/features/sync/ui/widgets/conflicts/conflict_detail_value.dart';
import 'package:lotti/features/sync/ui/widgets/conflicts/entry_field_diff.dart';
import 'package:lotti/get_it.dart';
import 'package:lotti/logic/persistence_logic.dart';
import 'package:lotti/services/editor_state_service.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../../helpers/fake_entry_controller.dart';
import '../../../../../helpers/journal_image_fixtures.dart';
import '../../../../../helpers/thumb_hash_fixtures.dart';
import '../../../../../mocks/mocks.dart';
import '../../../../../test_data/test_data.dart';
import '../../../../../widget_test_utils.dart';

void main() {
  setUp(() async {
    final documents = Directory.systemTemp.createTempSync('conflict_picture_');
    addTearDown(() => documents.deleteSync(recursive: true));
    await setUpTestGetIt(
      additionalSetup: () => getIt
        ..registerSingleton<Directory>(documents)
        ..registerSingleton<EditorStateService>(MockEditorStateService())
        ..registerSingleton<PersistenceLogic>(MockPersistenceLogic()),
    );
  });
  tearDown(tearDownTestGetIt);

  Future<void> pump(WidgetTester tester, String? raw, {String? thumbHash}) =>
      tester.pumpWidget(
        makeTestableWidgetNoScroll(
          Center(child: ConflictPicture(raw)),
          overrides: [
            createEntryControllerOverride(
              buildJournalImage(thumbHash: thumbHash),
            ),
          ],
        ),
      );

  String? photoOf(AvatarCrop? crop) => entryFieldValue(
    EntryField.avatar,
    testRelationship.copyWith(
      data: testRelationship.data.copyWith(
        avatarImageId: 'image-1',
        avatarCrop: crop,
      ),
    ),
  );

  testWidgets("a person's photo is framed as the version frames it", (
    tester,
  ) async {
    const crop = AvatarCrop(x: 0.2, y: 0.9, scale: 2.5);
    await pump(tester, photoOf(crop), thumbHash: sampleThumbHash);
    await tester.pump();
    expect(
      tester.widget<AvatarCropPicture>(find.byType(AvatarCropPicture)).crop,
      crop,
    );

    await pump(tester, photoOf(null), thumbHash: sampleThumbHash);
    await tester.pump();
    expect(
      tester.widget<AvatarCropPicture>(find.byType(AvatarCropPicture)).crop,
      const AvatarCrop(),
    );
  });

  testWidgets('a cover and a banner are cut where the version cuts them', (
    tester,
  ) async {
    for (final (id, crop) in [
      ('coverArtId', 'coverArtCropX'),
      ('bannerImageId', 'bannerCropX'),
    ]) {
      await pump(tester, jsonEncode({crop: 0.25, id: 'image-1'}));
      final picture = tester.widget<CoverArtThumbnail>(
        find.byType(CoverArtThumbnail),
      );
      expect((picture.imageId, picture.cropX), ('image-1', 0.25));
    }
  });

  testWidgets('a picture that has not arrived leaves a sign of one', (
    tester,
  ) async {
    await pump(tester, photoOf(null));
    await tester.pump();
    expect(find.byType(AvatarCropPicture), findsNothing);
    expect(find.byIcon(LottiIcons.image), findsOneWidget);
  });

  testWidgets('no picture is said', (tester) async {
    await pump(tester, null);
    expect(find.text('Not set'), findsOneWidget);
    expect(find.byIcon(LottiIcons.image), findsNothing);
  });
}
