// Golden test for payee display names (port of payee.py). Fixtures: payee.jsonl.
@TestOn('vm')
library;

import 'dart:convert';
import 'dart:io';

import 'package:koin_engine/src/parse/payee.dart';
import 'package:test/test.dart';

void main() {
  test('payee.jsonl: displayPayee matches Python', () {
    final failures = <String>[];
    for (final line in File(
      'test/golden/payee.jsonl',
    ).readAsLinesSync().where((l) => l.trim().isNotEmpty)) {
      final r = jsonDecode(line) as Map<String, Object?>;
      final input = r['in']! as Map<String, Object?>;
      final out = r['out']! as Map<String, Object?>;
      final (name, type) = displayPayee(
        input['merchant'] as String?,
        input['vpa'] as String?,
      );
      if (name != out['payee'] || type.wire != out['payee_type']) {
        failures.add(
          '${jsonEncode(input)}: expected ${out['payee']} (${out['payee_type']}), got $name (${type.wire})',
        );
      }
    }
    expect(
      failures,
      isEmpty,
      reason: '${failures.length} mismatches:\n${failures.take(15).join('\n')}',
    );
  });
}
