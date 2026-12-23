import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:towtrackwhiz/Core/Common/Widgets/base_scaffold.dart';
import 'package:towtrackwhiz/Core/Common/Widgets/towtrack_dashboard_widgets.dart';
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
          appBar: const TowTrackDashboardHeader(),
          body:
              controller.isDashboardLoading.value
                  ? Center(child: CircularProgressIndicator())
                  // : IndexedStack(
                  //   index: controller.currentIndex.value,
                  //   children: controller.pages,
                  // ),
                  : controller.pages[controller.currentIndex.value],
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
                  : TowTrackBottomNavigationBar(
                    currentIndex: controller.currentIndex.value,
                    onTap: controller.changeTab,
                  ),
        ),
      ),
    );
  }
}
