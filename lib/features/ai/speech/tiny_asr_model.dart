import 'package:lotti/features/ai/model_files/pinned_model_files.dart';

/// The TinyASR recognizer with what every recording needs: the language pack
/// that has English, voice activity detection and paragraph breaks. All files
/// are gzip-compressed and are unpacked in memory when a recording is read.
class TinyAsrModel implements PinnedModel {
  const new();

  static const recognizerFile = 'en-es-it-pt.tzf.gz';
  static const vadFile = 'silero_vad.onnx.gz';
  static const paragraphsFile = 'tinypar.tpar.gz';

  /// The spoken language recordings are recognized in. The engine takes one
  /// per recording and never guesses it; the pack's Spanish, Italian and
  /// Portuguese need a way to choose them first.
  static const language = 'en';

  @override
  String get id => 'tinyasr';

  String get name => 'TinyASR';

  String get publisher => 'Telegram';

  @override
  String get revision => '0b8ad96c026b90e3d47e20fa2b3d7b0c87a68239';

  @override
  List<PinnedModelFile> get files => const [
    PinnedModelFile(
      recognizerFile,
      32201841,
      '7f2dcfcf16abd076769291aff538afa48ae08697c1ec69b90c7b9896f28b2e20',
    ),
    PinnedModelFile(
      vadFile,
      1936861,
      '4f4fd094f7d05a852d037c5c190c91fd2c0b87047f4f788da63ad7322e7fbc13',
    ),
    PinnedModelFile(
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

const tinyAsrModel = TinyAsrModel();
