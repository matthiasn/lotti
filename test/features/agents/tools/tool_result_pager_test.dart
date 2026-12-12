import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/features/agents/tools/tool_result_pager.dart';
import 'package:lotti/features/ai/conversation/context_budget.dart';

void main() {
  test('pages include framing, preserve Unicode and reject stale or unrelated cursors', () {
    final pager = ToolResultPager();
    final body = '🥝雪"\n' * 500;
    final result = StringBuffer();
    String? cursor;
    do {
      final page = pager.read(
        scope: 'report/a',
        text: body,
        cursor: cursor,
        tokenBudget: 128,
      );
      expect(estimateInputTokens(page.text), lessThanOrEqualTo(128));
      final decoded = jsonDecode(page.text) as Map<String, dynamic>;
      result.write(decoded['userData']);
      cursor = decoded['next'] as String?;
      expect(page.complete, cursor == null);
      if (cursor != null) {
        expect(
          pager.read(scope: 'report/b', text: body, cursor: cursor).text,
          ToolResultPager.unavailable,
        );
      }
    } while (cursor != null);
    expect(result.toString(), body);
    final page = pager.read(
      scope: 'report/a',
      text: body,
      cursor: null,
      tokenBudget: 128,
    );
    final next = (jsonDecode(page.text) as Map<String, dynamic>)['next'];
    expect(
      pager.read(scope: 'report/a', text: 'edited', cursor: next).text,
      ToolResultPager.unavailable,
    );
  });

  test('a page that fits exactly never drops the last complete emoji', () {
    // Vary the alignment of the two-unit characters against the search
    // midpoint. A lone surrogate costs more in JSON than the entire emoji.
    for (var padding = 0; padding < 8; padding++) {
      final body = '${'a' * padding}${'🐧' * 100}';
      const budget = 32;
      final page = ToolResultPager().read(
        scope: 'report',
        text: body,
        cursor: null,
        tokenBudget: budget,
      );
      final data = jsonDecode(page.text) as Map<String, dynamic>;
      final part = data['userData'] as String;
      expect(body, startsWith(part));
      expect(part.runes.last, '🐧'.runes.single);
      expect(estimateInputTokens(page.text), lessThanOrEqualTo(budget));
      final longer = jsonEncode({...data, 'userData': '$part🐧'});
      expect(
        estimateInputTokens(longer),
        greaterThan(budget),
        reason: 'padding $padding',
      );
    }
  });

  test('at the budget a short result stays byte identical', () {
    const body = 'A short result.';
    final page = ToolResultPager().read(
      scope: 'a',
      text: body,
      cursor: null,
      tokenBudget: estimateInputTokens(body),
    );
    expect(page, (text: body, complete: true));
  });
}
