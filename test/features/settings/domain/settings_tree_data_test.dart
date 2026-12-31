import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/features/settings/domain/settings_node.dart';
import 'package:lotti/features/settings/domain/settings_tree_data.dart';

/// Deterministic labels keyed off the node id — keeps the tests
/// focused on tree *shape* (which ids appear, in what order, with
/// what parent/child relationship) rather than string equality.
SettingsTreeLabel _labels(String id) => (title: 'title:$id', desc: 'desc:$id');

List<SettingsNode> _tree({
  bool enableHabits = true,
  bool enableDashboards = true,
  bool enableMatrix = true,
  bool enableWhatsNew = true,
  bool enableSpeechTts = false,
  bool enableCompanion = false,
  bool enableYearInSpace = false,
  bool enableHealthImport = false,
  bool enableAccount = false,
  bool syncFeatureAvailable = true,
}) => buildSettingsTree(
  labels: _labels,
  enableHabits: enableHabits,
  enableDashboards: enableDashboards,
  enableMatrix: enableMatrix,
  enableWhatsNew: enableWhatsNew,
  enableSpeechTts: enableSpeechTts,
  enableCompanion: enableCompanion,
  enableYearInSpace: enableYearInSpace,
  enableHealthImport: enableHealthImport,
  enableAccount: enableAccount,
  syncFeatureAvailable: syncFeatureAvailable,
);

SettingsNode? _find(List<SettingsNode> nodes, String id) {
  for (final node in nodes) {
    if (node.id == id) return node;
    final children = node.children;
    if (children != null) {
      final found = _find(children, id);
      if (found != null) return found;
    }
  }
  return null;
}

Set<String> _ids(List<SettingsNode> nodes) {
  final out = <String>{};
  void walk(List<SettingsNode> list) {
    for (final n in list) {
      out.add(n.id);
      final c = n.children;
      if (c != null) walk(c);
    }
  }

  walk(nodes);
  return out;
}

