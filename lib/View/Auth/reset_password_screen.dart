import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:towtrackwhiz/Controller/Auth/reset_password_controller.dart';
import 'package:towtrackwhiz/Core/Common/Widgets/towtrack_auth_widgets.dart';
import 'package:towtrackwhiz/Core/Common/validation_helper.dart';
import 'package:towtrackwhiz/Core/Constants/app_strings.dart';
import 'package:towtrackwhiz/Core/Routes/app_route.dart';

class ResetPasswordScreen extends GetView<ResetPasswordController> {
  const ResetPasswordScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return TowTrackAuthPage(
      children: [
        TowTrackAuthHeader(
          title: '${AppHeadings.resetPassTitle}\n${AppHeadings.resetPassSubTitle}',
        ),
        SizedBox(height: 28.h),
        Form(
          key: controller.formKey,
          child: Column(
            children: [
              Obx(
                () => TowTrackAuthField(
                  heading: AppHeadings.password,
                  hintText: '**********',
                  controller: controller.passwordController,
                  obscureText: !controller.isPasswordVisible.value,
                  onVisibilityPressed: controller.togglePasswordVisibility,
                  validator: ValidationHelper.validatePassword,
                  autofillHints: const [AutofillHints.newPassword],
                ),
              ),
              SizedBox(height: 12.h),
              Obx(
                () => TowTrackAuthField(
                  heading: AppHeadings.confirmPassword,
                  hintText: '**********',
                  controller: controller.confirmPasswordController,
                  obscureText: !controller.isConfirmVisible.value,
                  onVisibilityPressed: controller.toggleConfirmVisibility,
                  validator: (value) => ValidationHelper.validateConfirmPassword(
                    controller.passwordController.text,
                    value,
                  ),
                  textInputAction: TextInputAction.done,
                  autofillHints: const [AutofillHints.newPassword],
                ),
              ),
            ],
          ),
        ),
        SizedBox(height: 22.h),
        TowTrackAuthButton(title: 'Update password', onPressed: controller.reset),
        SizedBox(height: 12.h),
        TowTrackAuthSwitch(
          prompt: '',
          action: '← Back to Sign In',
          onTap: () => Get.offAllNamed(AppRoute.loginScreen),
        ),
      ],
    );
  }
}
