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
  HomeScreen({super.key});
  final HomeTabController homeTabController = Get.put(HomeTabController());

  @override
  Widget build(BuildContext context) {
    return Column(
      spacing: 15.w,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        18.verticalSpace,
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 2.w),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                AppHeadings.towingHotZonesMap,
                style: Get.textTheme.headlineLarge?.copyWith(
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.3,
                ),
              ),
              SizedBox(height: 3.h),
              Text(
                'Monitor community activity near you',
                style: Get.textTheme.bodySmall?.copyWith(
                  color: AppColors.hintColor,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
        Expanded(
          child: Obx(() {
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
                        bool isPermissionGranted = await PermissionManager.requestNeedyPermissions();
                        if (isPermissionGranted) {
                          controller.refreshZones();
                        }
                      },
                      title:
                          !controller.isLocServiceEnabled.value
                              ? "Enable"
                              : "Allow",
                    ),
                  ],
                ),
              );
            }
            return Column(
              children: [
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 7.w, vertical: 7.h),
                  decoration: BoxDecoration(
                    color: AppColors.white,
                    borderRadius: BorderRadius.circular(18.r),
                    border: Border.all(color: const Color(0xFFE7EEEE)),
                    boxShadow: const [
                      BoxShadow(
                        color: Color(0x140C5157),
                        blurRadius: 16,
                        offset: Offset(0, 6),
                      ),
                    ],
                  ),
                  child: TabBar(
                    indicator: BoxDecoration(
                      color: AppColors.primary,
                      borderRadius: BorderRadius.circular(14.r),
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
                    // onTap: (tab) {
                    //   if (tab == 0) {
                    //   } else {
                    //   }
                    // },
                    tabs: [
                      Tab(
                        child: Text(
                          Strings.liveCommunityAlerts,
                          style: TextStyle(
                            fontSize: 12.sp,
                            fontWeight: FontWeight.w700,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ),
                      Tab(
                        child: Text(
                          Strings.observedTowingPatterns,
                          style: TextStyle(
                            fontSize: 12.sp,
                            fontWeight: FontWeight.w700,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ),
                    ],
                  ),
                ),
                5.verticalSpace,
                Expanded(
                  child: TabBarView(
                    physics: NeverScrollableScrollPhysics(),
                    controller: homeTabController.tabController,
                    children: [
                      Container(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(18.r),
                          color: Colors.grey.shade300,
                          border: Border.all(color: const Color(0xFFE7EEEE)),
                          boxShadow: const [
                            BoxShadow(
                              color: Color(0x160C5157),
                              blurRadius: 18,
                              offset: Offset(0, 7),
                            ),
                          ],
                          // image: DecorationImage(
                          //   image: AssetImage(ImgPath.mapImg),
                          //   fit: BoxFit.cover,
                          // ),
                        ),
                        clipBehavior: Clip.antiAlias,
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(18.r),
                          child: HeatmapWidget(),
                        ),
                      ),
                      Container(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(18.r),
                          color: Colors.grey.shade300,
                          border: Border.all(color: const Color(0xFFE7EEEE)),
                          boxShadow: const [
                            BoxShadow(
                              color: Color(0x160C5157),
                              blurRadius: 18,
                              offset: Offset(0, 7),
                            ),
                          ],
                        ),
                        clipBehavior: Clip.antiAlias,
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(18.r),
                          child: ObservedMapWidget(),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            );

            // return Container(
            //   decoration: BoxDecoration(
            //     borderRadius: BorderRadius.circular(12.r),
            //     color: Colors.grey.shade300,
            //     // image: DecorationImage(
            //     //   image: AssetImage(ImgPath.mapImg),
            //     //   fit: BoxFit.cover,
            //     // ),
            //   ),
            //   child: ClipRRect(
            //     borderRadius: BorderRadius.circular(12.r),
            //     child: HeatmapWidget(),
            //   ),
            // );
          }),
        ),
        // 30.verticalSpace,
      ],
    );
  }
}
