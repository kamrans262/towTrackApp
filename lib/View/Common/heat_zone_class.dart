import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:towtrackwhiz/Controller/Dashboard/home_controller.dart';

import '../../Core/Utils/app_colors.dart';

class HeatmapWidget extends GetView<HomeController> {
  const HeatmapWidget({super.key});

  @override
  Widget build(BuildContext context) {
    // assign params after creation

    return Stack(
      children: [
        Obx(
          () => GoogleMap(
            polygons: controller.polygons,
            initialCameraPosition: CameraPosition(
              // Start zoomed out until the device GPS fix arrives.
              target: controller.hasDeviceLocation
                  ? LatLng(
                      controller.initialLat.value,
                      controller.initialLong.value,
                    )
                  : const LatLng(0, 0),
              zoom: controller.hasDeviceLocation ? controller.heatMapZoom : 2,
            ),
            onMapCreated: controller.onHomeMapCreated,
            onCameraMove: (position) {
              controller.heatMapZoom = position.zoom;
            },
            onTap: (position) {
              controller.showParkingBottomSheet(position: position);
            },
            // markers: {
            //   if (controller.currentMarker.value != null)
            //     Marker(
            //       markerId: const MarkerId("me"),
            //       position: controller.currentMarker.value!,
            //       infoWindow: const InfoWindow(title: "You"),
            //       icon: BitmapDescriptor.defaultMarkerWithHue(
            //         BitmapDescriptor.hueAzure,
            //       ),
            //     ),
            // },
            markers: controller.getMarkers(),
            compassEnabled: false,
            zoomControlsEnabled: false,
            myLocationEnabled: true,
            myLocationButtonEnabled: false,
          ),
        ),
        Positioned(
          top: 132.w,
          right: 10.w,
          child: Column(
            children: [
              FloatingActionButton.small(
                heroTag: 'favorites',
                shape: const CircleBorder(),
                backgroundColor: AppColors.white,
                elevation: 4,
                onPressed: () {
                  if (controller.isShowingFavorites.value) {
                    controller.getAllParkingSpots();
                  } else {
                    controller.getMyFavouritesSpots();
                  }
                },
                child: Icon(
                  Icons.star_rounded,
                  color: AppColors.primary,
                  size: 23.sp,
                ),
              ),
              SizedBox(height: 8.h),
              FloatingActionButton.small(
                heroTag: 'zoomInHeatmap',
                shape: const CircleBorder(),
                backgroundColor: AppColors.white,
                elevation: 4,
                onPressed: controller.zoomInHeatmap,
                child: Icon(
                  Icons.add_rounded,
                  color: AppColors.primary,
                  size: 24.sp,
                ),
              ),
              SizedBox(height: 8.h),
              FloatingActionButton.small(
                heroTag: 'zoomOutHeatmap',
                shape: const CircleBorder(),
                backgroundColor: AppColors.white,
                elevation: 4,
                onPressed: controller.zoomOutHeatmap,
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
