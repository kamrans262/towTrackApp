import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:towtrackwhiz/Controller/Dashboard/home_controller.dart';
import 'package:towtrackwhiz/Core/Common/Widgets/app_button.dart';
import 'package:towtrackwhiz/Core/Common/Widgets/app_heading_text_field.dart';
import 'package:towtrackwhiz/Core/Common/Widgets/towtrack_overlay_widgets.dart';
import 'package:towtrackwhiz/Core/Constants/app_strings.dart';
import 'package:towtrackwhiz/Core/Utils/app_colors.dart';

class ReportTowActivityDialog extends GetView<HomeController> {
  const ReportTowActivityDialog({super.key});

  @override
  Widget build(BuildContext context) {
    return Dialog(
      insetPadding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 24.h),
      backgroundColor: AppColors.white,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(26.r),
      ),
      child: ConstrainedBox(
        constraints: BoxConstraints(maxHeight: context.height * 0.86),
        child: Padding(
          padding: EdgeInsets.fromLTRB(20.w, 18.h, 20.w, 18.h),
          child: SingleChildScrollView(
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TowTrackPanelHeader(
                  title: AppHeadings.reportTowActivity,
                  subtitle: "Help your community stay informed",
                  icon: Icons.campaign_rounded,
                  onClose: () => Get.back(),
                ),
                SizedBox(height: 22.h),
                Obx(_buildTypeSection),
                SizedBox(height: 18.h),
                Obx(_buildLocationSection),
                SizedBox(height: 18.h),
                AppHeadingTextField(
                  contentPadding: EdgeInsets.fromLTRB(14.w, 14.h, 14.w, 14.h),
                  controller: controller.commentController,
                  heading: AppHeadings.comments,
                  hintText: Strings.typeComment,
                  fillColor: AppColors.scaffoldBgColor,
                  filled: true,
                  textInputAction: TextInputAction.newline,
                  textInputType: TextInputType.multiline,
                  maxLines: 4,
                  inputFormatters: [
                    LengthLimitingTextInputFormatter(100),
                  ],
                ),
                SizedBox(height: 18.h),
                _buildUploadSection(context),
                SizedBox(height: 22.h),
                AppButton(
                  onPressed: controller.reportTow,
                  title: ActionText.submitReport,
                  width: double.infinity,
                  height: 52.h,
                  cornerRadius: 16.r,
                  btnColor: AppColors.primary,
                  textColor: AppColors.white,
                ),
              ],
            ),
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
        SizedBox(height: 9.h),
        Container(
          padding: EdgeInsets.symmetric(horizontal: 14.w),
          decoration: BoxDecoration(
            color: AppColors.scaffoldBgColor,
            borderRadius: BorderRadius.circular(14.r),
            border: Border.all(
              color: controller.isTypeValid.value
                  ? const Color(0xFFE4ECEB)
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
                  fontSize: 14.sp,
                ),
              ),
              isExpanded: true,
              value: controller.selectedType.value,
              icon: Icon(
                Icons.keyboard_arrow_down_rounded,
                color: AppColors.primary,
                size: 24.sp,
              ),
              items: TowEvent.values.map((event) {
                return DropdownMenuItem(
                  value: event,
                  child: Text(
                    event.label,
                    style: TextStyle(
                      color: AppColors.black,
                      fontSize: 14.sp,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                );
              }).toList(),
              onChanged: (value) {
                if (value != null) {
                  controller.selectedType.value = value;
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
        SizedBox(height: 9.h),
        Material(
          color: AppColors.scaffoldBgColor,
          borderRadius: BorderRadius.circular(14.r),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: () {
              controller.navigateToPickLoc();
              controller.isLocationPicked.value = true;
            },
            child: Container(
              padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 14.h),
              decoration: BoxDecoration(
                border: Border.all(
                  color: controller.isLocationPicked.value
                      ? const Color(0xFFE4ECEB)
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
                        fontSize: 14.sp,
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

  Widget _buildUploadSection(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const TowTrackFieldLabel(
          label: AppHeadings.uploadImage,
          icon: Icons.image_outlined,
          optional: true,
        ),
        SizedBox(height: 9.h),
        Material(
          color: AppColors.scaffoldBgColor,
          borderRadius: BorderRadius.circular(14.r),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: () => _showAvatarPicker(context),
            child: Container(
              padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 14.h),
              decoration: BoxDecoration(
                border: Border.all(color: const Color(0xFFE4ECEB)),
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
                          fontSize: 14.sp,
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
