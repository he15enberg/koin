import 'package:flutter/widgets.dart';
import 'package:get/get.dart';
import 'package:koin/data/models/read_models.dart';
import 'package:koin/data/repositories/transaction_repository.dart';

/// One transaction, live, with the edits the detail screen offers today (notes, counted in totals).
class TransactionDetailController extends GetxController {
  TransactionDetailController(this.id);

  final String id;
  final _repo = Get.find<TransactionRepository>();

  final Rxn<TransactionView> view = Rxn<TransactionView>();
  final RxInt visits = 0.obs;
  final notesController = TextEditingController();
  bool _notesLoaded = false;

  @override
  void onInit() {
    super.onInit();
    view.bindStream(
      _repo.watchById(id).map((v) {
        if (v != null && !_notesLoaded) {
          notesController.text = v.row.notes ?? '';
          _notesLoaded = true;
        }
        return v;
      }),
    );
    _repo.visitCount(id).then((n) => visits.value = n);
  }

  Future<void> saveNotes() => _repo.setNotes(id, notesController.text);

  /// "Expense" switch: on = counted in totals.
  Future<void> setCounted({required bool counted}) =>
      _repo.setExcluded(id, excluded: !counted);

  @override
  void onClose() {
    notesController.dispose();
    super.onClose();
  }
}
