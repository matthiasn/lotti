import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/features/ai/speech/tiny_asr_model.dart';

void main() {
  test('English keeps the id and the files existing installs have', () {
    expect(tinyAsrEnglish.id, 'tinyasr');
    expect(tinyAsrEnglish.code, 'en');
    expect(tinyAsrEnglish.files.map((file) => file.name), [
      'en-es-it-pt.tzf.gz',
      'silero_vad.onnx.gz',
      'tinypar.tpar.gz',
    ]);
  });

  test('every language is one model with whole, pinned files', () {
    expect(tinyAsrModels, hasLength(78));
    expect(tinyAsrModels.map((model) => model.id).toSet(), hasLength(78));
    expect(tinyAsrModels.map((model) => model.name).toSet(), hasLength(78));
    for (final model in tinyAsrModels) {
      expect(model.id, matches(r'^tinyasr(-[a-z]+)*$'));
      expect(model.publisher, 'Telegram');
      expect(model.files, hasLength(3));
      for (final file in model.files) {
        expect(file.sha256, matches(r'^[0-9a-f]{64}$'), reason: file.name);
        expect(file.bytes, inInclusiveRange(700000, 42000000));
      }
    }
  });

  test(
    'only the packs that hear a sentence end are read with their pauses',
    () {
      expect(
        [
          for (final model in tinyAsrModels)
            if (model.pack.hearsSentenceEnds) model.tag,
        ],
        ['en', 'es', 'it', 'pt', 'ru', 'uk'],
      );
    },
  );

  for (final (locale, id) in [
    (const Locale('en', 'GB'), 'tinyasr'),
    (const Locale('de', 'AT'), 'tinyasr-de'),
    (const Locale('nb', 'NO'), 'tinyasr-nb'),
    (const Locale('no'), 'tinyasr-nb'),
    (const Locale('nn'), 'tinyasr-nn'),
    (const Locale('ku'), 'tinyasr-kmr'),
    (const Locale('sr', 'RS'), 'tinyasr-sr-cyrl'),
    (
      const Locale.fromSubtags(languageCode: 'sr', scriptCode: 'Latn'),
      'tinyasr-sr-latn',
    ),
    (const Locale('uz'), 'tinyasr-uz-latn'),
    (
      const Locale.fromSubtags(languageCode: 'uz', scriptCode: 'Cyrl'),
      'tinyasr-uz-cyrl',
    ),
    (const Locale('zh', 'CN'), 'tinyasr-zh-hans'),
    (const Locale('zh', 'TW'), 'tinyasr-zh-hant'),
    (
      const Locale.fromSubtags(
        languageCode: 'zh',
        scriptCode: 'Hans',
        countryCode: 'HK',
      ),
      'tinyasr-zh-hans',
    ),
    (
      const Locale.fromSubtags(languageCode: 'zh', scriptCode: 'Hant'),
      'tinyasr-zh-hant',
    ),
    // No pack has Catalan.
    (const Locale('ca'), 'tinyasr'),
  ]) {
    test('a device in ${locale.toLanguageTag()} starts with $id', () {
      expect(tinyAsrModelFor(locale).id, id);
    });
  }
}
