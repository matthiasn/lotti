import 'dart:io';

import 'package:clock/clock.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/entry_text.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/classes/relationship_data.dart';
import 'package:lotti/features/agents/ui/agent_chat_button.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/features/design_system/theme/photo_chrome_tokens.dart';
import 'package:lotti/features/keyboard/ui/list_detail_focus_traversal.dart';
import 'package:lotti/features/relationships/model/imported_contact.dart';
import 'package:lotti/features/relationships/service/contacts_service.dart';
import 'package:lotti/features/relationships/state/contact_import_controller.dart';
import 'package:lotti/features/relationships/state/contact_link_controller.dart';
import 'package:lotti/features/relationships/ui/shared/persona_avatar.dart';
import 'package:lotti/features/relationships/ui/shared/relationship_timestamps.dart';
import 'package:lotti/features/relationships/ui/widgets/person_cover.dart';
import 'package:lotti/features/relationships/ui/widgets/person_cover_scroll.dart';
import 'package:lotti/get_it.dart';
import 'package:lotti/logic/persistence_logic.dart';
import 'package:lotti/services/editor_state_service.dart';
import 'package:lotti/widgets/app_bar/glass_action_button.dart';
import 'package:lotti/widgets/app_bar/glass_back_button.dart';
import 'package:lotti/widgets/layout/viewport_stable_animated_size.dart';
import 'package:lotti/widgets/media/thumb_hash_backed_image.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../helpers/fake_entry_controller.dart';
import '../../../../helpers/journal_image_fixtures.dart';
import '../../../../helpers/thumb_hash_fixtures.dart';
import '../../../../mocks/mocks.dart';
import '../../../../widget_test_utils.dart';

class _FakeContactsService implements ContactsService {
  new({this.supported = true});

  final bool supported;

  @override
  bool get isSupported => supported;

  @override
  Future<ContactsAccess> requestReadAccess() async => ContactsAccess.granted;

  @override
  Future<ImportedContact?> pickSingle() async => null;

  @override
  Future<List<ImportedContact>> readAll() async => const [];

  @override
  Future<ImportedContact?> readById(String id) async => null;

  @override
  Future<void> openSystemSettings() async {}
}

class _FakeContactLinkController implements ContactLinkController {
  final List<String> calls = [];

  @override
  Future<ContactLinkOutcome> linkContact(RelationshipEntry relationship) async {
    calls.add('link');
    return ContactLinkOutcome.linked;
  }

  @override
  Future<ContactLinkOutcome> refreshFromContact(
    RelationshipEntry relationship,
  ) async {
    calls.add('refresh');
    return ContactLinkOutcome.linked;
  }
}

