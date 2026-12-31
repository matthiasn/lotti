part of 'tiny_asr_model.dart';

/// Every language TinyASR has a pack for, English first. Where two packs have
/// a language, the one the engine's authors measured best is used, and a code
/// that only spells the same speech another way is left out.
const List<TinyAsrModel> tinyAsrModels = [
  TinyAsrModel._('en', 'en', 'English', _enEsItPtPack),
  TinyAsrModel._('es', 'es', 'Spanish', _enEsItPtPack),
  TinyAsrModel._('it', 'it', 'Italian', _enEsItPtPack),
  TinyAsrModel._('pt', 'pt', 'Portuguese', _enEsItPtPack),
  TinyAsrModel._('ru', 'ru', 'Russian', _enRuUkPack),
  TinyAsrModel._('uk', 'uk', 'Ukrainian', _enRuUkPack),
  TinyAsrModel._('km', 'km', 'Khmer', _enKmPack),
  TinyAsrModel._('am', 'am', 'Amharic', _amPack),
  TinyAsrModel._('ar', 'ar', 'Arabic', _arPack),
  TinyAsrModel._('be', 'be', 'Belarusian', _bePack),
  TinyAsrModel._('bg', 'bg', 'Bulgarian', _bgSrHrBsSlMkPack),
  TinyAsrModel._('sr-Cyrl', 'sr', 'Serbian (Cyrillic)', _bgSrHrBsSlMkPack),
  TinyAsrModel._('sr-Latn', 'sr_latn', 'Serbian (Latin)', _bgSrHrBsSlMkPack),
  TinyAsrModel._('hr', 'hr', 'Croatian', _bgSrHrBsSlMkPack),
  TinyAsrModel._('bs', 'bs', 'Bosnian', _bgSrHrBsSlMkPack),
  TinyAsrModel._('sl', 'sl', 'Slovenian', _bgSrHrBsSlMkPack),
  TinyAsrModel._('mk', 'mk', 'Macedonian', _bgSrHrBsSlMkPack),
  TinyAsrModel._('bn', 'bn', 'Bengali', _bnPack),
  TinyAsrModel._('el', 'el', 'Greek', _elPack),
  TinyAsrModel._('fa', 'fa', 'Persian', _faPack),
  TinyAsrModel._('fr', 'fr', 'French', _frDePack),
  TinyAsrModel._('de', 'de', 'German', _frDePack),
  TinyAsrModel._('gu', 'gu', 'Gujarati', _guBnPaSiOrAsPack),
  TinyAsrModel._('pa', 'pa', 'Punjabi', _guBnPaSiOrAsPack),
  TinyAsrModel._('si', 'si', 'Sinhala', _guBnPaSiOrAsPack),
  TinyAsrModel._('or', 'or', 'Odia', _guBnPaSiOrAsPack),
  TinyAsrModel._('as', 'as', 'Assamese', _guBnPaSiOrAsPack),
  TinyAsrModel._('he', 'he', 'Hebrew', _hePack),
  TinyAsrModel._('hi', 'hi', 'Hindi', _hiMrUrPack),
  TinyAsrModel._('mr', 'mr', 'Marathi', _hiMrUrPack),
  TinyAsrModel._('ur', 'ur', 'Urdu', _hiMrUrPack),
  TinyAsrModel._('hu', 'hu', 'Hungarian', _huFiEtPack),
  TinyAsrModel._('fi', 'fi', 'Finnish', _huFiEtPack),
  TinyAsrModel._('et', 'et', 'Estonian', _huFiEtPack),
  TinyAsrModel._('id', 'id', 'Indonesian', _idMsPack),
  TinyAsrModel._('ms', 'ms', 'Malay', _idMsPack),
  TinyAsrModel._('ja', 'ja', 'Japanese', _jaPack),
  TinyAsrModel._('ka', 'ka', 'Georgian', _kaHyPack),
  TinyAsrModel._('hy', 'hy', 'Armenian', _kaHyPack),
  TinyAsrModel._('kk', 'kk', 'Kazakh', _kkKyPack),
  TinyAsrModel._('ky', 'ky', 'Kyrgyz', _kkKyPack),
  TinyAsrModel._('ko', 'ko', 'Korean', _koPack),
  TinyAsrModel._('kmr', 'ku-Kurmanji', 'Kurdish (Kurmanji)', _kuPack),
  TinyAsrModel._('ckb', 'ku-Sorani', 'Kurdish (Sorani)', _kuPack),
  TinyAsrModel._('lt', 'lt', 'Lithuanian', _ltLvPack),
  TinyAsrModel._('lv', 'lv', 'Latvian', _ltLvPack),
  TinyAsrModel._('mn', 'mn', 'Mongolian', _mnPack),
  TinyAsrModel._('my', 'my', 'Burmese', _myPack),
  TinyAsrModel._('nl', 'nl', 'Dutch', _nlSvNoDaIsAfPack),
  TinyAsrModel._('sv', 'sv', 'Swedish', _nlSvNoDaIsAfPack),
  TinyAsrModel._('nb', 'no-Bokmål', 'Norwegian Bokmål', _nlSvNoDaIsAfPack),
  TinyAsrModel._('nn', 'no-Nynorsk', 'Norwegian Nynorsk', _nlSvNoDaIsAfPack),
  TinyAsrModel._('da', 'da', 'Danish', _nlSvNoDaIsAfPack),
  TinyAsrModel._('is', 'is', 'Icelandic', _nlSvNoDaIsAfPack),
  TinyAsrModel._('af', 'af', 'Afrikaans', _nlSvNoDaIsAfPack),
  TinyAsrModel._('pl', 'pl', 'Polish', _plCsSkPack),
  TinyAsrModel._('cs', 'cs', 'Czech', _plCsSkPack),
  TinyAsrModel._('sk', 'sk', 'Slovak', _plCsSkPack),
  TinyAsrModel._('ro', 'ro', 'Romanian', _roSqPack),
  TinyAsrModel._('sq', 'sq', 'Albanian', _roSqPack),
  TinyAsrModel._('ta', 'ta', 'Tamil', _taTeKnMlPack),
  TinyAsrModel._('te', 'te', 'Telugu', _taTeKnMlPack),
  TinyAsrModel._('kn', 'kn', 'Kannada', _taTeKnMlPack),
  TinyAsrModel._('ml', 'ml', 'Malayalam', _taTeKnMlPack),
  TinyAsrModel._('tg', 'tg', 'Tajik', _tgPack),
  TinyAsrModel._('th', 'th', 'Thai', _thLoPack),
  TinyAsrModel._('lo', 'lo', 'Lao', _thLoPack),
  TinyAsrModel._('tk', 'tk', 'Turkmen', _tkPack),
  TinyAsrModel._('tr', 'tr', 'Turkish', _trAzPack),
  TinyAsrModel._('az', 'az', 'Azerbaijani', _trAzPack),
  TinyAsrModel._('tt', 'tt', 'Tatar', _ttBaPack),
  TinyAsrModel._('ba', 'ba', 'Bashkir', _ttBaPack),
  TinyAsrModel._('uz-Latn', 'uz-Latn', 'Uzbek (Latin)', _uzPack),
  TinyAsrModel._('uz-Cyrl', 'uz-Cyrl', 'Uzbek (Cyrillic)', _uzPack),
  TinyAsrModel._('vi', 'vi', 'Vietnamese', _viPack),
  TinyAsrModel._('yue', 'yue', 'Cantonese', _yuePack),
  TinyAsrModel._('zh-Hans', 'zh-Hans', 'Chinese (Simplified)', _zhPack),
  TinyAsrModel._('zh-Hant', 'zh-Hant', 'Chinese (Traditional)', _zhPack),
];

