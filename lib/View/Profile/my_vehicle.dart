import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:towtrackwhiz/Controller/Dashboard/profile_controller.dart';
import 'package:towtrackwhiz/Core/Common/Widgets/app_button.dart';
import 'package:towtrackwhiz/Core/Common/Widgets/base_scaffold.dart';
import 'package:towtrackwhiz/Core/Common/Widgets/common_app_bar.dart';
import 'package:towtrackwhiz/Core/Constants/app_strings.dart';
import 'package:towtrackwhiz/Core/Utils/app_colors.dart';
import 'package:towtrackwhiz/Core/Routes/app_route.dart';
import 'package:towtrackwhiz/View/Profile/vehicle_detail_page.dart';

import '../../Core/Common/Widgets/toasts.dart';
import '../Common/vehicle_card.dart';
import 'package:towtrackwhiz/Core/Theme/app_typography.dart';

class VehicleScreen extends GetView<ProfileController> {
  const VehicleScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BaseScaffold(
      appBar: profileSectionAppBar("My Vehicles"),
      body: Obx(() {
        if (controller.isVehicleLoading.value) {
          return Center(
            child: CircularProgressIndicator(color: AppColors.primary),
          );
        }

        if (controller.vehiclesList.isEmpty) {
          return Column(
            children: [
              Expanded(
                child: Center(
                  child: Container(
                    width: double.infinity,
                    padding: EdgeInsets.symmetric(
                      horizontal: 18.w,
                      vertical: 24.h,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFFE9FAF8),
                      borderRadius: BorderRadius.circular(18.r),
                      border: Border(
                        left: BorderSide(
                          color: AppColors.primary,
                          width: 4.w,
                        ),
                      ),
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.directions_car_outlined,
                          color: AppColors.primary,
                          size: 42.sp,
                        ),
                        10.verticalSpace,
                        Text(
                          Strings.noRecordFound,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: const Color(0xFF102C3E),
                            fontSize: AppTypography.cardTitleSize.sp,
                            fontWeight: AppTypography.bold,
                          ),
                        ),
                        5.verticalSpace,
                        Text(
                          "Add your vehicle to manage it here.",
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: const Color(0xFF536873),
                            fontSize: AppTypography.supportingSize.sp,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              AppButton(
                onPressed: () {
                  controller.clearAddVehicleForm();
                  Get.toNamed(AppRoute.addVehicles);
                },
                title: ActionText.addVehicle,
              ),
            ],
          );
        }

        return Column(
          children: [
            Expanded(
              child: ListView.separated(
                itemCount: controller.vehiclesList.length,
                separatorBuilder: (_, __) => 10.verticalSpace,
                itemBuilder: (context, index) {
                  final vehicle = controller.vehiclesList[index];
                  return VehicleCard(
                    name: vehicle.make!,
                    plate: vehicle.licensePlate!,
                    model: vehicle.model!,
                    onDelete: () async {
                      final response = await ToastAndDialog.confirmation(
                        title: ToastMsg.deleteVehicle,
                        message: ToastMsg.areYouSureToDelVehicle,
                      );
                      if (response) {
                        controller.deleteVehicle(vId: vehicle.id!);
                      }
                    },
                    onEdit: () {
                      controller.navigateToUpdateVehicle(vehicle);
                    },
                    onTap: () {
                      Get.to(() => VehicleDetailPage(vehicle: vehicle));
                    },
                  );
                },
              ),
            ),
            AppButton(
              onPressed: () {
                controller.clearAddVehicleForm();
                Get.toNamed(AppRoute.addVehicles);
              },
              title: ActionText.addVehicle,
            ),
          ],
        );
      }),
    );
  }
}
