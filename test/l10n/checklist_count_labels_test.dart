import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/l10n/app_localizations_da.dart';
import 'package:lotti/l10n/app_localizations_sv.dart';

void main() {
  test('one checklist item is told in the singular in Danish and Swedish', () {
    final da = AppLocalizationsDa();
    final sv = AppLocalizationsSv();
    expect(
      [da.checklistDoneCount(1), da.checklistDoneCount(2)],
      ['1 færdig', '2 færdige'],
    );
    expect(
      [sv.checklistDoneCount(1), sv.checklistDoneCount(2)],
      ['1 klar', '2 klara'],
    );
    expect(
      [sv.checklistArchivedCount(1), sv.checklistArchivedCount(2)],
      ['1 arkiverad', '2 arkiverade'],
    );
  });
}