const _enEsItPtPack = TinyAsrPack(
  PinnedModelFile(
    'en-es-it-pt.tzf.gz',
    32201841,
    '7f2dcfcf16abd076769291aff538afa48ae08697c1ec69b90c7b9896f28b2e20',
  ),
  hearsSentenceEnds: true,
);

const _enRuUkPack = TinyAsrPack(
  PinnedModelFile(
    'en-ru-uk.tzf.gz',
    33400935,
    '5215d4e6c90b9c119f1267862d83833ba5b6ea9c28c5df4ebefe4265e26f2f53',
  ),
  hearsSentenceEnds: true,
);

const _enKmPack = TinyAsrPack(
  PinnedModelFile(
    'en-km.tzf.gz',
    30127841,
    '3c967ecf85208ef859f8610084df306b844f01a82f072aeda1413f960774d590',
  ),
);

const _amPack = TinyAsrPack(
  PinnedModelFile(
    'am.tzf.gz',
    36730123,
    '51a75b6df8bdc1b1d220015c5a9849499dfe63b8e1c59b7e9d4fa5777f6bb827',
  ),
);

const _arPack = TinyAsrPack(
  PinnedModelFile(
    'ar.tzf.gz',
    31288180,
    'ab77dcb6a17fd2b4b0d0ecf1534f6b1147ab28dbabcd6e5a4c4340bdd5eeb4e3',
  ),
);

