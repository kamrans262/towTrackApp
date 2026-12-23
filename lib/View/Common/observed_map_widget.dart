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
    Get.bottomSheet(
      Container(
        padding: EdgeInsets.all(16),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.vertical(top: Radius.circular(12)),
          color: Colors.white,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Observed Map Legend',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 8),
            Row(
              children: [
                Icon(Icons.square, color: Colors.green),
                SizedBox(width: 8),
                Text('Low (Lower activity): ${controller.towingPatternStatModel.value.stats!.low.toString()}'),
              ],
            ),
            SizedBox(height: 8),
            Row(
              children: [
                Icon(Icons.square, color: Colors.orange),
                SizedBox(width: 8),
                Text('Medium (Moderate activity): ${controller.towingPatternStatModel.value.stats!.medium.toString()}'),
              ],
            ),
            SizedBox(height: 8),
            Row(
              children: [
                Icon(Icons.square, color: Colors.red),
                SizedBox(width: 8),
                Text('High (Elevated towing activity): ${controller.towingPatternStatModel.value.stats!.high.toString()}'),
              ],
            ),
          ],
        ),
      ),
    );
  }

}