import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../../Utils/app_colors.dart';
import 'package:towtrackwhiz/Core/Theme/app_typography.dart';

class ErrorDialogBody extends StatelessWidget {
  final Function? ok;
  final String? message;
  final String? title;

  const ErrorDialogBody({
    super.key,
    this.ok,
    this.message,
    this.title,
  });

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {},
      child: Dialog(
        backgroundColor: Colors.transparent,
        elevation: 0,
        insetPadding: EdgeInsets.symmetric(horizontal: 28.w),
        child: Container(
          padding: EdgeInsets.fromLTRB(22.w, 22.h, 22.w, 18.h),
          decoration: BoxDecoration(
            color: AppColors.white,
            borderRadius: BorderRadius.circular(24.r),
            border: Border.all(color: const Color(0xFFE6EEEE)),
            boxShadow: const [
              BoxShadow(
                color: Color(0x26102C3E),
                blurRadius: 28,
                offset: Offset(0, 12),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 58.w,
                height: 58.w,
                decoration: BoxDecoration(
                  color: const Color(0xFFFFF0F0),
                  borderRadius: BorderRadius.circular(19.r),
                ),
                child: Icon(
                  Icons.error_outline_rounded,
                  color: AppColors.redColor,
                  size: 31.sp,
                ),
              ),
              SizedBox(height: 15.h),
              Text(
                title?.trim().isNotEmpty == true
                    ? title!.trim()
                    : 'Something went wrong',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: const Color(0xFF102C3E),
                  fontSize: AppTypography.pageTitleSize.sp,
                  fontWeight: AppTypography.bold,
                  height: 1.2,
                ),
              ),
              SizedBox(height: 8.h),
              Text(
                message?.trim().isNotEmpty == true
                    ? message!.trim()
                    : 'Please try again.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: const Color(0xFF66747C),
                  fontSize: AppTypography.bodySize.sp,
                  height: 1.45,
                ),
              ),
              SizedBox(height: 20.h),
              SizedBox(
                width: double.infinity,
                height: 48.h,
                child: ElevatedButton(
                  onPressed: () async {
                    Get.back(result: true);
                    ok?.call();
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: AppColors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16.r),
                    ),
                  ),
                  child: Text(
                    'OK',
                    style: TextStyle(
                      fontSize: AppTypography.bodySize.sp,
                      fontWeight: AppTypography.semibold,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
