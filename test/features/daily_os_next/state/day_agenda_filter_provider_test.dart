import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/features/daily_os_next/state/day_agenda_filter_provider.dart';

void main() {
  test('starts on everything and keeps the last pick', () {
    final container = ProviderContainer();
    addTearDown(container.dispose);
    expect(container.read(dayAgendaLeftOnlyProvider), isFalse);

    container.read(dayAgendaLeftOnlyProvider.notifier).select(true);
    expect(container.read(dayAgendaLeftOnlyProvider), isTrue);
  });
}
