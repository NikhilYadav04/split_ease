import 'package:get/get.dart';
import '../../../../core/network/api_exception.dart';
import '../../../../core/network/auth_service.dart';
import '../../../../core/utils/app_routes.dart';
import '../../../../core/utils/snackbar_utils.dart';
import '../../../auth/data/repositories/auth_repository_impl.dart';

class AuthController extends GetxController {
  final _repo = AuthRepositoryImpl();

  final isLoading = false.obs;

  // ── Login ────────────────────────────────────────────────────────────────────

  Future<void> login(String email, String password) async {
    isLoading.value = true;
    try {
      await _repo.login(email, password);
      Get.offAllNamed(AppRoutes.main);
    } on ApiException catch (e) {
      showErrorSnackbar(e.message);
    } finally {
      isLoading.value = false;
    }
  }

  // ── Register ─────────────────────────────────────────────────────────────────

  Future<void> register(String name, String email, String password) async {
    isLoading.value = true;
    try {
      await _repo.register(name, email, password);
      Get.offAllNamed(AppRoutes.main);
    } on ApiException catch (e) {
      showErrorSnackbar(e.message);
    } finally {
      isLoading.value = false;
    }
  }

  // ── Logout ───────────────────────────────────────────────────────────────────

  Future<void> logout() async {
    await AuthService.instance.clearAll();
    Get.offAllNamed(AppRoutes.login);
  }

  // ── Error snackbar ───────────────────────────────────────────────────────────

}
