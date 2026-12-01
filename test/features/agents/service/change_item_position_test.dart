import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/agents/agent_enums.dart';
import 'package:lotti/classes/agents/change_set.dart';
import 'package:lotti/features/agents/service/change_item_position.dart';

import '../test_data/change_set_factories.dart';

void main() {
  ChangeItem proposal(String name, {int? origin}) => ChangeItem(
    toolName: 'add_checklist_item',
    args: {'title': name},
    humanSummary: 'Add $name',
    origin: origin,
  );

  final seen = makeTestChangeSet(items: [proposal('x'), proposal('z')]);

  group('currentIndexOf', () {
    test('keeps the index while it holds the same proposal, whatever its '
        'status or arguments', () {
      final current = seen.copyWith(
        items: [
          proposal('x'),
          proposal('z').withStatus(ChangeItemStatus.confirmed).withArgs({
            'title': 'resolved',
          }),
        ],
      );

      expect(currentIndexOf(seen, 1, current), 1);
    });

    test('follows a proposal a merge moved', () {
      final current = seen.copyWith(
        items: [proposal('x'), proposal('a'), proposal('z', origin: 1)],
      );

      expect(currentIndexOf(seen, 1, current), 2);
    });

    test('is -1 when no item is the proposal any more', () {
      final current = seen.copyWith(items: [proposal('x')]);

      expect(currentIndexOf(seen, 1, current), -1);
    });

    test('returns an index the caller never saw as it is', () {
      expect(currentIndexOf(seen, 5, seen), 5);
      expect(currentIndexOf(seen, -1, seen), -1);
    });
  });
}
