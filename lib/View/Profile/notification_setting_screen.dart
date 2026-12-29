import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:towtrackwhiz/Controller/Dashboard/profile_controller.dart';
import 'package:towtrackwhiz/Core/Common/Widgets/base_scaffold.dart';
import 'package:towtrackwhiz/Core/Common/Widgets/common_app_bar.dart';
import 'package:towtrackwhiz/Core/Constants/app_strings.dart';
import 'package:towtrackwhiz/Core/Utils/app_colors.dart';
import 'package:towtrackwhiz/Core/Theme/app_typography.dart';

class NotificationSettingScreen extends StatefulWidget {
  const NotificationSettingScreen({super.key});

  @override
  State<NotificationSettingScreen> createState() =>
      _NotificationSettingScreenState();
}

class _NotificationSettingScreenState extends State<NotificationSettingScreen>
    with WidgetsBindingObserver {
  late final ProfileController controller;

  @override
  void initState() {
    super.initState();
    controller = Get.find<ProfileController>();
    WidgetsBinding.instance.addObserver(this);
    controller.refreshNotificationPermission();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      controller.refreshNotificationPermission();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BaseScaffold(
      appBar: profileSectionAppBar('Notification Settings'),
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
            SizedBox(height: 12.h),
            _buildDevicePermissionCard(),
          ],
        ),
      ),
    );
  }

  Widget _buildDevicePermissionCard() {
    return Obx(() {
      final loading = controller.isNotificationPermissionLoading.value;
      final allowed = controller.isDeviceNotificationPermissionGranted.value;
      final permanentlyDenied =
          controller.isNotificationPermissionPermanentlyDenied.value;

      return Container(
        width: double.infinity,
        padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 13.h),
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(16.r),
          border: Border.all(color: AppColors.primary.withValues(alpha: 0.2)),
          boxShadow: [
            BoxShadow(
              color: AppColors.primary.withValues(alpha: 0.07),
              blurRadius: 12.r,
              offset: Offset(0, 4.h),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 40.w,
                  height: 40.w,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: AppColors.lightPrimary,
                    borderRadius: BorderRadius.circular(13.r),
                  ),
                  child: Icon(
                    Icons.phone_iphone_rounded,
                    color: AppColors.primary,
                    size: 21.sp,
                  ),
                ),
                SizedBox(width: 10.w),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Device notifications',
                        style: TextStyle(
                          color: const Color(0xFF102C3E),
                          fontSize: AppTypography.supportingSize.sp,
                          fontWeight: AppTypography.bold,
                        ),
                      ),
                      SizedBox(height: 3.h),
                      Text(
                        loading
                            ? 'Checking permission…'
                            : allowed
                                ? 'Allowed on this device'
                                : permanentlyDenied
                                    ? 'Blocked in device settings'
                                    : 'Permission is not enabled',
                        style: TextStyle(
                          color: loading
                              ? AppColors.hintColor
                              : allowed
                                  ? AppColors.greenColor
                                  : AppColors.redColor,
                          fontSize: AppTypography.captionSize.sp,
                        ),
                      ),
                    ],
                  ),
                ),
                if (loading)
                  SizedBox(
                    width: 17.w,
                    height: 17.w,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: AppColors.primary,
                    ),
                  )
                else
                  Icon(
                    allowed
                        ? Icons.check_circle_rounded
                        : Icons.error_outline_rounded,
                    color:
                        allowed ? AppColors.greenColor : AppColors.redColor,
                    size: 21.sp,
                  ),
              ],
            ),
            if (!allowed) ...[
              SizedBox(height: 8.h),
              Text(
                'Enable device notifications to receive TowTrackWhiz alerts.',
                style: TextStyle(
                  color: const Color(0xFF536873),
                  fontSize: AppTypography.captionSize.sp,
                  height: 1.35,
                ),
              ),
              Align(
                alignment: Alignment.centerRight,
                child: TextButton.icon(
                  onPressed: loading
                      ? null
                      : permanentlyDenied
                          ? controller.openNotificationAppSettings
                          : controller.requestNotificationPermission,
                  icon: Icon(
                    permanentlyDenied
                        ? Icons.settings_outlined
                        : Icons.notifications_active_outlined,
                    color: AppColors.primary,
                    size: 18.sp,
                  ),
                  label: Text(
                    permanentlyDenied ? 'Open Settings' : 'Allow notifications',
                    style: TextStyle(
                      color: AppColors.primary,
                      fontSize: AppTypography.captionSize.sp,
                      fontWeight: AppTypography.semibold,
                    ),
                  ),
                ),
              ),
            ],
          ],
        ),
      );
    });
  }
}
