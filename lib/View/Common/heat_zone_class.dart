import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:towtrackwhiz/Controller/Dashboard/home_controller.dart';

import '../../Core/Common/Widgets/towtrack_overlay_widgets.dart';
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
            polygons: controller.polygons.value,
            initialCameraPosition: CameraPosition(
              target: LatLng(
                controller.initialLat.value,
                controller.initialLong.value,
              ),
              zoom: 13,
            ),
            onMapCreated: (c) {
              if (!controller.heatMapControllerCompleter.isCompleted) {
                controller.heatMapControllerCompleter.complete(c);
              }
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
                heroTag: 'favorites',
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10.r),
                ),
                backgroundColor: AppColors.primary,
                onPressed: () {
                  if (controller.isShowingFavorites.value) {
                    controller.getAllParkingSpots();
                  } else {
                    controller.getMyFavouritesSpots();
                  }
                },
                child: const Icon(Icons.star, color: AppColors.white),
              ),
            ],
          ),
        ),
      ],
    );
  }

  void _showLegend() {
    Get.bottomSheet(
      const TowTrackLegendSheet(
        title: 'Heatmap Legend',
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
  }
}
