import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/utils/intersperse.dart';

void main() {
  test('puts the separator between neighbours only', () {
    expect([1, 2, 3].intersperse(0), [1, 0, 2, 0, 3]);
    expect([1].intersperse(0), [1]);
    expect(<int>[].intersperse(0), isEmpty);
  });
}
