import 'dart:ui' show Locale;

import 'package:lotti/features/ai/model_files/pinned_model_files.dart';

part 'tiny_asr_languages_part.dart';

/// One recognizer file, which has one to seven languages.
class TinyAsrPack {
  const new(this.file, {this.hearsSentenceEnds = false});

  final PinnedModelFile file;

  /// Whether the recognizer can tell a finished sentence from a pause in the
  /// middle of one. One that cannot reads on through a pause, and may then
  /// leave out whole sentences (`TinyAsrPauses`).
  final bool hearsSentenceEnds;
}

/// TinyASR in one language: the pack that has it with what every recording
/// needs, voice activity detection and paragraph breaks. All files are
/// gzip-compressed and are unpacked in memory when a recording is read.
///
/// Each language is a model of its own because the engine takes exactly one
/// per recording and never guesses it, so choosing the model in an inference
/// profile is choosing the language.
class TinyAsrModel implements PinnedModel {
  const new _(this.tag, this.code, this.language, this.pack);

  static const vadFile = 'silero_vad.onnx.gz';
  static const paragraphsFile = 'tinypar.tpar.gz';
  static const provider = 'TinyASR';

  /// The language as a BCP 47 tag, with a script where the engine writes more
  /// than one.
  final String tag;

  /// The engine's own code for the language.
  final String code;

  /// The language's English name.
  final String language;
  final TinyAsrPack pack;

  String get recognizerFile => pack.file.name;

  /// English was the first language and has the plain id: synced models and
  /// profiles, and the files already on a device, go by it.
  @override
  String get id => tag == 'en' ? 'tinyasr' : 'tinyasr-${tag.toLowerCase()}';

  String get name => '$provider $language';

  String get publisher => 'Telegram';

  @override
  String get revision => '0b8ad96c026b90e3d47e20fa2b3d7b0c87a68239';

  @override
  List<PinnedModelFile> get files => [
    pack.file,
    const PinnedModelFile(
      vadFile,
      1936861,
      '4f4fd094f7d05a852d037c5c190c91fd2c0b87047f4f788da63ad7322e7fbc13',
    ),
    const PinnedModelFile(
      paragraphsFile,
      714826,
      'cc84c450dd4e4fd84932e09f1e4154cced22ce2026a2e949d26ceeca072a4d50',
    ),
  ];

  @override
  Uri uri(PinnedModelFile file) => Uri.parse(
    'https://huggingface.co/TelegramMessenger/TinyASR/'
    'resolve/$revision/models/${file.name}',
  );
}

/// The model every existing install has.
final TinyAsrModel tinyAsrEnglish = tinyAsrModels.first;

/// The model for the language of [locale], or English where there is none.
TinyAsrModel tinyAsrModelFor(Locale locale) {
  final language = locale.languageCode;
  final script = locale.scriptCode;
  final tag = switch (language) {
    'no' => 'nb',
    'ku' => 'kmr',
    'sr' => script == 'Latn' ? 'sr-Latn' : 'sr-Cyrl',
    'uz' => script == 'Cyrl' ? 'uz-Cyrl' : 'uz-Latn',
    'zh' =>
      script == 'Hant' ||
              script == null &&
                  const {'TW', 'HK', 'MO'}.contains(locale.countryCode)
          ? 'zh-Hant'
          : 'zh-Hans',
    _ => language,
  };
  return tinyAsrModels.firstWhere(
    (model) => model.tag == tag,
    orElse: () => tinyAsrEnglish,
  );
}
