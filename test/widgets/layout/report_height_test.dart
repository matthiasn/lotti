import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/widgets/layout/report_height.dart';

void main() {
  testWidgets("tells its child's height after the frame, and again only when "
      'it changes, to whoever asks now', (tester) async {
    final first = <double>[];
    final second = <double>[];
    Widget host(double height, ValueChanged<double> onChanged) => Center(
      child: ReportHeight(
        onChanged: onChanged,
        child: SizedBox(width: 10, height: height),
      ),
    );

    await tester.pumpWidget(host(40, first.add));
    expect(first, [40]);
    await tester.pumpWidget(host(40, second.add));
    expect(second, isEmpty);
    await tester.pumpWidget(host(70, second.add));
    expect(second, [70]);
    expect(first, [40]);
  });
}
