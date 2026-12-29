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
