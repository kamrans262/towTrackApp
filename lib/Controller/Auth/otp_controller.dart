import 'dart:async';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:towtrackwhiz/Controller/Auth/auth_controller.dart';
import 'package:towtrackwhiz/Core/Common/Widgets/toasts.dart';
import 'package:towtrackwhiz/Core/Constants/app_strings.dart';
import 'package:towtrackwhiz/Core/Routes/app_route.dart';
import 'package:towtrackwhiz/Model/Auth/auth_response_model.dart';

class OtpController extends GetxController {
  final formKey = GlobalKey<FormState>();
  final codeController = TextEditingController();
  final secondsRemaining = 60.obs;
  final isResending = false.obs;

  late final String email;
  late final String purpose;
  String? name;
  String? password;
  String? confirmPassword;
  String? deviceToken;
  Timer? _timer;

  bool get isSignup => purpose == 'signup';
  bool get canResend => secondsRemaining.value == 0 && !isResending.value;

  @override
  void onInit() {
    super.onInit();
    final arguments = (Get.arguments as Map?)?.cast<String, dynamic>() ?? {};
    email = (arguments['email'] ?? '').toString();
    purpose = (arguments['purpose'] ?? 'reset').toString();
    name = arguments['name']?.toString();
    password = arguments['password']?.toString();
    confirmPassword = arguments['confirmPassword']?.toString();
    deviceToken = arguments['deviceToken']?.toString();
    _startTimer();
  }

  void _startTimer() {
    _timer?.cancel();
    secondsRemaining.value = 60;
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (secondsRemaining.value <= 1) {
        secondsRemaining.value = 0;
        timer.cancel();
      } else {
        secondsRemaining.value--;
      }
    });
  }

  Future<void> verify() async {
    if (!(formKey.currentState?.validate() ?? false)) return;

    final result = await Get.find<AuthController>().verifyOtp(
      email: email,
      code: codeController.text.trim(),
      purpose: purpose,
      name: name,
      password: password,
      confirmPassword: confirmPassword,
      deviceToken: deviceToken,
    );
    if (result == null) return;

    if (isSignup) {
      final authResponse = AuthResponseModel.fromJson(result);
      if (authResponse.token != null && authResponse.user?.id != null) {
        final authController = Get.find<AuthController>();
        authController.setAuthInfo = authResponse;
        await GetStorage().write(
          GetStorageKeys.authInfo,
          authResponse.toJson(),
        );
        ToastAndDialog.showCustomSnackBar('Account created successfully.');
        Get.offAllNamed(AppRoute.dashboard);
      }
      return;
    }

    Get.toNamed(
      AppRoute.resetPassword,
      arguments: {'email': email, 'code': codeController.text.trim()},
    );
  }

  Future<void> resend() async {
    if (!canResend) return;
    isResending.value = true;

    final authController = Get.find<AuthController>();
    final result = isSignup
        ? await authController.requestSignupOtp(
            name: name ?? '',
            email: email,
            password: password ?? '',
            confirmPassword: confirmPassword ?? '',
          )
        : await authController.requestForgotPasswordCode(email: email);

    isResending.value = false;
    if (result != null) {
      codeController.clear();
      _startTimer();
      ToastAndDialog.showCustomSnackBar('A new verification code was sent.');
    }
  }

  @override
  void onClose() {
    _timer?.cancel();
    codeController.dispose();
    super.onClose();
  }
}
