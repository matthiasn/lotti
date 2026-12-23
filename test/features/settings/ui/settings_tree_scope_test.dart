import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/features/profiles/model/profile.dart';
import 'package:lotti/features/profiles/model/profile_context.dart';
import 'package:lotti/features/profiles/state/profile_providers.dart';
import 'package:lotti/features/settings/domain/settings_node.dart';
import 'package:lotti/features/settings/domain/settings_tree_index.dart';
import 'package:lotti/features/settings/ui/settings_tree_builder.dart';
import 'package:lotti/features/settings/ui/settings_tree_scope.dart';
import 'package:lotti/providers/service_providers.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

import '../../../mocks/mocks.dart';
import '../../../widget_test_utils.dart';

void main() {
  group('SettingsTreeScope — InheritedWidget access', () {
    testWidgets(
      'maybeOf returns the scope when descendants are mounted under it',
      (tester) async {
        late SettingsTreeScope? captured;
        const tree = <SettingsNode>[
          SettingsNode(
            id: 'flags',
            icon: LottiIcons.flag,
            title: 'Flags',
            desc: '',
          ),
        ];
        final index = SettingsTreeIndex.build(tree);

        await tester.pumpWidget(
          makeTestableWidgetNoScroll(
            SettingsTreeScope(
              tree: tree,
              index: index,
              child: Builder(
                builder: (context) {
                  captured = SettingsTreeScope.maybeOf(context);
                  return const SizedBox.shrink();
                },
              ),
            ),
          ),
        );

        expect(captured, isNotNull);
        expect(captured!.tree, same(tree));
        expect(captured!.index, same(index));
      },
    );

    testWidgets(
      'maybeOf returns null when no scope is in the ancestry',
      (tester) async {
        late SettingsTreeScope? captured;
        await tester.pumpWidget(
          makeTestableWidgetNoScroll(
            Builder(
              builder: (context) {
                captured = SettingsTreeScope.maybeOf(context);
                return const SizedBox.shrink();
              },
            ),
          ),
        );

        expect(captured, isNull);
      },
    );

    testWidgets('of returns the scope when one exists', (tester) async {
      late SettingsTreeScope captured;
      const tree = <SettingsNode>[];
      final index = SettingsTreeIndex.build(tree);

      await tester.pumpWidget(
        makeTestableWidgetNoScroll(
          SettingsTreeScope(
            tree: tree,
            index: index,
            child: Builder(
              builder: (context) {
                captured = SettingsTreeScope.maybeOf(context)!;
                return const SizedBox.shrink();
              },
            ),
          ),
        ),
      );

      expect(captured.tree, same(tree));
      expect(captured.index, same(index));
    });
  });

  group('SettingsTreeScope — updateShouldNotify', () {
    test(
      'returns false when both tree and index are identical references',
      () {
        const tree = <SettingsNode>[];
        final index = SettingsTreeIndex.build(tree);
        final a = SettingsTreeScope(
          tree: tree,
          index: index,
          child: const SizedBox.shrink(),
        );
        final b = SettingsTreeScope(
          tree: tree,
          index: index,
          child: const SizedBox.shrink(),
        );
        expect(a.updateShouldNotify(b), isFalse);
      },
    );

    test('returns true when the tree reference changes', () {
      const treeA = <SettingsNode>[];
      const treeB = <SettingsNode>[
        SettingsNode(
          id: 'flags',
          icon: LottiIcons.flag,
          title: 'Flags',
          desc: '',
        ),
      ];
      final indexA = SettingsTreeIndex.build(treeA);
      final indexB = SettingsTreeIndex.build(treeB);
      final a = SettingsTreeScope(
        tree: treeA,
        index: indexA,
        child: const SizedBox.shrink(),
      );
      final b = SettingsTreeScope(
        tree: treeB,
        index: indexB,
        child: const SizedBox.shrink(),
      );
      expect(a.updateShouldNotify(b), isTrue);
    });

    test('returns true when only the index reference changes', () {
      const tree = <SettingsNode>[];
      final indexA = SettingsTreeIndex.build(tree);
      final indexB = SettingsTreeIndex.build(tree);
      // indexA and indexB are distinct references, so the host should
      // notify even though the tree list is the same instance.
      final a = SettingsTreeScope(
        tree: tree,
        index: indexA,
        child: const SizedBox.shrink(),
      );
      final b = SettingsTreeScope(
        tree: tree,
        index: indexB,
        child: const SizedBox.shrink(),
      );
      expect(a.updateShouldNotify(b), isTrue);
    });
  });

  group('SettingsTreeScopeHost — flag-driven tree assembly', () {
    testWidgets(
      'publishes a tree built from the watched gating flags',
      (tester) async {
        // Stub config flag stream so the host emits with Agents on,
        // Habits/Dashboards/Matrix/WhatsNew off — the tree should
        // contain the agents branch and exclude the others.
        final mockJournalDb = MockJournalDb();
        registerFallbackValue('');

        late SettingsTreeScope scope;
        await tester.pumpWidget(
          makeTestableWidgetNoScroll(
            SettingsTreeScopeHost(
              child: Builder(
                builder: (context) {
                  scope = SettingsTreeScope.maybeOf(context)!;
                  return const SizedBox.shrink();
                },
              ),
            ),
            overrides: [
              journalDbProvider.overrideWithValue(mockJournalDb),
            ],
          ),
        );
        // The host watches `configFlagProvider` (a Stream provider).
        // The mock's `watchConfigFlag` emits `false` for every flag on
        // the first event-loop turn after subscription; one `pump()`
        // delivers that emission and a second applies the resulting
        // provider rebuild. Bounded pumps replace `pumpAndSettle` so
        // there is no 10 s settle-loop. (The tree assertions hold even
        // before emission because the host falls back to `false` via
        // `.value ?? false`, but draining keeps the stream from leaking
        // into the post-test pending-work check.)
        await tester.pump();
        await tester.pump();

        // Agents flag is on, so the agents branch should be present.
        expect(scope.index.findById('agents'), isNotNull);
        // Habits flag is off, so the habits leaf should not be in
        // the gated tree (now namespaced under `definitions/`).
        expect(scope.index.findById('definitions/habits'), isNull);
        // Always-on entries stay regardless of flag state.
        // `flags` reparented under `advanced` in the settings tree, and
        // categories now hangs off the `definitions` branch.
        expect(scope.index.findById('advanced/flags'), isNotNull);
        expect(scope.index.findById('definitions'), isNotNull);
        expect(scope.index.findById('definitions/categories'), isNotNull);
      },
    );

    testWidgets(
      'publishes the same tree as the phone, so a flag-gated row cannot be '
      'missing on desktop',
      (tester) async {
        // Regression: the host listed its flags by hand and left out the
        // newest ones, so a row gated on them showed on phones only.
        final mockJournalDb = MockJournalDb();
        when(
          () => mockJournalDb.watchConfigFlag(any()),
        ).thenAnswer((_) => Stream.value(true));

        late SettingsTreeScope scope;
        late List<SettingsNode> shared;
        await tester.pumpWidget(
          makeTestableWidgetNoScroll(
            SettingsTreeScopeHost(
              child: Consumer(
                builder: (context, ref, _) {
                  scope = SettingsTreeScope.maybeOf(context)!;
                  shared = watchSettingsTree(context, ref);
                  return const SizedBox.shrink();
                },
              ),
            ),
            overrides: [
              journalDbProvider.overrideWithValue(mockJournalDb),
            ],
          ),
        );
        await tester.pump();
        await tester.pump();

        List<String> ids(List<SettingsNode> nodes) => [
          for (final node in nodes) ...[
            node.id,
            ...ids(node.children ?? const []),
          ],
        ];
        expect(ids(scope.tree), ids(shared));
        expect(
          scope.index.findById('year-in-space')?.action,
          SettingsNodeAction.openYearInSpace,
        );
        expect(scope.index.findById('preferences/companion'), isNotNull);
      },
    );

    testWidgets(
      'guest world publishes the sync-unavailable tile instead of the '
      'sync branch',
      (tester) async {
        final mockJournalDb = MockJournalDb();
        registerFallbackValue('');

        late SettingsTreeScope scope;
        await tester.pumpWidget(
          makeTestableWidgetNoScroll(
            SettingsTreeScopeHost(
              child: Builder(
                builder: (context) {
                  scope = SettingsTreeScope.maybeOf(context)!;
                  return const SizedBox.shrink();
                },
              ),
            ),
            overrides: [
              journalDbProvider.overrideWithValue(mockJournalDb),
              profileContextProvider.overrideWithValue(_guestContext()),
            ],
          ),
        );
        await tester.pump();
        await tester.pump();

        expect(scope.index.findById('sync'), isNull);
        expect(scope.index.findById('sync/outbox'), isNull);
        final tile = scope.index.findById('sync-unavailable');
        expect(tile, isNotNull);
        expect(tile!.action, isNull);
        expect(tile.action, isNull);
      },
    );
  });
}

ProfileContext _guestContext() => ProfileContext.forProfile(
  profile: Profile(
    id: 'demo-guest',
    type: ProfileType.guest,
    name: 'Demo',
    dirName: 'guest_profiles/demo-guest',
    createdAt: DateTime(2026),
  ),
  root: Directory.systemTemp,
);
