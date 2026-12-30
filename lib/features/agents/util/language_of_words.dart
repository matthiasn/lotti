import 'package:lotti/classes/supported_language.dart';

/// The language [text] is written in, or null when that isn't clear.
///
/// It counts the small words every sentence needs and answers only when one
/// language has several different ones and clearly more than any other, so a
/// short or mixed text gets null rather than a guess. One word is not enough
/// however often it comes: "on" is Finnish for "is". Only the languages in
/// [recognizedLanguages] are told apart; text in any other gets null, or in
/// rare cases the language of a close relative.
SupportedLanguage? languageOfWords(String text) {
  final counts = <SupportedLanguage, int>{};
  final heard = <SupportedLanguage, Set<String>>{};
  final words = <String>{};
  for (final match in _word.allMatches(text.toLowerCase())) {
    final word = match[0]!;
    words.add(word);
    for (final language in _languagesOf[word] ?? const <SupportedLanguage>[]) {
      counts.update(language, (count) => count + 1, ifAbsent: () => 1);
      heard.putIfAbsent(language, () => {}).add(word);
    }
  }
  if (_pidgin.intersection(words).length > 1) return null;
  final ranked = counts.entries.toList()
    ..sort((a, b) => b.value.compareTo(a.value));
  if (ranked.isEmpty) return null;
  if (heard[ranked.first.key]!.length < _enoughWords) return null;
  if (ranked.length > 1 && ranked.first.value < ranked[1].value * _clearLead) {
    return null;
  }
  return ranked.first.key;
}

/// The languages [languageOfWords] can answer with.
Set<SupportedLanguage> get recognizedLanguages => _smallWords.keys.toSet();

const _enoughWords = 3;
const _clearLead = 1.5;

/// Nigerian Pidgin shares most small words with English, so counting can't tell
/// them apart. These are never English.
const _pidgin = {
  'dey', 'wey', 'wetin', 'sabi', 'abeg', 'pikin', 'wahala', 'oga', //
};

final _word = RegExp(r'\p{L}+', unicode: true);

final Map<String, List<SupportedLanguage>> _languagesOf = () {
  final languagesOf = <String, List<SupportedLanguage>>{};
  for (final MapEntry(key: language, value: words) in _smallWords.entries) {
    for (final word in words.split(' ')) {
      languagesOf.putIfAbsent(word, () => []).add(language);
    }
  }
  return languagesOf;
}();

