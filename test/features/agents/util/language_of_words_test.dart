import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/supported_language.dart';
import 'package:lotti/features/agents/util/language_of_words.dart';

void main() {
  group('languageOfWords', () {
    const sentences = {
      SupportedLanguage.en:
          'So we have a free tier for the first-time users and then they pay.',
      SupportedLanguage.de:
          'Ich muss den Garten vorbereiten und dann noch die Samen bestellen.',
      SupportedLanguage.fr:
          'Je dois préparer le jardin et commander les graines pour la fête.',
      SupportedLanguage.es:
          'Tengo que preparar el jardín y también comprar las semillas hoy.',
      SupportedLanguage.it:
          'Devo preparare il giardino e anche ordinare i semi per la festa.',
      SupportedLanguage.pt:
          'Tenho de preparar o jardim e também não esquecer as sementes.',
      SupportedLanguage.nl:
          'Ik moet de tuin klaarmaken en ook nog het zaad bestellen.',
      SupportedLanguage.da:
          'Jeg skal gøre haven klar og også købe noget af det efter mig.',
      SupportedLanguage.sv:
          'Jag måste göra trädgården klar och sedan också köpa något.',
      SupportedLanguage.cs:
          'Musím připravit zahradu a také objednat semena, protože už je čas.',
      SupportedLanguage.ro:
          'Trebuie să pregătesc grădina și apoi să comand semințe pentru ea.',
    };
    for (final MapEntry(key: language, value: text) in sentences.entries) {
      test('hears ${language.name}', () {
        expect(languageOfWords(text), language);
      });
    }

    test('does not take a language the app lacks for one it has', () {
      const others = [
        (
          SupportedLanguage.fi,
          'Kokous on maanantaina ja esitys on vielä kesken. Projekti on '
              'myöhässä.',
        ),
        (
          SupportedLanguage.fi,
          'On tärkeää, että lasku on maksettu. Se on nyt valmis.',
        ),
        (
          SupportedLanguage.et,
          'Koosolek on homme ja esitlus on veel pooleli. See on tähtis, et '
              'arve on makstud.',
        ),
        (
          SupportedLanguage.id,
          'Saya harus membeli sayur di pasar, lalu bertemu teman di kantor '
              'dan makan malam di rumah.',
        ),
        (
          SupportedLanguage.pcm,
          'I wan go market but the rain dey fall and my pikin dey for house, '
              'so I no fit go. Wetin I go do?',
        ),
        (
          SupportedLanguage.no,
          'Jeg må ringe legen og så kjøpe noe til middag etter jobb, men ikke '
              'før klokka fem.',
        ),
        (
          SupportedLanguage.sk,
          'Musím zavolať lekárovi a potom ešte kúpiť niečo na večeru, pretože '
              'nie je čo jesť.',
        ),
        (
          SupportedLanguage.ca,
          'He de trucar al metge i després comprar el sopar per als nens, '
              'però no tinc temps.',
        ),
        (
          SupportedLanguage.pl,
          'Muszę zadzwonić do lekarza i kupić coś na kolację, bo nie ma nic '
              'w domu.',
        ),
        (
          SupportedLanguage.hu,
          'Fel kell hívnom az orvost, és utána vennem kell valamit vacsorára.',
        ),
        (
          SupportedLanguage.tr,
          'Doktoru aramam ve sonra akşam yemeği için bir şeyler almam lazım.',
        ),
        (
          SupportedLanguage.hr,
          'Moram nazvati liječnika i onda kupiti nešto za večeru jer nema '
              'ničega.',
        ),
        (
          SupportedLanguage.sw,
          'Ninahitaji kumpigia daktari na kisha kununua chakula cha jioni.',
        ),
      ];
      for (final (language, text) in others) {
        expect(languageOfWords(text), anyOf(isNull, language), reason: text);
      }
    });

    test('one small word is not enough, however often it comes', () {
      expect(languageOfWords('on on on on on'), isNull);
    });

    test('does not guess at a few words, names or another script', () {
      for (final text in ['', 'Go-to-Market', 'Call the dentist', 'Купить']) {
        expect(languageOfWords(text), isNull, reason: text);
      }
    });

    test('does not choose between two languages in one text', () {
      expect(
        languageOfWords('I have to call them and ich muss noch einkaufen und'),
        isNull,
      );
    });

    test('product names in English do not make a German note English', () {
      expect(
        languageOfWords(
          'Wir müssen für den Launch noch das Pricing und den Free Tier planen',
        ),
        SupportedLanguage.de,
      );
    });
  });

  test('recognizedLanguages leaves out what it cannot tell apart', () {
    expect(recognizedLanguages, contains(SupportedLanguage.en));
    expect(recognizedLanguages, isNot(contains(SupportedLanguage.ja)));
  });
}
