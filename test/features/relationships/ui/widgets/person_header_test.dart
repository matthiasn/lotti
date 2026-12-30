import 'package:clock/clock.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/check_in_data.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/classes/relationship_data.dart';
import 'package:lotti/database/state/config_flag_provider.dart';
import 'package:lotti/features/agents/ui/agent_surface_menu.dart';
import 'package:lotti/features/design_system/components/buttons/design_system_button.dart';
import 'package:lotti/features/design_system/components/chips/ds_pill.dart';
import 'package:lotti/features/design_system/components/context_menus/design_system_context_menu.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/features/design_system/theme/photo_chrome_tokens.dart';
import 'package:lotti/features/relationships/model/imported_contact.dart';
import 'package:lotti/features/relationships/service/contacts_service.dart';
import 'package:lotti/features/relationships/state/contact_import_controller.dart';
import 'package:lotti/features/relationships/state/contact_link_controller.dart';
import 'package:lotti/features/relationships/ui/widgets/person_header.dart';
import 'package:lotti/services/nav_service.dart';
import 'package:lotti/utils/consts.dart';
import 'package:material_ui/material_ui.dart';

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

  group('PersonMenuButton', () {
    var deletes = 0;
    late _FakeContactLinkController linkController;

    setUp(() {
      deletes = 0;
      linkController = _FakeContactLinkController();
    });

    Future<void> pump(
      WidgetTester tester, {
      RelationshipEntry? relationship,
      bool contactsSupported = false,
      List<Override> overrides = const [],
      ThemeData? theme,
      Color? glyphColor,
    }) async {
      const size = Size(400, 800);
      setTestSurfaceSize(tester, size);
      await tester.pumpWidget(
        makeTestableWidgetNoScroll(
          theme: theme,
          // A Scaffold, because the menu's link intents report in toasts.
          Scaffold(
            body: Align(
              alignment: Alignment.topRight,
              child: PersonMenuButton(
                relationship: relationship ?? person(important: true),
                onDelete: () async => deletes++,
                glyphColor: glyphColor,
              ),
            ),
          ),
          mediaQueryData: const MediaQueryData(size: size),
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

    testWidgets('opens the menu every agent surface shares, over a dimmed '
        'page', (tester) async {
      await pump(tester);
      expect(
        tester.widget(find.byKey(const ValueKey('person-menu'))),
        isA<AgentSurfaceMenuButton>(),
      );
      await tester.tap(find.byKey(const ValueKey('person-menu')));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('person-menu-edit')), findsOneWidget);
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
      final entry = find.byKey(const ValueKey('person-menu-ourTime'));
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
      expect(find.text('Our time'), findsOneWidget);
      await tester.tap(entry);
      await tester.pumpAndSettle();
      expect(navigated, ['/tunnel?person=${person().meta.id}']);
    });

    testWidgets('the kebab goes neutral on a picture, but the menu it opens '
        'keeps the theme ink — white rows would vanish on a light popup', (
      tester,
    ) async {
      // With an address book the menu has a plain row (Link contact)
      // beside the red Delete row, so both inks are on show.
      await pump(
        tester,
        contactsSupported: true,
        theme: ThemeData(brightness: Brightness.light),
        glyphColor: PhotoNeutralGlass.glyph,
      );
      final trigger = find.byKey(const ValueKey('person-menu'));
      final ink = tester.element(trigger).designTokens.colors.text.highEmphasis;
      expect(
        ink,
        isNot(PhotoNeutralGlass.glyph),
        reason: 'the light theme is where the two colours differ',
      );
      expect(
        tester
            .widget<Icon>(
              find.descendant(of: trigger, matching: find.byType(Icon)),
            )
            .color,
        PhotoNeutralGlass.glyph,
      );

      await tester.tap(trigger);
      await tester.pumpAndSettle();

      final colours = tester
          .widgetList<Text>(
            find.descendant(
              of: find.byType(DesignSystemContextMenu),
              matching: find.byType(Text),
            ),
          )
          .map((row) => row.style?.color)
          .toList();
      expect(colours, isNotEmpty);
      expect(colours, everyElement(isNot(PhotoNeutralGlass.glyph)));
      expect(
        colours,
        contains(ink),
        reason: 'the plain rows read in the theme ink; delete keeps its own',
      );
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
  });

  group('PersonStateRow', () {
    Future<void> pump(
      WidgetTester tester, {
      required RelationshipEntry relationship,
      CheckInEntry? lastCheckIn,
      VoidCallback? onPlanMeeting,
      bool alignEnd = false,
    }) async {
      await withClock(Clock.fixed(now), () async {
        await tester.pumpWidget(
          makeTestableWidgetWithScaffold(
            SizedBox(
              width: 600,
              child: PersonStateRow(
                item: (
                  relationship: relationship,
                  lastMeeting: null,
                  lastCheckIn: lastCheckIn,
                ),
                onPlanMeeting: onPlanMeeting,
                alignEnd: alignEnd,
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
      });
    }

    DsPill pill(WidgetTester tester, String key) =>
        tester.widget<DsPill>(find.byKey(ValueKey(key)));

    /// The reminders control: a button that names the rhythm and opens the
    /// sheet that changes it.
    String reminders(WidgetTester tester) => tester
        .widget<DesignSystemButton>(
          find.byKey(const ValueKey('person-pill-reminders')),
        )
        .label;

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

    testWidgets('overdue: one line saying how far over, which plans the '
        'conversation it asks for, and no next-due pill', (tester) async {
      var planned = 0;
      await pump(
        tester,
        relationship: person(important: true, cadenceDays: 7),
        lastCheckIn: checkIn(DateTime(2026, 8)),
        onPlanMeeting: () => planned++,
      );

      final due = find.byKey(const ValueKey('person-pill-due'));
      expect(
        find.descendant(of: due, matching: find.text('5 days overdue')),
        findsOneWidget,
      );
      await tester.tap(due);
      expect(planned, 1);
      expect(find.byKey(const ValueKey('person-pill-next-due')), findsNothing);
      expect(find.byKey(const ValueKey('person-pill-cadence')), findsNothing);
      // The interval does not vanish the moment someone is due: that is
      // exactly when the user may want to change it.
      expect(reminders(tester), 'Weekly');
    });

    testWidgets('the fact stands on the leading edge and the reminders '
        'control on the trailing one; at the head of the timeline both stand '
        'on the trailing side', (tester) async {
      for (final alignEnd in [false, true]) {
        await pump(
          tester,
          relationship: person(important: true, cadenceDays: 7),
          lastCheckIn: checkIn(DateTime(2026, 8)),
          alignEnd: alignEnd,
        );
        final row = tester.getRect(
          find.byKey(const ValueKey('person-state-row')),
        );
        final due = tester.getRect(
          find.byKey(const ValueKey('person-pill-due')),
        );
        final control = tester.getRect(
          find.byKey(const ValueKey('person-pill-reminders')),
        );
        expect(control.right, row.right);
        expect(due.center.dy, closeTo(control.center.dy, 1));
        expect(due.left, alignEnd ? greaterThan(row.left) : row.left);
      }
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
