// Speed check: parsing must stay fast enough to import thousands of SMS in a couple of seconds.
@TestOn('vm')
@Tags(['benchmark'])
library;

import 'dart:convert';
import 'dart:io';

import 'package:koin_engine/koin_engine.dart';
import 'package:test/test.dart';

void main() {
  test('parse() averages well under 1 ms per SMS', () {
    final inputs = [
      for (final f in ['parse_unit', 'parse_external', 'parse_synthetic'])
        for (final l in File(
          'test/golden/$f.jsonl',
        ).readAsLinesSync().where((l) => l.trim().isNotEmpty))
          Sms.fromJson(
            (jsonDecode(l) as Map<String, Object?>)['in']!
                as Map<String, Object?>,
          ),
    ];
    final engine = KoinEngine();
    for (final s in inputs.take(200)) {
      engine.parse(s); // warm-up (regex compilation, JIT)
    }
    const rounds = 3;
    final sw = Stopwatch()..start();
    for (var r = 0; r < rounds; r++) {
      for (final s in inputs) {
        engine.parse(s);
      }
    }
    sw.stop();
    final perSmsUs = sw.elapsedMicroseconds / (inputs.length * rounds);
    printOnFailure(
      '${inputs.length} SMS x $rounds: ${perSmsUs.toStringAsFixed(1)} µs per SMS',
    );
    expect(
      perSmsUs,
      lessThan(1000),
    ); // desktop VM; phones are ~3-5x slower, still ~2 s for 6,000 SMS
  });
}
