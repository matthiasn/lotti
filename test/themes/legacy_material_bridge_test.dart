// `legacy` is Flutter's own material library, kept on purpose: dependencies
// such as flutter_quill still take its types, and the bridge maps to them.
// ignore_for_file: deprecated_member_use

// Deliberately the legacy library: see lib/themes/legacy_material_bridge.dart.
// ignore: migrate_design_widgets
import 'package:flutter/material.dart' as legacy;
import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/features/design_system/theme/design_system_theme.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/themes/legacy_material_bridge.dart';
import 'package:lotti/themes/theme_overrides.dart';
import 'package:material_ui/material_ui.dart';
import 'package:wolt_modal_sheet/wolt_modal_sheet.dart';

void main() {
  testWidgets('legacy consumers follow the active theme and locale', (
    tester,
  ) async {
    for (final theme in [
      withOverrides(DesignSystemTheme.light()),
      withOverrides(DesignSystemTheme.dark()),
    ]) {
      late BuildContext consumer;
      await tester.pumpWidget(
        MaterialApp(
          theme: theme,
          themeAnimationDuration: Duration.zero,
          locale: const Locale('de'),
          supportedLocales: const [Locale('de')],
          localizationsDelegates: GlobalMaterialLocalizations.delegates,
          builder: LegacyMaterialBridge.builder,
          home: Builder(
            builder: (context) {
              consumer = context;
              return const SizedBox.shrink();
            },
          ),
        ),
      );
      await tester.pump();
      final oldTheme = legacy.Theme.of(consumer);
      expect(oldTheme.brightness, theme.brightness);
      expect(oldTheme.colorScheme.primary, theme.colorScheme.primary);
      expect(
        oldTheme.colorScheme.surfaceContainer,
        theme.colorScheme.surfaceContainer,
      );
      expect(
        oldTheme.textTheme.bodyMedium?.fontFamily,
        theme.textTheme.bodyMedium?.fontFamily,
      );
      expect(
        oldTheme.textTheme.bodyMedium?.fontSize,
        theme.textTheme.bodyMedium?.fontSize,
      );
      expect(
        oldTheme.textTheme.bodyMedium?.color,
        theme.textTheme.bodyMedium?.color,
      );
      expect(
        Theme.of(
          consumer,
        ).extension<WoltModalSheetThemeData>()?.surfaceTintColor,
        Colors.transparent,
      );
      expect(
        Theme.of(consumer).extension<DsTokens>(),
        theme.extension<DsTokens>(),
      );
      expect(
        legacy.MaterialLocalizations.of(consumer).cancelButtonLabel,
        MaterialLocalizations.of(consumer).cancelButtonLabel,
      );
      expect(
        legacy.MaterialLocalizations.of(consumer).cancelButtonLabel,
        'Abbrechen',
      );
    }
  });

  test('the legacy elevated button style keeps density and tap target', () {
    final theme = ThemeData(
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          visualDensity: const VisualDensity(horizontal: -2, vertical: -3),
          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        ),
      ),
    );

    final style = legacyMaterialTheme(theme).elevatedButtonTheme.style!;

    expect(style.visualDensity?.horizontal, -2);
    expect(style.visualDensity?.vertical, -3);
    expect(style.tapTargetSize, legacy.MaterialTapTargetSize.shrinkWrap);
  });

  test('a theme without an elevated button style bridges to none', () {
    expect(legacyMaterialTheme(ThemeData()).elevatedButtonTheme.style, isNull);
  });
}
