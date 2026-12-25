import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:towtrackwhiz/Controller/Dashboard/home_controller.dart';
import 'package:towtrackwhiz/Core/Common/Widgets/app_button.dart';
import 'package:towtrackwhiz/Core/Common/Widgets/towtrack_auth_widgets.dart';
import 'package:towtrackwhiz/Core/Common/Widgets/towtrack_overlay_widgets.dart';
import 'package:towtrackwhiz/Core/Constants/app_strings.dart';
import 'package:towtrackwhiz/Core/Utils/app_colors.dart';
import 'package:towtrackwhiz/Core/Theme/app_typography.dart';

class ReportTowActivityDialog extends GetView<HomeController> {
  const ReportTowActivityDialog({super.key});

  @override
  Widget build(BuildContext context) {
    return Dialog(
      insetPadding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 20.h),
      backgroundColor: AppColors.white,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(28.r),
      ),
      child: ConstrainedBox(
        constraints: BoxConstraints(maxHeight: context.height * 0.9),
        child: SingleChildScrollView(
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          padding: EdgeInsets.fromLTRB(16.w, 18.h, 16.w, 16.h),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TowTrackPanelHeader(
                title: AppHeadings.reportTowActivity,
                subtitle: "Help your community stay informed",
                icon: Icons.campaign_rounded,
                onClose: () => Get.back(),
              ),
              SizedBox(height: 18.h),
              TowTrackSectionCard(
                title: "Tow Details",
                icon: Icons.local_shipping_outlined,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Obx(_buildTypeSection),
                    SizedBox(height: 14.h),
                    Obx(_buildLocationSection),
                  ],
                ),
              ),
              SizedBox(height: 14.h),
              TowTrackSectionCard(
                title: "Additional Information",
                icon: Icons.forum_outlined,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _buildCommentsSection(),
                    SizedBox(height: 14.h),
                    _buildUploadSection(context),
                  ],
                ),
              ),
              SizedBox(height: 18.h),
              Obx(() {
                final error = controller.reportTowError.value;
                if (error.isEmpty) return const SizedBox.shrink();
                return Padding(
                  padding: EdgeInsets.only(bottom: 12.h),
                  child: Container(
                    padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 10.h),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFFF1F0),
                      borderRadius: BorderRadius.circular(12.r),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(Icons.error_outline_rounded,
                            color: AppColors.redColor, size: 20.sp),
                        SizedBox(width: 9.w),
                        Expanded(
                          child: Text(
                            error,
                            style: TextStyle(
                              color: AppColors.redColor,
                              fontSize: AppTypography.supportingSize.sp,
                              height: 1.35,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }),
              Obx(() => AppButton(
                onPressed: controller.isSubmittingTow.value
                    ? null : controller.reportTow,
                title: controller.isSubmittingTow.value
                    ? 'Submitting report…' : ActionText.submitReport,
                width: double.infinity,
                height: 50.h,
                cornerRadius: 25.r,
                btnColor: AppColors.primary,
                textColor: AppColors.white,
                fontSize: AppTypography.buttonSize.sp,
              )),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTypeSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const TowTrackFieldLabel(
          label: AppHeadings.type,
          icon: Icons.local_shipping_outlined,
        ),
        SizedBox(height: 7.h),
        Container(
          height: 48.h,
          padding: EdgeInsets.symmetric(horizontal: 12.w),
          decoration: BoxDecoration(
            color: AppColors.white,
            borderRadius: BorderRadius.circular(14.r),
            border: Border.all(
              color: controller.isTypeValid.value
                  ? const Color(0xFFD0D9DA)
                  : AppColors.redColor,
              width: controller.isTypeValid.value ? 1 : 1.4,
            ),
          ),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<TowEvent>(
              dropdownColor: AppColors.white,
              hint: Text(
                Strings.selectType,
                style: TextStyle(
                  color: AppColors.hintColor,
                  fontSize: AppTypography.bodySize.sp,
                ),
              ),
              isExpanded: true,
              value: controller.selectedType.value,
              icon: Icon(
                Icons.keyboard_arrow_down_rounded,
                color: AppColors.primary,
                size: 25.sp,
              ),
              items: TowEvent.values.map((event) {
                return DropdownMenuItem(
                  value: event,
                  child: Text(
                    event.label,
                    style: TextStyle(
                      color: AppColors.black,
                      fontSize: AppTypography.bodySize.sp,
                      fontWeight: AppTypography.semibold,
                    ),
                  ),
                );
              }).toList(),
              onChanged: (value) {
                if (value != null) {
                  controller.selectedType.value = value;
                  controller.reportTowError.value = '';
                }
                controller.isTypeValid.value = true;
              },
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildLocationSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const TowTrackFieldLabel(
          label: AppHeadings.location,
          icon: Icons.location_on_outlined,
        ),
        SizedBox(height: 7.h),
        Material(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(14.r),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: () {
              controller.navigateToPickLoc();
              controller.reportTowError.value = '';
              controller.isLocationPicked.value = true;
            },
            child: Container(
              height: 48.h,
              padding: EdgeInsets.symmetric(horizontal: 12.w),
              decoration: BoxDecoration(
                border: Border.all(
                  color: controller.isLocationPicked.value
                      ? const Color(0xFFD0D9DA)
                      : AppColors.redColor,
                  width: controller.isLocationPicked.value ? 1 : 1.4,
                ),
                borderRadius: BorderRadius.circular(14.r),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      controller.pickedAddress.value,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: controller.pickedAddress.value ==
                                Strings.chooseOnMap
                            ? AppColors.hintColor
                            : AppColors.black,
                        fontSize: AppTypography.bodySize.sp,
                      ),
                    ),
                  ),
                  SizedBox(width: 10.w),
                  Icon(
                    Icons.my_location_rounded,
                    color: AppColors.primary,
                    size: 21.sp,
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildCommentsSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const TowTrackFieldLabel(
          label: AppHeadings.comments,
          icon: Icons.chat_bubble_outline_rounded,
          optional: true,
        ),
        SizedBox(height: 7.h),
        Container(
          decoration: BoxDecoration(
            color: AppColors.white,
            borderRadius: BorderRadius.circular(14.r),
            border: Border.all(color: const Color(0xFFD0D9DA)),
          ),
          child: TextFormField(
            controller: controller.commentController,
            textInputAction: TextInputAction.newline,
            maxLines: 3,
            inputFormatters: [
              LengthLimitingTextInputFormatter(100),
            ],
            cursorColor: AppColors.primary,
            style: TextStyle(
              color: TowTrackAuthStyle.ink,
              fontSize: AppTypography.bodySize.sp,
            ),
            decoration: InputDecoration(
              hintText: Strings.typeComment,
              hintStyle: TextStyle(
                color: AppColors.hintColor,
                fontSize: AppTypography.bodySize.sp,
              ),
              border: InputBorder.none,
              contentPadding: EdgeInsets.symmetric(
                horizontal: 12.w,
                vertical: 11.h,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildUploadSection(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const TowTrackFieldLabel(
          label: AppHeadings.uploadImage,
          icon: Icons.image_outlined,
          optional: true,
        ),
        SizedBox(height: 7.h),
        Material(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(14.r),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: () => _showAvatarPicker(context),
            child: Container(
              height: 48.h,
              padding: EdgeInsets.symmetric(horizontal: 12.w),
              decoration: BoxDecoration(
                border: Border.all(color: const Color(0xFFD0D9DA)),
                borderRadius: BorderRadius.circular(14.r),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Obx(() {
                      final hasImage = controller.imagePath.value.isNotEmpty &&
                          controller.imagePath.value != Strings.attachFile;
                      return Text(
                        hasImage
                            ? controller.imagePath.value
                            : Strings.attachFile,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: hasImage
                              ? AppColors.black
                              : AppColors.hintColor,
                          fontSize: AppTypography.bodySize.sp,
                        ),
                      );
                    }),
                  ),
                  SizedBox(width: 10.w),
                  Icon(
                    Icons.attach_file_rounded,
                    color: AppColors.primary,
                    size: 21.sp,
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  void _showAvatarPicker(BuildContext context) {
    Get.bottomSheet(
      TowTrackSheetShell(
        title: Strings.chooseImg,
        subtitle: "Select a source for the tow photo",
        icon: Icons.add_a_photo_outlined,
        child: Column(
          children: [
            TowTrackActionTile(
              icon: Icons.photo_camera_outlined,
              title: Strings.camera,
              subtitle: "Take a new photo",
              onTap: () {
                Get.back();
                controller.pickImageFromSource(ImageSource.camera);
              },
            ),
            SizedBox(height: 10.h),
            TowTrackActionTile(
              icon: Icons.photo_library_outlined,
              title: Strings.gallery,
              subtitle: "Choose from your gallery",
              onTap: () {
                Get.back();
                controller.pickImageFromSource(ImageSource.gallery);
              },
            ),
          ],
        ),
      ),
      isScrollControlled: true,
    );
  }
}
