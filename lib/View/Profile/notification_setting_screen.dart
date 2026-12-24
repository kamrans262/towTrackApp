import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:towtrackwhiz/Controller/Dashboard/profile_controller.dart';
import 'package:towtrackwhiz/Core/Common/Widgets/base_scaffold.dart';
import 'package:towtrackwhiz/Core/Common/Widgets/common_app_bar.dart';
import 'package:towtrackwhiz/Core/Constants/app_strings.dart';
import 'package:towtrackwhiz/Core/Utils/app_colors.dart';
import 'package:towtrackwhiz/Core/Theme/app_typography.dart';

class NotificationSettingScreen extends GetView<ProfileController> {
  const NotificationSettingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BaseScaffold(
      appBar: profileSectionAppBar("Notification Settings"),
      body: Padding(
        padding: EdgeInsets.only(top: 8.h),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: double.infinity,
              padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 14.h),
              decoration: BoxDecoration(
                color: const Color(0xFFE9FAF8),
                borderRadius: BorderRadius.circular(16.r),
                border: Border(
                  left: BorderSide(color: AppColors.primary, width: 4.w),
                ),
              ),
              child: Row(
                children: [
                  Container(
                    width: 44.w,
                    height: 44.w,
                    decoration: BoxDecoration(
                      color: AppColors.white.withValues(alpha: 0.82),
                      shape: BoxShape.circle,
                    ),
                    alignment: Alignment.center,
                    child: Icon(
                      Icons.notifications_none_rounded,
                      color: AppColors.primary,
                      size: 25.sp,
                    ),
                  ),
                  SizedBox(width: 12.w),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          AppHeadings.notificationSetting,
                          style: TextStyle(
                            color: const Color(0xFF102C3E),
                            fontSize: AppTypography.cardTitleSize.sp,
                            fontWeight: AppTypography.bold,
                          ),
                        ),
                        4.verticalSpace,
                        Text(
                          Strings.availabilityOfNotification,
                          style: TextStyle(
                            color: const Color(0xFF536873),
                            fontSize: AppTypography.captionSize.sp,
                            fontWeight: AppTypography.regular,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Obx(
                    () => Switch(
                      padding: EdgeInsets.zero,
                      activeThumbColor: AppColors.white,
                      activeTrackColor: AppColors.primary,
                      inactiveThumbColor: AppColors.greyColor,
                      inactiveTrackColor:
                          AppColors.greyColor.withValues(alpha: 0.35),
                      value: controller.isNotificationEnabled.value,
                      onChanged: (value) {
                        controller.toggleNotify(value: value);
                      },
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
