import 'dart:io';

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:towtrackwhiz/Core/Common/Widgets/base_scaffold.dart';
import 'package:towtrackwhiz/Core/Notify/notification_service.dart';
import 'package:towtrackwhiz/Core/Constants/app_strings.dart';
import 'package:towtrackwhiz/Core/Utils/app_colors.dart';

import '../../Controller/Dashboard/dashboard_controller.dart';
import '../../Core/Common/Widgets/toasts.dart';
import '../../Core/Routes/app_route.dart';
import 'package:towtrackwhiz/Core/Theme/app_typography.dart';

class DashboardScreen extends GetView<DashboardController> {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) async {
        if (didPop) return;
        bool result = await ToastAndDialog.confirmation(
          title: ToastMsg.closeApp,
          message: ToastMsg.closeAppConfirmation,
        );
        if (result) {
          exit(0);
        }
      },
      child: Obx(() {
        final selectedIndex = controller.currentIndex.value;
        final overlaysScrollableContent =
            selectedIndex == 1 || selectedIndex == 3;
        final pagePadding =
            selectedIndex == 0 || selectedIndex == 4
                ? EdgeInsets.zero
                : EdgeInsets.all(16.w);

        return BaseScaffold(
          appBar:
              selectedIndex == 4
                  ? null
                  : _buildDashboardHeader(selectedIndex),
          body: controller.isDashboardLoading.value
              ? Center(child: CircularProgressIndicator())
              : overlaysScrollableContent
                  ? Stack(
                      fit: StackFit.expand,
                      clipBehavior: Clip.none,
                      children: [
                        Positioned.fill(
                          child: Padding(
                            padding: pagePadding,
                            child: controller.pages[selectedIndex],
                          ),
                        ),
                        Positioned(
                          left: 0,
                          right: 0,
                          bottom: 0,
                          child: _buildBottomNavigationBar(controller),
                        ),
                      ],
                    )
                  : controller.pages[selectedIndex],
          bodyPadding: overlaysScrollableContent ? EdgeInsets.zero : pagePadding,
          bottomNavigationBar: controller.isDashboardLoading.value ||
                  overlaysScrollableContent
              ? null
              : _buildBottomNavigationBar(controller),
        );
      }),
    );
  }

  PreferredSizeWidget _buildDashboardHeader(int selectedIndex) {
    const titles = [
      AppHeadings.towingHotZonesMap,
      AppHeadings.communityAlerts,
      AppHeadings.signExplanation,
      'Who Towed My Car?',
      AppHeadings.profile,
    ];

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
        titles[selectedIndex],
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: GoogleFonts.poppins(
          color: AppColors.black,
          fontSize: AppTypography.sectionTitleSize.sp,
          fontWeight: FontWeight.w700,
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
                          shape: count > 9 ? BoxShape.rectangle : BoxShape.circle,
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


  Widget _buildBottomNavigationBar(DashboardController controller) {
    final selectedIndex = controller.currentIndex.value;

    return Stack(
      clipBehavior: Clip.none,
      children: [
        Positioned(
          left: 0,
          right: 0,
          top: -26.h,
          height: 26.h,
          child: IgnorePointer(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    AppColors.scaffoldBgColor.withValues(alpha: 0),
                    AppColors.scaffoldBgColor,
                  ],
                ),
              ),
            ),
          ),
        ),
        Container(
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
          onTap: controller.changeTab,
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
        ),
      ],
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
