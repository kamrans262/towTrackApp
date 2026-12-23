import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:towtrackwhiz/Controller/Auth/auth_controller.dart';
import 'package:towtrackwhiz/Core/Routes/app_route.dart';

class ForgotPasswordController extends GetxController {
  final formKey = GlobalKey<FormState>();
  final emailController = TextEditingController();

  Future<void> sendCode() async {
    if (!(formKey.currentState?.validate() ?? false)) return;

    final email = emailController.text.trim().toLowerCase();
    final result = await Get.find<AuthController>().requestForgotPasswordCode(
      email: email,
    );
    if (result != null) {
      Get.toNamed(
        AppRoute.otpVerification,
        arguments: {'email': email, 'purpose': 'reset'},
      );
    }
  }

  void backToLogin() => Get.back();

  @override
  void onClose() {
    emailController.dispose();
    super.onClose();
  }
}
