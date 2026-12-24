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
                heroTag: 'zoomInObserved',
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14.r),
                ),
                backgroundColor: AppColors.white,
                elevation: 4,
                onPressed: controller.zoomInObserved,
                child: Icon(
                  Icons.add_rounded,
                  color: AppColors.primary,
                  size: 24.sp,
                ),
              ),
              SizedBox(height: 8.h),
              FloatingActionButton.small(
                heroTag: 'zoomOutObserved',
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14.r),
                ),
                backgroundColor: AppColors.white,
                elevation: 4,
                onPressed: controller.zoomOutObserved,
                child: Icon(
                  Icons.remove_rounded,
                  color: AppColors.primary,
                  size: 24.sp,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }


}