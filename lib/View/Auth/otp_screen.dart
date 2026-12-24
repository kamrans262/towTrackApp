import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:towtrackwhiz/Controller/Auth/otp_controller.dart';
import 'package:towtrackwhiz/Core/Common/Widgets/towtrack_auth_widgets.dart';
import 'package:towtrackwhiz/Core/Constants/app_strings.dart';
import 'package:towtrackwhiz/Core/Theme/app_typography.dart';

class OtpScreen extends GetView<OtpController> {
  const OtpScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final subtitle = AppHeadings.otpSubTitle(controller.email);
    return TowTrackAuthPage(
      children: [
        TowTrackAuthHeader(title: '${AppHeadings.otpTitle}\n$subtitle'),
        SizedBox(height: 30.h),
        Form(
          key: controller.formKey,
          child: TowTrackAuthField(
            heading: 'Verification code',
            hintText: '000000',
            controller: controller.codeController,
            keyboardType: TextInputType.number,
            textInputAction: TextInputAction.done,
            validator: (value) {
              final code = value?.trim() ?? '';
              if (code.length != 6) return 'Enter the 6-digit code.';
              return null;
            },
          ),
        ),
        SizedBox(height: 22.h),
        TowTrackAuthButton(title: 'Verify code', onPressed: controller.verify),
        SizedBox(height: 14.h),
        Obx(
          () => Center(
            child: controller.secondsRemaining.value > 0
                ? Text(
                    'Resend code in ${controller.secondsRemaining.value}s',
                    style: TextStyle(
                      color: TowTrackAuthStyle.ink,
                      fontSize: AppTypography.bodySize.sp,
                    ),
                  )
                : TextButton(
                    onPressed: controller.resend,
                    child: Text(
                      controller.isResending.value ? 'Sending…' : 'Resend code',
                      style: TextStyle(
                        color: TowTrackAuthStyle.ink,
                        fontWeight: AppTypography.semibold,
                        fontSize: AppTypography.bodySize.sp,
                      ),
                    ),
                  ),
          ),
        ),
        SizedBox(height: 8.h),
        TowTrackAuthSwitch(
          prompt: '',
          action: '← Back',
          onTap: Get.back,
        ),
      ],
    );
  }
}