void main() {
  group('buildSettingsTree — enableSpeechTts', () {
    test('adds the speech leaf only when enabled', () {
      expect(_ids(_tree()), isNot(contains('preferences/speech')));

      final enabled = _tree(enableSpeechTts: true);
      expect(_ids(enabled), contains('preferences/speech'));
      expect(_find(enabled, 'preferences/speech')?.hasChildren, isFalse);
    });

    test('with the companion on, the speech leaf gives way to her page, '
        'which holds the voice too', () {
      final both = _tree(enableSpeechTts: true, enableCompanion: true);
      expect(_ids(both), isNot(contains('preferences/speech')));
      expect(_ids(both), contains('preferences/companion'));
    });

    test('the speech leaf hangs off the preferences branch, not the root', () {
      // Gating must not promote it back to a root entry: the whole point
      // of the branch is that the root stays five menus wide whether or
      // not the TTS flag is on.
      final tree = _tree(enableSpeechTts: true);
      expect(tree.map((n) => n.id), isNot(contains('preferences/speech')));
      final preferences = tree.firstWhere((n) => n.id == 'preferences');
      expect(
        preferences.children!.map((n) => n.id),
        contains('preferences/speech'),
      );
    });
  });

  group('buildSettingsTree — enableYearInSpace', () {
    test('adds a root row that opens it instead of a page', () {
      expect(_ids(_tree()), isNot(contains('year-in-space')));

      final tree = _tree(enableYearInSpace: true);
      // A place to visit, not a setting: near the top, after what's new.
      expect(tree.map((n) => n.id).take(3), [
        'whats-new',
        'year-in-space',
        'onboarding',
      ]);
      final space = tree.firstWhere((n) => n.id == 'year-in-space');
      expect(space.action, SettingsNodeAction.openYearInSpace);
      expect(space.hasChildren, isFalse);
      expect(space.title, 'title:year-in-space');

      // It leads the list when what's new is off.
      expect(
        _tree(enableYearInSpace: true, enableWhatsNew: false).first.id,
        'year-in-space',
      );
    });
  });

  group('buildSettingsTree — enableCompanion', () {
    test('adds her page under preferences, after theming, only when '
        'enabled', () {
      expect(_ids(_tree()), isNot(contains('preferences/companion')));

      final tree = _tree(enableCompanion: true);
      expect(tree.map((n) => n.id), isNot(contains('preferences/companion')));
      final preferences = tree.firstWhere((n) => n.id == 'preferences');
      final ids = preferences.children!.map((n) => n.id).toList();
      expect(ids.indexOf('preferences/companion'), 1);
      expect(_find(tree, 'preferences/companion')?.hasChildren, isFalse);
    });
  });

  group('buildSettingsTree — GitHub', () {
    test(
      'always lists the GitHub leaf under Advanced, after Config Flags: '
      'adding a token there is what makes pull requests trackable',
      () {
        final tree = _tree();
        final advanced = tree.firstWhere((n) => n.id == 'advanced');
        final ids = advanced.children!.map((n) => n.id).toList();
        expect(
          ids.indexOf('advanced/github'),
          ids.indexOf('advanced/flags') + 1,
        );
        expect(_find(tree, 'advanced/github')?.hasChildren, isFalse);
      },
    );
  });

  test('the demo world has a row of its own, whatever is switched off', () {
    // With one entry in the journal no empty state offers the demo any more:
    // this row is then the only way in.
    final node = _find(
      _tree(
        enableHabits: false,
        enableDashboards: false,
        enableMatrix: false,
        enableWhatsNew: false,
      ),
      'demo',
    );
    expect(node, isNotNull);
    expect(node!.hasChildren, isFalse);
  });

  group('buildSettingsTree — onboarding', () {
    // The onboarding replay entry is unconditional: it is the only way back
    // to the welcome once the auto-show budget is spent or the rollout
    // retired it for an already-configured install, so no flag may hide it.
    test('always exposes a top-level onboarding leaf', () {
      final node = _find(_tree(), 'onboarding');
      expect(node, isNotNull);
      expect(node!.hasChildren, isFalse);
      expect(node.action, isNull);
    });

    test('survives every other feature flag being off', () {
      expect(
        _ids(
          _tree(
            enableHabits: false,
            enableDashboards: false,
            enableMatrix: false,
            enableWhatsNew: false,
          ),
        ),
        contains('onboarding'),
      );
    });

    test('sits at the root, right after whats-new and before ai', () {
      expect(_tree().map((n) => n.id).toList(), [
        'whats-new',
        'onboarding',
        'demo',
        'sections',
        'ai',
        'agents',
        'daily-os',
        'sync',
        'social-import',
        'spotify-import',
        'definitions',
        'preferences',
        'advanced',
        'manual',
      ]);
    });
  });

  group('buildSettingsTree — labels', () {
    test('every node is populated via the passed label resolver', () {
      final tree = _tree();
      final seen = <String>{};
      void walk(List<SettingsNode> nodes) {
        for (final n in nodes) {
          seen.add(n.id);
          expect(n.title, 'title:${n.id}', reason: 'title for ${n.id}');
          expect(n.desc, 'desc:${n.id}', reason: 'desc for ${n.id}');
          final c = n.children;
          if (c != null) walk(c);
        }
      }

      walk(tree);
      expect(seen, isNotEmpty);
    });
  });

  group('buildSettingsTree — always-on nodes', () {
    test('root order is stable with every flag on', () {
      // Entity definitions (habits / categories / labels / dashboards
      // / measurables) collapse into the single `definitions` branch; the
      // personal-preference leaves (theming / keyboard shortcuts /
      // recording style / speech) collapse into `preferences`; config
      // flags reparent under `advanced`. Root reads as
      // Onboarding · AI · Agents · Daily OS · Sync · Import
      // social media · Definitions · Preferences · Advanced · Manual.
      final rootIds = _tree().map((n) => n.id).toList();
      expect(rootIds, [
        'whats-new',
        'onboarding',
        'demo',
        'sections',
        'ai',
        'agents',
        'daily-os',
        'sync',
        'social-import',
        'spotify-import',
        'definitions',
        'preferences',
        'advanced',
        'manual',
      ]);
    });

    test(
      'categories, labels, measurables, '
      'preferences/theming, advanced/flags always present',
      () {
        final ids = _ids(
          _tree(
            enableHabits: false,
            enableDashboards: false,
            enableMatrix: false,
            enableWhatsNew: false,
          ),
        );
        expect(
          ids,
          containsAll(<String>[
            'definitions',
            'definitions/categories',
            'definitions/labels',
            'definitions/measurables',
            'preferences',
            'preferences/notifications',
            'preferences/theming',
            'preferences/keyboard-shortcuts',
            'advanced/flags',
          ]),
        );
      },
    );

    test('AI and Advanced branches are unconditional', () {
      final ids = _ids(
        _tree(
          enableHabits: false,
          enableDashboards: false,
          enableMatrix: false,
          enableWhatsNew: false,
        ),
      );
      expect(
        ids,
        containsAll(<String>[
          'ai',
          'ai/profiles',
          'advanced',
          'advanced/logging',
          'advanced/maintenance',
          'advanced/about',
          'manual',
        ]),
      );
    });

    test(
      'sync branch and all its leaves disappear when enableMatrix is off',
      () {
        // Sync is now an all-or-nothing surface — flag on = full
        // sync tree (including conflicts); flag off = no Sync entry
        // at all, mirroring the mobile root list behaviour.
        expect(_ids(_tree()), contains('sync/conflicts'));
        expect(_ids(_tree(enableMatrix: false)), isNot(contains('sync')));
        expect(
          _ids(_tree(enableMatrix: false)),
          isNot(contains('sync/conflicts')),
        );
      },
    );

    test(
      'guest worlds swap the sync branch for an inert explainer tile — '
      'even with enableMatrix on',
      () {
        // Guest/demo worlds have no Matrix stack, so no sync id may
        // survive: any surviving leaf would route to a panel that
        // resolves the absent MatrixService.
        final tree = _tree(syncFeatureAvailable: false);
        final ids = _ids(tree);
        expect(ids, isNot(contains('sync')));
        expect(ids, isNot(contains('sync/provisioned')));
        expect(ids, isNot(contains('sync/outbox')));
        expect(ids, isNot(contains('sync/backfill')));
        expect(ids, isNot(contains('sync/conflicts')));
        expect(ids, isNot(contains('sync/matrix-maintenance')));

        // The replacement tile is a leaf with neither panel nor action —
        // the shape both tap handlers treat as inert.
        final tile = _find(tree, 'sync-unavailable');
        expect(tile, isNotNull);
        expect(tile!.hasChildren, isFalse);
        expect(tile.action, isNull);

        // It occupies the sync slot in the root order (below agents /
        // daily-os, above definitions).
        final rootIds = tree.map((n) => n.id).toList();
        expect(
          rootIds.indexOf('sync-unavailable'),
          rootIds.indexOf('daily-os') + 1,
        );
      },
    );

    test('real worlds never grow the sync-unavailable tile', () {
      expect(_ids(_tree()), isNot(contains('sync-unavailable')));
      expect(
        _ids(_tree(enableMatrix: false)),
        isNot(contains('sync-unavailable')),
      );
    });
  });

  group('buildSettingsTree — enableAccount', () {
    test('omits the account page when off (default)', () {
      expect(_ids(_tree()), isNot(contains('account')));
    });

    test('puts it right over the way back to the welcome when on', () {
      final tree = _tree(enableAccount: true);
      final ids = tree.map((n) => n.id).toList();
      expect(ids.indexOf('account'), ids.indexOf('onboarding') - 1);
      final account = _find(tree, 'account')!;
      expect(account.title, 'title:account');
      expect(account.hasChildren, isFalse);
      expect(account.action, isNull);
    });
  });

  group('buildSettingsTree — enableHealthImport', () {
    test('omits the health-import leaf when off (default)', () {
      expect(_ids(_tree()).contains('advanced/health-import'), isFalse);
    });

    test('adds the health-import leaf under advanced when on', () {
      final ids = _ids(_tree(enableHealthImport: true));
      expect(ids.contains('advanced/health-import'), isTrue);
      // Sits inside the advanced branch, not at the root.
      final advanced = _tree(
        enableHealthImport: true,
      ).firstWhere((n) => n.id == 'advanced');
      expect(
        advanced.children!.map((n) => n.id),
        contains('advanced/health-import'),
      );
    });
  });

  group('buildSettingsTree — enableWhatsNew', () {
    test('omits whats-new when off', () {
      expect(_ids(_tree(enableWhatsNew: false)), isNot(contains('whats-new')));
    });

    test('includes whats-new when on', () {
      final whatsNew = _tree().firstWhere((n) => n.id == 'whats-new');
      // An action, not a page: on both surfaces a tap opens the
      // release-notes modal over whatever is on screen.
      expect(whatsNew.action, SettingsNodeAction.openWhatsNew);
    });
  });

  group('buildSettingsTree — agents branch', () {
    test('children mirror the tab order in AgentSettingsBody', () {
      // Templates / Instances / Souls / Pending Wakes — same order as
      // the in-page TabBar, so the tree shape matches the right-pane
      // tab strip when the user lands on Agents.
      final agents = _tree().firstWhere((n) => n.id == 'agents');
      expect(agents.hasChildren, isTrue);
      expect(agents.children!.map((n) => n.id).toList(), [
        'agents/templates',
        'agents/instances',
        'agents/souls',
        'agents/pending-wakes',
      ]);
    });
  });

  group('buildSettingsTree — enableHabits', () {
    test('omits habits leaf when off; siblings under definitions remain', () {
      final ids = _ids(_tree(enableHabits: false));
      expect(ids, isNot(contains('definitions/habits')));
      expect(ids, contains('definitions'));
      expect(ids, contains('definitions/categories'));
    });

    test('renders the habits leaf under definitions', () {
      final habits = SettingsTreeIndexTestHelper.findInTree(
        _tree(),
        'definitions/habits',
      );
      expect(habits, isNotNull);
      expect(habits!.hasChildren, isFalse);
    });
  });

  group('buildSettingsTree — enableDashboards', () {
    test(
      'omits dashboards leaf when off; siblings under definitions remain',
      () {
        final ids = _ids(_tree(enableDashboards: false));
        expect(ids, isNot(contains('definitions/dashboards')));
        expect(ids, contains('definitions'));
        expect(ids, contains('definitions/measurables'));
      },
    );

    test(
      'renders the dashboards leaf under definitions',
      () {
        final dashboards = SettingsTreeIndexTestHelper.findInTree(
          _tree(),
          'definitions/dashboards',
        );
        expect(dashboards, isNotNull);
        expect(dashboards!.hasChildren, isFalse);
      },
    );
  });

  group('buildSettingsTree — definitions branch', () {
    test('definitions is a branch with a stable child order', () {
      final definitions = _tree().firstWhere((n) => n.id == 'definitions');
      expect(definitions.children!.map((n) => n.id).toList(), [
        'definitions/categories',
        'definitions/labels',
        'definitions/speech-dictionary',
        'definitions/habits',
        'definitions/dashboards',
        'definitions/measurables',
      ]);
    });

    test(
      'with habits and dashboards off, definitions keeps its other leaves',
      () {
        final tree = _tree(enableHabits: false, enableDashboards: false);
        final definitions = tree.firstWhere((n) => n.id == 'definitions');
        expect(definitions.children!.map((n) => n.id).toList(), [
          'definitions/categories',
          'definitions/labels',
          'definitions/speech-dictionary',
          'definitions/measurables',
        ]);
      },
    );
  });

  group('buildSettingsTree — preferences branch', () {
    test('is a branch with a stable child order', () {
      final preferences = _tree(
        enableSpeechTts: true,
      ).firstWhere((n) => n.id == 'preferences');
      expect(preferences.hasChildren, isTrue);
      expect(preferences.children!.map((n) => n.id).toList(), [
        'preferences/theming',
        'preferences/animations',
        'preferences/notifications',
        'preferences/speech',
        'preferences/keyboard-shortcuts',
      ]);
    });

    test('animations moved in from Advanced, and left no copy behind', () {
      // Completion celebrations are taste, not tooling. Leaving the old
      // id in place as well would put the same page in two menus.
      final tree = _tree();
      expect(_ids(tree), contains('preferences/animations'));
      expect(_ids(tree), isNot(contains('advanced/animations')));
      final advanced = tree.firstWhere((n) => n.id == 'advanced');
      expect(
        advanced.children!.map((n) => n.id),
        isNot(contains('advanced/animations')),
      );
    });

    test('animations is a leaf of the preferences branch', () {
      final node = _find(_tree(), 'preferences/animations');
      expect(node, isNotNull);
      expect(node!.hasChildren, isFalse);
    });

    test('sits immediately above advanced at the root', () {
      // "Above Advanced" is the whole point of the grouping — a later
      // insertion between the two would put an unrelated entry in the
      // gap this change closed.
      final rootIds = _tree().map((n) => n.id).toList();
      expect(
        rootIds.indexOf('preferences'),
        rootIds.indexOf('advanced') - 1,
      );
    });

    test('sits below definitions, so the two menus read as a pair', () {
      final rootIds = _tree().map((n) => n.id).toList();
      expect(
        rootIds.indexOf('preferences'),
        rootIds.indexOf('definitions') + 1,
      );
    });

    test('no preference leaf survives at the root level', () {
      // The old flat ids are gone entirely: a stale id left behind would
      // render a duplicate row (and `SettingsTreeIndex.build` asserts on
      // duplicates only for identical ids, not for near-misses).
      final rootIds = _tree(enableSpeechTts: true).map((n) => n.id).toSet();
      for (final legacyId in const [
        'theming',
        'keyboard-shortcuts',
        'recording-style',
        'speech',
      ]) {
        expect(rootIds, isNot(contains(legacyId)), reason: legacyId);
      }
    });

    test('keeps its five unconditional leaves with every flag off', () {
      final preferences = _tree(
        enableHabits: false,
        enableDashboards: false,
        enableMatrix: false,
        enableWhatsNew: false,
      ).firstWhere((n) => n.id == 'preferences');
      expect(preferences.children!.map((n) => n.id).toList(), [
        'preferences/theming',
        'preferences/animations',
        'preferences/notifications',
        'preferences/keyboard-shortcuts',
      ]);
    });

    test('survives in guest worlds, where the sync branch does not', () {
      // Preferences are local-only settings — nothing in the branch
      // touches the Matrix stack, so a demo world must keep it.
      final ids = _ids(_tree(syncFeatureAvailable: false));
      expect(ids, contains('preferences'));
      expect(ids, contains('preferences/theming'));
    });
  });

  group('buildSettingsTree — advanced/flags reparenting', () {
    test('advanced branch carries flags as its first child', () {
      final advanced = _tree().firstWhere((n) => n.id == 'advanced');
      expect(advanced.children!.map((n) => n.id).toList(), [
        'advanced/flags',
        'advanced/github',
        'advanced/manual-language',
        'advanced/logging',
        'advanced/system-health',
        'advanced/maintenance',
        'advanced/onboarding-metrics',
        'advanced/about',
      ]);
    });

    test('advanced/flags is a leaf', () {
      final flags = SettingsTreeIndexTestHelper.findInTree(
        _tree(),
        'advanced/flags',
      );
      expect(flags, isNotNull);
      expect(flags!.hasChildren, isFalse);
    });
  });

  group('buildSettingsTree — enableMatrix', () {
    test('drops the entire Sync branch when off', () {
      final ids = _ids(_tree(enableMatrix: false));
      // The whole Sync surface is hidden: branch + every leaf,
      // including conflicts. Sync is either on or off.
      expect(ids, isNot(contains('sync')));
      expect(ids, isNot(contains('sync/node-profile')));
      expect(ids, isNot(contains('sync/conflicts')));
      expect(ids, isNot(contains('sync/backfill')));
      expect(ids, isNot(contains('sync/stats')));
      expect(ids, isNot(contains('sync/outbox')));
      expect(ids, isNot(contains('sync/matrix-maintenance')));
    });

    test(
      'emits Sync with exactly provisioned/node-profile/backfill/stats/ '
      'outbox/conflicts/matrix-maintenance when on',
      () {
        final sync = _tree().firstWhere((n) => n.id == 'sync');
        expect(sync.hasChildren, isTrue);
        expect(sync.children!.map((n) => n.id).toList(), [
          'sync/provisioned',
          'sync/node-profile',
          'sync/backfill',
          'sync/stats',
          'sync/outbox',
          'sync/conflicts',
          'sync/matrix-maintenance',
        ]);
      },
    );
  });

  group('buildSettingsTree — child ordering', () {
    test('AI has Providers / Models / Profiles in tab order', () {
      // v4 split the AI branch into per-tab leaves so the sidebar
      // exposes the same surfaces as the in-page tab bar
      // (Providers → Models → Profiles → Writing skills), keeping the navigation grammar
      // consistent between desktop sidebar and mobile tabs.
      final ai = _tree().firstWhere((n) => n.id == 'ai');
      expect(ai.children!.map((n) => n.id).toList(), [
        'ai/providers',
        'ai/models',
        'ai/profiles',
        'ai/skills',
        'ai/usage',
      ]);
    });

    test(
      'Advanced has flags / GitHub / manual language / logging / maintenance / '
      'about in order',
      () {
        // Conflicts moved out of Advanced and into Sync, animations out
        // and into Preferences; flags moved in from the root list. The
        // order locks visual stability across the menu.
        final advanced = _tree().firstWhere((n) => n.id == 'advanced');
        expect(advanced.children!.map((n) => n.id).toList(), [
          'advanced/flags',
          'advanced/github',
          'advanced/manual-language',
          'advanced/logging',
          'advanced/system-health',
          'advanced/maintenance',
          'advanced/onboarding-metrics',
          'advanced/about',
        ]);
      },
    );

    test(
      'Sync has provisioned / node-profile / backfill / stats / outbox / '
      'conflicts / matrix-maintenance in order',
      () {
        final sync = _tree().firstWhere((n) => n.id == 'sync');
        expect(sync.children!.map((n) => n.id).toList(), [
          'sync/provisioned',
          'sync/node-profile',
          'sync/backfill',
          'sync/stats',
          'sync/outbox',
          'sync/conflicts',
          'sync/matrix-maintenance',
        ]);
      },
    );
  });

  group('buildSettingsTree — flag combinations', () {
    test('every flag off: minimal always-on tree', () {
      final ids = _tree(
        enableHabits: false,
        enableDashboards: false,
        enableMatrix: false,
        enableWhatsNew: false,
      ).map((n) => n.id).toList();

      expect(ids, [
        // Onboarding has no flag: it is always in the minimal tree.
        'onboarding',
        'demo',
        // Nor does Sections: the page that turns features on cannot
        // itself be gated behind one.
        'sections',
        'ai',
        'agents',
        'daily-os',
        // Sync branch is gated by enableMatrix — flag off drops the
        // entire Sync surface, matching the mobile root list.
        'social-import',
        'spotify-import',
        'definitions',
        'preferences',
        'advanced',
        'manual',
      ]);
    });

    test(
      'matrix flag toggles the Sync branch as a whole; other roots stay put',
      () {
        final on = _tree().map((n) => n.id).toList();
        final off = _tree(enableMatrix: false).map((n) => n.id).toList();

        // Sync appears only in the on-tree; every other root entry
        // shows up in both, in the same order.
        expect(on.contains('sync'), isTrue);
        expect(off.contains('sync'), isFalse);
        expect(off, on.where((id) => id != 'sync').toList());
      },
    );
  });

  group('buildSettingsTree — Manual action', () {
    test('is the separated final root action', () {
      final manual = _tree().last;

      expect(manual.id, 'manual');
      expect(manual.action, SettingsNodeAction.openManual);
      expect(manual.sectionBreakBefore, isTrue);
    });
  });
}

/// Local helper that walks the whole tree to find a node by id —
/// keeps the test file independent of `SettingsTreeIndex` so the
/// tree-data tests don't reach into another implementation.
class SettingsTreeIndexTestHelper {
  static SettingsNode? findInTree(List<SettingsNode> tree, String id) {
    for (final n in tree) {
      if (n.id == id) return n;
      final c = n.children;
      if (c != null) {
        final hit = findInTree(c, id);
        if (hit != null) return hit;
      }
    }
    return null;
  }
}
