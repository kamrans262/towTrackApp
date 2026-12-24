import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:towtrackwhiz/Controller/Auth/sign_up_controller.dart';
import 'package:towtrackwhiz/Core/Common/Widgets/towtrack_auth_widgets.dart';
import 'package:towtrackwhiz/Core/Common/validation_helper.dart';
import 'package:towtrackwhiz/Core/Constants/app_strings.dart';
import 'package:towtrackwhiz/Core/Theme/app_typography.dart';

class SignUpScreen extends GetView<SignUpController> {
  const SignUpScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return TowTrackAuthPage(
      children: [
        TowTrackAuthHeader(title: AppHeadings.signUpTitle),
        SizedBox(height: 22.h),
        Form(
          key: controller.signUpFormKey,
          child: AutofillGroup(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                TowTrackAuthField(
                  heading: AppHeadings.name,
                  hintText: Strings.enterNameHere,
                  controller: controller.nameController,
                  validator: (value) => ValidationHelper.validateName(value, 'Name'),
                  autofillHints: const [AutofillHints.name],
                ),
                SizedBox(height: 10.h),
                TowTrackAuthField(
                  heading: AppHeadings.email,
                  hintText: Strings.enterEmailHere,
                  controller: controller.emailController,
                  validator: ValidationHelper.validateEmail,
                  keyboardType: TextInputType.emailAddress,
                  autofillHints: const [AutofillHints.email],
                ),
                SizedBox(height: 10.h),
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
                SizedBox(height: 10.h),
                Obx(
                  () => TowTrackAuthField(
                    heading: AppHeadings.confirmPassword,
                    hintText: '**********',
                    controller: controller.passwordConfirmController,
                    obscureText: !controller.isConfirmVisible.value,
                    onVisibilityPressed: controller.togglePasswordVisibility,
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
        ),
        SizedBox(height: 22.h),
        TowTrackAuthButton(title: ActionText.singUp, onPressed: controller.signUp),
        SizedBox(height: 17.h),
        Row(
          children: [
            const Expanded(child: Divider()),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 12.w),
              child: Text(Strings.orContinueWithText, style: TextStyle(fontSize: AppTypography.supportingSize.sp)),
            ),
            const Expanded(child: Divider()),
          ],
        ),
        SizedBox(height: 12.h),
        TowTrackSocialButtons(
          onGoogle: controller.signInWithGoogle,
          onApple: controller.signInWithApple,
        ),
        SizedBox(height: 8.h),
        TowTrackAuthSwitch(
          prompt: Strings.haveAnAccount,
          action: ActionText.signIn,
          onTap: controller.loginPage,
        ),
      ],
    );
  }
}
