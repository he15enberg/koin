// services/sms_listener_service.dart
import 'package:easy_sms_receiver/easy_sms_receiver.dart';
import 'package:koin/data/local/repositories/transaction_repository.dart';
import 'package:koin/services/sms_engine/bank_directory.dart';
import 'package:koin/services/sms_engine/sms_parser.dart';
import 'package:koin/services/sms_engine/sms_transaction_model.dart';
import 'package:koin/utils/logging/logger.dart';
import 'package:permission_handler/permission_handler.dart';

class SmsListenerService {
  static final EasySmsReceiver _receiver = EasySmsReceiver.instance;
  static bool _isListening = false;

  static Future<bool> initialize() async {
    try {
      if (_isListening) {
        AppLogger.debug('SMS listener already active');
        return true;
      }

      final permissionStatus = await Permission.sms.request();
      if (!permissionStatus.isGranted) {
        AppLogger.error('SMS permission denied');
        return false;
      }

      _receiver.listenIncomingSms(
        onNewMessage: (message) async {
          await _processSms(message);
        },
      );

      _isListening = true;
      AppLogger.debug('SMS listener initialized successfully');
      return true;
    } catch (e) {
      AppLogger.error('Error initializing SMS listener: $e');
      return false;
    }
  }

  static Future<void> _processSms(dynamic message) async {
    try {
      final sender = message.address ?? '';
      final bankCodes = BankDirectory.getBankCodes();

      if (bankCodes.any(
        (code) => sender.toUpperCase().contains(code.toUpperCase()),
      )) {
        final transaction = SmsParser.parseTransaction(message);
        if (transaction != null) {
          await TransactionRepository.instance.saveTransaction(
            SmsTransactionModel.toTransactionModel(transaction),
          );
          AppLogger.debug('Transaction saved: ${transaction.merchantName}');
        }
      }
    } catch (e) {
      AppLogger.error('Error processing SMS: $e');
    }
  }

  static void stopListening() {
    _receiver.stopListenIncomingSms();
    _isListening = false;
  }

  static bool get isListening => _isListening;
}
