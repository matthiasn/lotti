import 'dart:io';

import 'package:flutter_quill/flutter_quill.dart';
import 'package:flutter_quill/quill_delta.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/features/journal/ui/widgets/editor/embed_builders.dart';
import 'package:lotti/themes/legacy_material_bridge.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../../helpers/test_app.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('Quill embed builders', () {
    const config = QuillEditorConfig(
      embedBuilders: [
        DividerEmbedBuilder(),
        ImageEmbedBuilder(),
      ],
      unknownEmbedBuilder: UnknownEmbedBuilder(),
    );

    testWidgets('renders divider embeds with DividerEmbedBuilder', (
      tester,
    ) async {
      final controller = QuillController(
        document: Document.fromDelta(
          Delta()
            ..insert(const BlockEmbed('divider', 'hr'))
            ..insert('\n'),
        ),
        selection: const TextSelection.collapsed(offset: 0),
      );

      await tester.pumpWidget(
        MaterialApp(
          builder: LegacyMaterialBridge.builder,
          home: Scaffold(
            body: QuillEditor(
              controller: controller,
              scrollController: ScrollController(),
              focusNode: FocusNode(),
              config: config,
            ),
          ),
        ),
      );

      // Builder contract: registered under the 'divider' key, expanded.
      const builder = DividerEmbedBuilder();
      expect(builder.key, 'divider');
      expect(builder.expanded, isTrue);

      // Rendered output: a hairline divider with the dimmed theme color,
      // padded vertically.
      final divider = tester.widget<Divider>(find.byType(Divider));
      expect(divider.thickness, 1);
      expect(divider.height, 1);
      final theme = Theme.of(tester.element(find.byType(Divider)));
      expect(
        divider.color,
        theme.dividerColor.withValues(alpha: 0.6),
      );
      expect(
        find.ancestor(
          of: find.byType(Divider),
          matching: find.byType(Padding),
        ),
        findsWidgets,
      );
    });

    Future<void> pumpImageEmbed(WidgetTester tester, String source) {
      final controller = QuillController(
        document: Document.fromDelta(
          Delta()
            ..insert(BlockEmbed.image(source))
            ..insert('\n'),
        ),
        selection: const TextSelection.collapsed(offset: 0),
      );
      return tester.pumpWidget(
        makeTestableWidgetNoScroll(
          QuillEditor(
            controller: controller,
            scrollController: ScrollController(),
            focusNode: FocusNode(),
            config: config,
          ),
        ),
      );
    }

    testWidgets('an http(s) image source loads from the network', (
      tester,
    ) async {
      await pumpImageEmbed(tester, 'https://example.com/a.png');

      expect(const ImageEmbedBuilder().key, 'image');
      final image = tester.widget<Image>(find.byType(Image));
      expect(image.image, const NetworkImage('https://example.com/a.png'));
    });

    testWidgets('any other image source loads from a local file', (
      tester,
    ) async {
      await pumpImageEmbed(tester, '/photos/a.png');

      final image = tester.widget<Image>(find.byType(Image));
      expect(image.image, isA<FileImage>());
      expect((image.image as FileImage).file.path, '/photos/a.png');
    });

    testWidgets('a data: URI image loads from its own bytes', (tester) async {
      await pumpImageEmbed(tester, 'data:image/png;base64,AQID');

      final image = tester.widget<Image>(find.byType(Image));
      expect(image.image, isA<MemoryImage>());
      expect((image.image as MemoryImage).bytes, [1, 2, 3]);
    });

    testWidgets('a data: URI that does not decode shows the unsupported '
        'notice', (tester) async {
      await pumpImageEmbed(tester, 'data:image/png;base64,!!!');

      expect(find.byType(Image), findsNothing);
      expect(find.text('Unsupported content (image)'), findsOneWidget);
    });

    testWidgets('an image that fails to load shows the unsupported notice', (
      tester,
    ) async {
      await pumpImageEmbed(tester, '/does/not/exist.png');
      final image = tester.widget<Image>(find.byType(Image));
      final fallback = image.errorBuilder!(
        tester.element(find.byType(Image)),
        const FileSystemException('missing'),
        null,
      );
      await tester.pumpWidget(makeTestableWidgetNoScroll(fallback));

      expect(find.text('Unsupported content (image)'), findsOneWidget);
    });

    testWidgets('renders fallback widget for unknown embed types', (
      tester,
    ) async {
      final controller = QuillController(
        document: Document.fromDelta(
          Delta()
            ..insert(
              BlockEmbed.custom(
                const CustomBlockEmbed('unsupported', 'data'),
              ),
            )
            ..insert('\n'),
        ),
        selection: const TextSelection.collapsed(offset: 0),
      );

      await tester.pumpWidget(
        MaterialApp(
          builder: LegacyMaterialBridge.builder,
          home: Scaffold(
            body: QuillEditor(
              controller: controller,
              scrollController: ScrollController(),
              focusNode: FocusNode(),
              config: config,
            ),
          ),
        ),
      );

      // The QuillEditor renders the embed synchronously; a single bounded
      // pump is sufficient (no entrance animation to settle).
      await tester.pump();

      // Builder contract: registered as the unknown fallback, expanded.
      const builder = UnknownEmbedBuilder();
      expect(builder.key, 'unknown');
      expect(builder.expanded, isTrue);

      // Rendered output: warning glyph plus the labelled fallback text
      // carrying the unknown embed's type name.
      expect(find.byIcon(LottiIcons.warning), findsOneWidget);
      expect(find.text('Unsupported content (unsupported)'), findsOneWidget);
    });
  });
}
