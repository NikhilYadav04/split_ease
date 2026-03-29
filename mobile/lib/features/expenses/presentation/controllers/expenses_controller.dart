import 'package:get/get.dart';
import '../../../../core/network/api_exception.dart';
import '../../../../core/utils/snackbar_utils.dart';
import '../../../expenses/data/repositories/expenses_repository_impl.dart';
import '../../../rooms/presentation/controllers/rooms_controller.dart';

class ExpensesController extends GetxController {
  final _repo = ExpensesRepositoryImpl();

  final isSubmitting = false.obs;

  Future<void> updateExpense({
    required String roomId,
    required String expenseId,
    required String name,
    required String category,
    required double amount,
    required String paidById,
    required String splitType,
    required List<Map<String, dynamic>> participants,
  }) async {
    isSubmitting.value = true;
    try {
      await _repo.updateExpense(
        roomId: roomId,
        expenseId: expenseId,
        name: name,
        category: category,
        amount: amount,
        paidById: paidById,
        splitType: splitType,
        participants: participants,
      );
      Get.find<RoomsController>().fetchExpenses(roomId);
      Get.back(); // close add_expense_screen
      Get.back(); // close expense_detail_screen
    } on ApiException catch (e) {
      showErrorSnackbar(e.message);
    } finally {
      isSubmitting.value = false;
    }
  }

  Future<void> addExpense({
    required String roomId,
    required String name,
    required String category,
    required double amount,
    required String paidById,
    required String splitType,
    required List<Map<String, dynamic>> participants,
    String? description,
  }) async {
    isSubmitting.value = true;
    try {
      await _repo.addExpense(
        roomId: roomId,
        name: name,
        category: category,
        amount: amount,
        paidById: paidById,
        splitType: splitType,
        participants: participants,
        description: description,
      );
      Get.find<RoomsController>().fetchExpenses(roomId);
      Get.back();
    } on ApiException catch (e) {
      showErrorSnackbar(e.message);
    } finally {
      isSubmitting.value = false;
    }
  }
}
