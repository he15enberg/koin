// Golden tests for the internal text helpers (port of text.py). Fixtures: text.jsonl.
@TestOn('vm')
library;

import 'dart:convert';
import 'dart:io';

import 'package:koin_engine/src/text/decimal.dart';
import 'package:koin_engine/src/text/text.dart';
import 'package:test/test.dart';

void main() {
  final rows = File('test/golden/text.jsonl')
      .readAsLinesSync()
      .where((l) => l.trim().isNotEmpty)
      .map((l) => jsonDecode(l) as Map<String, Object?>)
      .toList();

  Object? run(String fn, Object? input) {
    switch (fn) {
      case 'normalize':
        return normalize(input! as String);
      case 'find_date':
        return findDate(input! as String);
      case 'sender_parts':
        final (core, suffix) = senderParts(input! as String);
        return [core, suffix];
      case 'is_personal_number':
        return isPersonalNumber(input! as String);
      case 'money':
        return toDecimal(input! as String)?.minor;
      case 'iso_date':
        final a = (input! as List<Object?>).cast<String?>();
        return isoDate(a[0], a[1]);
    }
    throw ArgumentError(fn);
  }

  for (final fn in [
    'normalize',
    'find_date',
    'sender_parts',
    'is_personal_number',
    'money',
    'iso_date',
  ]) {
    test('text.jsonl: $fn matches Python', () {
      final failures = <String>[];
      for (final r in rows.where((r) => r['fn'] == fn)) {
        final got = run(fn, r['in']);
        if (jsonEncode(got) != jsonEncode(r['out'])) {
          failures.add(
            'in: ${jsonEncode(r['in'])}\n    expected ${jsonEncode(r['out'])}\n    got      ${jsonEncode(got)}',
          );
        }
      }
      expect(
        failures,
        isEmpty,
        reason:
            '${failures.length} mismatches:\n${failures.take(10).join('\n')}',
      );
    });
  }
}
