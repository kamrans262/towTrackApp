import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:towtrackwhiz/Controller/Dashboard/home_controller.dart';
import 'package:towtrackwhiz/Controller/Dashboard/home_tab_controller.dart';
import 'package:towtrackwhiz/Core/Constants/app_strings.dart';
import 'package:towtrackwhiz/View/Common/observed_map_widget.dart';

import '../../../Core/Common/Widgets/app_button.dart';
import '../../../Core/Common/Widgets/towtrack_overlay_widgets.dart';
import '../../../Core/Common/permission_manager.dart';
import '../../../Core/Utils/app_colors.dart';
import '../../Common/heat_zone_class.dart';
import 'package:towtrackwhiz/Core/Theme/app_typography.dart';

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
          if (homeTabController.selectedTabIndex.value == 1)
            Positioned(
              top: 76.h,
              left: 16.w,
              right: 16.w,
              child: _buildPatternStatus(),
            ),
          if (onReportTow != null)
            Positioned(
              bottom: 14.h,
              left: 16.w,
              right: 16.w,
              child: _buildActionDock(),
            ),
        ],
      );
    });
  }

  Widget _buildPatternStatus() {
    return Obx(() {
      final loading = controller.isObservedPatternsLoading.value;
      final message = controller.observedPatternsError.value;
      if (!loading && message.isEmpty) return const SizedBox.shrink();
      return Container(
        padding: EdgeInsets.symmetric(horizontal: 13.w, vertical: 10.h),
        decoration: BoxDecoration(
          color: AppColors.white.withValues(alpha: 0.96),
          borderRadius: BorderRadius.circular(14.r),
          border: Border.all(color: const Color(0xFFD8E3E2)),
          boxShadow: const [
            BoxShadow(color: Color(0x180C5157), blurRadius: 10, offset: Offset(0, 3)),
          ],
        ),
        child: Row(children: [
          if (loading) ...[
            SizedBox(
              width: 15.w,
              height: 15.w,
              child: CircularProgressIndicator(strokeWidth: 2, color: AppColors.primary),
            ),
            SizedBox(width: 9.w),
          ],
          Expanded(
            child: Text(
              loading ? 'Loading towing patterns for ${controller.observedCity.value}…' : message,
              style: TextStyle(color: const Color(0xFF536873), fontSize: AppTypography.captionSize.sp, height: 1.3),
            ),
          ),
          if (!loading)
            IconButton(
              visualDensity: VisualDensity.compact,
              tooltip: 'Retry loading towing patterns',
              onPressed: controller.loadObservedZones,
              icon: Icon(Icons.refresh_rounded, color: AppColors.primary, size: 20.sp),
            ),
        ]),
      );
    });
  }

  Widget _buildMapSelection() {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 7.w, vertical: 7.h),
      decoration: BoxDecoration(
        color: AppColors.white.withValues(alpha: 0.98),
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
          color: const Color(0xFF102C3E),
          borderRadius: BorderRadius.circular(22.r),
        ),
        indicatorAnimation: TabIndicatorAnimation.elastic,
        labelColor: AppColors.white,
        unselectedLabelColor: const Color(0xFF102C3E),
        indicatorPadding: EdgeInsets.zero,
        labelPadding: EdgeInsets.zero,
        padding: EdgeInsets.zero,
        controller: homeTabController.tabController,
        indicatorSize: TabBarIndicatorSize.tab,
        dividerColor: Colors.transparent,
        indicatorColor: Colors.transparent,
        tabs: [
          Tab(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.wifi_tethering_rounded, color: AppColors.primary, size: 18.sp),
                SizedBox(width: 7.w),
                Text(
                  Strings.liveCommunityAlerts,
                  style: TextStyle(fontSize: AppTypography.supportingSize.sp, fontWeight: AppTypography.bold),
                ),
              ],
            ),
          ),
          Tab(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.bar_chart_rounded, color: AppColors.primary, size: 18.sp),
                SizedBox(width: 7.w),
                Text(
                  Strings.observedTowingPatterns,
                  style: TextStyle(fontSize: AppTypography.supportingSize.sp, fontWeight: AppTypography.bold),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionDock() {
    return Container(
      padding: EdgeInsets.all(7.w),
      decoration: BoxDecoration(
        color: AppColors.white.withValues(alpha: 0.98),
        borderRadius: BorderRadius.circular(26.r),
        border: Border.all(color: const Color(0xFFD8E3E2)),
        boxShadow: const [
          BoxShadow(
            color: Color(0x300C5157),
            blurRadius: 16,
            offset: Offset(0, 5),
          ),
        ],
      ),
      child: Row(
        children: [
          _buildDockAction(
            icon: Icons.refresh_rounded,
            onTap: controller.refreshZones,
          ),
          SizedBox(width: 8.w),
          Expanded(child: _buildReportTowButton()),
          SizedBox(width: 8.w),
          _buildDockAction(
            icon: Icons.legend_toggle,
            onTap: _showCurrentLegend,
          ),
        ],
      ),
    );
  }

  Widget _buildDockAction({
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return Material(
      color: AppColors.white,
      borderRadius: BorderRadius.circular(16.r),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16.r),
        child: SizedBox(
          width: 46.w,
          height: 46.w,
          child: Icon(icon, color: const Color(0xFF102C3E), size: 23.sp),
        ),
      ),
    );
  }

  Widget _buildReportTowButton() {
    return Material(
      color: AppColors.primary,
      borderRadius: BorderRadius.circular(24.r),
      child: InkWell(
        onTap: onReportTow,
        borderRadius: BorderRadius.circular(24.r),
        child: SizedBox(
          height: 46.w,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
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
                  fontSize: AppTypography.buttonSize.sp,
                  fontWeight: AppTypography.semibold,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _showCurrentLegend() async {
    if (homeTabController.selectedTabIndex.value == 0) {
      Get.bottomSheet(
        const TowTrackLegendSheet(
          title: 'Live Alerts Legend',
          entries: [
            TowTrackLegendEntry(
              color: Colors.green,
              label: 'Green · Safe activity',
              value: '1–4',
            ),
            TowTrackLegendEntry(
              color: Colors.orange,
              label: 'Yellow · Caution activity',
              value: '5–9',
            ),
            TowTrackLegendEntry(
              color: Colors.red,
              label: 'Red · High activity',
              value: '10+',
            ),
          ],
        ),
        isScrollControlled: true,
      );
      return;
    }

    await controller.getTowingPatternStats();
    final stats = controller.towingPatternStatModel.value.stats;
    if (stats == null) return;

    Get.bottomSheet(
      TowTrackLegendSheet(
        title: 'Towing Patterns Legend',
        footerNote: 'Patterns based on past reports and public data. Not real-time.',
        entries: [
          TowTrackLegendEntry(
            color: Colors.green,
            label: 'Low · Lower activity',
            value: stats.low.toString(),
          ),
          TowTrackLegendEntry(
            color: Colors.orange,
            label: 'Medium · Moderate activity',
            value: stats.medium.toString(),
          ),
          TowTrackLegendEntry(
            color: Colors.red,
            label: 'High · Elevated activity',
            value: stats.high.toString(),
          ),
        ],
      ),
      isScrollControlled: true,
    );
  }
}
