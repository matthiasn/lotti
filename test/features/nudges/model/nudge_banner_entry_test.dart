import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/features/nudges/model/nudge_banner_entry.dart';

void main() {
  test('goal nudges keep exactly their pre-generalization surfaces — '
      'tasks, dailyOs, habits — and stay off the People pages', () {
    expect(
      nudgeKindShowsOn(NudgeBannerKind.goal, NudgeBannerSurface.tasks),
      isTrue,
    );
    expect(
      nudgeKindShowsOn(NudgeBannerKind.goal, NudgeBannerSurface.dailyOs),
      isTrue,
    );
    expect(
      nudgeKindShowsOn(NudgeBannerKind.goal, NudgeBannerSurface.habits),
      isTrue,
    );
    expect(
      nudgeKindShowsOn(NudgeBannerKind.goal, NudgeBannerSurface.people),
      isFalse,
      reason:
          'a goal ad on the People tab would be a behavior change '
          'for goals AND noise for relationships (ADR 0059 Decision 6)',
    );
  });

  test('new-model and month banners speak on exactly the surfaces goal '
      'banners do', () {
    for (final surface in NudgeBannerSurface.values) {
      for (final kind in [NudgeBannerKind.aiModels, NudgeBannerKind.month]) {
        expect(
          nudgeKindShowsOn(kind, surface),
          nudgeKindShowsOn(NudgeBannerKind.goal, surface),
          reason: '$kind on $surface',
        );
      }
    }
    expect(
      nudgeKindShowsOn(NudgeBannerKind.aiModels, NudgeBannerSurface.people),
      isFalse,
    );
  });

  test('relationship nudges speak on every dock surface including People', () {
    for (final surface in NudgeBannerSurface.values) {
      expect(
        nudgeKindShowsOn(NudgeBannerKind.relationship, surface),
        isTrue,
        reason: '$surface',
      );
    }
  });
}
