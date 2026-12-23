import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:towtrackwhiz/Controller/Dashboard/home_controller.dart';
import 'package:towtrackwhiz/Controller/Dashboard/home_tab_controller.dart';
import 'package:towtrackwhiz/Core/Constants/app_strings.dart';
import 'package:towtrackwhiz/View/Common/observed_map_widget.dart';

import '../../../Core/Common/Widgets/app_button.dart';
import '../../../Core/Common/permission_manager.dart';
import '../../../Core/Utils/app_colors.dart';
import '../../Common/heat_zone_class.dart';

class HomeScreen extends GetView<HomeController> {
  HomeScreen({super.key, this.onReportTow});

  final HomeTabController homeTabController = Get.put(HomeTabController());
  final VoidCallback? onReportTow;

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      if (controller.isHeatMapLoading.value) {
        return Center(child: CircularProgressIndicator());
      }

      if (!controller.isLocServiceEnabled.value ||
          !controller.isLocPermissionGranted.value) {
        return Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            spacing: 40.w,
            children: [
              Text(
                !controller.isLocServiceEnabled.value
                    ? "Location Service Disabled! Please click to enable location services"
                    : "Location Permission Denied! Please click to allow location access",
                textAlign: TextAlign.center,
                style: Get.textTheme.bodyMedium,
              ),
              AppButton(
                isOutlined: true,
                width: context.width * 0.3,
                btnColor: AppColors.primary,
                onPressed: () async {
                  bool isPermissionGranted =
                      await PermissionManager.requestNeedyPermissions();
                  if (isPermissionGranted) {
                    controller.refreshZones();
                  }
                },
                title:
                    !controller.isLocServiceEnabled.value ? "Enable" : "Allow",
              ),
            ],
          ),
        );
      }

      return Stack(
        fit: StackFit.expand,
        children: [
          TabBarView(
            physics: const NeverScrollableScrollPhysics(),
            controller: homeTabController.tabController,
            children: const [
              HeatmapWidget(),
              ObservedMapWidget(),
            ],
          ),
          Positioned(
            top: 10.h,
            left: 16.w,
            right: 16.w,
            child: _buildMapSelection(),
          ),
          if (onReportTow != null)
            Positioned(
              bottom: 20.h,
              left: 0,
              right: 0,
              child: Center(child: _buildReportTowButton()),
            ),
        ],
      );
    });
  }

  Widget _buildMapSelection() {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 7.w, vertical: 7.h),
      decoration: BoxDecoration(
        color: AppColors.white.withValues(alpha: 0.97),
        borderRadius: BorderRadius.circular(28.r),
        border: Border.all(color: const Color(0xFFD8E3E2)),
        boxShadow: const [
          BoxShadow(
            color: Color(0x220C5157),
            blurRadius: 12,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: TabBar(
        indicator: BoxDecoration(
          color: AppColors.primary,
          borderRadius: BorderRadius.circular(22.r),
        ),
        indicatorAnimation: TabIndicatorAnimation.elastic,
        labelColor: Colors.white,
        unselectedLabelColor: Colors.black,
        indicatorPadding: EdgeInsets.zero,
        labelPadding: EdgeInsets.zero,
        padding: EdgeInsets.zero,
        controller: homeTabController.tabController,
        indicatorSize: TabBarIndicatorSize.tab,
        dividerColor: Colors.transparent,
        indicatorColor: Colors.transparent,
        tabs: [
          Tab(
            child: Text(
              Strings.liveCommunityAlerts,
              style: TextStyle(fontSize: 12.sp, fontWeight: FontWeight.w700),
              textAlign: TextAlign.center,
            ),
          ),
          Tab(
            child: Text(
              Strings.observedTowingPatterns,
              style: TextStyle(fontSize: 12.sp, fontWeight: FontWeight.w700),
              textAlign: TextAlign.center,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildReportTowButton() {
    return Material(
      color: AppColors.primary,
      elevation: 8,
      shadowColor: const Color(0x550C5157),
      borderRadius: BorderRadius.circular(24.r),
      child: InkWell(
        onTap: onReportTow,
        borderRadius: BorderRadius.circular(24.r),
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 22.w, vertical: 11.h),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.local_shipping_outlined,
                color: AppColors.white,
                size: 21.sp,
              ),
              SizedBox(width: 8.w),
              Text(
                Strings.reportTow,
                style: TextStyle(
                  color: AppColors.white,
                  fontSize: 15.sp,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
