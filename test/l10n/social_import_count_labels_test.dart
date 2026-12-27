import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/l10n/app_localizations_fr.dart';
import 'package:lotti/l10n/app_localizations_pt.dart';

void main() {
  // Both languages count zero as singular, whose text says "1".
  test('none is not told as one in French and Portuguese', () {
    for (final messages in [AppLocalizationsFr(), AppLocalizationsPt()]) {
      for (final label in [
        messages.socialImportNewPostCount(0),
        messages.socialImportPostCount(0),
        messages.socialPostLikes(0),
      ]) {
        expect(label, startsWith('0 '));
      }
    }
  });
}
