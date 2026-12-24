import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../core/Constants/app_strings.dart';
import '../../../core/Utils/app_colors.dart';
import 'package:towtrackwhiz/Core/Theme/app_typography.dart';

AppBar? get commonAppBar {
  return AppBar(
    // leading: SizedBox.shrink(),
    // leadingWidth: 0,
    centerTitle: false,
    iconTheme: IconThemeData(color: AppColors.primary),
    backgroundColor: AppColors.scaffoldBgColor,
    surfaceTintColor: AppColors.scaffoldBgColor,
    title: Image.asset(
      ImgPath.appLogo1,
      // width: Get.width * 0.5,
      fit: BoxFit.fitHeight,
      height: 40.w,
    ),
  );
}


PreferredSizeWidget profileSectionAppBar(String title) {
  return AppBar(
    automaticallyImplyLeading: true,
    leading: const BackButton(),
    leadingWidth: 52.w,
    iconTheme: IconThemeData(
      color: AppColors.primary,
      size: 23.sp,
    ),
    titleSpacing: 0,
    centerTitle: false,
    backgroundColor: AppColors.white,
    surfaceTintColor: Colors.transparent,
    elevation: 0,
    title: Text(
      title,
      style: GoogleFonts.poppins(
        color: AppColors.black,
        fontSize: AppTypography.sectionTitleSize.sp,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.2,
      ),
    ),
    bottom: PreferredSize(
      preferredSize: Size.fromHeight(1.h),
      child: Container(
        height: 1.h,
        color: const Color(0xFFE8EEEE),
      ),
    ),
  );
}
