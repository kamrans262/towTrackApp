import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:towtrackwhiz/Core/Constants/app_strings.dart';

import '../../Controller/Dashboard/profile_controller.dart';
import '../../Core/Common/Widgets/app_button.dart';
import '../../Core/Common/Widgets/base_scaffold.dart';
import '../../Core/Common/Widgets/common_app_bar.dart';
import '../../Core/Common/Widgets/towtrack_overlay_widgets.dart';
import '../../Core/Common/validation_helper.dart';
import '../../core/Utils/app_colors.dart';
import 'package:towtrackwhiz/Core/Theme/app_typography.dart';

class AccountSettingsScreen extends GetView<ProfileController> {
  const AccountSettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BaseScaffold(
      appBar: profileSectionAppBar("Account Settings"),
      body: SingleChildScrollView(
          child: Obx(() {
            if (controller.isProfileLoading.value) {
              return Center(child: CircularProgressIndicator());
            }
            final user = controller.currentUser.value;

            return Form(
              key: controller.profileFormKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  GestureDetector(
                    onTap: () => _showAvatarPicker(context),
                    child: Container(
                      height: 130.w,
                      width: 130.w,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: AppColors.greyColor,
                        image:
                            user.avatar != null
                                ? DecorationImage(
                                  fit: BoxFit.cover,
                                  image:
                                      user.avatar!.startsWith("http")
                                          ? NetworkImage(user.avatar!)
                                          : FileImage(File(user.avatar!))
                                              as ImageProvider,
                                )
                                : null,
                      ),
                      child:
                          user.avatar == null
                              ? Icon(
                                Icons.camera_alt,
                                size: 40.w,
                                color: Colors.white,
                              )
                              : null,
                    ),
                  ),
                  30.verticalSpace,
                  _AccountAuthField(
                    heading: AppHeadings.email,
                    initialValue: user.email ?? '',
                    enabled: false,
                    textInputType: TextInputType.emailAddress,
                  ),
                  14.verticalSpace,
                  _AccountAuthField(
                    heading: AppHeadings.name,
                    initialValue: user.name ?? '',
                    textInputType: TextInputType.name,
                    onChanged: (value) => controller.updateField(name: value),
                    validator:
                        (name) => ValidationHelper.validateName(
                          name,
                          AppHeadings.name,
                        ),
                  ),
                  14.verticalSpace,
                  _AccountAuthField(
                    heading: AppHeadings.password,
                    controller: controller.passwordC,
                    textInputType: TextInputType.visiblePassword,
                    onChanged: (_) => controller.checkChanges(),
                  ),
                  14.verticalSpace,
                  _AccountAuthField(
                    heading: AppHeadings.confirmPassword,
                    controller: controller.confirmPasswordC,
                    textInputType: TextInputType.visiblePassword,
                    onChanged: (_) => controller.checkChanges(),
                  ),
                ],
              ),
            );
          }),
        ),
      bottomNavigationBar: Obx(
        () => SafeArea(
          top: false,
          child: Container(
            color: AppColors.white,
            padding: EdgeInsets.fromLTRB(16.w, 8.h, 16.w, 12.h),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                AppButton(
                  title: ActionText.update,
                  height: 52.h,
                  cornerRadius: 16.r,
                  btnColor: AppColors.primary,
                  textColor: const Color(0xFF102C3E),
                  fontSize: AppTypography.buttonSize.sp,
                  onPressed:
                      !controller.isChanged.value
                          ? null
                          : () async {
                            await controller.updateUserProfile();
                          },
                ),
                10.verticalSpace,
                AppButton(
                  title: ActionText.delete,
                  height: 52.h,
                  cornerRadius: 16.r,
                  btnColor: AppColors.redColor,
                  textColor: AppColors.white,
                  fontSize: AppTypography.buttonSize.sp,
                  onPressed: controller.deleteUserProfile,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _showAvatarPicker(BuildContext context) {
    Get.bottomSheet(
      TowTrackSheetShell(
        title: Strings.chooseImg,
        subtitle: "Select a source for your profile photo",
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

class _AccountAuthField extends StatelessWidget {
  const _AccountAuthField({
    required this.heading,
    this.initialValue,
    this.controller,
    this.enabled = true,
    this.textInputType,
    this.onChanged,
    this.validator,
  });

  final String heading;
  final String? initialValue;
  final TextEditingController? controller;
  final bool enabled;
  final TextInputType? textInputType;
  final ValueChanged<String>? onChanged;
  final FormFieldValidator<String>? validator;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: const Color(0xFFE4ECEB)),
        boxShadow: const [
          BoxShadow(
            color: Color(0x140C5157),
            blurRadius: 14,
            offset: Offset(0, 5),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Container(
            width: 3.w,
            height: 36.h,
            margin: EdgeInsets.only(left: 15.w, right: 15.w),
            decoration: BoxDecoration(
              color: AppColors.primary,
              borderRadius: BorderRadius.circular(2.r),
            ),
          ),
          Expanded(
            child: TextFormField(
              initialValue: initialValue,
              controller: controller,
              enabled: enabled,
              onChanged: onChanged,
              validator: validator,
              keyboardType: textInputType,
              cursorColor: AppColors.primary,
              style: TextStyle(
                fontSize: AppTypography.cardTitleSize.sp,
                color: const Color(0xFF102C3E),
              ),
              decoration: InputDecoration(
                isDense: true,
                contentPadding: EdgeInsets.symmetric(vertical: 10.h),
                labelText: heading,
                floatingLabelBehavior: FloatingLabelBehavior.always,
                labelStyle: TextStyle(
                  fontSize: AppTypography.bodySize.sp,
                  fontWeight: AppTypography.bold,
                  color: const Color(0xFF102C3E),
                ),
                floatingLabelStyle: TextStyle(
                  fontSize: AppTypography.bodySize.sp,
                  fontWeight: AppTypography.bold,
                  color: const Color(0xFF102C3E),
                ),
                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                disabledBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
                errorBorder: InputBorder.none,
                focusedErrorBorder: InputBorder.none,
              ),
            ),
          ),
          SizedBox(width: 16.w),
        ],
      ),
    );
  }
}