/// The ones the app isn't translated into are here to keep them from being
/// taken for another: Norwegian for Danish, Slovak for Czech, Catalan for
/// Spanish, Finnish and Estonian for English, and Indonesian for Italian.
const _smallWords = <SupportedLanguage, String>{
  SupportedLanguage.en:
      'the and to of is are was were be been it that this these with for from '
      'have has had not you your we our they them their he she his her my i am '
      'on at by as an or but if so then there what when which who how will '
      'would can could should do does did about into after before because',
  SupportedLanguage.de:
      'der die das den dem des ein eine einen einem einer und oder aber ist '
      'sind war waren wird werden wurde ich du er wir ihr mich mir dich dir '
      'nicht kein keine mit für von vom zu zum zur auf aus bei nach über unter '
      'im am dass wenn weil wie noch auch nur schon muss müssen kann können '
      'soll sollen haben hat habe dann bis vor',
  SupportedLanguage.fr:
      'le la les un une des du de et ou mais est sont était être je tu il elle '
      'nous vous ils elles ce cette ces mon ma mes ton ta tes son sa ses notre '
      'votre ne pas que qui dans pour par avec sur sous au aux avant après '
      'faut dois doit peut avoir ai avons plus puis chez',
  SupportedLanguage.es:
      'el la los las un una unos unas de del y o pero es son era ser estar '
      'está están yo tú él ella nosotros mi mis tu tus su sus no que quien en '
      'para por con sin sobre al antes después tengo tiene tenemos hay hacer '
      'este esta estos estas ese esa como cuando también más muy lo se me',
  SupportedLanguage.it:
      'il lo la i gli le un uno una di del della dei delle degli e o ma è sono '
      'era essere io tu lui lei noi voi mio mia tuo tua suo sua non che chi in '
      'nel nella per con su sul sulla al alla prima dopo devo deve dobbiamo ho '
      'ha abbiamo questo questa questi come quando anche più si mi ci da dal',
  SupportedLanguage.pt:
      'o a os as um uma uns umas de do da dos das e ou mas é são era ser estar '
      'está estão eu tu ele ela nós meu minha teu tua seu sua não que quem em '
      'no na nos nas para por com sem sobre ao à antes depois tenho tem temos '
      'há fazer este esta esse essa isto como quando também mais muito se me',
  SupportedLanguage.nl:
      'de het een en of maar is zijn was waren wordt worden ik jij je hij zij '
      'ze wij we jullie mijn jouw onze niet geen dat die deze dit met voor van '
      'naar op uit bij over onder in om te als omdat hoe nog ook alleen moet '
      'moeten kan kunnen heb hebt heeft hebben dan tot aan er',
  SupportedLanguage.da:
      'den det en et og eller men er var bliver blev jeg du han hun vi de mig '
      'dig min mit mine din dit dine ikke ingen som med for fra af til på i om '
      'ved efter før når fordi hvordan også kun skal kan har havde at så '
      'noget nogle hvad',
  SupportedLanguage.no:
      'den det en et ei og eller men er var blir ble jeg du han hun vi de meg '
      'deg min mitt mine din ditt dine ikke ingen som med for fra av til på i '
      'om ved etter før når fordi hvordan også bare skal kan har hadde at så '
      'noe noen hva',
  SupportedLanguage.sv:
      'den det en ett och eller men är var blir blev jag du han hon vi de mig '
      'dig min mitt mina din ditt dina inte ingen som med för från av till på '
      'i om vid efter innan när eftersom hur också bara ska kan har hade att '
      'så något några vad måste',
  SupportedLanguage.cs:
      'a i v ve na se si je jsou byl byla být jsem jsi já ty my vy můj moje '
      'tvůj tvoje není že který která které s z ze do od po pro při za před o '
      'u k ke nebo ale když protože jak také jen musím musí může mám máme '
      'to ten ta tím co už až',
  SupportedLanguage.sk:
      'a i v vo na sa si je sú bol bola byť som ja ty my vy môj moja tvoj '
      'tvoja nie že ktorý ktorá ktoré s so z zo do od po pre pri za pred o u k '
      'ku alebo ale keď pretože ako aj tiež len musím musí môže mám máme to '
      'ten tá tým čo už až',
  SupportedLanguage.ro:
      'un o și sau dar este sunt era fi eu tu el ea noi voi meu mea tău ta '
      'nu că care în din de la pe cu fără pentru prin după înainte să se mă te '
      'am ai are avem trebuie poate cum când doar mai foarte acest această '
      'ce al ale lui',
  SupportedLanguage.ca:
      'el la els les un una uns unes de del dels i o però és són era ser estar '
      'està estan jo tu ell ella nosaltres meu meva teu teva seu seva no que '
      'qui en per amb sense sobre al als abans després tinc té tenim hi ha fer '
      'aquest aquesta com quan també més molt es em',
  SupportedLanguage.fi:
      'on ja ei se että olla oli ovat olen en minä sinä hän me te he mutta tai '
      'kun jos niin kuin myös vain sitten nyt tämä tämän sen pitää täytyy voi '
      'voin mitä missä miten vielä jo kanssa ennen jälkeen',
  SupportedLanguage.et:
      'on ja ei see et ma mina sa sina ta me te nad aga või kui siis ka nii '
      'mis kes kus kuidas oli olen pole veel juba ning pean peab vaja enne '
      'pärast kuni koos minu',
  SupportedLanguage.id:
      'dan yang di ke dari untuk dengan ini itu saya aku kamu kami kita dia '
      'mereka tidak bukan ada akan sudah belum harus bisa atau tapi karena '
      'kalau juga lagi lalu pada adalah jadi sebelum setelah',
};