const _bePack = TinyAsrPack(
  PinnedModelFile(
    'be.tzf.gz',
    36771925,
    '550c75a2e67f7d9a8f9a294a30d174ea3d4e6823035ce7905581f034c406f744',
  ),
);

const _bgSrHrBsSlMkPack = TinyAsrPack(
  PinnedModelFile(
    'bg-sr-hr-bs-sl-mk.tzf.gz',
    36792910,
    '5a0818f88129b4ca15a6e5684901329a056661d9b8b8025d69ac8bb242d9d189',
  ),
);

const _bnPack = TinyAsrPack(
  PinnedModelFile(
    'bn.tzf.gz',
    35834382,
    'acf676cdf33b97072f83224a5af7af105f1a4d86d7e448b6a4afc5d387cba791',
  ),
);

const _elPack = TinyAsrPack(
  PinnedModelFile(
    'el.tzf.gz',
    35845004,
    'd3f8672c1908d2bcc34c92ee33b32ea89deea0c0e94559b923d5b4a7f3cc2361',
  ),
);

const _faPack = TinyAsrPack(
  PinnedModelFile(
    'fa.tzf.gz',
    35815690,
    '88dce8f9af55e337f325834222808017fe5764a35e5a8ac52375b4779808e71f',
  ),
);

const _frDePack = TinyAsrPack(
  PinnedModelFile(
    'fr-de.tzf.gz',
    32274593,
    'bad824503ae2250abab9004e36e863746e540209e01200a2294314e185a6b226',
  ),
);

const _guBnPaSiOrAsPack = TinyAsrPack(
  PinnedModelFile(
    'gu-bn-pa-si-or-as.tzf.gz',
    38290793,
    '5199fb8981ed019731d7baa1b078043607814b9c10ee76f0ef741a4583d9c83d',
  ),
);

const _hePack = TinyAsrPack(
  PinnedModelFile(
    'he.tzf.gz',
    37799563,
    'dcda824d137c690816796803af6dfccaab82beb3a1d9387e446803b12aa2d365',
  ),
);

const _hiMrUrPack = TinyAsrPack(
  PinnedModelFile(
    'hi-mr-ur.tzf.gz',
    31845582,
    'e3e961db0dfb0fc7508b70015280a1e7aae97d5a458840ca08b7d475e59a94ed',
  ),
);

const _huFiEtPack = TinyAsrPack(
  PinnedModelFile(
    'hu-fi-et.tzf.gz',
    37774766,
    '1a9748a89206e1dd0d34111d36e9c26e6ce81118da9258287601adcaaebca353',
  ),
);

const _idMsPack = TinyAsrPack(
  PinnedModelFile(
    'id-ms.tzf.gz',
    31307736,
    '5f4dc3a9a59b4ffbac3dfcef3cbd487c1859cb3967f38c1400e7a85230ae7eac',
  ),
);

const _jaPack = TinyAsrPack(
  PinnedModelFile(
    'ja.tzf.gz',
    38764152,
    'a45ae9ceefd835f445129186d305162ee40a2c7603b2c8bd762e4a51cbb303d7',
  ),
);

const _kaHyPack = TinyAsrPack(
  PinnedModelFile(
    'ka-hy.tzf.gz',
    36813389,
    '28977ea8f4dae34968e1bc8f717dc8c34773fdbad97e5991c4fa369e22e5d73b',
  ),
);

const _kkKyPack = TinyAsrPack(
  PinnedModelFile(
    'kk-ky.tzf.gz',
    37766858,
    '9af0bc3bb49824d7c5e02a9f81118b19d5d8984af75479a8ab18e8e0ccc7bd12',
  ),
);

const _koPack = TinyAsrPack(
  PinnedModelFile(
    'ko.tzf.gz',
    37771646,
    '90628502ceb88b0d06f7d47a0d01f2a2c5be7ff5df940050c8a58837396a24f0',
  ),
);

