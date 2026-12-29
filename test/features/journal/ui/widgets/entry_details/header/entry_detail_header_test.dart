import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:intl/intl.dart';
import 'package:lotti/beamer/ai_skill_wiring.dart';
import 'package:lotti/classes/ai/ai_config.dart';
import 'package:lotti/classes/ai/skill_type.dart';
import 'package:lotti/classes/event_data.dart';
import 'package:lotti/classes/event_status.dart';
import 'package:lotti/classes/geolocation.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/classes/rating_data.dart';
import 'package:lotti/database/database.dart';
import 'package:lotti/database/editor_db.dart';
import 'package:lotti/features/ai/skills/built_in_skills.dart';
import 'package:lotti/features/ai/state/consts.dart';
import 'package:lotti/features/ai/state/skill_entity_provider.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/features/journal/ui/widgets/category_selection_icon_button.dart';
import 'package:lotti/features/journal/ui/widgets/entry_details/entry_datetime_widget.dart';
import 'package:lotti/features/journal/ui/widgets/entry_details/header/entry_detail_header.dart';
import 'package:lotti/features/journal/ui/widgets/entry_details/header/switch_icon_widget.dart';
import 'package:lotti/features/journal/ui/widgets/video_thumbnail.dart';
import 'package:lotti/features/ratings/repository/rating_repository.dart';
import 'package:lotti/features/ratings/ui/session_rating_modal.dart';
import 'package:lotti/get_it.dart';
import 'package:lotti/l10n/app_localizations_context.dart';
import 'package:lotti/logic/persistence_logic.dart';
import 'package:lotti/services/db_notification.dart';
import 'package:lotti/services/editor_state_service.dart';
import 'package:lotti/services/entities_cache_service.dart';
import 'package:lotti/services/link_service.dart';
import 'package:lotti/themes/theme.dart';
import 'package:lotti/utils/image_utils.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:path_provider/path_provider.dart';

import '../../../../../../classes/listen_fixtures.dart';
import '../../../../../../classes/social_post_fixtures.dart';
import '../../../../../../helpers/fake_video.dart';
import '../../../../../../helpers/fallbacks.dart';
import '../../../../../../helpers/path_provider.dart';
import '../../../../../../mocks/mocks.dart';
import '../../../../../../test_data/test_data.dart';
import '../../../../../../widget_test_utils.dart';

/// The spacing tokens as resolved inside the pumped header, so gap assertions
/// track the design system instead of duplicating token values.
DsSpacing _headerSpacing(WidgetTester tester) =>
    tester.element(find.byType(EntryDetailHeader)).designTokens.spacing;

/// The widths of the spacer boxes between the header's trailing action
/// controls (step2 at every width).
///
/// Inspects only the direct children of the header's outer Row (the one whose
/// leading child is the Expanded timestamp cluster), so same-width SizedBoxes
/// nested inside other header widgets can never pollute the result.
List<double> _trailingGapWidths(WidgetTester tester) {
  final spacing = _headerSpacing(tester);
  final headerRow = tester
      .widgetList<Row>(
        find.descendant(
          of: find.byType(EntryDetailHeader),
          matching: find.byType(Row),
        ),
      )
      .firstWhere((r) => r.children.isNotEmpty && r.children.first is Expanded);
  return headerRow.children
      .whereType<SizedBox>()
      .where(
        (s) => s.child == null && s.width == spacing.step2,
      )
      .map((s) => s.width!)
      .toList();
}

