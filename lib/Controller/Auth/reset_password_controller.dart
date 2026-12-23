import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:towtrackwhiz/Controller/Auth/auth_controller.dart';
import 'package:towtrackwhiz/Core/Routes/app_route.dart';

class ResetPasswordController extends GetxController {
  final formKey = GlobalKey<FormState>();
  final passwordController = TextEditingController();
  final confirmPasswordController = TextEditingController();
  final isPasswordVisible = false.obs;
  final isConfirmVisible = false.obs;

  late final String email;
  late final String code;

  @override
  void onInit() {
    super.onInit();
    final arguments = (Get.arguments as Map?)?.cast<String, dynamic>() ?? {};
    email = (arguments['email'] ?? '').toString();
    code = (arguments['code'] ?? '').toString();
  }

  void togglePasswordVisibility() {
    isPasswordVisible.value = !isPasswordVisible.value;
  }

  void toggleConfirmVisibility() {
    isConfirmVisible.value = !isConfirmVisible.value;
  }

  Future<void> reset() async {
    if (!(formKey.currentState?.validate() ?? false)) return;

    final result = await Get.find<AuthController>().resetPassword(
      email: email,
      code: code,
      password: passwordController.text,
      confirmPassword: confirmPasswordController.text,
    );
    if (result != null) {
      Get.snackbar(
        'Password updated',
        'You can now sign in with your new password.',
        snackPosition: SnackPosition.TOP,
      );
      Get.offAllNamed(AppRoute.loginScreen);
    }
  }

  @override
  void onClose() {
    passwordController.dispose();
    confirmPasswordController.dispose();
    super.onClose();
  }
}
