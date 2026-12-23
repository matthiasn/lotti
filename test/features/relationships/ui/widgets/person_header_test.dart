import 'dart:io';
import 'dart:math' as math;

import 'package:clock/clock.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/check_in_data.dart';
import 'package:lotti/classes/entity_definitions.dart';
import 'package:lotti/classes/entry_text.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/classes/relationship_data.dart';
import 'package:lotti/database/state/config_flag_provider.dart';
import 'package:lotti/features/agents/ui/agent_chat_button.dart';
import 'package:lotti/features/agents/ui/agent_surface_menu.dart';
import 'package:lotti/features/design_system/components/buttons/design_system_button.dart';
import 'package:lotti/features/design_system/components/chips/ds_pill.dart';
import 'package:lotti/features/design_system/components/context_menus/design_system_context_menu.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/features/design_system/theme/photo_chrome_tokens.dart';
import 'package:lotti/features/keyboard/ui/list_detail_focus_traversal.dart';
import 'package:lotti/features/relationships/model/imported_contact.dart';
import 'package:lotti/features/relationships/service/contacts_service.dart';
import 'package:lotti/features/relationships/state/contact_import_controller.dart';
import 'package:lotti/features/relationships/state/contact_link_controller.dart';
import 'package:lotti/features/relationships/ui/shared/persona_avatar.dart';
import 'package:lotti/features/relationships/ui/shared/relationship_timestamps.dart';
import 'package:lotti/features/relationships/ui/widgets/person_header.dart';
import 'package:lotti/get_it.dart';
import 'package:lotti/logic/persistence_logic.dart';
import 'package:lotti/providers/service_providers.dart';
import 'package:lotti/services/editor_state_service.dart';
import 'package:lotti/services/entities_cache_service.dart';
import 'package:lotti/services/nav_service.dart';
import 'package:lotti/utils/consts.dart';
import 'package:lotti/widgets/app_bar/glass_action_button.dart';
import 'package:lotti/widgets/app_bar/glass_back_button.dart';
import 'package:lotti/widgets/media/thumb_hash_backed_image.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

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

  CheckInEntry checkIn(DateTime at) => CheckInEntry(
    meta: Metadata(
      id: 'check-1',
      createdAt: at,
      updatedAt: at,
      dateFrom: at,
      dateTo: at,
    ),
    data: const CheckInData(
      relationshipId: 'rel-1',
      interactionType: CheckInInteractionType.call,
    ),
  );

  group('PersonHeroAppBar', () {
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
    }) async {
      setTestSurfaceSize(tester, size);
      await tester.pumpWidget(
        makeTestableWidgetNoScroll(
          theme: theme,
          // A Scaffold, because the menu's link intents report in toasts.
          Scaffold(
            body: CustomScrollView(
              slivers: [
                PersonHeroAppBar(
                  // Enrolled by default: the hero's agent entry only exists
                  // for a person who has an agent, and these tests are
                  // about the hero's chrome, not about enrolment. The gate
                  // itself has a test of its own below.
                  relationship: relationship ?? person(important: true),
                  hasAgent: hasAgent,
                  onBack: () => backs++,
                  onTalkToAgent: () => chats++,
                  onDelete: () async => deletes++,
                  onAvatarTap: onAvatarTap,
                ),
                SliverToBoxAdapter(
                  child: SizedBox(height: tall ? 3000 : 100),
                ),
              ],
            ),
          ),
          mediaQueryData: MediaQueryData(size: size),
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

    testWidgets('carries back, talk to agent and the menu, edit inside it; '
        'the wash is the decorative tint over the page surface', (
      tester,
    ) async {
      await pump(tester);

      final bar = tester.widget<SliverPersistentHeader>(
        find.byKey(const ValueKey('person-hero')),
      );
      final tokens = tester
          .element(find.byKey(const ValueKey('person-hero')))
          .designTokens;
      expect(bar.pinned, isTrue);
      expect(
        tester
            .widget<ColoredBox>(find.byKey(const ValueKey('person-hero-wash')))
            .color,
        PersonHeroAppBar.washColor(tokens),
      );
      expect(find.byKey(const ValueKey('person-talk-to-agent')), findsOne);

      // The sparkle, not a speech bubble: the contact row spends the
      // bubble on "text this human", and one page must not show two of
      // them meaning two different correspondents.
      expect(
        find.descendant(
          of: find.byKey(const ValueKey('person-talk-to-agent')),
          matching: find.byIcon(LottiIcons.aiSpark),
        ),
        findsOneWidget,
      );
      // Edit is a rare act: it waits in the menu, leaving the hero two
      // controls beside back.
      expect(find.byKey(const ValueKey('person-edit')), findsNothing);
      expect(find.byKey(const ValueKey('person-menu')), findsOneWidget);
      // The name belongs to the header block; the open hero shows none.
      expect(find.text('Commander Pip Frostbeak'), findsNothing);

      // The menu every agent surface shares — the goal page's too.
      expect(
        tester.widget(find.byKey(const ValueKey('person-menu'))),
        isA<AgentSurfaceMenuButton>(),
      );
      await tester.tap(find.byKey(const ValueKey('person-menu')));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('person-menu-edit')), findsOneWidget);
      // Over a dimmed page, not floating on an undimmed one.
      expect(
        tester
            .widgetList<ModalBarrier>(find.byType(ModalBarrier))
            .any((barrier) => (barrier.color?.a ?? 0) > 0),
        isTrue,
      );
    });

    testWidgets("the menu's edit opens this person's editor page — the "
        "goal editor's page, not a sheet over the person", (tester) async {
      final navigated = <String>[];
      beamToNamedOverride = navigated.add;
      addTearDown(() => beamToNamedOverride = null);
      await pump(tester);

      await tester.tap(find.byKey(const ValueKey('person-menu')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('person-menu-edit')));
      await tester.pumpAndSettle();

      expect(navigated, ['/people/${person().meta.id}/edit']);
    });

    testWidgets('the menu leads to the year with this person, while the time '
        'tunnel is on', (tester) async {
      final navigated = <String>[];
      beamToNamedOverride = navigated.add;
      addTearDown(() => beamToNamedOverride = null);
      final entry = find.byKey(const ValueKey('person-menu-ourYear'));
      for (final on in [false, true]) {
        await tester.pumpWidget(const SizedBox());
        await pump(
          tester,
          overrides: [
            configFlagProvider(
              enableTimeTunnelFlag,
            ).overrideWith((ref) => Stream.value(on)),
          ],
        );
        await tester.tap(find.byKey(const ValueKey('person-menu')));
        await tester.pumpAndSettle();
        expect(entry, on ? findsOneWidget : findsNothing);
      }
      expect(find.text('Our year'), findsOneWidget);
      await tester.tap(entry);
      await tester.pumpAndSettle();
      expect(navigated, ['/tunnel?person=${person().meta.id}']);
    });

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

    testWidgets('names the person in the bar only once the band has folded, '
        'and fades the avatar with the band', (tester) async {
      await pump(tester, tall: true);
      expect(find.byKey(const ValueKey('person-hero-title')), findsNothing);
      Opacity avatar() => tester.widget<Opacity>(
        find.byKey(const ValueKey('person-hero-avatar')),
      );
      expect(avatar().opacity, 1);

      await tester.drag(find.byType(CustomScrollView), const Offset(0, -600));
      await tester.pumpAndSettle();

      expect(find.byKey(const ValueKey('person-hero-title')), findsOneWidget);
      expect(find.text('Commander Pip Frostbeak'), findsOneWidget);
      expect(avatar().opacity, 0);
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

    testWidgets('the avatar hangs half its diameter below the hero, on the '
        'content inset', (tester) async {
      await pump(tester);

      final hero = find.byKey(const ValueKey('person-hero-wash'));
      final avatar = find.byType(PersonaAvatar);
      expect(
        tester.getBottomLeft(avatar).dy,
        tester.getBottomLeft(hero).dy + PersonHeroAppBar.avatarSize / 2,
      );
      expect(tester.getTopLeft(avatar).dx, 0);
    });

    testWidgets("hands the person's photo and framing to the hero avatar, at "
        'the hero size', (tester) async {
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
      expect(avatar.id, 'rel-1', reason: 'the accent still comes from the id');
      expect(avatar.size, PersonHeroAppBar.avatarSize);
      expect(
        find.byKey(const ValueKey('persona-avatar-ring')),
        findsOneWidget,
        reason: 'an id the device cannot resolve yet still earns the ring',
      );
    });

    testWidgets('the avatar is a button while the band is open, and stops '
        'being one once the hero has folded', (tester) async {
      var taps = 0;
      await pump(tester, tall: true, onAvatarTap: () => taps++);
      final avatar = find.byKey(const ValueKey('person-hero-avatar-tap'));

      await tester.tap(avatar);
      expect(taps, 1);

      await tester.drag(find.byType(CustomScrollView), const Offset(0, -600));
      await tester.pumpAndSettle();
      // The faded avatar still exists but must not catch a tap meant for the
      // content under it.
      await tester.tap(avatar, warnIfMissed: false);
      expect(taps, 1);
    });

    testWidgets('every pixel of the avatar is tappable — including the half '
        'below the wash, which a sliver could not hit-test if it hung past '
        'the hero', (tester) async {
      var taps = 0;
      await pump(tester, tall: true, onAvatarTap: () => taps++);
      final avatar = find.byKey(const ValueKey('person-hero-avatar-tap'));
      final wash = find.byKey(const ValueKey('person-hero-wash'));

      // Just inside the avatar's bottom edge, below the wash.
      final nearBottom = tester.getBottomLeft(avatar) + const Offset(20, -1);
      expect(nearBottom.dy, greaterThan(tester.getBottomLeft(wash).dy));
      await tester.tapAt(nearBottom);
      expect(taps, 1);
    });

    testWidgets('the avatar names the sheet it opens', (tester) async {
      await pump(tester, onAvatarTap: () {});
      final semantics = tester.getSemantics(
        find.byKey(const ValueKey('person-hero-avatar-tap')),
      );
      expect(semantics.label, 'Photo of Commander Pip Frostbeak');
      expect(semantics.flagsCollection.isButton, isTrue);
    });

    testWidgets('without a handler the avatar is inert, not a dead button', (
      tester,
    ) async {
      await pump(tester);
      final semantics = tester.getSemantics(
        find.byKey(const ValueKey('person-hero-avatar-tap')),
      );
      expect(semantics.flagsCollection.isButton, isFalse);
    });

    group('with a banner (design 2026-09-08, direction 2b)', () {
      late Directory documents;

      setUp(() async {
        documents = Directory.systemTemp.createTempSync('person_hero_banner_');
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

      final banner = find.byKey(const ValueKey('person-hero-banner'));
      final scrim = find.byKey(const ValueKey('person-hero-scrim'));
      final wash = find.byKey(const ValueKey('person-hero-wash'));
      // From the hero itself: under a banner there is no wash element.
      DsTokens tokensOf(WidgetTester tester) =>
          tester.element(find.byType(PersonHeroAppBar)).designTokens;
      // The agent pill's label ink: the AI accent on the wash, the photo's
      // neutral glyph on a banner. Its sparkle keeps the agent's hue on
      // both — the one mark that says whose door it is.
      Color chatInk(WidgetTester tester) => tester
          .widget<Text>(
            find.descendant(
              of: find.byKey(const ValueKey('person-talk-to-agent')),
              matching: find.byType(Text),
            ),
          )
          .style!
          .color!;
      Color sparkle(WidgetTester tester) => tester
          .widget<Icon>(
            find.descendant(
              of: find.byKey(const ValueKey('person-talk-to-agent')),
              matching: find.byType(Icon),
            ),
          )
          .color!;

      testWidgets('without a banner the hero is the wash it always was: no '
          'strip, no scrim, themed chrome', (tester) async {
        await pump(tester);

        expect(banner, findsNothing);
        expect(scrim, findsNothing);
        expect(tester.getTopLeft(wash).dy, 0);
        expect(chatInk(tester), tokensOf(tester).colors.aiCard.accent);
        for (final button in tester.widgetList<GlassActionButton>(
          find.byType(GlassActionButton),
        )) {
          expect(button.fill, isNull);
        }
      });

      testWidgets('with a banner: the picture is the whole hero above the '
          "avatar's midline, no wash at all, the scrim over the top, and "
          'photo-neutral chrome', (tester) async {
        final image = buildJournalImage(imageFile: 'banner.jpg');
        createImageFile(image);

        await pump(
          tester,
          relationship: person(
            important: true,
            bannerImageId: image.id,
            bannerCropX: 0.25,
          ),
          overrides: [createEntryControllerOverride(image)],
        );
        final tokens = tokensOf(tester);
        // No status bar in the test shell.
        final strip = PersonHeroAppBar.bannerStripExtent(
          tokens,
          topPadding: 0,
        );

        expect(
          strip,
          kToolbarHeight + PersonHeroAppBar.bandExtent(tokens),
          reason: 'the strip is the toolbar and the whole band',
        );
        expect(tester.getSize(banner).height, strip);
        expect(
          wash,
          findsNothing,
          reason: 'the picture replaces the wash; no bar is left under it',
        );
        // The avatar straddles the picture's lower edge.
        final avatar = find.byKey(const ValueKey('person-hero-avatar-tap'));
        expect(tester.getCenter(avatar).dy, closeTo(strip, 1e-9));
        expect(
          tester.getSize(scrim).height,
          closeTo(strip * PhotoScrim.fadeExtent, 1e-9),
        );
        final picture = tester.widget<ThumbHashBackedImage>(
          find.descendant(
            of: banner,
            matching: find.byType(ThumbHashBackedImage),
          ),
        );
        expect(picture.alignment, const Alignment(-0.5, 0));
        expect(picture.image, isA<ResizeImage>());
        expect(chatInk(tester), PhotoNeutralGlass.glyph);
        expect(sparkle(tester), tokens.colors.aiCard.accent);
        for (final button in tester.widgetList<GlassActionButton>(
          find.byType(GlassActionButton),
        )) {
          expect(button.fill, PhotoNeutralGlass.fill);
        }
        final back = tester.widget<GlassBackButton>(
          find.byType(GlassBackButton),
        );
        expect(back.iconColor, PhotoNeutralGlass.glyph);
        expect(back.backgroundColor, PhotoNeutralGlass.fill);
        // The kebab is the one control on the photo that is not glass; its
        // glyph has to go neutral too or it vanishes in the light theme.
        final kebab = tester.widget<Icon>(
          find.descendant(
            of: find.byKey(const ValueKey('person-menu')),
            matching: find.byType(Icon),
          ),
        );
        expect(kebab.color, PhotoNeutralGlass.glyph);
      });

      testWidgets(
        'the kebab goes neutral on the banner, but the menu it opens keeps '
        'the theme ink — white rows would vanish on a light popup',
        (tester) async {
          final image = buildJournalImage(imageFile: 'banner.jpg');
          createImageFile(image);
          // With an address book the menu has a plain row (Link contact)
          // beside the red Delete row, so both inks are on show.
          await pump(
            tester,
            relationship: person(important: true, bannerImageId: image.id),
            contactsSupported: true,
            overrides: [createEntryControllerOverride(image)],
            theme: ThemeData(brightness: Brightness.light),
          );
          final ink = tokensOf(tester).colors.text.highEmphasis;
          expect(
            ink,
            isNot(PhotoNeutralGlass.glyph),
            reason: 'the light theme is where the two colours differ',
          );

          await tester.tap(find.byKey(const ValueKey('person-menu')));
          await tester.pumpAndSettle();

          final rows = tester.widgetList<Text>(
            find.descendant(
              of: find.byType(DesignSystemContextMenu),
              matching: find.byType(Text),
            ),
          );
          final colours = rows.map((row) => row.style?.color).toList();
          expect(colours, isNotEmpty);
          expect(
            colours,
            everyElement(isNot(PhotoNeutralGlass.glyph)),
            reason: "no row borrows the trigger's photo-neutral glyph",
          );
          expect(
            colours,
            contains(ink),
            reason:
                'the plain rows read in the theme ink; delete keeps its own',
          );
        },
      );

      testWidgets('folding: the picture keeps its height while the avatar '
          'tucks up, then shrinks to the toolbar, still under the scrim', (
        tester,
      ) async {
        final image = buildJournalImage(imageFile: 'banner.jpg');
        createImageFile(image);
        await pump(
          tester,
          tall: true,
          relationship: person(important: true, bannerImageId: image.id),
          overrides: [createEntryControllerOverride(image)],
        );
        final tokens = tokensOf(tester);
        // Spelled out rather than read from the static, so this pins the
        // shape: the picture is the toolbar and the whole band.
        final strip = kToolbarHeight + PersonHeroAppBar.bandExtent(tokens);
        const overhang = PersonHeroAppBar.avatarSize / 2;

        // Past the overhang: the avatar has tucked up, the picture is whole.
        await tester.drag(
          find.byType(CustomScrollView),
          const Offset(0, -overhang),
        );
        await tester.pumpAndSettle();
        expect(tester.getSize(banner).height, closeTo(strip, 1e-9));

        // Fully folded: the picture is the toolbar, still under the scrim.
        await tester.drag(
          find.byType(CustomScrollView),
          const Offset(0, -600),
        );
        await tester.pumpAndSettle();
        expect(tester.getSize(banner).height, kToolbarHeight);
        expect(
          tester.getSize(scrim).height,
          closeTo(
            math.min(kToolbarHeight, strip * PhotoScrim.fadeExtent),
            1e-9,
          ),
        );
        expect(
          find.byKey(const ValueKey('person-hero-title')),
          findsOneWidget,
        );
      });

      testWidgets('a banner still on its way shows its stand-in under the '
          'scrim, with the chrome already photo-neutral', (tester) async {
        final image = buildJournalImage(
          imageFile: 'downloading.webp',
          thumbHash: sampleThumbHash,
        );

        await pump(
          tester,
          relationship: person(important: true, bannerImageId: image.id),
          overrides: [createEntryControllerOverride(image)],
        );

        final picture = tester.widget<ThumbHashBackedImage>(
          find.descendant(
            of: banner,
            matching: find.byType(ThumbHashBackedImage),
          ),
        );
        expect(picture.image, isNull);
        expect(picture.thumbHash, isNotNull);
        expect(scrim, findsOneWidget);
        expect(chatInk(tester), PhotoNeutralGlass.glyph);
      });

      testWidgets('a banner id with nothing to show yet is the wash exactly '
          'as without one', (tester) async {
        final image = buildJournalImage(imageFile: 'downloading.webp');

        await pump(
          tester,
          relationship: person(important: true, bannerImageId: image.id),
          overrides: [createEntryControllerOverride(image)],
        );

        expect(banner, findsNothing);
        expect(scrim, findsNothing);
        expect(tester.getTopLeft(wash).dy, 0);
        expect(chatInk(tester), tokensOf(tester).colors.aiCard.accent);
      });
    });

    testWidgets('the menu offers delete, and delete calls back', (
      tester,
    ) async {
      await pump(tester);

      await tester.tap(find.byKey(const ValueKey('person-menu')));
      await tester.pumpAndSettle();
      expect(find.text('Delete person'), findsOneWidget);
      expect(find.text('Link contact'), findsNothing);
      // Destructive ink on the body token — not an ad hoc TextStyle.
      final tokens = tester.element(find.text('Delete person')).designTokens;
      final style = tester.widget<Text>(find.text('Delete person')).style!;
      expect(style.color, tokens.colors.alert.error.ink);
      expect(
        style.fontSize,
        tokens.typography.styles.body.bodyMedium.fontSize,
      );

      await tester.tap(find.text('Delete person'));
      await tester.pumpAndSettle();

      expect(deletes, 1);
    });

    testWidgets('with an address book, an unlinked person gets Link contact', (
      tester,
    ) async {
      await pump(tester, contactsSupported: true);

      await tester.tap(find.byKey(const ValueKey('person-menu')));
      await tester.pumpAndSettle();
      expect(find.text('Link contact'), findsOneWidget);
      expect(find.text('Update from contact'), findsNothing);

      await tester.tap(find.text('Link contact'));
      await tester.pumpAndSettle();

      expect(linkController.calls, ['link']);
    });

    testWidgets('a linked person gets refresh and re-link as separate '
        'intents', (tester) async {
      await pump(
        tester,
        contactsSupported: true,
        relationship: person(refs: {deviceKey: 'os-1'}),
      );

      await tester.tap(find.byKey(const ValueKey('person-menu')));
      await tester.pumpAndSettle();
      expect(find.text('Link contact'), findsNothing);
      expect(find.text('Update from contact'), findsOneWidget);
      expect(find.text('Link a different contact'), findsOneWidget);

      await tester.tap(find.text('Update from contact'));
      await tester.pumpAndSettle();
      expect(linkController.calls, ['refresh']);

      await tester.tap(find.byKey(const ValueKey('person-menu')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Link a different contact'));
      await tester.pumpAndSettle();
      expect(linkController.calls, ['refresh', 'link']);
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
            slivers: [
              PersonHeroAppBar(
                relationship: person(),
                hasAgent: true,
                onBack: () {},
                onTalkToAgent: () {},
                onDelete: () async {},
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

  group('PersonHeaderBlock', () {
    Future<void> pump(
      WidgetTester tester, {
      required RelationshipEntry relationship,
      CheckInEntry? lastCheckIn,
      String? categoryName,
    }) async {
      // A named category files the person in it, read back through the
      // category cache the header's selector resolves names with.
      final cache = MockEntitiesCacheService();
      when(() => cache.getCategoryById(any())).thenReturn(null);
      if (categoryName != null) {
        when(() => cache.getCategoryById('cat-ops')).thenReturn(
          CategoryDefinition(
            id: 'cat-ops',
            name: categoryName,
            color: '#3A7BD5',
            createdAt: now,
            updatedAt: now,
            vectorClock: null,
            private: false,
            active: true,
          ),
        );
      }
      await setUpTestGetIt(
        additionalSetup: () =>
            getIt.registerSingleton<EntitiesCacheService>(cache),
      );
      addTearDown(tearDownTestGetIt);
      final filed = categoryName == null
          ? relationship
          : relationship.copyWith(
              meta: relationship.meta.copyWith(categoryId: 'cat-ops'),
            );
      await withClock(Clock.fixed(now), () async {
        await tester.pumpWidget(
          makeTestableWidgetWithScaffold(
            PersonHeaderBlock(
              item: (
                relationship: filed,
                lastMeeting: null,
                lastCheckIn: lastCheckIn,
              ),
            ),
            overrides: [entitiesCacheServiceProvider.overrideWithValue(cache)],
          ),
        );
        await tester.pumpAndSettle();
      });
    }

    /// The one-liner widget: it carries the whole assembled line and the
    /// date inside it, so a test reads the fields rather than the spans.
    RelationshipLineWithDate oneLiner(WidgetTester tester) =>
        tester.widget<RelationshipLineWithDate>(
          find.byKey(const ValueKey('person-one-liner')),
        );

    DsPill pill(WidgetTester tester, String key) =>
        tester.widget<DsPill>(find.byKey(ValueKey(key)));

    /// The reminders control: a button that names the rhythm and opens the
    /// sheet that changes it.
    String reminders(WidgetTester tester) => tester
        .widget<DesignSystemButton>(
          find.byKey(const ValueKey('person-pill-reminders')),
        )
        .label;

    testWidgets('the eyebrow is the category alone — reminders are the '
        "pill's to say; the one-liner joins the nickname and the last "
        'contact', (tester) async {
      await pump(
        tester,
        relationship: person(important: true, nickname: 'Pip'),
        lastCheckIn: checkIn(DateTime(2026, 8, 13, 12, 44)),
        categoryName: 'Penguin Operations',
      );

      expect(
        tester
            .widget<Text>(find.byKey(const ValueKey('category-crumb-label')))
            .data,
        'Penguin Operations',
      );
      expect(find.text('Commander Pip Frostbeak'), findsOneWidget);

      final line = oneLiner(tester);
      expect(line.text, 'Pip · last spoke Today 12:44');
      // The mono face is spent on the timestamp and nothing else, so one
      // point in time never renders in two typefaces on one screen.
      expect(line.date, 'Today 12:44');
      expect(
        find.text('Pip · last spoke Today 12:44', findRichText: true),
        findsOneWidget,
      );

      // The eyebrow is a label, not a clock reading, so it takes the calm
      // eyebrow voice rather than borrowing the timestamp's mono one.
      final tokens = tester
          .element(find.byType(PersonHeaderBlock))
          .designTokens;
      expect(
        tester
            .widget<Text>(find.byKey(const ValueKey('category-crumb-label')))
            .style
            ?.fontFamily,
        isNot('Inconsolata'),
      );

      // Nothing on the line is tappable, so it must not wear the colour
      // that means "press this" everywhere else in the app.
      expect(line.style.color, tokens.colors.text.mediumEmphasis);
      expect(line.style.color, isNot(tokens.colors.interactive.enabled));
    });

    testWidgets('no category offers one where it goes; no '
        'check-in reads as just added', (tester) async {
      await pump(tester, relationship: person());

      // No category: the selector stays, offering one.
      expect(
        tester
            .widget<Text>(find.byKey(const ValueKey('category-crumb-label')))
            .data,
        'Set category',
      );
      // No check-in means no date in the line, so nothing goes mono.
      final line = oneLiner(tester);
      expect(line.text, 'Just added');
      expect(line.date, isNull);
    });

    testWidgets('on track: the cadence pill says so, the reminders pill names '
        'the rhythm, and the next-due pill the day', (tester) async {
      await pump(
        tester,
        relationship: person(important: true, cadenceDays: 7),
        lastCheckIn: checkIn(DateTime(2026, 8, 12, 19, 5)),
      );

      expect(pill(tester, 'person-pill-cadence').label, 'On track');
      expect(reminders(tester), 'Weekly');
      expect(pill(tester, 'person-pill-next-due').label, 'Next due Wed 19 Aug');
      expect(find.byKey(const ValueKey('person-pill-due')), findsNothing);
      expect(find.byKey(const ValueKey('person-pill-status')), findsNothing);
    });

    testWidgets('an enrolled person with no cadence set is on the default '
        'rhythm, and the pill says so', (tester) async {
      await pump(
        tester,
        relationship: person(important: true),
        lastCheckIn: checkIn(DateTime(2026, 8, 12)),
      );

      expect(reminders(tester), 'Monthly');
    });

    testWidgets('overdue: one warning-tinted pill saying since when and how '
        'far over, and no next-due pill', (tester) async {
      await pump(
        tester,
        relationship: person(important: true, cadenceDays: 7),
        lastCheckIn: checkIn(DateTime(2026, 8)),
      );

      final due = pill(tester, 'person-pill-due');
      final tokens = tester
          .element(find.byType(PersonHeaderBlock))
          .designTokens;
      expect(due.label, 'Due since Sat · 5 days overdue');
      expect(due.variant, DsPillVariant.tinted);
      expect(due.color, tokens.colors.alert.warning.defaultColor);
      expect(find.byKey(const ValueKey('person-pill-next-due')), findsNothing);
      expect(find.byKey(const ValueKey('person-pill-cadence')), findsNothing);
      // The interval does not vanish the moment someone is due: that is
      // exactly when the user may want to change it.
      expect(reminders(tester), 'Weekly');
    });

    testWidgets('dormant and archived get the status pill; not enrolled '
        'gets none — the offer card says it once, with the fix', (
      tester,
    ) async {
      await pump(tester, relationship: person(cadenceDays: 7));
      expect(find.byKey(const ValueKey('person-pill-status')), findsNothing);
      expect(find.text('No reminders'), findsNothing);
      // Not enrolled: the briefing card offers reminders, asking how often.
      expect(
        find.byKey(const ValueKey('person-pill-reminders')),
        findsNothing,
      );

      await pump(
        tester,
        relationship: person(
          important: true,
          status: RelationshipStatus.dormant(
            id: 's',
            createdAt: now,
            utcOffset: 0,
          ),
        ),
      );
      expect(pill(tester, 'person-pill-status').label, 'Dormant');

      await pump(
        tester,
        relationship: person(
          important: true,
          status: RelationshipStatus.archived(
            id: 's',
            createdAt: now,
            utcOffset: 0,
          ),
        ),
      );
      expect(pill(tester, 'person-pill-status').label, 'Archived');
    });

    testWidgets('a dormant person is not announced as having reminders on', (
      tester,
    ) async {
      // Enrolment is *important and active*, so the raw flag survives
      // going dormant while the runtime clears the reminders. Reading the
      // flag printed "Reminders on" directly above a "Dormant" pill.
      await pump(
        tester,
        relationship: person(
          important: true,
          status: RelationshipStatus.dormant(
            id: 's',
            createdAt: now,
            utcOffset: 0,
          ),
        ),
        categoryName: 'Penguin Operations',
      );

      expect(
        tester
            .widget<Text>(find.byKey(const ValueKey('category-crumb-label')))
            .data,
        'Penguin Operations',
      );
      expect(find.textContaining('Reminders on'), findsNothing);
      expect(pill(tester, 'person-pill-status').label, 'Dormant');
    });

    testWidgets('the header never carries the health band — the briefing '
        'card owns it, because only the card can date it', (tester) async {
      await pump(
        tester,
        relationship: person(important: true),
        lastCheckIn: checkIn(DateTime(2026, 8, 13, 12, 44)),
        categoryName: 'Penguin Operations',
      );

      // An undated `Thriving` beside the cadence said a fact the card
      // already states as "Thriving · as of 3 h ago", and said it less
      // truthfully — the band keeps reading as current long after the
      // briefing it came from stopped being so.
      expect(find.byKey(const ValueKey('person-pill-health')), findsNothing);
      expect(find.text('Thriving'), findsNothing);

      // What is left is what the runtime always knows: the cadence fact,
      // the reminders interval and the day it next comes due.
      expect(find.byKey(const ValueKey('person-pill-cadence')), findsOneWidget);
      expect(
        find.byKey(const ValueKey('person-pill-reminders')),
        findsOneWidget,
      );
      expect(
        find.byKey(const ValueKey('person-pill-next-due')),
        findsOneWidget,
      );
      // Two facts as pills; the reminders interval is a button, because
      // pressing it changes the rhythm.
      expect(find.byType(DsPill), findsNWidgets(2));
    });
  });
}
