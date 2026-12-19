import 'package:clock/clock.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/check_in_data.dart';
import 'package:lotti/classes/event_data.dart';
import 'package:lotti/classes/event_status.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/classes/relationship_data.dart';
import 'package:lotti/features/design_system/components/lists/grouped_card_row_surface.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/features/keyboard/domain/app_command.dart';
import 'package:lotti/features/keyboard/domain/app_command_handler.dart';
import 'package:lotti/features/keyboard/ui/app_command_scope.dart';
import 'package:lotti/features/keyboard/ui/list_detail_focus_traversal.dart';
import 'package:lotti/features/relationships/repository/relationship_repository.dart';
import 'package:lotti/features/relationships/ui/model/people_list_model.dart';
import 'package:lotti/features/relationships/ui/shared/persona_avatar.dart';
import 'package:lotti/features/relationships/ui/shared/relationship_timestamps.dart';
import 'package:lotti/features/relationships/ui/widgets/people_list_row.dart';
import 'package:lotti/themes/theme_text_styles.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/test_app.dart';
import '../../../../widget_test_utils.dart';

void main() {
  // A Thursday, mid-morning.
  final now = DateTime(2026, 8, 13, 10, 30);
  final trackingStart = DateTime(2026, 7, 1, 9);

  RelationshipListItem item({
    String id = 'rel-1',
    String title = 'Anna',
    bool important = true,
    int? cadenceDays = 7,
    DateTime? lastCheckInAt,
    CheckInInteractionType lastType = CheckInInteractionType.call,
    RelationshipStatus? status,
    String? avatarImageId,
    AvatarCrop? avatarCrop,
  }) => (
    relationship: RelationshipEntry(
      meta: Metadata(
        id: id,
        createdAt: trackingStart,
        updatedAt: trackingStart,
        dateFrom: trackingStart,
        dateTo: trackingStart,
      ),
      data: RelationshipData(
        title: title,
        important: important,
        checkInCadenceDays: cadenceDays,
        avatarImageId: avatarImageId,
        avatarCrop: avatarCrop,
        status:
            status ??
            RelationshipStatus.active(
              id: 'status-$id',
              createdAt: trackingStart,
              utcOffset: 0,
            ),
      ),
    ),
    lastMeeting: null,
    lastCheckIn: lastCheckInAt == null
        ? null
        : CheckInEntry(
            meta: Metadata(
              id: 'check-$id',
              createdAt: lastCheckInAt,
              updatedAt: lastCheckInAt,
              dateFrom: lastCheckInAt,
              dateTo: lastCheckInAt,
            ),
            data: CheckInData(relationshipId: id, interactionType: lastType),
          ),
  );

  Future<void> pump(
    WidgetTester tester,
    RelationshipListItem item, {
    bool selected = false,
    VoidCallback? onTap,
    VoidCallback? onLongPress,
  }) => withClock(Clock.fixed(now), () async {
    await tester.pumpWidget(
      makeTestableWidgetWithScaffold(
        PeopleListRow(
          item: item,
          selected: selected,
          onTap: onTap ?? () {},
          onLongPress: onLongPress,
        ),
      ),
    );
    await tester.pumpAndSettle();
  });

  testWidgets('the status line is the last contact — what, when, cadence — '
      'with the mono voice on the date alone', (tester) async {
    await pump(tester, item(lastCheckInAt: DateTime(2026, 8, 13, 9, 5)));

    expect(
      find.text('Call · Today 09:05 · Weekly', findRichText: true),
      findsOneWidget,
    );

    // Tabular figures line a date up down the column; the prose around it
    // (`Call`, `Weekly`) keeps the line's own style. No monospace face
    // anywhere: the date is Inter like the sentence it sits in.
    final spans = _spanStyles(tester);
    expect(spans['Today 09:05']?.fontFeatures, dateFigureFontFeatures);
    expect(spans['Today 09:05']?.fontFamily, isNot('Inconsolata'));
    expect(
      spans['Call · ']?.fontFeatures ?? const <FontFeature>[],
      isNot(contains(const FontFeature('cv02'))),
      reason: 'the prose around the date is left alone',
    );
    expect(spans[' · Weekly']?.fontFamily, isNot('Inconsolata'));
  });

  testWidgets('a status line with no date in it stays one plain string', (
    tester,
  ) async {
    // Not enrolled and never contacted: `Just added · Weekly`, no date to
    // set in mono, so the line must not become a one-span RichText.
    await pump(tester, item(important: false));

    final line = tester.widget<RelationshipLineWithDate>(
      find.byKey(const ValueKey('people-row-status')),
    );
    expect(line.text, 'Just added · Weekly');
    expect(line.date, isNull);
    expect(line.style.fontFamily, isNot('Inconsolata'));
  });

  group('without reminders or an interval, the line leaves the cadence out '
      '— the band above already says "No reminders"', () {
    testWidgets('never contacted: just "Just added"', (tester) async {
      await pump(tester, item(important: false, cadenceDays: null));

      final line = tester.widget<RelationshipLineWithDate>(
        find.byKey(const ValueKey('people-row-status')),
      );
      expect(line.text, 'Just added');
      expect(line.date, isNull);
      expect(find.textContaining('No cadence'), findsNothing);
    });

    testWidgets('contacted: what and when, the date still in mono', (
      tester,
    ) async {
      await pump(
        tester,
        item(
          important: false,
          cadenceDays: null,
          lastCheckInAt: DateTime(2026, 8, 13, 9, 5),
        ),
      );

      expect(
        find.text('Call · Today 09:05', findRichText: true),
        findsOneWidget,
      );
      expect(
        _spanStyles(tester)['Today 09:05']?.fontFeatures,
        dateFigureFontFeatures,
      );
      expect(find.textContaining('No cadence'), findsNothing);
    });
  });

  testWidgets('a person never contacted reads Just added, the cadence, and '
      'when the first check-in falls due', (tester) async {
    await pump(tester, item(cadenceDays: 30));

    // Tracking started 1 Jul; a monthly cadence falls due on 31 Jul.
    expect(
      find.text(
        'Just added · Monthly · first due Fri 31 Jul',
        findRichText: true,
      ),
      findsOneWidget,
    );
  });

  testWidgets('no marker beside the name — the band the row sits in says '
      'whether reminders are on — and the name is the whole line', (
    tester,
  ) async {
    await pump(tester, item());

    expect(find.byIcon(LottiIcons.aiSpark), findsNothing);
    expect(
      tester.widget<Text>(find.byKey(const ValueKey('people-row-name'))).data,
      'Anna',
    );
  });

  testWidgets('a long press speaks a check-in for the person, a tap opens '
      'their page', (tester) async {
    var taps = 0;
    var holds = 0;
    await pump(
      tester,
      item(),
      onTap: () => taps++,
      onLongPress: () => holds++,
    );

    await tester.longPress(find.byType(PeopleListRow));
    await tester.tap(find.byType(PeopleListRow));

    expect(holds, 1);
    expect(taps, 1);
  });

  group('the state tells the truth about the cadence', () {
    testWidgets('lapsed: days overdue behind the warning glyph, in the '
        'warning ink, on the caption line — never "Due Sun"', (tester) async {
      // Weekly, last contact 3 Aug 09:00 → due 10 Aug → 3 days overdue on the 13th.
      await pump(tester, item(lastCheckInAt: DateTime(2026, 8, 3, 9)));

      expect(find.text('3 days overdue'), findsOneWidget);
      expect(find.textContaining('Due '), findsNothing);
      final state = find.byKey(const ValueKey('people-row-overdue'));
      final tokens = tester.element(find.byType(PeopleListRow)).designTokens;
      final ink = tokens.colors.alert.warning.ink;
      expect(
        tester
            .widget<Icon>(
              find.descendant(of: state, matching: find.byType(Icon)),
            )
            .color,
        ink,
      );
      expect(
        tester
            .widget<Text>(
              find.descendant(of: state, matching: find.byType(Text)),
            )
            .style
            ?.color,
        ink,
      );
      // Off the name's line: the state sits below the name, not beside it,
      // so the name keeps the row's full width.
      expect(
        tester.getTopLeft(state).dy,
        greaterThan(
          tester
              .getBottomLeft(find.byKey(const ValueKey('people-row-name')))
              .dy,
        ),
      );
    });

    // ADR 0200: time together at an event is contact, read as in person.
    testWidgets('an event after the last check-in is the last contact: in '
        'person, its time, and the cadence counted from it', (tester) async {
      // Weekly; the call on 3 Aug alone would be 3 days overdue.
      final called = item(lastCheckInAt: DateTime(2026, 8, 3, 9));
      final dinner = DateTime(2026, 8, 12, 19);
      await pump(tester, (
        relationship: called.relationship,
        lastCheckIn: called.lastCheckIn,
        lastMeeting: JournalEvent(
          meta: Metadata(
            id: 'dinner',
            createdAt: dinner,
            updatedAt: dinner,
            dateFrom: dinner,
            dateTo: dinner,
          ),
          data: const EventData(
            title: 'Dinner',
            stars: 0,
            status: EventStatus.completed,
          ),
        ),
      ));

      expect(
        find.text('In person · Yesterday 19:00 · Weekly', findRichText: true),
        findsOneWidget,
      );
      expect(find.textContaining('overdue'), findsNothing);
      // Due 19 Aug, a week from the dinner.
      expect(find.text('Due Wed'), findsOneWidget);
    });

    testWidgets('due within the week: the weekday', (tester) async {
      // Weekly, last contact this morning → due Thu 20 Aug.
      await pump(tester, item(lastCheckInAt: DateTime(2026, 8, 13, 9)));
      expect(find.text('Due Thu'), findsOneWidget);
    });

    testWidgets('further out: nothing — the On track band already said it', (
      tester,
    ) async {
      await pump(
        tester,
        item(cadenceDays: 30, lastCheckInAt: DateTime(2026, 8, 1, 9)),
      );
      // The row sits under an `On track` heading; a pill repeating the word
      // spends the width the name needs to say nothing new.
      expect(find.text('On track'), findsNothing);
      expect(find.byKey(const ValueKey('people-row-state')), findsNothing);
    });

    testWidgets('due today says so, in the warning ink', (tester) async {
      // Weekly, last contact a week ago this morning → due today.
      await pump(tester, item(lastCheckInAt: DateTime(2026, 8, 6, 9)));
      expect(find.text('Due today'), findsOneWidget);
      expect(
        find.byKey(const ValueKey('people-row-overdue')),
        findsOneWidget,
      );
    });

    testWidgets(
      'an enrolled person without a stored cadence follows the '
      "runtime's monthly default — the line names it, the pill counts by it",
      (tester) async {
        // Tracking since 1 Jul, contacted 3 Aug: monthly default → due 2 Sep.
        await pump(
          tester,
          item(cadenceDays: null, lastCheckInAt: DateTime(2026, 8, 3, 9)),
        );
        expect(
          find.text('Call · Mon 3 Aug 09:00 · Monthly', findRichText: true),
          findsOneWidget,
        );
        expect(find.byKey(const ValueKey('people-row-state')), findsNothing);
      },
    );

    testWidgets('not important: not enrolled, whatever the cadence says', (
      tester,
    ) async {
      await pump(
        tester,
        item(important: false, lastCheckInAt: DateTime(2026, 8, 3, 9)),
      );
      // Under the `Not enrolled` heading the pill would be the same two
      // words again, so the row drops it.
      expect(find.text('No reminders'), findsNothing);
      expect(find.byKey(const ValueKey('people-row-state')), findsNothing);
      expect(find.textContaining('days overdue'), findsNothing);
      // The stored setting is still what the line names.
      expect(
        find.text('Call · Mon 3 Aug 09:00 · Weekly', findRichText: true),
        findsOneWidget,
      );
    });

    testWidgets('a person who is not enrolled is never given a first-due '
        'day — the runtime schedules none for them', (tester) async {
      await pump(tester, item(important: false, cadenceDays: 30));
      expect(find.text('Just added · Monthly'), findsOneWidget);
      expect(find.textContaining('first due'), findsNothing);
    });

    testWidgets('dormant and archived name their status', (tester) async {
      await pump(
        tester,
        item(
          status: RelationshipStatus.dormant(
            id: 'd',
            createdAt: trackingStart,
            utcOffset: 0,
          ),
        ),
      );
      expect(find.text('Dormant'), findsOneWidget);

      await pump(
        tester,
        item(
          status: RelationshipStatus.archived(
            id: 'a',
            createdAt: trackingStart,
            utcOffset: 0,
          ),
        ),
      );
      expect(find.text('Archived'), findsOneWidget);
    });
  });

  testWidgets('the selected row wears the selected wash; an unselected one '
      'paints nothing of its own over the card', (tester) async {
    await pump(tester, item(), selected: true);
    final tokens = tester.element(find.byType(PeopleListRow)).designTokens;
    Finder wash(Color color) => find.descendant(
      of: find.byType(GroupedCardRowSurface),
      matching: find.byWidgetPredicate(
        (widget) =>
            widget is DecoratedBox &&
            (widget.decoration as BoxDecoration).color == color,
      ),
    );
    expect(wash(tokens.colors.surface.selected), findsOneWidget);

    await pump(tester, item());
    expect(wash(tokens.colors.surface.selected), findsNothing);
  });

  testWidgets('the name leads in the row-title tier, Subtitle 1', (
    tester,
  ) async {
    await pump(tester, item());
    final tokens = tester.element(find.byType(PeopleListRow)).designTokens;
    final style = tester
        .widget<Text>(find.byKey(const ValueKey('people-row-name')))
        .style!;
    expect(
      style.fontSize,
      tokens.typography.styles.subtitle.subtitle1.fontSize,
    );
    expect(
      style.fontWeight,
      tokens.typography.styles.subtitle.subtitle1.fontWeight,
    );
  });

  testWidgets('assistive tech meets the row as one button: the name, the '
      'state and the status line in one sentence, selected, tap and hold', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await pump(
      tester,
      item(lastCheckInAt: DateTime(2026, 8, 3, 9)),
      selected: true,
      onLongPress: () {},
    );

    expect(
      tester.getSemantics(find.byType(GroupedCardRowSurface)),
      matchesSemantics(
        label: 'Anna, 3 days overdue, Call · Mon 3 Aug 09:00 · Weekly',
        isButton: true,
        isSelected: true,
        hasSelectedState: true,
        hasTapAction: true,
        hasLongPressAction: true,
        isFocusable: true,
        hasFocusAction: true,
      ),
    );
    handle.dispose();
  });

  testWidgets('at large text the status line takes a second line instead '
      'of ending in an ellipsis', (tester) async {
    int statusMaxLines() => tester
        .widget<RelationshipLineWithDate>(
          find.byKey(const ValueKey('people-row-status')),
        )
        .maxLines!;
    await pump(tester, item(lastCheckInAt: DateTime(2026, 8, 3, 9)));
    expect(statusMaxLines(), 1);

    tester.platformDispatcher.textScaleFactorTestValue = 1.6;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await pump(tester, item(lastCheckInAt: DateTime(2026, 8, 3, 9)));
    expect(statusMaxLines(), 2);
  });

  testWidgets('in the desktop split the expand command opens the person and '
      'moves focus into their page, as on a task or project row', (
    tester,
  ) async {
    var taps = 0;
    await withClock(Clock.fixed(now), () async {
      await tester.pumpWidget(
        makeTestableWidgetNoScroll(
          ListDetailFocusTraversal(
            debugLabel: 'people-test-split',
            listPane: SizedBox(
              width: 320,
              child: PeopleListRow(item: item(), onTap: () => taps++),
            ),
            divider: const SizedBox(width: 3),
            detailPane: TextButton(
              onPressed: () {},
              child: const Text('Detail action'),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
    });

    final scope = tester.widget<AppCommandScope>(find.byType(AppCommandScope));
    await scope.handlers[AppCommandId.expand]!.invoke(
      AppCommandInvocation(
        context: tester.element(find.text('Anna')),
        snapshot: _Snapshot(),
      ),
    );
    await tester.pumpAndSettle();

    expect(taps, 1);
    // Focus left the list for the detail pane's first control.
    final focused = FocusManager.instance.primaryFocus?.context;
    expect(focused, isNotNull);
    expect(
      focused!.findAncestorWidgetOfExactType<TextButton>(),
      isNotNull,
      reason: 'focus moved into the detail pane',
    );
  });

  testWidgets('outside a split the row carries no expand command', (
    tester,
  ) async {
    await pump(tester, item());
    expect(find.byType(AppCommandScope), findsNothing);
  });

  testWidgets('a long state at large text in a narrow pane wraps beside its '
      'glyph instead of running past the row', (tester) async {
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await withClock(Clock.fixed(now), () async {
      await tester.pumpWidget(
        makeTestableWidgetWithScaffold(
          SizedBox(
            width: 150,
            child: PeopleListRow(
              item: item(lastCheckInAt: DateTime(2026, 8, 3, 9)),
              onTap: () {},
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
    });

    expect(tester.takeException(), isNull);
    final state = tester.getRect(
      find.byKey(const ValueKey('people-row-overdue')),
    );
    expect(
      state.right,
      lessThanOrEqualTo(tester.getRect(find.byType(PeopleListRow)).right),
    );
  });

  testWidgets('tapping anywhere on the row fires onTap', (tester) async {
    var taps = 0;
    await pump(tester, item(), onTap: () => taps++);
    await tester.tap(find.textContaining('Anna', findRichText: true));
    expect(taps, 1);
  });

  test(
    'peopleCadencePillOf and the row agree on the kinds the row renders',
    () {
      // Every kind the model can produce has a rendering branch; this pins the
      // enum so a new kind cannot be added without the row learning its label.
      expect(PeopleCadencePillKind.values, hasLength(6));
    },
  );

  testWidgets("hands the person's photo and its framing to the avatar, and "
      'the avatar stays the same size with or without one', (tester) async {
    const crop = AvatarCrop(x: 0.2, y: 0.3, scale: 2);
    await pump(tester, item(avatarImageId: 'image-1', avatarCrop: crop));

    final avatar = tester.widget<PersonaAvatar>(find.byType(PersonaAvatar));
    expect(avatar.imageId, 'image-1');
    expect(avatar.crop, crop);
    expect(avatar.id, 'rel-1', reason: 'the accent still comes from the id');
    expect(
      avatar.size,
      40,
      reason: 'the row does not grow because the person has a face',
    );
  });
}

/// The styles of the status line's spans, as {text: style}.
///
/// The line is a `Text.rich` so the date can wear the timestamp style while
/// the prose around it does not; this reads that tree back rather than
/// trusting one style on the whole widget.
Map<String, TextStyle?> _spanStyles(WidgetTester tester) {
  final fonts = <String, TextStyle?>{};
  tester
      .widget<Text>(
        find.descendant(
          of: find.byKey(const ValueKey('people-row-status')),
          matching: find.byType(Text),
        ),
      )
      .textSpan!
      .visitChildren((span) {
        if (span is TextSpan && span.text != null) {
          fonts[span.text!] = span.style;
        }
        return true;
      });
  return fonts;
}

class _Snapshot extends Mock implements AppCommandContextSnapshot;
