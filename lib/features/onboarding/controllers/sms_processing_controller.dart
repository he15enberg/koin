import 'package:get/get.dart';
import 'package:koin/data/services/settings_service.dart';
import 'package:koin/ingestion/ingestion_service.dart';
import 'package:koin/ingestion/sms_ingestor.dart';
import 'package:koin/utils/logging/logger.dart';
import 'package:permission_handler/permission_handler.dart';

/// First-run SMS import for the loader screen.
class SmsProcessingController extends GetxController {
  static SmsProcessingController get instance => Get.find();

  final RxBool isLoading = false.obs;
  final RxString loadingMessage = ''.obs;
  final RxDouble progress = 0.0.obs;
  final RxBool isProcessingComplete = false.obs;
  final RxInt transactionsFound = 0.obs;

  Future<void> processSmsMessages() async {
    if (isLoading.value) return;
    isLoading.value = true;
    progress.value = 0;
    try {
      if (!(await Permission.sms.request()).isGranted) {
        _showError('SMS permission is needed to read bank messages');
        return;
      }
      final ingestion = IngestionService.instance;
      final sub = ingestion.progress.listen(_onProgress);
      final report = await ingestion.importInbox();
      await sub.cancel();

      await SettingsService.instance.update(
        (s) => s.copyWith(smsImportCompleted: true),
      );
      ingestion.startLive();

      transactionsFound.value = report.transactions;
      progress.value = 1;
      loadingMessage.value = 'Found ${report.transactions} transactions';
      isProcessingComplete.value = true;
    } catch (e, st) {
      AppLogger.error('SMS import failed', e, st);
      _showError(
        'Something went wrong while reading your SMS. Please try again.',
      );
    } finally {
      isLoading.value = false;
    }
  }

  void _onProgress(IngestProgress? p) {
    if (p == null) return;
    switch (p.phase) {
      case IngestPhase.reading:
        progress.value = 0.05;
        loadingMessage.value = 'Reading your SMS…';
      case IngestPhase.parsing:
        progress.value = 0.1 + 0.7 * (p.fraction ?? 0);
        loadingMessage.value = 'Finding transactions (${p.done}/${p.total})…';
      case IngestPhase.reconciling:
        progress.value = 0.85;
        loadingMessage.value = 'Removing duplicates…';
      case IngestPhase.saving:
        progress.value = 0.95;
        loadingMessage.value = 'Saving securely…';
      case IngestPhase.done:
        progress.value = 1;
    }
  }

  void _showError(String message) {
    loadingMessage.value = message;
    progress.value = 0;
  }
}
