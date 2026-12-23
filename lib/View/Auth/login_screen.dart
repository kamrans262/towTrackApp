import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:towtrackwhiz/Controller/Auth/login_controller.dart';
import 'package:towtrackwhiz/Core/Common/Widgets/app_web_view.dart';
import 'package:towtrackwhiz/Core/Common/Widgets/towtrack_auth_widgets.dart';
import 'package:towtrackwhiz/Core/Common/validation_helper.dart';
import 'package:towtrackwhiz/Core/Constants/app_strings.dart';
import 'package:towtrackwhiz/Core/Utils/app_colors.dart';

class LoginScreen extends GetView<LoginController> {
  const LoginScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return TowTrackAuthPage(
      children: [
        TowTrackAuthHeader(title: AppHeadings.signInTitle),
        SizedBox(height: 32.h),
        Form(
          key: controller.loginFormKey,
          child: AutofillGroup(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                TowTrackAuthField(
                  heading: AppHeadings.email,
                  hintText: Strings.enterEmailHere,
                  controller: controller.emailController,
                  validator: ValidationHelper.validateEmail,
                  keyboardType: TextInputType.emailAddress,
                  autofillHints: const [AutofillHints.email],
                ),
                SizedBox(height: 14.h),
                Obx(
                  () => TowTrackAuthField(
                    heading: AppHeadings.password,
                    hintText: '**********',
                    controller: controller.passwordController,
                    obscureText: !controller.isPasswordVisible.value,
                    onVisibilityPressed: controller.togglePasswordVisibility,
                    validator: ValidationHelper.validatePassword,
                    textInputAction: TextInputAction.done,
                    autofillHints: const [AutofillHints.password],
                  ),
                ),
              ],
            ),
          ),
        ),
        Align(
          alignment: Alignment.centerRight,
          child: TextButton(
            onPressed: () {
              Get.to(
                () => AppWebView(
                  fileUrl: 'https://towtrack.devdioxide.com/forgot-password',
                  barTitle: AppHeadings.forgetPassTitle,
                ),
              );
            },
            child: Text(AppHeadings.forgetPassBtnTitle),
          ),
        ),
        SizedBox(height: 14.h),
        TowTrackAuthButton(title: ActionText.signIn, onPressed: controller.login),
        SizedBox(height: 25.h),
        Row(
          children: [
            const Expanded(child: Divider(color: AppColors.lightGreyColor)),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 12.w),
              child: Text(
                Strings.orContinueWithText,
                style: TextStyle(fontSize: 12.sp, color: AppColors.hintColor),
              ),
            ),
            const Expanded(child: Divider(color: AppColors.lightGreyColor)),
          ],
        ),
        SizedBox(height: 15.h),
        TowTrackSocialButtons(
          onGoogle: controller.signInWithGoogle,
          onApple: controller.signInWithApple,
        ),
        SizedBox(height: 16.h),
        TowTrackAuthSwitch(
          prompt: Strings.dontHaveAccount,
          action: ActionText.singUp,
          onTap: controller.signUp,
        ),
      ],
    );
  }
}
