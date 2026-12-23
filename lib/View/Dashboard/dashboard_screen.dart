import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:towtrackwhiz/Core/Common/Widgets/base_scaffold.dart';
import 'package:towtrackwhiz/Core/Constants/app_strings.dart';
import 'package:towtrackwhiz/Core/Utils/app_colors.dart';

import '../../Controller/Dashboard/dashboard_controller.dart';
import '../../Core/Common/Widgets/toasts.dart';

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
      child: Obx(
        () => BaseScaffold(
          appBar:
              controller.currentIndex.value == 4
                  ? null
                  : _buildDashboardHeader(controller.currentIndex.value),
          body:
              controller.isDashboardLoading.value
                  ? Center(child: CircularProgressIndicator())
                  : controller.pages[controller.currentIndex.value],
          bodyPadding:
              controller.currentIndex.value == 0
                  ? EdgeInsets.zero
                  : EdgeInsets.all(16.w),
          floatingActionButton:
              controller.isDashboardLoading.value
                  ? null
                  : ((controller.currentIndex.value == 0)
                      ? FloatingActionButton.extended(
                        backgroundColor: AppColors.primary,
                        elevation: 8,
                        extendedPadding: EdgeInsets.symmetric(horizontal: 20.w),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(18.r),
                        ),
                        icon: Image.asset(
                          ImgPath.announcementIcon,
                          height: 24.w,
                          width: 24.w,
                        ),
                        label: Text(
                          Strings.reportTow,
                          style: Get.textTheme.headlineSmall?.copyWith(
                            color: AppColors.white,
                          ),
                        ),
                        onPressed: controller.showReportTowActivityDialog,
                      )
                      : null),
          floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
          bottomNavigationBar:
              controller.isDashboardLoading.value
                  ? null
                  : _buildBottomNavigationBar(controller),
        ),
      ),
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
      toolbarHeight: 54.h,
      backgroundColor: AppColors.scaffoldBgColor,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      title: Text(
        titles[selectedIndex],
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: Get.textTheme.titleLarge?.copyWith(
          color: AppColors.black,
          fontSize: 18.sp,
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

  Widget _buildBottomNavigationBar(DashboardController controller) {
    final selectedIndex = controller.currentIndex.value;

    return Container(
      decoration: const BoxDecoration(
        color: AppColors.scaffoldBgColor,
        border: Border(
          top: BorderSide(color: Color(0xFFE8EEEE), width: 1),
        ),
        boxShadow: [
          BoxShadow(
            color: Color(0x160C5157),
            blurRadius: 14,
            offset: Offset(0, -3),
          ),
        ],
      ),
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
          selectedFontSize: 11.sp,
          unselectedFontSize: 11.sp,
          selectedLabelStyle: const TextStyle(fontWeight: FontWeight.w700),
          unselectedLabelStyle: const TextStyle(fontWeight: FontWeight.w500),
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
