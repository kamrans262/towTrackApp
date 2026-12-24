import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:towtrackwhiz/Core/Constants/app_strings.dart';
import 'package:towtrackwhiz/Core/Notify/notification_service.dart';
import 'package:towtrackwhiz/Core/Routes/app_route.dart';
import 'package:towtrackwhiz/Core/Utils/app_colors.dart';
import 'package:towtrackwhiz/Core/Theme/app_typography.dart';

class TowTrackDashboardHeader extends StatelessWidget
    implements PreferredSizeWidget {
  const TowTrackDashboardHeader({
    super.key,
    required this.selectedIndex,
  });

  final int selectedIndex;

  static const titles = [
    AppHeadings.towingHotZonesMap,
    AppHeadings.communityAlerts,
    AppHeadings.signExplanation,
    'Who Towed My Car?',
    AppHeadings.profile,
  ];

  @override
  Size get preferredSize => Size.fromHeight(49.h);

  @override
  Widget build(BuildContext context) {
    final title = selectedIndex >= 0 && selectedIndex < titles.length
        ? titles[selectedIndex]
        : titles.first;

    return AppBar(
      automaticallyImplyLeading: false,
      titleSpacing: 20.w,
      toolbarHeight: 48.h,
      backgroundColor: AppColors.scaffoldBgColor,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      centerTitle: false,
      actions: [_notificationAction()],
      title: Text(
        title,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: Get.textTheme.titleLarge?.copyWith(
          color: AppColors.black,
          fontSize: AppTypography.sectionTitleSize.sp,
          fontWeight: AppTypography.bold,
          letterSpacing: -0.2,
        ),
      ),
      bottom: PreferredSize(
        preferredSize: Size.fromHeight(1.h),
        child: Container(
          height: 1.h,
          color: const Color(0xFFE8EEEE),
        ),
      ),
    );
  }

  Widget _notificationAction() {
    final notificationService = NotificationService();

    return Obx(() {
      final count = notificationService.unreadCount;
      final label = count > 99 ? '99+' : count.toString();

      return Padding(
        padding: EdgeInsets.only(right: 14.w),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: () => Get.toNamed(AppRoute.notificationsScreen),
            customBorder: const CircleBorder(),
            child: SizedBox(
              width: 38.w,
              height: 38.w,
              child: Stack(
                clipBehavior: Clip.none,
                alignment: Alignment.center,
                children: [
                  Container(
                    width: 36.w,
                    height: 36.w,
                    decoration: BoxDecoration(
                      color: AppColors.white,
                      shape: BoxShape.circle,
                      boxShadow: const [
                        BoxShadow(
                          color: Color(0x1F0C5157),
                          blurRadius: 10,
                          offset: Offset(0, 3),
                        ),
                      ],
                    ),
                    child: Icon(
                      Icons.notifications_none_rounded,
                      color: AppColors.black,
                      size: 20.sp,
                    ),
                  ),
                  if (count > 0)
                    Positioned(
                      right: -2.w,
                      top: -3.h,
                      child: Container(
                        constraints: BoxConstraints(
                          minWidth: 17.w,
                          minHeight: 17.w,
                        ),
                        padding: EdgeInsets.symmetric(horizontal: 4.w),
                        decoration: BoxDecoration(
                          color: AppColors.redColor,
                          shape: count > 9
                              ? BoxShape.rectangle
                              : BoxShape.circle,
                          borderRadius:
                              count > 9 ? BorderRadius.circular(9.r) : null,
                          border: Border.all(
                            color: AppColors.scaffoldBgColor,
                            width: 2,
                          ),
                        ),
                        alignment: Alignment.center,
                        child: Text(
                          label,
                          style: TextStyle(
                            color: AppColors.white,
                            fontSize: AppTypography.eyebrowSize.sp,
                            fontWeight: AppTypography.semibold,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      );
    });
  }
}

class TowTrackBottomNavigationBar extends StatelessWidget {
  const TowTrackBottomNavigationBar({
    super.key,
    required this.selectedIndex,
    required this.onTap,
  });

  final int selectedIndex;
  final ValueChanged<int> onTap;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.scaffoldBgColor,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24.r)),
        border: const Border(
          top: BorderSide(color: Color(0xFFE8EEEE), width: 1),
        ),
        boxShadow: const [
          BoxShadow(
            color: Color(0x1A0C5157),
            blurRadius: 14,
            offset: Offset(0, -4),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24.r)),
        child: SafeArea(
        top: false,
        child: BottomNavigationBar(
          currentIndex: selectedIndex,
          onTap: onTap,
          type: BottomNavigationBarType.fixed,
          elevation: 0,
          selectedItemColor: AppColors.primary,
          unselectedItemColor: AppColors.greyColor,
          backgroundColor: AppColors.white,
          selectedFontSize: AppTypography.captionSize.sp,
          unselectedFontSize: AppTypography.captionSize.sp,
          selectedLabelStyle: const TextStyle(fontWeight: AppTypography.semibold),
          unselectedLabelStyle: const TextStyle(fontWeight: AppTypography.medium),
          items: [
            BottomNavigationBarItem(
              icon: _navigationIcon(
                asset: selectedIndex == 0
                    ? ImgPath.filledHomeIcon
                    : ImgPath.homeIcon,
                selected: selectedIndex == 0,
              ),
              label: AppHeadings.home,
            ),
            BottomNavigationBarItem(
              icon: _navigationIcon(
                asset: selectedIndex == 1
                    ? ImgPath.alertIcon
                    : ImgPath.outlinedAlertIcon,
                selected: selectedIndex == 1,
                color: selectedIndex == 1 ? AppColors.primary : null,
              ),
              label: AppHeadings.alert,
            ),
            BottomNavigationBarItem(
              icon: _navigationIcon(
                asset: selectedIndex == 2
                    ? ImgPath.filledAiIcon
                    : ImgPath.aiIcon,
                selected: selectedIndex == 2,
                color: selectedIndex == 2
                    ? AppColors.primary
                    : AppColors.greyColor,
              ),
              label: AppHeadings.explain,
            ),
            BottomNavigationBarItem(
              icon: _navigationIcon(
                asset: selectedIndex == 3
                    ? ImgPath.filledLookupIcon
                    : ImgPath.lookupIcon,
                selected: selectedIndex == 3,
              ),
              label: AppHeadings.lookUp,
            ),
            BottomNavigationBarItem(
              icon: _navigationIcon(
                asset: selectedIndex == 4
                    ? ImgPath.filledProfileIcon
                    : ImgPath.profileIcon,
                selected: selectedIndex == 4,
              ),
              label: AppHeadings.profile,
            ),
          ],
        ),
        ),
      ),
    );
  }

  Widget _navigationIcon({
    required String asset,
    required bool selected,
    Color? color,
  }) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 220),
      curve: Curves.easeOut,
      padding: EdgeInsets.symmetric(
        horizontal: selected ? 13.w : 8.w,
        vertical: 5.h,
      ),
      decoration: BoxDecoration(
        color: selected ? AppColors.lightPrimary : Colors.transparent,
        borderRadius: BorderRadius.circular(14.r),
      ),
      child: Image.asset(
        asset,
        height: 23.w,
        width: 23.w,
        color: color,
      ),
    );
  }
}
