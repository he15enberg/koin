import 'package:another_telephony/telephony.dart' as tel;
import 'package:koin_engine/koin_engine.dart';

import 'background_sms_handler.dart';

/// Where SMS come from. The rest of the app never sees the plugin.
abstract interface class SmsSource {
  /// Inbox SMS, oldest first; only those received after [sinceMs] when given.
  Future<List<Sms>> readInbox({int? sinceMs});

  /// Starts delivering new SMS: [onSms] while the app is open, [onBackgroundSms] when it isn't.
  /// Calling it again replaces the foreground callback (there is only ever one listener).
  void listen(void Function(Sms sms) onSms);
}

/// [SmsSource] backed by `another_telephony` (inbox query + live receive + headless background handler).
class TelephonySmsSource implements SmsSource {
  TelephonySmsSource([tel.Telephony? telephony])
    : _telephony = telephony ?? tel.Telephony.instance;

  final tel.Telephony _telephony;

  static const _columns = [
    tel.SmsColumn.ADDRESS,
    tel.SmsColumn.BODY,
    tel.SmsColumn.DATE,
  ];

  @override
  Future<List<Sms>> readInbox({int? sinceMs}) async {
    final rows = await _telephony.getInboxSms(
      columns: _columns,
      filter: sinceMs == null
          ? null
          : tel.SmsFilter.where(tel.SmsColumn.DATE).greaterThan('$sinceMs'),
      sortOrder: [tel.OrderBy(tel.SmsColumn.DATE, sort: tel.Sort.ASC)],
    );
    return [for (final m in rows) ?toSms(m)];
  }

  @override
  void listen(void Function(Sms sms) onSms) => _telephony.listenIncomingSms(
    onNewMessage: (m) {
      final s = toSms(m);
      if (s != null) onSms(s);
    },
    onBackgroundMessage: onBackgroundSms,
  );

  /// Plugin message -> engine [Sms]. Null when sender or body is missing.
  static Sms? toSms(tel.SmsMessage m) {
    final sender = m.address, body = m.body;
    if (sender == null || body == null || body.isEmpty) return null;
    return Sms(
      body: body,
      sender: sender,
      timestampMs: m.date ?? DateTime.now().millisecondsSinceEpoch,
    );
  }
}
