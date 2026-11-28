import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:campus_navigator/controllers/auth_controller.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('AuthController Tests', () {
    late AuthController authController;

    setUp(() {
      SharedPreferences.setMockInitialValues({});
      Get.testMode = true; // Important for GetX routing in tests
      authController = AuthController();
      Get.put(authController);
    });

    tearDown(() {
      Get.delete<AuthController>();
    });

    test('Initial state is correct', () {
      expect(authController.currentRole.value, UserRole.none);
      expect(authController.selectedLoginMode.value, null);
      expect(authController.isLoading.value, false);
      expect(authController.errorMessage.value, '');
    });

    test('selectLoginMode updates mode', () {
      authController.selectLoginMode(UserRole.visitor);
      expect(authController.selectedLoginMode.value, UserRole.visitor);
    });

    test('verifyCredentials with correct fallback visitor sets role to visitor', () async {
      authController.selectLoginMode(UserRole.visitor);
      final result = await authController.verifyCredentials('user', 'user123');
      expect(result, true);
      expect(authController.currentRole.value, UserRole.visitor);
      expect(authController.errorMessage.value, '');
    });

    test('verifyCredentials with correct fallback admin sets role to admin', () async {
      authController.selectLoginMode(UserRole.admin);
      final result = await authController.verifyCredentials('admin', 'admin123');
      expect(result, true);
      expect(authController.currentRole.value, UserRole.admin);
      expect(authController.errorMessage.value, '');
    });

    test('verifyCredentials with incorrect credentials sets error message', () async {
      authController.selectLoginMode(UserRole.admin);
      final result = await authController.verifyCredentials('wrong', 'wrong');
      expect(result, false);
      expect(authController.currentRole.value, UserRole.none);
      expect(authController.errorMessage.value.isNotEmpty, true);
    });

    test('logout resets role to none and mode to null', () async {
      authController.currentRole.value = UserRole.admin;
      authController.selectedLoginMode.value = UserRole.admin;
      await authController.logout();
      expect(authController.currentRole.value, UserRole.none);
      expect(authController.selectedLoginMode.value, null);
    });
  });
}