void main() {
  group('EntryDetailHeader', () {
    registerFallbackValue(fallbackJournalEntity);
    registerFallbackValue(FakeMetadata());
    registerFallbackValue((JournalEntity stored) => stored);
    final mockJournalDb = MockJournalDb();
    final mockPersistenceLogic = MockPersistenceLogic();

    /// The one change a toggle handed `PersistenceLogic.updateEntity` for
    /// [testTextEntry], applied to it as stored.
    JournalEntity toggled() {
      final change =
          verify(
                () => mockPersistenceLogic.updateEntity(
                  testTextEntry.meta.id,
                  captureAny(),
                ),
              ).captured.single
              as JournalEntity? Function(JournalEntity);
      return change(testTextEntry)!;
    }

    final mockEditorDb = MockEditorDb();
    final mockEditorStateService = MockEditorStateService();
    final mockEntitiesCacheService = MockEntitiesCacheService();

    setUpAll(() async {
      await getIt.reset();
      registerFallbackValue(FakeEntryText());
      registerFallbackValue(FakeQuillController());

      final mockUpdateNotifications = MockUpdateNotifications();

      when(() => mockUpdateNotifications.updateStream).thenAnswer(
        (_) => Stream<Set<String>>.fromIterable([]),
      );

      getIt
        ..registerSingleton<UpdateNotifications>(mockUpdateNotifications)
        ..registerSingleton<JournalDb>(mockJournalDb)
        ..registerSingleton<EntitiesCacheService>(mockEntitiesCacheService)
        ..registerSingleton<LinkService>(MockLinkService())
        ..registerSingleton<PersistenceLogic>(mockPersistenceLogic)
        ..registerSingleton<EditorDb>(mockEditorDb)
        ..registerSingleton<EditorStateService>(mockEditorStateService);

      when(() => mockUpdateNotifications.updateStream).thenAnswer(
        (_) => Stream<Set<String>>.fromIterable([]),
      );

      when(
        () => mockEditorStateService.entryWasSaved(
          id: any(named: 'id'),
          lastSaved: any(named: 'lastSaved'),
          controller: any(named: 'controller'),
        ),
      ).thenAnswer(
        (_) async {},
      );

      when(
        () => mockPersistenceLogic.updateEntity(any(), any()),
      ).thenAnswer(
        (_) async => true,
      );

      when(
        () => mockEntitiesCacheService.getCategoryById(any()),
      ).thenReturn(null);
      when(() => mockEntitiesCacheService.getHabitById(any())).thenReturn(null);
      when(
        () => mockEntitiesCacheService.getDataTypeById(any()),
      ).thenReturn(null);
      when(
        () => mockEntitiesCacheService.getDashboardById(any()),
      ).thenReturn(null);
      when(() => mockEntitiesCacheService.sortedCategories).thenReturn([]);

      when(
        () => mockJournalDb.journalEntityById(testTextEntry.meta.id),
      ).thenAnswer((_) async => testTextEntry);

      when(
        () => mockEditorStateService.getUnsavedStream(
          any(),
          any(),
        ),
      ).thenAnswer(
        (_) => Stream<bool>.fromIterable([false]),
      );
    });

    tearDownAll(() async {
      await getIt.reset();
    });

    testWidgets('tap star icon', (WidgetTester tester) async {
      await tester.pumpWidget(
        makeTestableWidgetWithScaffold(
          EntryDetailHeader(entryId: testTextEntry.meta.id),
          overrides: [skillEntityProvider.overrideWith(skillEntityFromJournal)],
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      // The entry is starred, so the header shows the *filled* star. Lucide
      // is stroke-only and has no filled set, so this glyph comes from the
      // generated LottiFilled font — see tool/icons/filled_font/README.md.
      final starIconActiveFinder = find.byIcon(LottiIconsFilled.star);
      expect(starIconActiveFinder, findsOneWidget);

      await tester.tap(starIconActiveFinder);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      // The tap unstars the entry as stored.
      expect(toggled().meta.starred, isFalse);
    });

    testWidgets('tap flagged icon', (WidgetTester tester) async {
      // Create a copy of testTextEntry with flag set to EntryFlag.import
      final flaggedTextEntry = testTextEntry.copyWith(
        meta: testTextEntry.meta.copyWith(flag: EntryFlag.import),
      );

      // Mock the database to return the flagged entry
      when(
        () => mockJournalDb.journalEntityById(testTextEntry.meta.id),
      ).thenAnswer((_) async => flaggedTextEntry);

      await tester.pumpWidget(
        makeTestableWidgetWithScaffold(
          EntryDetailHeader(entryId: testTextEntry.meta.id),
          overrides: [skillEntityProvider.overrideWith(skillEntityFromJournal)],
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      // Now the flag icon should be visible
      // Flagged, so the filled flag — this is the one toggle that had no
      // colour signal at all, and would otherwise be indistinguishable.
      final flagIconFinder = find.byIcon(LottiIconsFilled.flag);
      expect(flagIconFinder, findsOneWidget);

      await tester.tap(flagIconFinder);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      // The toggle flips the flag of the entry as stored.
      expect(toggled().meta.flag, EntryFlag.import);
    });

    testWidgets('the date leads the page of a note but not that of an '
        'imported post', (tester) async {
      Future<double?> dateSizeOf(JournalEntity entry) async {
        when(
          () => mockJournalDb.journalEntityById(entry.meta.id),
        ).thenAnswer((_) async => entry);
        await tester.pumpWidget(
          makeTestableWidgetWithScaffold(
            EntryDetailHeader(key: UniqueKey(), entryId: entry.meta.id),
            overrides: [
              skillEntityProvider.overrideWith(skillEntityFromJournal),
            ],
          ),
        );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 300));
        return tester
            .widget<Text>(
              find.descendant(
                of: find.byType(EntryDatetimeWidget),
                matching: find.byType(Text),
              ),
            )
            .style
            ?.fontSize;
      }

      final ofNote = await dateSizeOf(testTextEntry);
      final ofPost = await dateSizeOf(socialPostEntry());

      expect(ofPost, lessThan(ofNote!));
      expect(await dateSizeOf(listenEntry()), ofPost);
      expect(
        ofPost,
        dsTokensLight.typography.styles.others.caption.fontSize,
      );
    });

    testWidgets(
      'does not overflow / clip trailing actions at a narrow phone width',
      (WidgetTester tester) async {
        // A flagged entry maximizes the trailing rail (AI + flag + star +
        // overflow). Constrain to a small-phone content width to reproduce the
        // header overflow that clipped the overflow `…` on narrow screens.
        final flaggedTextEntry = testTextEntry.copyWith(
          meta: testTextEntry.meta.copyWith(flag: EntryFlag.import),
        );
        when(
          () => mockJournalDb.journalEntityById(testTextEntry.meta.id),
        ).thenAnswer((_) async => flaggedTextEntry);

        await tester.pumpWidget(
          makeTestableWidgetWithScaffold(
            Align(
              // Anchor at the left edge so the box spans x: 0..280 and the
              // overflow control's global x maps directly to the 280px width.
              alignment: Alignment.topLeft,
              child: SizedBox(
                width: 280,
                child: EntryDetailHeader(
                  entryId: testTextEntry.meta.id,
                  inLinkedEntries: true,
                ),
              ),
            ),
            overrides: [
              skillEntityProvider.overrideWith(skillEntityFromJournal),
            ],
          ),
        );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 300));

        // No RenderFlex overflow was thrown while laying out the row...
        expect(tester.takeException(), isNull);
        // ...and the trailing overflow control is present and rendered within
        // the 280px width (not clipped off the right edge).
        final overflow = find.byIcon(LottiIcons.more);
        expect(overflow, findsOneWidget);
        expect(tester.getTopRight(overflow).dx, lessThanOrEqualTo(280));
      },
    );

    testWidgets(
      'uses compact trailing gaps so the timestamp keeps room at narrow width',
      (WidgetTester tester) async {
        // Flag + AI skill maximize the trailing rail (AI + flag + star +
        // overflow, four full 48px controls) — the worst case that squeezed
        // the timestamp to `20…` on phones.
        final flaggedTextEntry = testTextEntry.copyWith(
          meta: testTextEntry.meta.copyWith(flag: EntryFlag.import),
        );
        when(
          () => mockJournalDb.journalEntityById(testTextEntry.meta.id),
        ).thenAnswer((_) async => flaggedTextEntry);

        final textSkill = AiConfig.skill(
          id: 'skill-narrow-header',
          name: 'Narrow Header Skill',
          createdAt: DateTime(2024, 3, 15),
          skillType: SkillType.audioSummary,
          requiredInputModalities: const [Modality.text],
          systemInstructions: 'sys',
          userInstructions: 'usr',
        ) as AiConfigSkill;

        const headerWidth = 300.0;
        await tester.pumpWidget(
          makeTestableWidgetWithScaffold(
            Align(
              alignment: Alignment.topLeft,
              child: SizedBox(
                width: headerWidth,
                child: EntryDetailHeader(
                  entryId: testTextEntry.meta.id,
                  inLinkedEntries: true,
                ),
              ),
            ),
            overrides: [
              skillEntityProvider.overrideWith(skillEntityFromJournal),
              skillRegistryProvider.overrideWithValue([textSkill]),
            ],
          ),
        );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 300));

        expect(tester.takeException(), isNull);
        // All four trailing controls render...
        expect(find.byIcon(LottiIcons.assistant), findsOneWidget);
        expect(find.byIcon(LottiIconsFilled.flag), findsOneWidget);
        expect(find.byIcon(LottiIconsFilled.star), findsOneWidget);
        expect(find.byIcon(LottiIcons.more), findsOneWidget);
        // ...separated by compact step2 gaps.
        final spacing = _headerSpacing(tester);
        expect(_trailingGapWidths(tester), List.filled(3, spacing.step2));
        // The reclaimed width goes to the timestamp: the rail is
        // 4 × 48 + 3 × step2 = 204px, so the leading cluster keeps
        // 300 − 204 = 96px for the leading cluster. The flag — the first of
        // the two status glyphs, which lead the rail — is the first trailing
        // slot, so its left edge marks that width.
        final compactRail = 4 * AppTheme.headerActionWidth + 3 * spacing.step2;
        final flagButton = find.ancestor(
          of: find.byIcon(LottiIconsFilled.flag),
          matching: find.byType(IconButton),
        );
        expect(
          tester.getTopLeft(flagButton).dx,
          moreOrLessEquals(headerWidth - compactRail),
        );
      },
    );

    testWidgets(
      'uses compact step2 gaps between trailing actions when the header is '
      'wide',
      (WidgetTester tester) async {
        final flaggedTextEntry = testTextEntry.copyWith(
          meta: testTextEntry.meta.copyWith(flag: EntryFlag.import),
        );
        when(
          () => mockJournalDb.journalEntityById(testTextEntry.meta.id),
        ).thenAnswer((_) async => flaggedTextEntry);

        final textSkill = AiConfig.skill(
          id: 'skill-wide-header',
          name: 'Wide Header Skill',
          createdAt: DateTime(2024, 3, 15),
          skillType: SkillType.audioSummary,
          requiredInputModalities: const [Modality.text],
          systemInstructions: 'sys',
          userInstructions: 'usr',
        ) as AiConfigSkill;

        // Full test-surface width (800px): the compact gaps remain uniform.
        await tester.pumpWidget(
          makeTestableWidgetWithScaffold(
            EntryDetailHeader(
              entryId: testTextEntry.meta.id,
              inLinkedEntries: true,
            ),
            overrides: [
              skillEntityProvider.overrideWith(skillEntityFromJournal),
              skillRegistryProvider.overrideWithValue([textSkill]),
            ],
          ),
        );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 300));

        expect(find.byIcon(LottiIcons.assistant), findsOneWidget);
        expect(
          _trailingGapWidths(tester),
          List.filled(3, _headerSpacing(tester).step2),
        );
      },
    );

    testWidgets(
      'uses compact gaps without an invisible AI slot at narrow width',
      (WidgetTester tester) async {
        // Same flagged entry and 330px width as the compression test above,
        // but with no AI skills the assistant slot must not render — and must
        // not be counted: three real controls (flag + star + overflow) leave
        // the timestamp 178px with the compact gaps.
        final flaggedTextEntry = testTextEntry.copyWith(
          meta: testTextEntry.meta.copyWith(flag: EntryFlag.import),
        );
        when(
          () => mockJournalDb.journalEntityById(testTextEntry.meta.id),
        ).thenAnswer((_) async => flaggedTextEntry);

        const headerWidth = 330.0;
        await tester.pumpWidget(
          makeTestableWidgetWithScaffold(
            Align(
              alignment: Alignment.topLeft,
              child: SizedBox(
                width: headerWidth,
                child: EntryDetailHeader(
                  entryId: testTextEntry.meta.id,
                  inLinkedEntries: true,
                ),
              ),
            ),
            overrides: [
              skillEntityProvider.overrideWith(skillEntityFromJournal),
              skillRegistryProvider.overrideWithValue(const <AiConfigSkill>[]),
            ],
          ),
        );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 300));

        expect(tester.takeException(), isNull);
        expect(find.byIcon(LottiIcons.assistant), findsNothing);
        expect(find.byIcon(LottiIconsFilled.flag), findsOneWidget);
        expect(find.byIcon(LottiIconsFilled.star), findsOneWidget);
        expect(find.byIcon(LottiIcons.more), findsOneWidget);
        expect(
          _trailingGapWidths(tester),
          List.filled(2, _headerSpacing(tester).step2),
        );
      },
    );

    testWidgets(
      'collapsible expanded header also uses its five-control compact rail at '
      'phone width',
      (WidgetTester tester) async {
        // Flag + star + AI + overflow + chevron: the five-control rail from
        // the linked-entries screenshot that left the date only `20…`.
        final flaggedTextEntry = testTextEntry.copyWith(
          meta: testTextEntry.meta.copyWith(flag: EntryFlag.import),
        );
        when(
          () => mockJournalDb.journalEntityById(testTextEntry.meta.id),
        ).thenAnswer((_) async => flaggedTextEntry);

        final textSkill = AiConfig.skill(
          id: 'skill-collapsible-header',
          name: 'Collapsible Header Skill',
          createdAt: DateTime(2024, 3, 15),
          skillType: SkillType.audioSummary,
          requiredInputModalities: const [Modality.text],
          systemInstructions: 'sys',
          userInstructions: 'usr',
        ) as AiConfigSkill;

        const headerWidth = 360.0;
        await tester.pumpWidget(
          makeTestableWidgetWithScaffold(
            Align(
              alignment: Alignment.topLeft,
              child: SizedBox(
                width: headerWidth,
                child: EntryDetailHeader(
                  entryId: testTextEntry.meta.id,
                  inLinkedEntries: true,
                  isCollapsible: true,
                  onToggleCollapse: () {},
                ),
              ),
            ),
            overrides: [
              skillEntityProvider.overrideWith(skillEntityFromJournal),
              skillRegistryProvider.overrideWithValue([textSkill]),
            ],
          ),
        );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 300));

        expect(tester.takeException(), isNull);
        expect(find.byIcon(LottiIcons.expand), findsOneWidget);
        expect(find.byIcon(LottiIcons.assistant), findsOneWidget);
        // Four compact gaps between the five controls.
        final spacing = _headerSpacing(tester);
        expect(_trailingGapWidths(tester), List.filled(4, spacing.step2));
        // Rail: 5 × 48 + 4 × step2 = 256px, leaving the timestamp 104px. The
        // flag is the first trailing slot, so its left edge marks it.
        final compactRail = 5 * AppTheme.headerActionWidth + 4 * spacing.step2;
        final flagButton = find.ancestor(
          of: find.byIcon(LottiIconsFilled.flag),
          matching: find.byType(IconButton),
        );
        expect(
          tester.getTopLeft(flagButton).dx,
          moreOrLessEquals(headerWidth - compactRail),
        );
        // ...and the chevron closes the rail on the right, past the overflow:
        // it discloses the row, so it trails every action on the entry.
        final chevronButton = find.ancestor(
          of: find.byIcon(LottiIcons.expand),
          matching: find.byType(IconButton),
        );
        final overflowButton = find.ancestor(
          of: find.byIcon(LottiIcons.more),
          matching: find.byType(IconButton),
        );
        expect(
          tester.getTopLeft(chevronButton).dx,
          greaterThanOrEqualTo(tester.getTopRight(overflowButton).dx),
        );
      },
    );

    testWidgets('rating entry shows the edit affordance in the header', (
      WidgetTester tester,
    ) async {
      final ratingEntry = RatingEntry(
        meta: Metadata(
          id: 'rating-header-1',
          createdAt: DateTime(2024, 6, 15),
          updatedAt: DateTime(2024, 6, 15),
          dateFrom: DateTime(2024, 6, 15),
          dateTo: DateTime(2024, 6, 15),
        ),
        data: const RatingData(targetId: 'target-1', dimensions: []),
      );

      when(
        () => mockJournalDb.journalEntityById(ratingEntry.meta.id),
      ).thenAnswer((_) async => ratingEntry);

      await tester.pumpWidget(
        makeTestableWidgetWithScaffold(
          EntryDetailHeader(entryId: ratingEntry.meta.id),
          overrides: [skillEntityProvider.overrideWith(skillEntityFromJournal)],
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      // The rating edit pencil lives in the header action cluster (not orphaned
      // in the summary body), so it renders for a RatingEntry header.
      expect(find.byIcon(LottiIcons.edit), findsOneWidget);
    });

    testWidgets('tapping the rating edit affordance opens the rating modal', (
      WidgetTester tester,
    ) async {
      final ratingEntry = RatingEntry(
        meta: Metadata(
          id: 'rating-header-tap',
          createdAt: DateTime(2024, 6, 15),
          updatedAt: DateTime(2024, 6, 15),
          dateFrom: DateTime(2024, 6, 15),
          dateTo: DateTime(2024, 6, 15),
        ),
        data: const RatingData(targetId: 'target-1', dimensions: []),
      );

      when(
        () => mockJournalDb.journalEntityById(ratingEntry.meta.id),
      ).thenAnswer((_) async => ratingEntry);

      // The opened modal loads the existing rating through the repository; a
      // null result keeps it in the (empty) editable state.
      final mockRatingRepository = MockRatingRepository();
      when(
        () => mockRatingRepository.getRatingForTargetEntry('target-1'),
      ).thenAnswer((_) async => null);

      await tester.pumpWidget(
        makeTestableWidgetWithScaffold(
          EntryDetailHeader(entryId: ratingEntry.meta.id),
          overrides: [
            skillEntityProvider.overrideWith(skillEntityFromJournal),
            ratingRepositoryProvider.overrideWithValue(mockRatingRepository),
          ],
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      await tester.tap(find.byIcon(LottiIcons.edit));
      await tester.pumpAndSettle();

      // The header's onPressed routed into RatingModal.show with the entry's
      // target/catalog, presenting the rating sheet.
      expect(find.byType(RatingModal), findsOneWidget);
    });

    testWidgets('tap private icon', (WidgetTester tester) async {
      await tester.pumpWidget(
        makeTestableWidgetWithScaffold(
          EntryDetailHeader(
            entryId: testTextEntry.meta.id,
          ),
          overrides: [skillEntityProvider.overrideWith(skillEntityFromJournal)],
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      final moreHorizIconFinder = find.byIcon(LottiIcons.more);
      await tester.tap(moreHorizIconFinder);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      final lockIconFinder = find.byIcon(LottiIcons.unlocked);

      expect(lockIconFinder, findsOneWidget);

      await tester.tap(lockIconFinder);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      // The tap makes the entry as stored private.
      expect(toggled().meta.private, isTrue);
    });

    testWidgets('save button invisible when saved/clean', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        makeTestableWidgetWithScaffold(
          EntryDetailHeader(entryId: testTextEntry.meta.id),
          overrides: [skillEntityProvider.overrideWith(skillEntityFromJournal)],
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      final saveButtonFinder = find.text('SAVE');
      expect(saveButtonFinder, findsNothing);
    });

    testWidgets('map action not visible when no geolocation exists', (
      WidgetTester tester,
    ) async {
      // Create an entry without geolocation
      final entryWithoutGeo = testTextEntry.copyWith(geolocation: null);
      when(
        () => mockJournalDb.journalEntityById(testTextEntry.meta.id),
      ).thenAnswer((_) async => entryWithoutGeo);

      await tester.pumpWidget(
        makeTestableWidgetWithScaffold(
          EntryDetailHeader(entryId: testTextEntry.meta.id),
          overrides: [skillEntityProvider.overrideWith(skillEntityFromJournal)],
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      final moreHorizIconFinder = find.byIcon(LottiIcons.more);
      await tester.tap(moreHorizIconFinder);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      // Map action should not be visible when there's no geolocation
      final mapIconOutlinedFinder = find.byIcon(LottiIcons.map);
      final mapIconFilledFinder = find.byIcon(LottiIcons.map);
      expect(mapIconOutlinedFinder, findsNothing);
      expect(mapIconFilledFinder, findsNothing);

      // Also verify the text is not present
      expect(find.text('Show map'), findsNothing);
      expect(find.text('Hide map'), findsNothing);
    });

    testWidgets('map action visible and tappable when geolocation exists', (
      WidgetTester tester,
    ) async {
      // testTextEntry already has geolocation, so we should see the map action
      when(
        () => mockJournalDb.journalEntityById(testTextEntry.meta.id),
      ).thenAnswer((_) async => testTextEntry);

      await tester.pumpWidget(
        makeTestableWidgetWithScaffold(
          EntryDetailHeader(entryId: testTextEntry.meta.id),
          overrides: [skillEntityProvider.overrideWith(skillEntityFromJournal)],
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      final moreHorizIconFinder = find.byIcon(LottiIcons.more);
      await tester.tap(moreHorizIconFinder);
      // Give overlay animation an extra frame to complete to avoid
      // transient debugNeedsLayout during hit testing on fractional translations.
      await tester.pump(const Duration(milliseconds: 400));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      // The map action should be visible with the outlined icon initially
      final mapIconFinder = find.byIcon(LottiIcons.map);
      expect(mapIconFinder, findsOneWidget);
      expect(find.text('Show map'), findsOneWidget);

      // Tap the map action (icon is in an overlay; ensure layout is stable first)
      await tester.ensureVisible(mapIconFinder);
      await tester.pump();
      await tester.tap(mapIconFinder, warnIfMissed: false);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
    });

    testWidgets('map action not visible for Task entries', (
      WidgetTester tester,
    ) async {
      // Create a Task entry with geolocation (map should still not show)
      final taskEntry = testTask.copyWith(
        geolocation: Geolocation(
          geohashString: '',
          longitude: 13.43,
          latitude: 52.51,
          createdAt: DateTime(2022, 7, 7, 13),
        ),
      );
      when(
        () => mockJournalDb.journalEntityById(taskEntry.meta.id),
      ).thenAnswer((_) async => taskEntry);

      await tester.pumpWidget(
        makeTestableWidgetWithScaffold(
          EntryDetailHeader(entryId: taskEntry.meta.id),
          overrides: [skillEntityProvider.overrideWith(skillEntityFromJournal)],
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      final moreHorizIconFinder = find.byIcon(LottiIcons.more);
      await tester.tap(moreHorizIconFinder);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      // Map action should not be visible for tasks even with geolocation
      final mapIconOutlinedFinder = find.byIcon(LottiIcons.map);
      final mapIconFilledFinder = find.byIcon(LottiIcons.map);
      expect(mapIconOutlinedFinder, findsNothing);
      expect(mapIconFilledFinder, findsNothing);
    });

    testWidgets('entry date is visible', (WidgetTester tester) async {
      await tester.pumpWidget(
        makeTestableWidgetWithScaffold(
          EntryDetailHeader(
            entryId: testTextEntry.meta.id,
          ),
          overrides: [skillEntityProvider.overrideWith(skillEntityFromJournal)],
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      final local = testTextEntry.meta.dateFrom.toLocal();
      // The time half goes through the platform-aware TimeOfDay formatting the
      // widget uses; which clock it picks is asserted in
      // entry_datetime_widget_test.dart, this only needs the stamp present.
      final entryDateFromFinder = find.text(
        // The device's numeric order now, with its own clock.
        '${DateFormat.yMd().format(local)} '
        '${TimeOfDay.fromDateTime(local).format(tester.element(find.byType(EntryDetailHeader)))}',
      );
      expect(entryDateFromFinder, findsOneWidget);
    });

    testWidgets(
      'AI assistant icon is visible for text entries when text-modality '
      'skills are available',
      (WidgetTester tester) async {
        final textSkill = AiConfig.skill(
          id: 'skill-test-text-1',
          name: 'Test Text Skill',
          createdAt: DateTime(2024, 3, 15),
          skillType: SkillType.audioSummary,
          requiredInputModalities: const [Modality.text],
          systemInstructions: 'sys',
          userInstructions: 'usr',
        ) as AiConfigSkill;

        await tester.pumpWidget(
          makeTestableWidgetWithScaffold(
            EntryDetailHeader(entryId: testTextEntry.meta.id),
            overrides: [
              skillEntityProvider.overrideWith(skillEntityFromJournal),
              skillRegistryProvider.overrideWithValue([textSkill]),
            ],
          ),
        );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 300));

        expect(find.byIcon(LottiIcons.assistant), findsOneWidget);
      },
    );

    testWidgets(
      'AI assistant icon is hidden for text entries when no skills match',
      (WidgetTester tester) async {
        await tester.pumpWidget(
          makeTestableWidgetWithScaffold(
            EntryDetailHeader(entryId: testTextEntry.meta.id),
            overrides: [
              skillEntityProvider.overrideWith(skillEntityFromJournal),
              skillRegistryProvider.overrideWithValue(const []),
            ],
          ),
        );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 300));

        expect(find.byIcon(LottiIcons.assistant), findsNothing);
      },
    );
  });
  group('EntryDetailHeader — collapsible', () {
    group('EntryDetailHeader Collapsible', () {
      final mockJournalDb = MockJournalDb();
      final mockEditorDb = MockEditorDb();
      final mockEditorStateService = MockEditorStateService();
      final mockEntitiesCacheService = MockEntitiesCacheService();

      setUpAll(() async {
        await getIt.reset();
        registerFallbackValue(fallbackJournalEntity);
        registerFallbackValue(FakeMetadata());
        registerFallbackValue(FakeEntryText());
        registerFallbackValue(FakeQuillController());

        final mockUpdateNotifications = MockUpdateNotifications();
        final mockPersistenceLogic = MockPersistenceLogic();

        when(() => mockUpdateNotifications.updateStream).thenAnswer(
          (_) => Stream<Set<String>>.fromIterable([]),
        );

        getIt
          ..registerSingleton<UpdateNotifications>(mockUpdateNotifications)
          ..registerSingleton<JournalDb>(mockJournalDb)
          ..registerSingleton<EntitiesCacheService>(mockEntitiesCacheService)
          ..registerSingleton<LinkService>(MockLinkService())
          ..registerSingleton<PersistenceLogic>(mockPersistenceLogic)
          ..registerSingleton<EditorDb>(mockEditorDb)
          ..registerSingleton<EditorStateService>(mockEditorStateService);

        when(
          () => mockEditorStateService.entryWasSaved(
            id: any(named: 'id'),
            lastSaved: any(named: 'lastSaved'),
            controller: any(named: 'controller'),
          ),
        ).thenAnswer((_) async {});

        when(
          () => mockPersistenceLogic.updateEntity(any(), any()),
        ).thenAnswer((_) async => true);

        when(
          () => mockEntitiesCacheService.getCategoryById(any()),
        ).thenReturn(null);
        when(
          () => mockEntitiesCacheService.getHabitById(any()),
        ).thenReturn(null);
        when(
          () => mockEntitiesCacheService.getDataTypeById(any()),
        ).thenReturn(null);
        when(
          () => mockEntitiesCacheService.getDashboardById(any()),
        ).thenReturn(null);
        when(() => mockEntitiesCacheService.sortedCategories).thenReturn([]);

        when(
          () => mockEditorStateService.getUnsavedStream(any(), any()),
        ).thenAnswer(
          (_) => Stream<bool>.fromIterable([false]),
        );
      });

      tearDownAll(() async {
        await getIt.reset();
      });

      group('default header (non-collapsible)', () {
        testWidgets('shows menu but no collapse arrow', (tester) async {
          when(
            () => mockJournalDb.journalEntityById(testImageEntry.meta.id),
          ).thenAnswer((_) async => testImageEntry);

          await tester.pumpWidget(
            makeTestableWidgetWithScaffold(
              EntryDetailHeader(
                entryId: testImageEntry.meta.id,
              ),
              overrides: [
                skillEntityProvider.overrideWith(skillEntityFromJournal),
              ],
            ),
          );
          await tester.pump();
          await tester.pump(const Duration(milliseconds: 300));

          expect(find.byIcon(LottiIcons.more), findsOneWidget);
          expect(find.byIcon(LottiIcons.expand), findsNothing);
        });
      });

      group('collapsible header - expanded state', () {
        testWidgets('shows collapse arrow, menu, and no preview icons', (
          tester,
        ) async {
          when(
            () => mockJournalDb.journalEntityById(testImageEntry.meta.id),
          ).thenAnswer((_) async => testImageEntry);

          await tester.pumpWidget(
            makeTestableWidgetWithScaffold(
              EntryDetailHeader(
                entryId: testImageEntry.meta.id,
                inLinkedEntries: true,
                isCollapsible: true,
                onToggleCollapse: () {},
              ),
              overrides: [
                skillEntityProvider.overrideWith(skillEntityFromJournal),
              ],
            ),
          );
          await tester.pump();
          await tester.pump(const Duration(milliseconds: 300));

          expect(find.byIcon(LottiIcons.expand), findsOneWidget);
          expect(find.byIcon(LottiIcons.more), findsOneWidget);
          // When expanded, no thumbnail or mic icon in the header
          expect(find.byIcon(LottiIcons.mic), findsNothing);
        });
      });

      group('collapsible header - collapsed state', () {
        testWidgets(
          'shows mic icon, duration, collapse arrow, but hides menu for audio',
          (tester) async {
            when(
              () => mockJournalDb.journalEntityById(testAudioEntry.meta.id),
            ).thenAnswer((_) async => testAudioEntry);

            await tester.pumpWidget(
              makeTestableWidgetWithScaffold(
                EntryDetailHeader(
                  entryId: testAudioEntry.meta.id,
                  inLinkedEntries: true,
                  isCollapsible: true,
                  isCollapsed: true,
                  onToggleCollapse: () {},
                ),
                overrides: [
                  skillEntityProvider.overrideWith(skillEntityFromJournal),
                ],
              ),
            );
            await tester.pump();
            await tester.pump(const Duration(milliseconds: 300));

            expect(find.byIcon(LottiIcons.mic), findsOneWidget);
            // testAudioEntry has duration of 1 hour -> h:mm:ss format
            expect(find.text('01:00:00'), findsOneWidget);
            expect(find.byIcon(LottiIcons.expand), findsOneWidget);
            expect(find.byIcon(LottiIcons.more), findsNothing);
          },
        );

        testWidgets('does NOT show mic icon when audio entry is expanded', (
          tester,
        ) async {
          when(
            () => mockJournalDb.journalEntityById(testAudioEntry.meta.id),
          ).thenAnswer((_) async => testAudioEntry);

          await tester.pumpWidget(
            makeTestableWidgetWithScaffold(
              EntryDetailHeader(
                entryId: testAudioEntry.meta.id,
                inLinkedEntries: true,
                isCollapsible: true,
                onToggleCollapse: () {},
              ),
              overrides: [
                skillEntityProvider.overrideWith(skillEntityFromJournal),
              ],
            ),
          );
          await tester.pump();
          await tester.pump(const Duration(milliseconds: 300));

          expect(find.byIcon(LottiIcons.mic), findsNothing);
        });
      });

      group('collapsible header - collapsed text entry', () {
        testWidgets(
          'shows text icon, collapse arrow, and date but hides menu',
          (
            tester,
          ) async {
            when(
              () => mockJournalDb.journalEntityById(testTextEntry.meta.id),
            ).thenAnswer((_) async => testTextEntry);

            await tester.pumpWidget(
              makeTestableWidgetWithScaffold(
                EntryDetailHeader(
                  entryId: testTextEntry.meta.id,
                  inLinkedEntries: true,
                  isCollapsible: true,
                  isCollapsed: true,
                  onToggleCollapse: () {},
                ),
                overrides: [
                  skillEntityProvider.overrideWith(skillEntityFromJournal),
                ],
              ),
            );
            await tester.pump();
            await tester.pump(const Duration(milliseconds: 300));

            expect(find.byIcon(LottiIcons.description), findsOneWidget);
            expect(find.byIcon(LottiIcons.expand), findsOneWidget);
            expect(find.byType(EntryDatetimeWidget), findsOneWidget);
            expect(find.byIcon(LottiIcons.more), findsNothing);
          },
        );

        testWidgets('does NOT show text icon when text entry is expanded', (
          tester,
        ) async {
          when(
            () => mockJournalDb.journalEntityById(testTextEntry.meta.id),
          ).thenAnswer((_) async => testTextEntry);

          await tester.pumpWidget(
            makeTestableWidgetWithScaffold(
              EntryDetailHeader(
                entryId: testTextEntry.meta.id,
                inLinkedEntries: true,
                isCollapsible: true,
                onToggleCollapse: () {},
              ),
              overrides: [
                skillEntityProvider.overrideWith(skillEntityFromJournal),
              ],
            ),
          );
          await tester.pump();
          await tester.pump(const Duration(milliseconds: 300));

          expect(find.byIcon(LottiIcons.description), findsNothing);
          expect(find.byIcon(LottiIcons.expand), findsOneWidget);
          expect(find.byIcon(LottiIcons.more), findsOneWidget);
        });
      });

      group('collapse toggle callback', () {
        testWidgets('calls onToggleCollapse when collapse arrow is tapped', (
          tester,
        ) async {
          var toggled = false;

          when(
            () => mockJournalDb.journalEntityById(testImageEntry.meta.id),
          ).thenAnswer((_) async => testImageEntry);

          await tester.pumpWidget(
            makeTestableWidgetWithScaffold(
              EntryDetailHeader(
                entryId: testImageEntry.meta.id,
                inLinkedEntries: true,
                isCollapsible: true,
                onToggleCollapse: () => toggled = true,
              ),
              overrides: [
                skillEntityProvider.overrideWith(skillEntityFromJournal),
              ],
            ),
          );
          await tester.pump();
          await tester.pump(const Duration(milliseconds: 300));

          final collapseArrow = find.byIcon(LottiIcons.expand);
          expect(collapseArrow, findsOneWidget);

          await tester.tap(collapseArrow);
          await tester.pump();

          expect(toggled, isTrue);
        });

        testWidgets('labels the expanded collapse control and its state', (
          tester,
        ) async {
          final semantics = tester.ensureSemantics();
          when(
            () => mockJournalDb.journalEntityById(testImageEntry.meta.id),
          ).thenAnswer((_) async => testImageEntry);

          await tester.pumpWidget(
            makeTestableWidgetWithScaffold(
              EntryDetailHeader(
                entryId: testImageEntry.meta.id,
                inLinkedEntries: true,
                isCollapsible: true,
                onToggleCollapse: () {},
              ),
              overrides: [
                skillEntityProvider.overrideWith(skillEntityFromJournal),
              ],
            ),
          );
          await tester.pump();
          await tester.pump(const Duration(milliseconds: 300));

          final collapseArrow = find.byIcon(LottiIcons.expand);
          final expectedLabel = tester
              .element(collapseArrow)
              .messages
              .checklistCollapseTooltip;

          expect(
            tester.getSemantics(find.bySemanticsLabel(expectedLabel)),
            matchesSemantics(
              label: expectedLabel,
              isButton: true,
              hasToggledState: true,
              isToggled: true,
              hasTapAction: true,
            ),
          );
          semantics.dispose();
        });

        testWidgets(
          'labels a collapsed entry with a generic action and its date',
          (tester) async {
            final semantics = tester.ensureSemantics();
            when(
              () => mockJournalDb.journalEntityById(testAudioEntry.meta.id),
            ).thenAnswer((_) async => testAudioEntry);

            await tester.pumpWidget(
              makeTestableWidgetWithScaffold(
                EntryDetailHeader(
                  entryId: testAudioEntry.meta.id,
                  inLinkedEntries: true,
                  isCollapsible: true,
                  isCollapsed: true,
                  onToggleCollapse: () {},
                ),
                overrides: [
                  skillEntityProvider.overrideWith(skillEntityFromJournal),
                ],
              ),
            );
            await tester.pump();
            await tester.pump(const Duration(milliseconds: 300));

            final context = tester.element(find.byType(EntryDetailHeader));
            final expectedLabel = [
              context.messages.journalEntryExpandLabel,
              MaterialLocalizations.of(
                context,
              ).formatFullDate(testAudioEntry.meta.dateFrom),
            ].join(', ');

            expect(
              tester.getSemantics(find.bySemanticsLabel(expectedLabel)),
              matchesSemantics(
                label: expectedLabel,
                isButton: true,
                hasToggledState: true,
                // ignore: avoid_redundant_argument_values
                isToggled: false,
                hasTapAction: true,
              ),
            );
            semantics.dispose();
          },
        );
      });

      group('animated chevron rotation', () {
        testWidgets('chevron is not rotated when expanded', (tester) async {
          when(
            () => mockJournalDb.journalEntityById(testImageEntry.meta.id),
          ).thenAnswer((_) async => testImageEntry);

          await tester.pumpWidget(
            makeTestableWidgetWithScaffold(
              EntryDetailHeader(
                entryId: testImageEntry.meta.id,
                inLinkedEntries: true,
                isCollapsible: true,
                onToggleCollapse: () {},
              ),
              overrides: [
                skillEntityProvider.overrideWith(skillEntityFromJournal),
              ],
            ),
          );
          await tester.pump();
          await tester.pump(const Duration(milliseconds: 300));

          final animatedRotation = tester.widget<AnimatedRotation>(
            find.byType(AnimatedRotation),
          );
          expect(animatedRotation.turns, equals(0.0));
        });

        testWidgets('chevron is rotated when collapsed', (tester) async {
          // Use audio entry to avoid image thumbnail needing Directory in GetIt
          when(
            () => mockJournalDb.journalEntityById(testAudioEntry.meta.id),
          ).thenAnswer((_) async => testAudioEntry);

          await tester.pumpWidget(
            makeTestableWidgetWithScaffold(
              EntryDetailHeader(
                entryId: testAudioEntry.meta.id,
                inLinkedEntries: true,
                isCollapsible: true,
                isCollapsed: true,
                onToggleCollapse: () {},
              ),
              overrides: [
                skillEntityProvider.overrideWith(skillEntityFromJournal),
              ],
            ),
          );
          await tester.pump();
          await tester.pump(const Duration(milliseconds: 300));

          final animatedRotation = tester.widget<AnimatedRotation>(
            find.byType(AnimatedRotation),
          );
          expect(animatedRotation.turns, equals(-0.25));
        });

        testWidgets(
          'rapid collapse toggles mid-animation land on the final target turn',
          (tester) async {
            when(
              () => mockJournalDb.journalEntityById(testAudioEntry.meta.id),
            ).thenAnswer((_) async => testAudioEntry);

            var collapsed = false;
            late StateSetter setOuterState;
            await tester.pumpWidget(
              makeTestableWidgetWithScaffold(
                StatefulBuilder(
                  builder: (context, setState) {
                    setOuterState = setState;
                    return EntryDetailHeader(
                      entryId: testAudioEntry.meta.id,
                      inLinkedEntries: true,
                      isCollapsible: true,
                      isCollapsed: collapsed,
                      onToggleCollapse: () {},
                    );
                  },
                ),
                overrides: [
                  skillEntityProvider.overrideWith(skillEntityFromJournal),
                ],
              ),
            );
            await tester.pump();
            await tester.pump(const Duration(milliseconds: 300));

            // Flip collapse, advance only HALF the rotation, flip again,
            // then flip a third time — the implicit animation must retarget
            // each time and settle on the last requested orientation.
            setOuterState(() => collapsed = true);
            await tester.pump();
            await tester.pump(AppTheme.chevronRotationDuration ~/ 2);

            setOuterState(() => collapsed = false);
            await tester.pump();
            await tester.pump(AppTheme.chevronRotationDuration ~/ 2);

            setOuterState(() => collapsed = true);
            await tester.pump();
            await tester.pump(AppTheme.chevronRotationDuration);
            await tester.pump(AppTheme.chevronRotationDuration);

            final animatedRotation = tester.widget<AnimatedRotation>(
              find.byType(AnimatedRotation),
            );
            expect(animatedRotation.turns, -0.25);
          },
        );
      });

      group('duration formatting', () {
        testWidgets('formats short duration correctly', (tester) async {
          // Create audio entry with 2 minutes 34 seconds
          final shortAudio = testAudioEntry.copyWith(
            data: AudioData(
              dateFrom: DateTime(2022, 7, 7, 13),
              dateTo: DateTime(2022, 7, 7, 14),
              duration: const Duration(minutes: 2, seconds: 34),
              audioFile: '',
              audioDirectory: '',
            ),
          );

          when(
            () => mockJournalDb.journalEntityById(shortAudio.meta.id),
          ).thenAnswer((_) async => shortAudio);

          await tester.pumpWidget(
            makeTestableWidgetWithScaffold(
              EntryDetailHeader(
                entryId: shortAudio.meta.id,
                inLinkedEntries: true,
                isCollapsible: true,
                isCollapsed: true,
                onToggleCollapse: () {},
              ),
              overrides: [
                skillEntityProvider.overrideWith(skillEntityFromJournal),
              ],
            ),
          );
          await tester.pump();
          await tester.pump(const Duration(milliseconds: 300));

          expect(find.text('02:34'), findsOneWidget);
        });

        testWidgets('formats hour-long duration correctly', (tester) async {
          // testAudioEntry already has 1 hour duration
          when(
            () => mockJournalDb.journalEntityById(testAudioEntry.meta.id),
          ).thenAnswer((_) async => testAudioEntry);

          await tester.pumpWidget(
            makeTestableWidgetWithScaffold(
              EntryDetailHeader(
                entryId: testAudioEntry.meta.id,
                inLinkedEntries: true,
                isCollapsible: true,
                isCollapsed: true,
                onToggleCollapse: () {},
              ),
              overrides: [
                skillEntityProvider.overrideWith(skillEntityFromJournal),
              ],
            ),
          );
          await tester.pump();
          await tester.pump(const Duration(milliseconds: 300));

          // 1 hour = 3600 seconds, triggers h:mm:ss format
          expect(find.text('01:00:00'), findsOneWidget);
        });

        testWidgets('formats 59 minutes as m:ss (boundary)', (tester) async {
          final borderAudio = testAudioEntry.copyWith(
            data: AudioData(
              dateFrom: DateTime(2022, 7, 7, 13),
              dateTo: DateTime(2022, 7, 7, 14),
              duration: const Duration(minutes: 59, seconds: 59),
              audioFile: '',
              audioDirectory: '',
            ),
          );

          when(
            () => mockJournalDb.journalEntityById(borderAudio.meta.id),
          ).thenAnswer((_) async => borderAudio);

          await tester.pumpWidget(
            makeTestableWidgetWithScaffold(
              EntryDetailHeader(
                entryId: borderAudio.meta.id,
                inLinkedEntries: true,
                isCollapsible: true,
                isCollapsed: true,
                onToggleCollapse: () {},
              ),
              overrides: [
                skillEntityProvider.overrideWith(skillEntityFromJournal),
              ],
            ),
          );
          await tester.pump();
          await tester.pump(const Duration(milliseconds: 300));

          // 59 min 59 sec stays in m:ss format
          expect(find.text('59:59'), findsOneWidget);
        });

        testWidgets('formats exactly 60 minutes as h:mm:ss', (tester) async {
          final exactlyOneHour = testAudioEntry.copyWith(
            data: AudioData(
              dateFrom: DateTime(2022, 7, 7, 13),
              dateTo: DateTime(2022, 7, 7, 14),
              duration: const Duration(minutes: 60),
              audioFile: '',
              audioDirectory: '',
            ),
          );

          when(
            () => mockJournalDb.journalEntityById(exactlyOneHour.meta.id),
          ).thenAnswer((_) async => exactlyOneHour);

          await tester.pumpWidget(
            makeTestableWidgetWithScaffold(
              EntryDetailHeader(
                entryId: exactlyOneHour.meta.id,
                inLinkedEntries: true,
                isCollapsible: true,
                isCollapsed: true,
                onToggleCollapse: () {},
              ),
              overrides: [
                skillEntityProvider.overrideWith(skillEntityFromJournal),
              ],
            ),
          );
          await tester.pump();
          await tester.pump(const Duration(milliseconds: 300));

          expect(find.text('01:00:00'), findsOneWidget);
        });

        testWidgets('formats zero-second duration correctly', (tester) async {
          final zeroAudio = testAudioEntry.copyWith(
            data: AudioData(
              dateFrom: DateTime(2022, 7, 7, 13),
              dateTo: DateTime(2022, 7, 7, 14),
              duration: Duration.zero,
              audioFile: '',
              audioDirectory: '',
            ),
          );

          when(
            () => mockJournalDb.journalEntityById(zeroAudio.meta.id),
          ).thenAnswer((_) async => zeroAudio);

          await tester.pumpWidget(
            makeTestableWidgetWithScaffold(
              EntryDetailHeader(
                entryId: zeroAudio.meta.id,
                inLinkedEntries: true,
                isCollapsible: true,
                isCollapsed: true,
                onToggleCollapse: () {},
              ),
              overrides: [
                skillEntityProvider.overrideWith(skillEntityFromJournal),
              ],
            ),
          );
          await tester.pump();
          await tester.pump(const Duration(milliseconds: 300));

          expect(find.text('00:00'), findsOneWidget);
        });

        testWidgets('formats >1 hour duration with h:mm:ss', (tester) async {
          final longAudio = testAudioEntry.copyWith(
            data: AudioData(
              dateFrom: DateTime(2022, 7, 7, 13),
              dateTo: DateTime(2022, 7, 7, 14),
              duration: const Duration(hours: 1, minutes: 5, seconds: 30),
              audioFile: '',
              audioDirectory: '',
            ),
          );

          when(
            () => mockJournalDb.journalEntityById(longAudio.meta.id),
          ).thenAnswer((_) async => longAudio);

          await tester.pumpWidget(
            makeTestableWidgetWithScaffold(
              EntryDetailHeader(
                entryId: longAudio.meta.id,
                inLinkedEntries: true,
                isCollapsible: true,
                isCollapsed: true,
                onToggleCollapse: () {},
              ),
              overrides: [
                skillEntityProvider.overrideWith(skillEntityFromJournal),
              ],
            ),
          );
          await tester.pump();
          await tester.pump(const Duration(milliseconds: 300));

          expect(find.text('01:05:30'), findsOneWidget);
        });
      });

      group('default header AI popup condition', () {
        testWidgets(
          'shows menu for audio and image entries in default header',
          (
            tester,
          ) async {
            for (final entry in [testAudioEntry, testImageEntry]) {
              when(
                () => mockJournalDb.journalEntityById(entry.meta.id),
              ).thenAnswer((_) async => entry);

              await tester.pumpWidget(
                makeTestableWidgetWithScaffold(
                  EntryDetailHeader(
                    entryId: entry.meta.id,
                  ),
                  overrides: [
                    skillEntityProvider.overrideWith(skillEntityFromJournal),
                  ],
                ),
              );
              await tester.pump();
              await tester.pump(const Duration(milliseconds: 300));

              expect(find.byIcon(LottiIcons.more), findsOneWidget);
            }
          },
        );
      });

      group('expanded state shows action buttons', () {
        testWidgets('shows menu, arrow, date, but no preview icons', (
          tester,
        ) async {
          when(
            () => mockJournalDb.journalEntityById(testAudioEntry.meta.id),
          ).thenAnswer((_) async => testAudioEntry);

          await tester.pumpWidget(
            makeTestableWidgetWithScaffold(
              EntryDetailHeader(
                entryId: testAudioEntry.meta.id,
                inLinkedEntries: true,
                isCollapsible: true,
                onToggleCollapse: () {},
              ),
              overrides: [
                skillEntityProvider.overrideWith(skillEntityFromJournal),
              ],
            ),
          );
          await tester.pump();
          await tester.pump(const Duration(milliseconds: 300));

          expect(find.byIcon(LottiIcons.more), findsOneWidget);
          expect(find.byIcon(LottiIcons.expand), findsOneWidget);
          expect(find.byType(EntryDatetimeWidget), findsOneWidget);
          expect(find.byIcon(LottiIcons.mic), findsNothing);
        });
      });

      group('collapsed state shows only preview and arrow', () {
        testWidgets('shows date but hides menu, flag, and AI actions', (
          tester,
        ) async {
          when(
            () => mockJournalDb.journalEntityById(testAudioEntry.meta.id),
          ).thenAnswer((_) async => testAudioEntry);

          await tester.pumpWidget(
            makeTestableWidgetWithScaffold(
              EntryDetailHeader(
                entryId: testAudioEntry.meta.id,
                inLinkedEntries: true,
                isCollapsible: true,
                isCollapsed: true,
                onToggleCollapse: () {},
              ),
              overrides: [
                skillEntityProvider.overrideWith(skillEntityFromJournal),
              ],
            ),
          );
          await tester.pump();
          await tester.pump(const Duration(milliseconds: 300));

          expect(find.byType(EntryDatetimeWidget), findsOneWidget);
          // AI, flag, 3-dots all hidden when collapsed
          expect(find.byIcon(LottiIcons.more), findsNothing);
          expect(find.byIcon(LottiIcons.flag), findsNothing);
          expect(find.byIcon(LottiIconsFilled.flag), findsNothing);
        });
      });

      group('collapsible expanded state actions', () {
        testWidgets('shows flag icon when entry is flagged', (tester) async {
          final flaggedImage = testImageEntry.copyWith(
            meta: testImageEntry.meta.copyWith(flag: EntryFlag.import),
          );

          when(
            () => mockJournalDb.journalEntityById(flaggedImage.meta.id),
          ).thenAnswer((_) async => flaggedImage);

          await tester.pumpWidget(
            makeTestableWidgetWithScaffold(
              EntryDetailHeader(
                entryId: flaggedImage.meta.id,
                inLinkedEntries: true,
                isCollapsible: true,
                onToggleCollapse: () {},
              ),
              overrides: [
                skillEntityProvider.overrideWith(skillEntityFromJournal),
              ],
            ),
          );
          await tester.pump();
          await tester.pump(const Duration(milliseconds: 300));

          expect(find.byIcon(LottiIconsFilled.flag), findsOneWidget);
        });
      });
    });

    group('EntryDetailHeader Image Thumbnail', () {
      late MockJournalDb mockJournalDb;
      late MockEntitiesCacheService mockEntitiesCacheService;

      setUpAll(() {
        setFakeDocumentsPath();
        registerFallbackValue(fallbackJournalEntity);
        registerFallbackValue(FakeMetadata());
        registerFallbackValue(FakeEntryText());
        registerFallbackValue(FakeQuillController());
      });

      setUp(() async {
        await getIt.reset();
        mockJournalDb = MockJournalDb();
        mockEntitiesCacheService = MockEntitiesCacheService();

        final mockUpdateNotifications = MockUpdateNotifications();
        final mockPersistenceLogic = MockPersistenceLogic();
        final mockEditorStateService = MockEditorStateService();

        when(() => mockUpdateNotifications.updateStream).thenAnswer(
          (_) => Stream<Set<String>>.fromIterable([]),
        );

        getIt
          ..registerSingleton<Directory>(
            await getApplicationDocumentsDirectory(),
          )
          ..registerSingleton<UpdateNotifications>(mockUpdateNotifications)
          ..registerSingleton<JournalDb>(mockJournalDb)
          ..registerSingleton<EntitiesCacheService>(mockEntitiesCacheService)
          ..registerSingleton<LinkService>(MockLinkService())
          ..registerSingleton<PersistenceLogic>(mockPersistenceLogic)
          ..registerSingleton<EditorDb>(MockEditorDb())
          ..registerSingleton<EditorStateService>(mockEditorStateService);

        when(
          () => mockEditorStateService.entryWasSaved(
            id: any(named: 'id'),
            lastSaved: any(named: 'lastSaved'),
            controller: any(named: 'controller'),
          ),
        ).thenAnswer((_) async {});

        when(
          () => mockPersistenceLogic.updateEntity(any(), any()),
        ).thenAnswer((_) async => true);

        when(
          () => mockEntitiesCacheService.getCategoryById(any()),
        ).thenReturn(null);
        when(
          () => mockEntitiesCacheService.getHabitById(any()),
        ).thenReturn(null);
        when(
          () => mockEntitiesCacheService.getDataTypeById(any()),
        ).thenReturn(null);
        when(
          () => mockEntitiesCacheService.getDashboardById(any()),
        ).thenReturn(null);
        when(() => mockEntitiesCacheService.sortedCategories).thenReturn([]);

        when(
          () => mockEditorStateService.getUnsavedStream(any(), any()),
        ).thenAnswer(
          (_) => Stream<bool>.fromIterable([false]),
        );
      });

      tearDown(() async {
        await getIt.reset();
      });

      testWidgets('shows thumbnail, ClipRRect, and date for collapsed image', (
        tester,
      ) async {
        when(
          () => mockJournalDb.journalEntityById(testImageEntry.meta.id),
        ).thenAnswer((_) async => testImageEntry);

        await tester.pumpWidget(
          makeTestableWidgetWithScaffold(
            EntryDetailHeader(
              entryId: testImageEntry.meta.id,
              inLinkedEntries: true,
              isCollapsible: true,
              isCollapsed: true,
              onToggleCollapse: () {},
            ),
            overrides: [
              skillEntityProvider.overrideWith(skillEntityFromJournal),
            ],
          ),
        );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 300));

        // Image thumbnail is wrapped in a 40x40 SizedBox inside ClipRRect
        final sizedBoxes = tester.widgetList<SizedBox>(find.byType(SizedBox));
        final thumbnail = sizedBoxes.where(
          (s) => s.width == 40 && s.height == 40,
        );
        expect(thumbnail, isNotEmpty);
        expect(find.byType(ClipRRect), findsOneWidget);
        expect(find.byType(EntryDatetimeWidget), findsOneWidget);

        // The fixture's image file does not exist on disk. The load fails on
        // the real event loop, and the thumbnail falls back to the image
        // glyph instead of an empty square.
        final thumbnailGlyph = find.descendant(
          of: find.byType(ClipRRect),
          matching: find.byIcon(LottiIcons.image),
        );
        expect(thumbnailGlyph, findsNothing);
        for (var i = 0; i < 10 && thumbnailGlyph.evaluate().isEmpty; i++) {
          // One real IO round-trip lets the pending file read report back.
          await tester.runAsync(
            // ignore: avoid_slow_async_io
            () => File(getFullImagePath(testImageEntry)).exists(),
          );
          await tester.pump();
        }
        expect(thumbnailGlyph, findsOneWidget);
      });

      testWidgets('shows the preview picture of a collapsed video', (
        tester,
      ) async {
        final video = testVideo('fjord');
        when(
          () => mockJournalDb.journalEntityById(video.meta.id),
        ).thenAnswer((_) async => video);

        await tester.pumpWidget(
          makeTestableWidgetWithScaffold(
            EntryDetailHeader(
              entryId: video.meta.id,
              inLinkedEntries: true,
              isCollapsible: true,
              isCollapsed: true,
              onToggleCollapse: () {},
            ),
            overrides: [
              skillEntityProvider.overrideWith(skillEntityFromJournal),
            ],
          ),
        );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 300));

        expect(
          tester.widget<VideoThumbnail>(find.byType(VideoThumbnail)).video,
          video,
        );
        // Lets the file watcher's bounded poll run out.
        await tester.pump(const Duration(seconds: 3));
      });
    });
  });

  // The header is one leading timestamp plus one trailing rail of controls.
  // The category picker joined that rail in this change; while it sat in the
  // leading cluster instead, the row's leftover width collected *after* it,
  // opening a gap between the category and the first action that grew with the
  // window and left the category stranded between the two clusters.
  group('EntryDetailHeader — control rail', () {
    final mockJournalDb = MockJournalDb();
    final mockEntitiesCacheService = MockEntitiesCacheService();
    final mockEditorStateService = MockEditorStateService();

    final event = JournalEvent(
      meta: Metadata(
        id: 'rail-event',
        createdAt: DateTime(2026, 5, 12),
        updatedAt: DateTime(2026, 5, 12),
        dateFrom: DateTime(2026, 5, 12),
        dateTo: DateTime(2026, 5, 12),
      ),
      data: const EventData(
        title: 'Launch Party',
        stars: 0,
        status: EventStatus.completed,
      ),
    );

    // The same text entry the rest of this group uses, minus the star: the
    // header's star slot is a state readout, so its *absence* is the default
    // case and needs an entry that is genuinely not starred.
    final unstarredEntry = testTextEntry.copyWith(
      meta: testTextEntry.meta.copyWith(id: 'rail-unstarred', starred: false),
    );

    final skill = AiConfig.skill(
      id: 'skill-rail',
      name: 'Rail Skill',
      createdAt: DateTime(2024, 3, 15),
      skillType: SkillType.audioSummary,
      requiredInputModalities: const [Modality.text],
      systemInstructions: 'sys',
      userInstructions: 'usr',
    ) as AiConfigSkill;

    setUpAll(() async {
      await getIt.reset();
      final mockUpdateNotifications = MockUpdateNotifications();
      when(() => mockUpdateNotifications.updateStream).thenAnswer(
        (_) => Stream<Set<String>>.fromIterable([]),
      );
      getIt
        ..registerSingleton<UpdateNotifications>(mockUpdateNotifications)
        ..registerSingleton<JournalDb>(mockJournalDb)
        ..registerSingleton<EntitiesCacheService>(mockEntitiesCacheService)
        ..registerSingleton<LinkService>(MockLinkService())
        ..registerSingleton<PersistenceLogic>(MockPersistenceLogic())
        ..registerSingleton<EditorDb>(MockEditorDb())
        ..registerSingleton<EditorStateService>(mockEditorStateService);

      when(
        () => mockJournalDb.journalEntityById(testTextEntry.meta.id),
      ).thenAnswer((_) async => testTextEntry);
      when(
        () => mockJournalDb.journalEntityById(testTask.meta.id),
      ).thenAnswer((_) async => testTask);
      when(
        () => mockJournalDb.journalEntityById(unstarredEntry.meta.id),
      ).thenAnswer((_) async => unstarredEntry);
      when(
        () => mockJournalDb.journalEntityById(event.meta.id),
      ).thenAnswer((_) async => event);
      when(
        () => mockEditorStateService.getUnsavedStream(any(), any()),
      ).thenAnswer((_) => Stream<bool>.fromIterable([false]));
      when(
        () => mockEntitiesCacheService.getCategoryById(any()),
      ).thenReturn(null);
    });

    tearDownAll(() async => getIt.reset());

    /// Pumps a header anchored at x = 0 so a control's global x maps directly
    /// onto [width].
    ///
    /// [inColumn] hands the header an unbounded height, the way the entry
    /// card's own Column does, as opposed to the bounded height the test
    /// surface otherwise imposes.
    Future<void> pumpHeader(
      WidgetTester tester, {
      double width = 800,
      String? entryId,
      bool inLinkedEntries = false,
      bool withSkill = true,
      bool inColumn = false,
    }) async {
      Widget header = EntryDetailHeader(
        entryId: entryId ?? testTextEntry.meta.id,
        inLinkedEntries: inLinkedEntries,
      );
      if (inColumn) {
        header = Column(mainAxisSize: MainAxisSize.min, children: [header]);
      }
      await tester.pumpWidget(
        makeTestableWidgetWithScaffold(
          Align(
            alignment: Alignment.topLeft,
            child: SizedBox(width: width, child: header),
          ),
          overrides: [
            skillEntityProvider.overrideWith(skillEntityFromJournal),
            skillRegistryProvider.overrideWithValue(
              withSkill ? [skill] : const <AiConfigSkill>[],
            ),
          ],
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
    }

    Finder buttonFor(IconData icon) =>
        find.ancestor(of: find.byIcon(icon), matching: find.byType(IconButton));

    group('category slot', () {
      testWidgets('a standalone entry header offers the category picker', (
        tester,
      ) async {
        await pumpHeader(tester);

        expect(find.byType(CategorySelectionIconButton), findsOneWidget);
      });

      testWidgets('a header inside a linked-entries list does not', (
        tester,
      ) async {
        // The parent entry already establishes the category there.
        await pumpHeader(tester, inLinkedEntries: true);

        expect(find.byType(CategorySelectionIconButton), findsNothing);
      });

      testWidgets('a task header does not', (tester) async {
        // Tasks carry their category in the task header instead.
        await pumpHeader(tester, entryId: testTask.meta.id);

        expect(find.byType(CategorySelectionIconButton), findsNothing);
      });

      testWidgets('an event header does not', (tester) async {
        await pumpHeader(tester, entryId: event.meta.id);

        expect(find.byType(CategorySelectionIconButton), findsNothing);
      });
    });

    group('star slot', () {
      testWidgets('an unstarred entry spends no header slot on the star', (
        tester,
      ) async {
        // The star does not filter anything here, so an outline star on every
        // entry was a slot that carried no information. The action itself
        // stays in the overflow menu.
        await pumpHeader(tester, entryId: unstarredEntry.meta.id);

        expect(find.byIcon(LottiIcons.star), findsNothing);
        expect(find.byIcon(LottiIconsFilled.star), findsNothing);
        expect(buttonFor(LottiIcons.more), findsOneWidget);
      });

      testWidgets('a starred entry shows the filled star as a live toggle', (
        tester,
      ) async {
        await pumpHeader(tester);

        expect(find.byIcon(LottiIconsFilled.star), findsOneWidget);
        // Shown because it says something — and still tappable to clear it,
        // not decoration. ('tap star icon' above exercises the toggle path.)
        final star = tester.widget<SwitchIconWidget>(
          find.byType(SwitchIconWidget),
        );
        expect(star.value, isTrue);
        expect(star.onPressed, isNotNull);
      });
    });

    group('control order', () {
      testWidgets(
        'star, then AI, then overflow, then the collapse chevron rightmost',
        (tester) async {
          await pumpHeader(tester, inLinkedEntries: true, inColumn: true);

          double left(IconData icon) => tester.getTopLeft(buttonFor(icon)).dx;

          // The star reads as state, the AI menu and the overflow act on the
          // entry: quiet-to-loud, left to right.
          expect(
            left(LottiIconsFilled.star),
            lessThan(left(LottiIcons.assistant)),
          );
          expect(left(LottiIcons.assistant), lessThan(left(LottiIcons.more)));
        },
      );

      testWidgets('the chevron trails the overflow menu on a collapsible row', (
        tester,
      ) async {
        await tester.pumpWidget(
          makeTestableWidgetWithScaffold(
            Align(
              alignment: Alignment.topLeft,
              child: SizedBox(
                width: 500,
                child: EntryDetailHeader(
                  entryId: testTextEntry.meta.id,
                  inLinkedEntries: true,
                  isCollapsible: true,
                  onToggleCollapse: () {},
                ),
              ),
            ),
            overrides: [
              skillEntityProvider.overrideWith(skillEntityFromJournal),
              skillRegistryProvider.overrideWithValue([skill]),
            ],
          ),
        );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 300));

        // The chevron discloses the row rather than acting on the entry, so
        // it sits past every entry action — including the AI menu and the
        // star, which used to sit to its right.
        final chevronLeft = tester.getTopLeft(buttonFor(LottiIcons.expand)).dx;
        expect(
          chevronLeft,
          greaterThan(tester.getTopLeft(buttonFor(LottiIcons.more)).dx),
        );
        expect(
          chevronLeft,
          greaterThan(tester.getTopLeft(buttonFor(LottiIcons.assistant)).dx),
        );
        expect(
          chevronLeft,
          greaterThan(tester.getTopLeft(buttonFor(LottiIconsFilled.star)).dx),
        );
      });
    });

    group('gaps', () {
      /// The measured distance from the category control's right edge to the
      /// next control's left edge.
      ///
      /// Deliberately geometric rather than structural: the defect was slack
      /// distributed by the Row, which no assertion about spacer widgets can
      /// see.
      double categoryToNextGap(WidgetTester tester) =>
          tester.getTopLeft(buttonFor(LottiIconsFilled.star)).dx -
          tester.getTopRight(find.byType(CategorySelectionIconButton)).dx;

      testWidgets('the category sits one uniform gap from the next control', (
        tester,
      ) async {
        await pumpHeader(tester);

        expect(
          categoryToNextGap(tester),
          moreOrLessEquals(_headerSpacing(tester).step2),
        );
      });

      testWidgets('that gap is the same at every header width', (tester) async {
        // The reported symptom was width-dependent: the wider the window, the
        // wider the hole between the category and the AI menu.
        final gaps = <double>[];
        for (final width in [320.0, 500.0, 800.0]) {
          await pumpHeader(tester, width: width);
          gaps.add(categoryToNextGap(tester));
        }

        final step2 = _headerSpacing(tester).step2;
        expect(gaps, everyElement(moreOrLessEquals(step2)));
      });

      testWidgets('every gap in the rail is the same one step', (tester) async {
        await pumpHeader(tester);

        // Category + AI + star + overflow: three gaps, all step2.
        expect(
          _trailingGapWidths(tester),
          List.filled(3, _headerSpacing(tester).step2),
        );
      });

      testWidgets('the rail is flush right and the timestamp takes the rest', (
        tester,
      ) async {
        const width = 500.0;
        await pumpHeader(tester, width: width);

        final spacing = _headerSpacing(tester);
        final rail = 4 * AppTheme.headerActionWidth + 3 * spacing.step2;
        // The category is now the innermost rail slot, so its left edge marks
        // where the rail begins — and everything to its left belongs to the
        // timestamp.
        expect(
          tester.getTopLeft(find.byType(CategorySelectionIconButton)).dx,
          moreOrLessEquals(width - rail),
        );
        expect(
          tester.getTopRight(buttonFor(LottiIcons.more)).dx,
          moreOrLessEquals(width),
        );
      });
    });

    group('row geometry', () {
      testWidgets('a bounded parent height does not stretch the header', (
        tester,
      ) async {
        // The timestamp is wrapped in an Align to keep its tap target tight;
        // an Align handed a bounded maxHeight fills it unless it is told to
        // shrink-wrap, which silently gave the header the height of whatever
        // box enclosed the card.
        await pumpHeader(tester, inColumn: true);
        final unbounded = tester.getSize(find.byType(EntryDetailHeader)).height;

        await pumpHeader(tester);
        final bounded = tester.getSize(find.byType(EntryDetailHeader)).height;

        expect(bounded, unbounded);
      });

      testWidgets('the timestamp opens the date/time editor', (tester) async {
        await pumpHeader(tester);

        await tester.tap(find.byType(EntryDatetimeWidget));
        await tester.pumpAndSettle();

        expect(find.text('Date & Time'), findsOneWidget);
      });

      testWidgets('the timestamp tap target stops at the text, not the rail', (
        tester,
      ) async {
        await pumpHeader(tester);

        // The Expanded hands the leading slot everything up to the rail. The
        // Align keeps the GestureDetector at the text's own width; without it
        // the Expanded's tight constraints stretch the tap target across the
        // whole region and dead whitespace opens the picker.
        //
        // Asserted on the extent rather than by tapping the midpoint: with the
        // target stretched, the midpoint lands in the rail's own step2 control
        // gap and hits nothing either way, so a tap alone cannot tell the two
        // layouts apart.
        final tapTarget = tester
            .getSize(find.byType(EntryDatetimeWidget))
            .width;
        final leadingRegion = tester
            .getTopLeft(find.byType(CategorySelectionIconButton))
            .dx;
        expect(tapTarget, lessThan(leadingRegion));
      });

      testWidgets('the empty space beside the timestamp opens nothing', (
        tester,
      ) async {
        await pumpHeader(tester);

        // Midway between the end of the timestamp text and the rail.
        final textRight = tester
            .getTopRight(find.byType(EntryDatetimeWidget))
            .dx;
        final railLeft = tester
            .getTopLeft(find.byType(CategorySelectionIconButton))
            .dx;
        final box = tester.getRect(find.byType(EntryDetailHeader));
        await tester.tapAt(
          Offset((textRight + railLeft) / 2, box.center.dy),
        );
        await tester.pumpAndSettle();

        expect(find.text('Date & Time'), findsNothing);
      });
    });
  });
}
