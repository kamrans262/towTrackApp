import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:towtrackwhiz/Controller/Dashboard/home_controller.dart';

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
          top: 10.w,
          right: 10.w,
          child: Column(
            children: [
              FloatingActionButton.small(
                heroTag: 'refreshHeatmap',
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
                onPressed: _showLegend,
                child: const Icon(Icons.legend_toggle, color: AppColors.white),
              ),
              SizedBox(height: 3.w),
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
        Positioned(
          bottom: 15,
          left: 15,
          right: 15,
          child: Container(
            padding: EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.9),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Text(
              "Observed patterns based on recent activity. Not real-time.",
              style: TextStyle(fontSize: 12),
              textAlign: TextAlign.center,
            ),
          ),
        ),
      ],
    );
  }

  void _showLegend() {
    Get.bottomSheet(
      Container(
        padding: const EdgeInsets.all(16),
        decoration: const BoxDecoration(
          borderRadius: BorderRadius.vertical(top: Radius.circular(12)),
          color: Colors.white,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: const [
            Text(
              'Heatmap legend',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 8),
            Row(
              children: [
                Icon(Icons.square, color: Colors.green),
                SizedBox(width: 8),
                Text('Low – Lower activity'),
              ],
            ),
            SizedBox(height: 8),
            Row(
              children: [
                Icon(Icons.square, color: Colors.orange),
                SizedBox(width: 8),
                Text('Medium – Moderate activity'),
              ],
            ),
            SizedBox(height: 8),
            Row(
              children: [
                Icon(Icons.square, color: Colors.red),
                SizedBox(width: 8),
                Text('High – Elevated towing activity'),
              ],
            ),
          ],
        ),
      ),
    );
  }

}