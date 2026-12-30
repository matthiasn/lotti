import 'dart:async';

import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/classes/relationship_data.dart';
import 'package:lotti/features/design_system/components/buttons/design_system_button.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/features/relationships/service/contact_launcher.dart';
import 'package:lotti/features/relationships/service/pending_interaction_store.dart';
import 'package:lotti/features/relationships/ui/widgets/person_contact_row.dart';
import 'package:lotti/features/relationships/util/contact_channel_uri.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../widget_test_utils.dart';
import '../../helpers/fake_contact_launcher.dart';
import '../../helpers/fake_pending_interaction_store.dart';

void main() {
  final at = DateTime(2026, 8, 13, 10);
  const mobile = ContactChannel(
    type: ContactChannelType.mobile,
    value: '+15550100123',
    label: 'Mobile',
  );
  const work = ContactChannel(
    type: ContactChannelType.mobile,
    value: '+15550100456',
    label: 'Work',
  );
  const landline = ContactChannel(
    type: ContactChannelType.phone,
    value: '+493090182',
  );
  const email = ContactChannel(
    type: ContactChannelType.email,
    value: 'pip@frostbeak.example',
  );

  RelationshipEntry person(List<ContactChannel> channels) => RelationshipEntry(
    meta: Metadata(
      id: 'pip',
      createdAt: at,
      updatedAt: at,
      dateFrom: at,
      dateTo: at,
    ),
    data: RelationshipData(
      title: 'Commander Pip Frostbeak',
      nickname: 'Pip',
      contactChannels: channels,
      status: RelationshipStatus.active(id: 's', createdAt: at, utcOffset: 0),
    ),
  );

  late FakeContactLauncher launcher;
  late FakePendingInteractionStore store;

  setUp(() {
    launcher = FakeContactLauncher();
    store = FakePendingInteractionStore();
  });

  Widget build(
    List<ContactChannel> channels, {
    double? width,
  }) => makeTestableWidgetWithScaffold(
    Center(
      child: SizedBox(
        width: width,
        child: PersonContactRow(relationship: person(channels)),
      ),
    ),
    overrides: [
      contactLauncherProvider.overrideWithValue(launcher),
      pendingInteractionStoreProvider.overrideWithValue(store),
    ],
  );

  Future<void> pump(WidgetTester tester, List<ContactChannel> channels) async {
    await tester.pumpWidget(build(channels));
    // Availability is asked asynchronously; the first frame renders nothing.
    await tester.pumpAndSettle();
  }

  /// The least width that shows all three buttons whole, side by side:
  /// measured, because the font a test run draws with is not always the same.
  Future<double> tightWidth(WidgetTester tester) async {
    const key = ValueKey('natural');
    await tester.pumpWidget(
      makeTestableWidgetWithScaffold(
        Builder(
          builder: (context) => UnconstrainedBox(
            child: Row(
              key: key,
              mainAxisSize: MainAxisSize.min,
              spacing: context.designTokens.spacing.step3,
              children: [
                for (final label in ['Call', 'Message', 'Email'])
                  DesignSystemButton(
                    label: label,
                    leadingIcon: LottiIcons.call,
                    size: DesignSystemButtonSize.medium,
                    onPressed: () {},
                  ),
              ],
            ),
          ),
        ),
      ),
    );
    final width = tester.getSize(find.byKey(key)).width;
    await tester.pumpWidget(const SizedBox());
    return width;
  }

  Finder action(ContactAction a) =>
      find.byKey(ValueKey('person-contact-${a.name}'));

  group('which actions appear', () {
    testWidgets('one labelled button per action the device can service, '
        'call, message, email in that order', (tester) async {
      await pump(tester, const [email, mobile]);

      expect(find.text('Call'), findsOneWidget);
      expect(find.text('Message'), findsOneWidget);
      expect(find.text('Email'), findsOneWidget);
      final xs = [
        for (final a in ContactAction.values) tester.getTopLeft(action(a)).dx,
      ];
      expect(xs, orderedEquals([...xs]..sort()));
      expect(
        {for (final a in ContactAction.values) tester.getSize(action(a)).width},
        hasLength(1),
        reason: 'equal shares of the row',
      );
    });

    testWidgets('with large text the buttons stack, each across the row', (
      tester,
    ) async {
      final width = await tightWidth(tester);
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await tester.pumpWidget(
        build(const [email, mobile], width: width + 10),
      );
      await tester.pumpAndSettle();

      final row = tester.getRect(
        find.byKey(const ValueKey('person-contact-row')),
      );
      final call = tester.getRect(action(ContactAction.call));
      expect(call.width, row.width);
      expect(
        tester.getTopLeft(action(ContactAction.message)).dy,
        greaterThan(call.bottom),
      );
    });

    testWidgets('no label is cut off on a narrow phone: the buttons share '
        'the row unevenly, and stack where that is too tight', (tester) async {
      final tight = await tightWidth(tester);
      // The row rounds each label up to a whole pixel.
      for (final (width, stacked) in [(tight + 3, false), (tight - 1, true)]) {
        await tester.pumpWidget(
          build(const [email, mobile], width: width),
        );
        await tester.pumpAndSettle();
        final row = tester.getRect(
          find.byKey(const ValueKey('person-contact-row')),
        );
        expect(row.width, width);
        for (final label in ['Call', 'Message', 'Email']) {
          expect(
            tester
                .renderObject<RenderParagraph>(find.text(label))
                .didExceedMaxLines,
            isFalse,
            reason: '$label at $width',
          );
        }
        final call = tester.getRect(action(ContactAction.call));
        final mail = tester.getRect(action(ContactAction.email));
        expect(mail.top > call.top, stacked);
        expect(mail.right, closeTo(row.right, 0.01));
      }
    });

    testWidgets('a landline offers no message composer', (tester) async {
      await pump(tester, const [landline]);

      expect(action(ContactAction.call), findsOneWidget);
      expect(action(ContactAction.message), findsNothing);
    });

    testWidgets('renders nothing when the device can service nothing — no '
        'dead buttons', (tester) async {
      launcher = FakeContactLauncher(launchable: const {});

      await pump(tester, const [mobile, email]);

      expect(find.byKey(const ValueKey('person-contact-row')), findsNothing);
    });

    testWidgets('renders nothing for a person without channels', (
      tester,
    ) async {
      await pump(tester, const []);

      expect(find.byKey(const ValueKey('person-contact-row')), findsNothing);
    });

    testWidgets('asks again when the channels change — a landline corrected '
        'to a mobile gains Message', (tester) async {
      await pump(tester, const [landline]);
      expect(action(ContactAction.message), findsNothing);

      await tester.pumpWidget(build(const [mobile]));
      await tester.pumpAndSettle();

      expect(action(ContactAction.message), findsOneWidget);
    });

    testWidgets(
      'a fresh copy of the same person — what every reload of the '
      'page hands the row — keeps its buttons and asks the platform nothing',
      (
        tester,
      ) async {
        final counting = _CountingLauncher();
        launcher = counting;
        // Lists as a database read makes them: equal, never identical.
        await pump(tester, List.of(const [mobile, email]));
        final probes = counting.probes;
        expect(probes, greaterThan(0));
        final call = tester.element(action(ContactAction.call));

        await tester.pumpWidget(build(List.of(const [mobile, email])));
        await tester.pump();

        // The first frame after the reload, not a settled one: compared by
        // identity, the row emptied itself here and asked again, and the
        // verbs under the name vanished and came back on every write.
        expect(action(ContactAction.call), findsOneWidget);
        expect(action(ContactAction.email), findsOneWidget);
        expect(
          identical(tester.element(action(ContactAction.call)), call),
          isTrue,
          reason: 'the same button, not one built again',
        );
        expect(counting.probes, probes, reason: 'nothing to ask again');
      },
    );

    testWidgets('an answer about the old channels that lands late is '
        'discarded: the row never offers a number the person no longer has', (
      tester,
    ) async {
      // The first probe — about the mobile — hangs until released.
      final slow = _GatedLauncher(gated: mobile.value);
      launcher = slow;
      await tester.pumpWidget(build(const [mobile]));
      await tester.pump();

      // The number is corrected to the work line while that probe waits.
      await tester.pumpWidget(build(const [work]));
      await tester.pumpAndSettle();
      expect(action(ContactAction.call), findsOneWidget);

      // Now the stale answer arrives; the row stays on the work line.
      slow.release();
      await tester.pumpAndSettle();
      await tester.tap(action(ContactAction.call));
      await tester.pumpAndSettle();

      expect(
        find.byKey(const ValueKey('person-contact-choice-+15550100456')),
        findsOneWidget,
      );
      expect(
        find.byKey(const ValueKey('person-contact-choice-+15550100123')),
        findsNothing,
      );
    });
  });

  group('calling', () {
    testWidgets('a call is never placed by one tap: the sheet names the '
        'person and the number, and choosing it calls', (tester) async {
      await pump(tester, const [mobile]);

      await tester.tap(action(ContactAction.call));
      await tester.pumpAndSettle();

      expect(launcher.launched, isEmpty);
      expect(find.text('Call Pip?'), findsOneWidget);
      expect(find.text('+15550100123'), findsOneWidget);

      await tester.tap(
        find.byKey(const ValueKey('person-contact-choice-+15550100123')),
      );
      await tester.pumpAndSettle();

      expect(launcher.launched, [(mobile, ContactAction.call)]);
      expect(store.pending!.relationshipId, 'pip');
    });

    testWidgets('with several numbers the sheet asks which', (tester) async {
      await pump(tester, const [mobile, work]);

      await tester.tap(action(ContactAction.call));
      await tester.pumpAndSettle();
      await tester.tap(
        find.byKey(const ValueKey('person-contact-choice-+15550100456')),
      );
      await tester.pumpAndSettle();

      expect(launcher.launched, [(work, ContactAction.call)]);
    });

    testWidgets('closing the sheet calls no one', (tester) async {
      await pump(tester, const [mobile]);

      await tester.tap(action(ContactAction.call));
      await tester.pumpAndSettle();
      await tester.tapAt(const Offset(5, 5));
      await tester.pumpAndSettle();

      expect(launcher.launched, isEmpty);
      expect(store.pending, isNull);
    });
  });

  testWidgets('a message to one of several numbers asks which, under the '
      "action's name, and an unlabelled number is named by its kind", (
    tester,
  ) async {
    const unlabelled = ContactChannel(
      type: ContactChannelType.mobile,
      value: '+15550100789',
    );
    await pump(tester, const [mobile, unlabelled]);

    await tester.tap(action(ContactAction.message));
    await tester.pumpAndSettle();

    expect(find.text('Message'), findsWidgets);
    expect(launcher.launched, isEmpty);
    final choice = find.byKey(
      const ValueKey('person-contact-choice-+15550100789'),
    );
    expect(
      find.descendant(of: choice, matching: find.text('Mobile')),
      findsOneWidget,
    );

    await tester.tap(choice);
    await tester.pumpAndSettle();
    expect(launcher.launched, [(unlabelled, ContactAction.message)]);
  });

  testWidgets('a message to the one number that takes it opens at once', (
    tester,
  ) async {
    await pump(tester, const [mobile, landline]);

    await tester.tap(action(ContactAction.message));
    await tester.pumpAndSettle();

    expect(launcher.launched, [(mobile, ContactAction.message)]);
    expect(find.text('Message'), findsOneWidget, reason: 'no sheet opened');
  });
}

/// A launcher that answers at once for every channel but [gated], whose
/// answers wait until [release].
class _GatedLauncher extends FakeContactLauncher {
  new({required this.gated});

  final String gated;
  final Completer<void> _gate = Completer<void>();

  void release() => _gate.complete();

  @override
  Future<bool> canLaunch(ContactChannel channel, ContactAction action) async {
    if (channel.value == gated) await _gate.future;
    return super.canLaunch(channel, action);
  }
}

/// Counts how often the platform is asked, so a test can say "not again".
class _CountingLauncher extends FakeContactLauncher {
  int probes = 0;

  @override
  Future<bool> canLaunch(ContactChannel channel, ContactAction action) {
    probes++;
    return super.canLaunch(channel, action);
  }
}
