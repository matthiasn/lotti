import 'package:collection/collection.dart';
import 'package:flutter/widgets.dart';
import 'package:lotti/classes/supported_language.dart';
import 'package:lotti/database/title_search.dart';
import 'package:lotti/features/ai/speech/tiny_asr_model.dart';
import 'package:lotti/l10n/app_localizations_context.dart';

/// The name of a language a speech model recognizes, by its BCP 47 [tag], or
/// the tag itself for one the app has no name for.
///
/// Speech models know more languages than tasks can be set to
/// ([SupportedLanguage]), and tell scripts and dialects apart.
String speechLanguageName(BuildContext context, String tag) {
  final messages = context.messages;
  return SupportedLanguage.fromCode(tag)?.localizedName(context) ??
      switch (tag) {
        'yue' => messages.sherpaLanguageCantonese,
        'km' => messages.speechLanguageKhmer,
        'am' => messages.speechLanguageAmharic,
        'be' => messages.speechLanguageBelarusian,
        'sr-Cyrl' => messages.speechLanguageSerbianCyrillic,
        'sr-Latn' => messages.speechLanguageSerbianLatin,
        'bs' => messages.speechLanguageBosnian,
        'mk' => messages.speechLanguageMacedonian,
        'fa' => messages.speechLanguagePersian,
        'gu' => messages.speechLanguageGujarati,
        'pa' => messages.speechLanguagePunjabi,
        'si' => messages.speechLanguageSinhala,
        'or' => messages.speechLanguageOdia,
        'as' => messages.speechLanguageAssamese,
        'mr' => messages.speechLanguageMarathi,
        'ur' => messages.speechLanguageUrdu,
        'ms' => messages.speechLanguageMalay,
        'ka' => messages.speechLanguageGeorgian,
        'hy' => messages.speechLanguageArmenian,
        'kk' => messages.speechLanguageKazakh,
        'ky' => messages.speechLanguageKyrgyz,
        'kmr' => messages.speechLanguageKurdishKurmanji,
        'ckb' => messages.speechLanguageKurdishSorani,
        'mn' => messages.speechLanguageMongolian,
        'my' => messages.speechLanguageBurmese,
        'nb' => messages.speechLanguageNorwegianBokmal,
        'nn' => messages.speechLanguageNorwegianNynorsk,
        'is' => messages.speechLanguageIcelandic,
        'af' => messages.speechLanguageAfrikaans,
        'sq' => messages.speechLanguageAlbanian,
        'ta' => messages.speechLanguageTamil,
        'te' => messages.speechLanguageTelugu,
        'kn' => messages.speechLanguageKannada,
        'ml' => messages.speechLanguageMalayalam,
        'tg' => messages.speechLanguageTajik,
        'lo' => messages.speechLanguageLao,
        'tk' => messages.speechLanguageTurkmen,
        'az' => messages.speechLanguageAzerbaijani,
        'tt' => messages.speechLanguageTatar,
        'ba' => messages.speechLanguageBashkir,
        'uz-Latn' => messages.speechLanguageUzbekLatin,
        'uz-Cyrl' => messages.speechLanguageUzbekCyrillic,
        'zh-Hans' => messages.speechLanguageChineseSimplified,
        'zh-Hant' => messages.speechLanguageChineseTraditional,
        _ => tag,
      };
}

/// Every TinyASR language with its name in the app's language: those
/// [installed] first, then the device's own, then by name.
List<({TinyAsrModel model, String name})> tinyAsrLanguagesByName(
  BuildContext context, {
  Set<String> installed = const {},
}) {
  final own = tinyAsrModelFor(View.of(context).platformDispatcher.locale);
  final all = [
    for (final model in tinyAsrModels)
      (model: model, name: speechLanguageName(context, model.tag)),
  ];
  final byName = all.sortedBy(
    (entry) => foldDiacritics(entry.name.toLowerCase()),
  );
  int rank(TinyAsrModel model) =>
      (installed.contains(model.id) ? 0 : 2) + (model == own ? 0 : 1);
  return [
    for (var place = 0; place < 4; place++)
      ...byName.where((entry) => rank(entry.model) == place),
  ];
}
