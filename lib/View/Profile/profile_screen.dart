import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:towtrackwhiz/Controller/Dashboard/profile_controller.dart';
import 'package:towtrackwhiz/Core/Constants/app_strings.dart';
import 'package:towtrackwhiz/Core/Routes/app_route.dart';
import 'package:towtrackwhiz/Core/Utils/app_colors.dart';
import 'package:towtrackwhiz/View/Common/earning_progress_card.dart';
import 'package:towtrackwhiz/Core/Theme/app_typography.dart';

class ProfileScreen extends GetView<ProfileController> {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.primary,
      child: RefreshIndicator(
        backgroundColor: AppColors.white,
        color: AppColors.primary,
        onRefresh: () => controller.firstApiCall(),
        child: Obx(() {
          if (controller.isProfileLoading.value) {
            return Center(
              child: CircularProgressIndicator(color: AppColors.white),
            );
          }
          return SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            child: Column(
              children: [
                24.verticalSpace,
                GestureDetector(
                  onTap: () => Get.toNamed(AppRoute.accountSettingsScreen),
                  child: Container(
                    height: 120.w,
                    width: 120.w,
                    decoration: BoxDecoration(
                      color: AppColors.secondary,
                      shape: BoxShape.circle,
                      image:
                          controller.currentUser.value.avatar == null
                              ? null
                              : DecorationImage(
                                fit: BoxFit.fitWidth,
                                image: NetworkImage(
                                  controller.currentUser.value.avatar!,
                                ),
                              ),
                    ),
                    child:
                        controller.currentUser.value.avatar == null
                            ? Center(
                              child: Icon(
                                Icons.person,
                                size: 100.w,
                                color: AppColors.white,
                              ),
                            )
                            : null,
                  ),
                ),
                10.verticalSpace,
                Text(
                  controller.currentUser.value.name ?? "",
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: AppColors.white,
                    fontSize: AppTypography.pageTitleSize.sp,
                    fontWeight: AppTypography.bold,
                  ),
                ),
                Text(
                  controller.currentUser.value.email ?? "",
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: AppColors.white.withValues(alpha: 0.84),
                    fontSize: AppTypography.bodySize.sp,
                    fontWeight: AppTypography.regular,
                  ),
                ),
                Text(
                  "${Strings.memberSince} ${DateFormat("MMM yyyy").format(DateTime.parse(controller.currentUser.value.createdAt!))}",
                  style: TextStyle(
                    color: AppColors.white.withValues(alpha: 0.7),
                    fontSize: AppTypography.captionSize.sp,
                    fontWeight: AppTypography.regular,
                  ),
                ),
                24.verticalSpace,
                Container(
                  width: double.infinity,
                  padding: EdgeInsets.fromLTRB(16.w, 20.h, 16.w, 24.h),
                  decoration: BoxDecoration(
                    color: AppColors.white,
                    borderRadius: BorderRadius.only(
                      topLeft: Radius.circular(28.r),
                      topRight: Radius.circular(28.r),
                    ),
                  ),
                  child: Column(
                    children: [
                      if (controller.analyticsResModel.value.totalVehicles != null)
                        Row(
                          spacing: 8.w,
                          children: [
                            SelectionCard(
                              icon: ImgPath.alertIcon,
                              title: Strings.alertsReported,
                              value:
                                  "${controller.analyticsResModel.value.totalAlerts}",
                              bgColor: AppColors.lightPrimary,
                              onTap: controller.getMyAlertList,
                            ),
                            SelectionCard(
                              icon: ImgPath.verifyBadge,
                              title: Strings.verified,
                              value:
                                  "${controller.analyticsResModel.value.verifiedAlerts}",
                              bgColor: AppColors.lightPrimary,
                            ),
                            SelectionCard(
                              icon: ImgPath.myVehicleIcon,
                              title: Strings.carsRegistered,
                              value:
                                  "${controller.analyticsResModel.value.totalVehicles}",
                              bgColor: AppColors.lightPrimary,
                            ),
                          ],
                        ),
                      10.verticalSpace,
                      Container(
                        padding: EdgeInsets.all(12.w),
                        decoration: BoxDecoration(
                          color: AppColors.lightYellowColor,
                          borderRadius: BorderRadius.circular(16.r),
                          border: Border(
                            left: BorderSide(
                              color: AppColors.yellowColor,
                              width: 4.w,
                            ),
                          ),
                        ),
                        child: Row(
                          spacing: 10.w,
                          children: [
                            Image.asset(
                              ImgPath.badgeIcon,
                              height: 30.w,
                              width: 30.w,
                              color: AppColors.yellowColor,
                            ),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    controller.currentUser.value.verifiedLevel ??
                                        "New Whiz",
                                    style: TextStyle(
                                      color: const Color(0xFF102C3E),
                                      fontSize: AppTypography.cardTitleSize.sp,
                                      fontWeight: AppTypography.bold,
                                    ),
                                  ),
                                  Text(
                                    "${Strings.youHaveHelpedVerify} ${int.parse(controller.currentUser.value.totalVerifiedCount ?? "0") > 0 ? controller.currentUser.value.totalVerifiedCount : 0} ${Strings.communityAlerts}",
                                    style: TextStyle(
                                      color: AppColors.hintColor,
                                      fontSize: AppTypography.eyebrowSize.sp,
                                      fontWeight: AppTypography.regular,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Container(
                              height: 32.h,
                              padding: EdgeInsets.symmetric(horizontal: 10.w),
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                color: AppColors.yellowColor,
                                borderRadius: BorderRadius.circular(20.r),
                              ),
                              child: Text(
                                "${Strings.level} ${(controller.currentUser.value.verifiedLevel ?? "New Whiz").levelVerificationCount}",
                                style: TextStyle(
                                  color: const Color(0xFF8A5A00),
                                  fontSize: AppTypography.bodySize.sp,
                                  fontWeight: AppTypography.semibold,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      10.verticalSpace,
                      EarningProgressCard(),
                      10.verticalSpace,
                      _menuTile(
                        ImgPath.myVehicleIcon,
                        AppHeadings.myVehicles,
                        onTap: () => controller.getVehicleList(),
                      ),
                      _menuTile(
                        ImgPath.notificationIcon,
                        AppHeadings.notificationSettings,
                        onTap: () => Get.toNamed(AppRoute.notificationSettingScreen),
                      ),
                      _menuTile(
                        ImgPath.settingIcon,
                        AppHeadings.accountSettings,
                        onTap: () => Get.toNamed(AppRoute.accountSettingsScreen),
                      ),
                      _menuTile(
                        ImgPath.payMethodIcon,
                        AppHeadings.payoutMethod,
                        onTap: controller.goToPayOut,
                      ),
                      18.verticalSpace,
                      _menuTile(
                        ImgPath.logoutIcon,
                        ActionText.logout,
                        color: Colors.red,
                        onTap: controller.authController?.logout,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        }),
      ),
    );
  }

  Widget _menuTile(
    String icon,
    String title, {
    Function()? onTap,
    Color color = AppColors.primary,
  }) {
    final isDestructive = color == Colors.red;
    final accentColor = isDestructive ? Colors.red : AppColors.primary;
    final cardColor =
        isDestructive ? const Color(0xFFFFF1F1) : const Color(0xFFE9FAF8);

    return Container(
      margin: EdgeInsets.only(bottom: 10.h),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(16.r),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(16.r),
          child: Ink(
            padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 10.h),
            decoration: BoxDecoration(
              color: cardColor,
              borderRadius: BorderRadius.circular(16.r),
              border: Border(
                left: BorderSide(color: accentColor, width: 4.w),
              ),
            ),
            child: Row(
              children: [
                Container(
                  width: 36.w,
                  height: 36.w,
                  decoration: BoxDecoration(
                    color: AppColors.white.withValues(alpha: 0.78),
                    shape: BoxShape.circle,
                  ),
                  alignment: Alignment.center,
                  child: Image.asset(
                    icon,
                    color: accentColor,
                    height: 20.w,
                    width: 20.w,
                  ),
                ),
                SizedBox(width: 11.w),
                Expanded(
                  child: Text(
                    title,
                    style: TextStyle(
                      color: isDestructive
                          ? Colors.red
                          : const Color(0xFF102C3E),
                      fontSize: AppTypography.bodySize.sp,
                      fontWeight: AppTypography.bold,
                    ),
                  ),
                ),
                Icon(
                  Icons.chevron_right_rounded,
                  color: accentColor,
                  size: 23.sp,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class SelectionCard extends StatelessWidget {
  final String icon;
  final String title;
  final String value;
  final Color bgColor;
  final VoidCallback? onTap;

  const SelectionCard({
    super.key,
    required this.icon,
    required this.title,
    required this.value,
    this.bgColor = AppColors.lightPrimary,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: EdgeInsets.symmetric(vertical: 14.h),
          decoration: BoxDecoration(
            color: bgColor,
            borderRadius: BorderRadius.circular(12.r),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            spacing: 5.w,
            children: [
              Image.asset(
                icon,
                color: AppColors.primary,
                height: 25.w,
                width: 54.w,
              ),
              Text(
                value,
                style: TextStyle(
                  color: const Color(0xFF102C3E),
                  fontSize: AppTypography.sectionTitleSize.sp,
                  fontWeight: AppTypography.bold,
                ),
              ),
              Text(
                title,
                style: TextStyle(
                  color: const Color(0xFF536873),
                  fontSize: AppTypography.captionSize.sp,
                  fontWeight: AppTypography.bold,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

extension BadgeLevelExtension on String {
  int get levelVerificationCount {
    switch (toLowerCase()) {
      case 'community watcher':
        return 1;
      case 'community helper':
        return 2;
      case 'community advocate':
        return 3;
      case 'community guardian':
        return 4;
      case 'community hero':
        return 5;
      default:
        return 0;
    }
  }
}
