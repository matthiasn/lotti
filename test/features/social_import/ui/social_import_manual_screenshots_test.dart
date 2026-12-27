/// Deterministic manual screenshots of the social media import: where it
/// begins, and what it says about an export before it stores anything — at
/// phone and desktop sizes, light and dark.
///
/// Opt in with `LOTTI_SCREENSHOT_DIR=<external-dir>`; generated PNGs are never
/// committed here.
library;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/social_post_data.dart';
import 'package:lotti/features/design_system/theme/design_system_theme.dart';
import 'package:lotti/features/social_import/model/social_export.dart';
import 'package:lotti/features/social_import/service/social_export_reader.dart';
import 'package:lotti/features/social_import/state/social_import_controller.dart';
import 'package:lotti/features/social_import/ui/pages/social_import_page.dart';
import 'package:lotti/features/user_activity/state/user_activity_service.dart';
import 'package:lotti/get_it.dart';
import 'package:lotti/providers/service_providers.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

import '../../../mocks/mocks.dart';
import '../../../widget_test_utils.dart';
import '../../categories/test_utils.dart';
import '../../daily_os_next/screenshot_harness.dart';
import '../social_import_fakes.dart';

/// Posts per year since the year the penguins joined.
const _postsPerYear = [42, 168, 287, 341, 312, 274, 251, 223, 238, 196, 87, 35];

final SocialExport _export = (
  posts: [
    SocialExportPost(
      key: 'joined',
      at: DateTime(2009, 3, 14),
      data: const SocialPostData(
        platform: SocialPlatform.facebook,
        kind: SocialPostKind.joined,
      ),
    ),
    for (final (year, count) in _postsPerYear.indexed)
      for (var i = 0; i < count; i++)
        SocialExportPost(
          key: '$year-$i',
          at: DateTime(2009 + year, 4 + i * 8 ~/ count, 3),
          data: SocialPostData(
            platform: SocialPlatform.facebook,
            place: i % 7 == 0 ? 'Nuuk' : null,
          ),
        ),
  ],
  undated: 0,
  missingPhotos: 0,
  missingVideos: 0,
);

void main() {
  if (!screenshotCaptureEnabled) {
    test(
      'social import manual screenshot harness (opt-in)',
      () {},
      skip: 'Set LOTTI_SCREENSHOT_DIR to capture manual screenshots.',
    );
    return;
  }

  setUpAll(loadScreenshotFonts);
  setUp(
    () => setUpTestGetIt(
      additionalSetup: () => getIt.registerSingleton<UserActivityService>(
        UserActivityService(),
      ),
    ),
  );
  tearDown(tearDownTestGetIt);

  for (final device in [proDevice, desktopDevice]) {
    for (final brightness in Brightness.values) {
      final viewport = device.isPhone ? 'mobile' : 'desktop';

      testWidgets('$viewport social import — ${brightness.name}', (
        tester,
      ) async {
        applyScreenshotDevice(tester, device);
        final categories = MockEntitiesCacheService();
        when(() => categories.sortedCategories).thenReturn([
          CategoryTestUtils.createTestCategory(
            id: 'family',
            name: manualScreenshotText(
              en: 'Family',
              de: 'Familie',
              fr: 'Famille',
              it: 'Famiglia',
              es: 'Familia',
              cs: 'Rodina',
              nl: 'Familie',
              ro: 'Familie',
              pt: 'Família',
              da: 'Familie',
              sv: 'Familj',
            ),
            color: '#a694e5',
          ),
          CategoryTestUtils.createTestCategory(
            id: 'travel',
            name: manualScreenshotText(
              en: 'Travel',
              de: 'Reisen',
              fr: 'Voyages',
              it: 'Viaggi',
              es: 'Viajes',
              cs: 'Cestování',
              nl: 'Reizen',
              ro: 'Călătorii',
              pt: 'Viagens',
              da: 'Rejser',
              sv: 'Resor',
            ),
            color: '#4ab6e8',
          ),
        ]);
        await tester.pumpWidget(
          RepaintBoundary(
            key: screenshotBoundaryKey,
            child: makeTestableWidgetNoScroll(
              const SocialImportPage(),
              theme: brightness == Brightness.dark
                  ? DesignSystemTheme.dark()
                  : DesignSystemTheme.light(),
              locale: manualScreenshotLocale,
              overrides: [
                entitiesCacheServiceProvider.overrideWithValue(categories),
                ...socialImportOverrides(
                  picker: FakeZipPicker()..next = [zip('facebook-pip.zip')],
                  service: FakeSocialImportService()
                    ..planned = (
                      newPosts: 2455,
                      newPhotos: 1946,
                      newVideos: 87,
                      known: 0,
                      deleted: 0,
                    ),
                  export: _export,
                ),
              ],
            ),
          ),
        );
        await settleFrames(tester);
        Future<void> capture(String surface) => captureScreenshot(
          tester,
          'social_import_${surface}_${viewport}_${brightness.name}',
          subdir: 'manual',
        );

        await capture('start');

        final controller = ProviderScope.containerOf(
          tester.element(find.byType(SocialImportPage)),
        ).read(socialImportControllerProvider.notifier);
        await controller.chooseFiles();
        controller.selectCategory('family');
        await settleFrames(tester);
        expect(find.text('facebook-pip.zip'), findsOneWidget);
        await capture('preview');
      });
    }
  }
}
