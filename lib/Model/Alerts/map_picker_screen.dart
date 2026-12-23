import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:towtrackwhiz/Controller/Dashboard/home_controller.dart';
import 'package:towtrackwhiz/Core/Common/Widgets/app_button.dart';
import 'package:towtrackwhiz/Core/Common/Widgets/base_scaffold.dart';
import 'package:towtrackwhiz/Core/Utils/app_colors.dart';

class MapPickerScreen extends GetView<HomeController> {
  final CameraPosition? initialCameraPos;

  const MapPickerScreen({this.initialCameraPos, super.key});

  @override
  Widget build(BuildContext context) {
    final topInset = MediaQuery.paddingOf(context).top;

    return BaseScaffold(
      bodyPadding: EdgeInsets.zero,
      body: Obx(() {
        if (controller.isGetLocLoading.value) {
          return Center(
            child: CircularProgressIndicator(color: AppColors.primary),
          );
        }

        return Stack(
          fit: StackFit.expand,
          children: [
            Positioned.fill(
              child: GoogleMap(
                initialCameraPosition:
                    initialCameraPos ??
                    const CameraPosition(
                      target: LatLng(31.5204, 74.3587),
                      zoom: 12,
                    ),
                onMapCreated: (mapCtrl) {
                  if (!controller.mapController1.isCompleted) {
                    controller.mapController1.complete(mapCtrl);
                  }
                  if (initialCameraPos != null) {
                    mapCtrl.animateCamera(
                      CameraUpdate.newCameraPosition(initialCameraPos!),
                    );
                  }
                },
                markers: {
                  if (controller.tempLocation.value != null)
                    Marker(
                      markerId: const MarkerId("preview"),
                      position: controller.tempLocation.value!,
                    ),
                  if (controller.pickedLocation.value != null)
                    Marker(
                      markerId: const MarkerId("picked"),
                      position: controller.pickedLocation.value!,
                      icon: BitmapDescriptor.defaultMarkerWithHue(
                        BitmapDescriptor.hueOrange,
                      ),
                    ),
                },
                onTap: controller.previewMarker,
                myLocationEnabled: true,
                myLocationButtonEnabled: true,
                zoomControlsEnabled: false,
                compassEnabled: false,
              ),
            ),
            Positioned(
              top: topInset + 12.h,
              left: 16.w,
              right: 16.w,
              child: _buildHeader(),
            ),
            if (controller.tempLocation.value != null)
              Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                child: _buildSelectedLocationCard(context),
              ),
          ],
        );
      }),
    );
  }

  Widget _buildHeader() {
    return Container(
      height: 58.h,
      padding: EdgeInsets.symmetric(horizontal: 8.w),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(30.r),
        border: Border.all(color: const Color(0xFFE4ECEB)),
        boxShadow: const [
          BoxShadow(
            color: Color(0x260C5157),
            blurRadius: 18,
            offset: Offset(0, 6),
          ),
        ],
      ),
      child: Row(
        children: [
          SizedBox(
            width: 42.w,
            height: 42.w,
            child: IconButton(
              onPressed: () => Get.back(),
              padding: EdgeInsets.zero,
              icon: Icon(
                Icons.arrow_back_ios_new_rounded,
                color: AppColors.black,
                size: 21.sp,
              ),
              tooltip: "Back",
            ),
          ),
          Expanded(
            child: Text(
              "Pick Location",
              textAlign: TextAlign.center,
              style: TextStyle(
                color: const Color(0xFF102C3E),
                fontSize: 19.sp,
                fontWeight: FontWeight.w800,
                letterSpacing: -0.2,
              ),
            ),
          ),
          SizedBox(width: 42.w),
        ],
      ),
    );
  }

  Widget _buildSelectedLocationCard(BuildContext context) {
    return Container(
      padding: EdgeInsets.fromLTRB(
        20.w,
        12.h,
        20.w,
        MediaQuery.paddingOf(context).bottom + 12.h,
      ),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(30.r)),
        boxShadow: const [
          BoxShadow(
            color: Color(0x350C5157),
            blurRadius: 24,
            offset: Offset(0, -6),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Center(
            child: Container(
              width: 42.w,
              height: 4.h,
              decoration: BoxDecoration(
                color: const Color(0xFFD4DEDE),
                borderRadius: BorderRadius.circular(99.r),
              ),
            ),
          ),
          SizedBox(height: 14.h),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 58.w,
                height: 58.w,
                decoration: BoxDecoration(
                  color: AppColors.lightPrimary,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.location_on_rounded,
                  color: AppColors.primary,
                  size: 31.sp,
                ),
              ),
              SizedBox(width: 14.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "Selected location",
                      style: TextStyle(
                        color: AppColors.black,
                        fontSize: 14.sp,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    SizedBox(height: 4.h),
                    Text(
                      controller.showPickedAddressOnMap.value,
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: const Color(0xFF102C3E),
                        fontSize: 16.sp,
                        height: 1.22,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          SizedBox(height: 16.h),
          AppButton(
            onPressed: () async {
              await controller.setMarker();
              Get.back();
            },
            title: "Set Location",
            width: double.infinity,
            height: 48.h,
            cornerRadius: 24.r,
            btnColor: AppColors.primary,
            textColor: AppColors.white,
            fontSize: 16.sp,
          ),
        ],
      ),
    );
  }
}