const _kuPack = TinyAsrPack(
  PinnedModelFile(
    'ku.tzf.gz',
    36787158,
    '142e1985f19571e75761fecd7d40d27d67f6c21090e4245cdebbb28205b08ae8',
  ),
);

const _ltLvPack = TinyAsrPack(
  PinnedModelFile(
    'lt-lv.tzf.gz',
    36807639,
    '908d833e27a77289c20ff114b9567e45836d33eb7b79af037df649906b7d6991',
  ),
);

const _mnPack = TinyAsrPack(
  PinnedModelFile(
    'mn.tzf.gz',
    36715471,
    '4ad0c074a4996f2e7de27a96504b5967fb53dc218b1c701c7c7b34d87f50f295',
  ),
);

const _myPack = TinyAsrPack(
  PinnedModelFile(
    'my.tzf.gz',
    35838550,
    'd0deec7b8c745e5f66424c3b98e745d300b0c5f881372a040216dfcbdffda7ce',
  ),
);

const _nlSvNoDaIsAfPack = TinyAsrPack(
  PinnedModelFile(
    'nl-sv-no-da-is-af.tzf.gz',
    38278216,
    'f3953e13b986071c11fc333ae6d9ca973fc0a67e9364fb5203e4ac7082e8d234',
  ),
);

const _plCsSkPack = TinyAsrPack(
  PinnedModelFile(
    'pl-cs-sk.tzf.gz',
    31813763,
    '66ecf9a7b787e9dc77e8b1eb56357e38f309101ea8c531825b34961f8da891fd',
  ),
);

const _roSqPack = TinyAsrPack(
  PinnedModelFile(
    'ro-sq.tzf.gz',
    36809390,
    '3ded1e7a2330cf38ebabbf1521d90f91ab6f3c32fbf01be009910fc190546d91',
  ),
);

const _taTeKnMlPack = TinyAsrPack(
  PinnedModelFile(
    'ta-te-kn-ml.tzf.gz',
    38749394,
    '650a602c38c3472f0edc7aed79419fa059dc1b8887dc2e49e2333503add04853',
  ),
);

const _tgPack = TinyAsrPack(
  PinnedModelFile(
    'tg.tzf.gz',
    36742394,
    '362f72d70df36b7c7dfeb78b440165d2c3035468dcb39eed0997aa371ebe2f69',
  ),
);

const _thLoPack = TinyAsrPack(
  PinnedModelFile(
    'th-lo.tzf.gz',
    36804870,
    '0293cfe94a3a344c308365e348570427d6436f7bcc737da961d69eedc4c2b7d8',
  ),
);

const _tkPack = TinyAsrPack(
  PinnedModelFile(
    'tk.tzf.gz',
    36778359,
    '17c8a03f92f6a80f3d20536fea81b685b8fe801f7b2226c767cf0f27fb27c967',
  ),
);

const _trAzPack = TinyAsrPack(
  PinnedModelFile(
    'tr-az.tzf.gz',
    31313496,
    '8c24de3262e4615cb0734a32be7ebf9e48eaddf60d9a9bfd4f95d16bb0691a78',
  ),
);

const _ttBaPack = TinyAsrPack(
  PinnedModelFile(
    'tt-ba.tzf.gz',
    37754681,
    '3417ec872ce7cd9fff0935534a01d788d05b66d5c3e1b6c84f2b46d020442052',
  ),
);

const _uzPack = TinyAsrPack(
  PinnedModelFile(
    'uz.tzf.gz',
    34192838,
    '28593eb4d94907077162a508c3953913e25ee1ae7e1c49888812e86e4a955546',
  ),
);

const _viPack = TinyAsrPack(
  PinnedModelFile(
    'vi.tzf.gz',
    36794068,
    '57435cb0ccc03aabd571b15fe550dcb5474f7abc75d4e7f541aaa7d5cf6d25fe',
  ),
);

const _yuePack = TinyAsrPack(
  PinnedModelFile(
    'yue.tzf.gz',
    39728127,
    '8e7cce5aed5c546930259bb7f0eb5073b72194c2a403775b5b30e00c32fec29e',
  ),
);

const _zhPack = TinyAsrPack(
  PinnedModelFile(
    'zh.tzf.gz',
    37248428,
    '533cd1ccf30fc6f4e0308dfa81f80f0323bacc51a927c1850a24e7a8e176bb59',
  ),
);
