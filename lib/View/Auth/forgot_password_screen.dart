import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:towtrackwhiz/Controller/Auth/forgot_password_controller.dart';
import 'package:towtrackwhiz/Core/Common/Widgets/towtrack_auth_widgets.dart';
import 'package:towtrackwhiz/Core/Common/validation_helper.dart';
import 'package:towtrackwhiz/Core/Constants/app_strings.dart';

class ForgotPasswordScreen extends GetView<ForgotPasswordController> {
  const ForgotPasswordScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return TowTrackAuthPage(
      children: [
        TowTrackAuthHeader(
          title: '${AppHeadings.forgetPassTitle}\n${AppHeadings.forgetPassSubTitle}',
        ),
        SizedBox(height: 30.h),
        Form(
          key: controller.formKey,
          child: TowTrackAuthField(
            heading: AppHeadings.email,
            hintText: Strings.enterEmailHere,
            controller: controller.emailController,
            validator: ValidationHelper.validateEmail,
            keyboardType: TextInputType.emailAddress,
            textInputAction: TextInputAction.done,
            autofillHints: const [AutofillHints.email],
          ),
        ),
        SizedBox(height: 22.h),
        TowTrackAuthButton(
          title: 'Send verification code',
          onPressed: controller.sendCode,
        ),
        SizedBox(height: 12.h),
        TowTrackAuthSwitch(
          prompt: '',
          action: '← Back to Sign In',
          onTap: controller.backToLogin,
        ),
      ],
    );
  }
}