void main() {
  // A Thursday; the crew's dates are chosen around it.
  final now = DateTime(2026, 8, 13, 14);
  const deviceKey = 'android:host-a';

  RelationshipEntry person({
    bool important = false,
    int? cadenceDays,
    String? nickname,
    RelationshipStatus? status,
    Map<String, String> refs = const {},
    String? avatarImageId,
    AvatarCrop? avatarCrop,
    String? bannerImageId,
    double bannerCropX = 0.5,
  }) => RelationshipEntry(
    meta: Metadata(
      id: 'rel-1',
      createdAt: DateTime(2026, 7),
      updatedAt: DateTime(2026, 7),
      dateFrom: DateTime(2026, 7),
      dateTo: DateTime(2026, 7),
    ),
    data: RelationshipData(
      title: 'Commander Pip Frostbeak',
      nickname: nickname,
      important: important,
      checkInCadenceDays: cadenceDays,
      contactRefs: refs,
      avatarImageId: avatarImageId,
      avatarCrop: avatarCrop,
      bannerImageId: bannerImageId,
      bannerCropX: bannerCropX,
      status:
          status ??
          RelationshipStatus.active(
            id: 'status-1',
            createdAt: DateTime(2026, 7),
            utcOffset: 0,
          ),
    ),
  );

  group('PersonCover', () {
    var backs = 0;
    var chats = 0;
    var deletes = 0;
    late _FakeContactLinkController linkController;

    setUp(() {
      backs = 0;
      chats = 0;
      deletes = 0;
      linkController = _FakeContactLinkController();
    });

    late ViewportStableScrollController controller;

    setUp(() => controller = ViewportStableScrollController());
    tearDown(() => controller.dispose());

    Future<void> pump(
      WidgetTester tester, {
      RelationshipEntry? relationship,
      bool contactsSupported = false,
      Size size = const Size(400, 800),
      bool tall = false,
      List<Override> overrides = const [],
      VoidCallback? onAvatarTap,
      ThemeData? theme,
      bool hasAgent = true,
      DateTime? lastContactAt,
      double textScale = 1,
      VoidCallback? onContentTap,
    }) async {
      setTestSurfaceSize(tester, size);
      await tester.pumpWidget(
        makeTestableWidgetNoScroll(
          theme: theme,
          // A Scaffold, because the menu's link intents report in toasts.
          Scaffold(
            body: CustomScrollView(
              controller: controller,
              slivers: [
                PersonCoverSliver(
                  controller: controller,
                  hasPicture: relationship?.data.bannerImageId != null,
                  cover: (extent) => PersonCover(
                    // Enrolled by default: the agent entry only exists for a
                    // person who has an agent. The gate itself has a test of
                    // its own below.
                    relationship: relationship ?? person(important: true),
                    lastContactAt: lastContactAt,
                    extent: extent,
                    hasAgent: hasAgent,
                    onBack: () => backs++,
                    onTalkToAgent: () => chats++,
                    onDelete: () async => deletes++,
                    onAvatarTap: onAvatarTap,
                  ),
                ),
                SliverToBoxAdapter(
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: onContentTap,
                    child: SizedBox(height: tall ? 3000 : 100),
                  ),
                ),
              ],
            ),
          ),
          mediaQueryData: MediaQueryData(
            size: size,
            textScaler: TextScaler.linear(textScale),
          ),
          overrides: [
            contactsServiceProvider.overrideWithValue(
              _FakeContactsService(supported: contactsSupported),
            ),
            contactLinkControllerProvider.overrideWithValue(linkController),
            contactRefKeyProvider.overrideWith((ref) async => deviceKey),
            ...overrides,
          ],
        ),
      );
      await tester.pumpAndSettle();
    }

    testWidgets('a person with no agent gets no agent entry — a chat bubble '
        'over "No agent for this person" offered a conversation with '
        'something that does not exist', (tester) async {
      await pump(tester, relationship: person(), hasAgent: false);

      expect(find.byKey(const ValueKey('person-talk-to-agent')), findsNothing);
      // The rest of the hero is untouched: leaving is never gated.
      expect(find.byType(GlassBackButton), findsOneWidget);
      expect(find.byKey(const ValueKey('person-menu')), findsOneWidget);
    });

    testWidgets('an agent that outlives enrolment keeps its door: reminders '
        'off is not the same as no agent', (tester) async {
      // Unmarking someone, or making them dormant, stops the cadence but
      // deliberately keeps the agent and its history. Gating this on
      // enrolment would take away the only ordinary way back into a chat
      // that still exists and still answers at /people/<id>/chat.
      // ignore: avoid_redundant_argument_values
      await pump(tester, relationship: person(), hasAgent: true);

      expect(
        find.byKey(const ValueKey('person-talk-to-agent')),
        findsOneWidget,
      );
    });

    testWidgets('back and talk-to-agent call back', (tester) async {
      await pump(tester);

      await tester.tap(find.byIcon(LottiIcons.chevronLeft));
      await tester.tap(find.byKey(const ValueKey('person-talk-to-agent')));
      await tester.pump();

      expect(backs, 1);
      expect(chats, 1);
    });

    testWidgets('on desktop Talk to agent is a labelled button', (
      tester,
    ) async {
      await pump(tester, size: const Size(1280, 800));

      // The shared agent doorway — the same button the goal page offers.
      final button = find.byKey(const ValueKey('person-talk-to-agent'));
      expect(tester.widget(button), isA<AgentChatButton>());
      expect(
        find.descendant(of: button, matching: find.text('Talk to agent')),
        findsOneWidget,
      );
    });

    testWidgets('names the person in the bar only once the cover has folded, '
        'and fades the name block with the fold', (tester) async {
      await pump(tester, tall: true);
      expect(find.byKey(const ValueKey('person-hero-title')), findsNothing);
      Opacity whole() => tester.widget<Opacity>(
        find.byKey(const ValueKey('person-hero-identity')),
      );
      expect(whole().opacity, 1);

      await tester.drag(find.byType(CustomScrollView), const Offset(0, -600));
      await tester.pumpAndSettle();

      expect(find.byKey(const ValueKey('person-hero-title')), findsOneWidget);
      expect(whole().opacity, 0);
    });

    testWidgets('a name folded in and out faster than its fade never leaves '
        'two titles under one key', (tester) async {
      await pump(tester, tall: true);
      final position = tester
          .state<ScrollableState>(find.byType(Scrollable))
          .position;

      // In, out, in, out — each well inside the 160 ms fade, so the
      // switcher holds two outgoing titles at once.
      for (final offset in [600.0, 0.0, 600.0, 0.0]) {
        position.jumpTo(offset);
        await tester.pump(const Duration(milliseconds: 30));
        expect(tester.takeException(), isNull);
      }
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('person-hero-title')), findsNothing);
    });

    testWidgets('unfolding fades the name out rather than dropping it', (
      tester,
    ) async {
      await pump(tester, tall: true);
      final position =
          tester.state<ScrollableState>(find.byType(Scrollable)).position
            ..jumpTo(600);
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('person-hero-title')), findsOneWidget);

      position.jumpTo(0);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 80));
      expect(find.byKey(const ValueKey('person-hero-title')), findsOneWidget);

      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('person-hero-title')), findsNothing);
    });

    final identity = find.byKey(const ValueKey('person-hero-identity'));
    final avatarTap = find.byKey(const ValueKey('person-hero-avatar-tap'));
    final cover = find.byType(PersonCover);

    testWidgets("hands the person's photo and framing to the avatar, ringed "
        'in white on the cover', (tester) async {
      const crop = AvatarCrop(x: 0.4, y: 0.2, scale: 1.5);
      // A non-image entry behind the id: the resolver hands its host null
      // without reading the filesystem, which this test does not set up.
      final notAPicture = JournalEntry(
        meta: Metadata(
          id: 'image-1',
          createdAt: now,
          updatedAt: now,
          dateFrom: now,
          dateTo: now,
        ),
        entryText: const EntryText(plainText: 'not a picture'),
      );

      await pump(
        tester,
        relationship: person(avatarImageId: 'image-1', avatarCrop: crop),
        overrides: [createEntryControllerOverride(notAPicture)],
      );

      final avatar = tester.widget<PersonaAvatar>(find.byType(PersonaAvatar));
      expect(avatar.imageId, 'image-1');
      expect(avatar.crop, crop);
      expect(avatar.accent, PhotoNeutralGlass.glyph);
      expect(avatar.size, ControlSizes.avatar);
      expect(
        find.byKey(const ValueKey('persona-avatar-ring')),
        findsOneWidget,
        reason: 'an id the device cannot resolve yet still earns the ring',
      );
    });

    testWidgets('the avatar is a button while the cover is open, and stops '
        'being one once it has folded', (tester) async {
      var taps = 0;
      await pump(tester, tall: true, onAvatarTap: () => taps++);

      await tester.tap(avatarTap);
      expect(taps, 1);

      await tester.drag(find.byType(CustomScrollView), const Offset(0, -600));
      await tester.pumpAndSettle();
      await tester.tap(avatarTap, warnIfMissed: false);
      expect(taps, 1);
    });

    testWidgets('the avatar names the sheet it opens, and is no button '
        'without one', (tester) async {
      await pump(tester, onAvatarTap: () {});
      final semantics = tester.getSemantics(avatarTap);
      expect(semantics.label, 'Photo of Commander Pip Frostbeak');
      expect(semantics.flagsCollection.isButton, isTrue);

      await pump(tester);
      expect(
        tester.getSemantics(avatarTap).flagsCollection.isButton,
        isFalse,
      );
    });

    testWidgets('says who this is: the group, the full name, and the '
        'nickname with the last contact', (tester) async {
      await withClock(
        Clock.fixed(now),
        () => pump(
          tester,
          relationship: person(important: true, nickname: 'Pip'),
          lastContactAt: DateTime(2026, 8, 13, 12, 44),
        ),
      );

      // No category: the selector stays, offering one — in the cover's ink.
      final crumb = tester.widget<Text>(
        find.byKey(const ValueKey('category-crumb-label')),
      );
      expect(crumb.data, 'Set category');
      expect(crumb.style?.color, PhotoNeutralGlass.glyph);
      expect(find.text('Commander Pip Frostbeak'), findsOneWidget);

      final line = tester.widget<RelationshipLineWithDate>(
        find.byKey(const ValueKey('person-one-liner')),
      );
      expect(line.text, 'Pip · last spoke Today 12:44');
      expect(line.date, 'Today 12:44');
      expect(line.style.color, PhotoNeutralGlass.glyph);
    });

    testWidgets('someone never spoken to reads as just added', (tester) async {
      await pump(tester);
      final line = tester.widget<RelationshipLineWithDate>(
        find.byKey(const ValueKey('person-one-liner')),
      );
      expect(line.text, 'Just added');
      expect(line.date, isNull);
    });

    testWidgets('grows with large text, so the whole name block stays under '
        'the toolbar', (tester) async {
      await pump(tester);
      final before = tester.getSize(cover).height;

      await pump(tester, textScale: 2.4, size: const Size(320, 800));

      expect(tester.takeException(), isNull);
      expect(tester.getSize(cover).height, greaterThan(before));
      expect(
        tester.getTopLeft(identity).dy,
        greaterThanOrEqualTo(kToolbarHeight),
      );
      expect(
        tester.getBottomLeft(identity).dy,
        tester.getBottomLeft(cover).dy,
      );
    });

    testWidgets('a tap on the cover never reaches the row that has scrolled '
        'behind it, while a drag on it scrolls the page', (tester) async {
      var contentTaps = 0;
      await pump(tester, tall: true, onContentTap: () => contentTaps++);
      controller.jumpTo(900);
      await tester.pumpAndSettle();

      // Clear of the controls, on the folded bar.
      await tester.tapAt(const Offset(200, 3));
      expect(contentTaps, 0);
      await tester.tapAt(const Offset(200, 300));
      expect(contentTaps, 1);

      await tester.dragFrom(const Offset(200, 3), const Offset(0, 100));
      await tester.pumpAndSettle();
      expect(controller.offset, lessThan(900));
    });

    testWidgets("without a picture the cover is a field in the person's own "
        'colour, with their initial in it, on which white reads', (
      tester,
    ) async {
      await pump(tester);

      final field = find.byKey(const ValueKey('person-hero-field'));
      final gradient =
          (tester.widget<DecoratedBox>(field).decoration as BoxDecoration)
                  .gradient!
              as LinearGradient;
      final hue = personaAccentForId('rel-1', Brightness.light);
      expect(gradient.colors, [hue, PersonCover.fieldShade(hue)]);
      for (final id in ['a', 'b', 'c', 'd', 'e', 'f', 'g', 'h']) {
        final colour = personaAccentForId(id, Brightness.light);
        expect(_contrastWithWhite(colour), greaterThanOrEqualTo(4.5));
        expect(
          _contrastWithWhite(PersonCover.fieldShade(colour)),
          greaterThan(_contrastWithWhite(colour)),
        );
      }
      expect(
        find.descendant(of: field, matching: find.text('C')),
        findsOneWidget,
      );
      expect(find.byKey(const ValueKey('person-hero-banner')), findsNothing);
    });

    group('with a picture', () {
      late Directory documents;

      setUp(() async {
        documents = Directory.systemTemp.createTempSync('person_cover_');
        await setUpTestGetIt(
          additionalSetup: () {
            getIt
              ..registerSingleton<Directory>(documents)
              ..registerSingleton<EditorStateService>(MockEditorStateService())
              ..registerSingleton<PersistenceLogic>(MockPersistenceLogic());
          },
        );
      });

      tearDown(() async {
        await tearDownTestGetIt();
        try {
          documents.deleteSync(recursive: true);
        } catch (_) {}
      });

      final picture = find.byKey(const ValueKey('person-hero-banner'));
      final shade = find.byKey(const ValueKey('person-hero-shade'));
      final field = find.byKey(const ValueKey('person-hero-field'));

      Future<void> pumpPicture(
        WidgetTester tester, {
        String imageFile = 'banner.jpg',
        String? thumbHash,
        bool onDisk = true,
        bool tall = false,
      }) async {
        final image = buildJournalImage(
          imageFile: imageFile,
          thumbHash: thumbHash,
        );
        if (onDisk) createImageFile(image);
        await pump(
          tester,
          tall: tall,
          relationship: person(
            important: true,
            bannerImageId: image.id,
            bannerCropX: 0.25,
          ),
          overrides: [createEntryControllerOverride(image)],
        );
      }

      testWidgets('it fills the cover, at the framing the user chose', (
        tester,
      ) async {
        await pumpPicture(tester);
        final tokens = tester.element(cover).designTokens;

        expect(field, findsNothing);
        expect(tester.getRect(picture), tester.getRect(cover));
        expect(
          tester.getSize(cover).height,
          PersonCover.baseHeight(tokens, hasPicture: true),
        );
        final drawn = tester.widget<ThumbHashBackedImage>(
          find.descendant(
            of: picture,
            matching: find.byType(ThumbHashBackedImage),
          ),
        );
        expect(drawn.alignment, const Alignment(-0.5, 0));
        // Room for a landscape picture to reach the cover's height.
        final decode = drawn.image! as ResizeImage;
        final ratio = tester.view.devicePixelRatio;
        expect(
          decode.height! / ratio,
          greaterThan(tester.getSize(cover).height),
        );
      });

      testWidgets('behind the name it is blurred and shaded, so the text '
          'reads on a white picture as on any other', (tester) async {
        await pumpPicture(tester);
        final text = tester.getRect(identity);

        // The full shade is there from the top of the name block down.
        final gradient =
            (tester
                            .widget<DecoratedBox>(
                              find.descendant(
                                of: shade,
                                matching: find.byType(DecoratedBox),
                              ),
                            )
                            .decoration
                        as BoxDecoration)
                    .gradient!
                as LinearGradient;
        final box = tester.getRect(shade);
        expect(
          box.top + box.height * gradient.stops!.last,
          lessThanOrEqualTo(text.top + 0.01),
        );
        expect(box.bottom, tester.getBottomLeft(cover).dy);
        // White on the shade over a white picture, the worst there is.
        expect(
          _contrastWithWhite(
            Color.alphaBlend(gradient.colors.last, const Color(0xFFFFFFFF)),
          ),
          greaterThanOrEqualTo(7),
        );
        // The blur comes in over the same stretch.
        final blur = find.byKey(const ValueKey('person-hero-blur'));
        expect(
          find.descendant(of: blur, matching: find.byType(ImageFiltered)),
          findsOneWidget,
        );
        // Above the name the picture is left alone.
        expect(
          box.top,
          greaterThan(tester.getTopLeft(cover).dy + kToolbarHeight),
        );
      });

      testWidgets('the controls over it are glass with white glyphs', (
        tester,
      ) async {
        await pumpPicture(tester);
        for (final button in tester.widgetList<GlassActionButton>(
          find.byType(GlassActionButton),
        )) {
          expect(button.fill, PhotoNeutralGlass.fill);
        }
        final agent = tester.widget<AgentChatButton>(
          find.byKey(const ValueKey('person-talk-to-agent')),
        );
        expect(agent.fill, PhotoNeutralGlass.fill);
        expect(agent.foreground, PhotoNeutralGlass.glyph);
      });

      testWidgets('folded, it is a shaded toolbar with the name on it', (
        tester,
      ) async {
        await pumpPicture(tester, tall: true);
        controller.jumpTo(900);
        await tester.pumpAndSettle();

        expect(tester.getSize(cover).height, kToolbarHeight);
        expect(tester.getRect(picture), tester.getRect(cover));
        expect(
          find.byKey(const ValueKey('person-hero-title')),
          findsOneWidget,
        );
        // All of the bar is under the full shade.
        expect(
          tester.getSize(shade).height,
          greaterThan(kToolbarHeight),
        );
      });

      testWidgets('still on its way, its stand-in is on the cover', (
        tester,
      ) async {
        await pumpPicture(
          tester,
          imageFile: 'downloading.webp',
          thumbHash: sampleThumbHash,
          onDisk: false,
        );
        final drawn = tester.widget<ThumbHashBackedImage>(
          find.descendant(
            of: picture,
            matching: find.byType(ThumbHashBackedImage),
          ),
        );
        expect(drawn.image, isNull);
        expect(drawn.thumbHash, isNotNull);
      });

      testWidgets('with nothing to show yet the cover is the coloured field, '
          'already at the height the picture will take', (tester) async {
        await pumpPicture(
          tester,
          imageFile: 'downloading.webp',
          onDisk: false,
        );
        expect(picture, findsNothing);
        expect(field, findsOneWidget);
        expect(
          tester.getSize(cover).height,
          PersonCover.baseHeight(
            tester.element(cover).designTokens,
            hasPicture: true,
          ),
        );
      });
    });

    testWidgets('shows the show-list-pane control only while the desktop '
        'list pane is folded away', (tester) async {
      var visible = true;
      Widget host({required bool listVisible}) => makeTestableWidgetNoScroll(
        ListDetailFocusTraversal(
          debugLabel: 'test',
          listPaneVisible: listVisible,
          canHideListPane: true,
          onListPaneVisibilityChanged: (v) => visible = v,
          listPane: const SizedBox(width: 200),
          divider: const SizedBox(width: 1),
          detailPane: CustomScrollView(
            controller: controller,
            slivers: [
              PersonCoverSliver(
                controller: controller,
                hasPicture: false,
                cover: (extent) => PersonCover(
                  relationship: person(),
                  lastContactAt: null,
                  extent: extent,
                  hasAgent: true,
                  onBack: () {},
                  onTalkToAgent: () {},
                  onDelete: () async {},
                ),
              ),
            ],
          ),
        ),
        mediaQueryData: const MediaQueryData(size: Size(1280, 800)),
        overrides: [
          contactsServiceProvider.overrideWithValue(_FakeContactsService()),
        ],
      );
      setTestSurfaceSize(tester, const Size(1280, 800));

      await tester.pumpWidget(host(listVisible: true));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('people-show-list-pane')), findsNothing);

      await tester.pumpWidget(host(listVisible: false));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('people-show-list-pane')), findsOne);
      expect(find.byType(GlassActionButton), findsWidgets);

      await tester.tap(find.byKey(const ValueKey('people-show-list-pane')));
      await tester.pump();
      expect(visible, isTrue);
    });
  });
}

/// The WCAG contrast of white text on [background].
double _contrastWithWhite(Color background) =>
    1.05 / (background.computeLuminance() + 0.05);
