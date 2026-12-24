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
        Obx(() {
          final currentLocation = controller.currentMarker.value;
          final initialLocation = currentLocation ??
              LatLng(controller.initialLat.value, controller.initialLong.value);
          return GoogleMap(
            polygons: controller.observedPolygons,
            markers: {}, // NO markers in observed view
            initialCameraPosition: CameraPosition(
              target: initialLocation,
              zoom: controller.zoom.value,
            ),
            onMapCreated: (mapController) {
              controller.observedMapController = mapController;
              mapController.moveCamera(CameraUpdate.newLatLng(initialLocation));
            },
            onCameraMove: (position) {
              controller.observedMapCameraZoom = position.zoom;
            },
            compassEnabled: false,
            zoomControlsEnabled: false,
            myLocationEnabled: true,
            myLocationButtonEnabled: false,
          );
        }),
        Positioned(
          top: 132.w,
          right: 10.w,
          child: Column(
            children: [
              FloatingActionButton.small(
                heroTag: 'zoomInObserved',
                shape: const CircleBorder(),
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
                shape: const CircleBorder(),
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