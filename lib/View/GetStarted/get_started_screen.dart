import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:towtrackwhiz/Core/Common/Widgets/app_button.dart';
import 'package:towtrackwhiz/Core/Common/Widgets/towtrack_auth_widgets.dart';
import 'package:towtrackwhiz/Core/Constants/app_strings.dart';
import 'package:towtrackwhiz/Core/Routes/app_route.dart';
import 'package:towtrackwhiz/Core/Utils/app_colors.dart';

class GetStartedScreen extends StatelessWidget {
  const GetStartedScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return TowTrackAuthPage(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Column(
          children: [
            SizedBox(height: 28.h),
            Image.asset(
              ImgPath.appLogo,
              width: 235.w,
              fit: BoxFit.contain,
              semanticLabel: AppInfo.appTitle,
            ),
            SizedBox(height: 26.h),
            Text(
              AppHeadings.letGetStarted,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 29.sp,
                letterSpacing: -0.8,
                fontWeight: FontWeight.w800,
                color: TowTrackAuthStyle.ink,
              ),
            ),
            SizedBox(height: 10.h),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(width: 32.w, height: 2, color: AppColors.primary),
                SizedBox(width: 6.w),
                CircleAvatar(
                  radius: 4.r,
                  backgroundColor: TowTrackAuthStyle.yellow,
                ),
              ],
            ),
          ],
        ),
        Padding(
          padding: EdgeInsets.symmetric(vertical: 22.h),
          child: SizedBox(
            width: double.infinity,
            height: 255.h,
            child: Image.asset(
              ImgPath.towTruckCarGif,
              fit: BoxFit.contain,
              filterQuality: FilterQuality.high,
            ),
          ),
        ),
        Column(
          children: [
            TowTrackAuthButton(
              title: ActionText.signIn,
              onPressed: () => Get.toNamed(AppRoute.loginScreen),
            ),
            SizedBox(height: 12.h),
            AppButton(
              onPressed: () => Get.toNamed(AppRoute.signUpScreen),
              title: ActionText.singUp,
              height: 48.h,
              cornerRadius: 14.r,
              isOutlined: true,
              btnColor: AppColors.primary,
              textColor: TowTrackAuthStyle.ink,
            ),
            SizedBox(height: 12.h),
          ],
        ),
      ],
    );
  }
}
