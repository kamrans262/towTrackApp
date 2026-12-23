import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:towtrackwhiz/Controller/Dashboard/home_controller.dart';

import '../../Core/Common/Widgets/towtrack_overlay_widgets.dart';
import '../../Core/utils/app_colors.dart';

class ObservedMapWidget extends GetView<HomeController> {
  const ObservedMapWidget({super.key});

  @override
  Widget build(BuildContext context) {
    // assign params after creation

    return Stack(
      children: [
        Obx(() => GoogleMap(
          polygons: controller.observedPolygons.value,
          markers: {}, // NO markers in observed view
          // initialCameraPosition: CameraPosition(
          //   target: LatLng(
          //     controller.initialLat.value,
          //     controller.initialLong.value,
          //   ),
          //   zoom: 12,
          // ),
          initialCameraPosition: CameraPosition(
            target: LatLng(29.7604, -95.3698), // Houston
            zoom: controller.zoom.value,
          ),
          onMapCreated: (c) {
            if (!controller.observedMapControllerCompleter.isCompleted) {
              controller.observedMapControllerCompleter.complete(c);
            }
          },
          compassEnabled: false,
          zoomControlsEnabled: false,
          myLocationEnabled: true,
          myLocationButtonEnabled: false,
        )),
        Positioned(
          top: 132.w,
          right: 10.w,
          child: Column(
            children: [
              FloatingActionButton.small(
                heroTag: 'refreshMap',
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10.r),
                ),
                backgroundColor: AppColors.primary,
                onPressed: controller.refreshZones,
                child: const Icon(Icons.refresh, color: AppColors.white),
              ),
              SizedBox(height: 3.w),
              FloatingActionButton.small(
                heroTag: 'legend',
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10.r),
                ),
                backgroundColor: AppColors.primary,
                onPressed: () async {
                  await controller.getTowingPatternStats();
                  _showLegend();
                },
                child: const Icon(Icons.legend_toggle, color: AppColors.white),
              ),
            ],
          ),
        ),
        Positioned(
          top: 132.w,
          left: 10.w,
          child: Column(
            children: [
              FloatingActionButton.small(
                heroTag: 'zoomInObserved',
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10.r),
                ),
                backgroundColor: AppColors.primary,
                onPressed: controller.zoomInObserved,
                child: const Icon(Icons.add, color: AppColors.white),
              ),
              SizedBox(height: 3.w),
              FloatingActionButton.small(
                heroTag: 'zoomOutObserved',
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10.r),
                ),
                backgroundColor: AppColors.primary,
                onPressed: controller.zoomOutObserved,
                child: const Icon(Icons.remove, color: AppColors.white),
              ),
            ],
          ),
        ),
      ],
    );
  }

  void _showLegend() {
    final stats = controller.towingPatternStatModel.value.stats;
    if (stats == null) return;

    Get.bottomSheet(
      TowTrackLegendSheet(
        title: 'Observed Map Legend',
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