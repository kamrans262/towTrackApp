import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../Core/Constants/app_strings.dart';
import '../../Core/Utils/app_colors.dart';
import 'package:towtrackwhiz/Core/Theme/app_typography.dart';

class VehicleCard extends StatelessWidget {
  final String name;
  final String plate;
  final String model;
  final VoidCallback onTap;
  final VoidCallback onDelete;
  final VoidCallback onEdit;

  const VehicleCard({
    super.key,
    required this.name,
    required this.plate,
    required this.model,
    required this.onDelete,
    required this.onEdit,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      borderRadius: BorderRadius.circular(16.r),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16.r),
        child: Ink(
          padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 11.h),
          decoration: BoxDecoration(
            color: const Color(0xFFE9FAF8),
            borderRadius: BorderRadius.circular(16.r),
            border: Border(
              left: BorderSide(color: AppColors.primary, width: 4.w),
            ),
          ),
          child: Row(
            children: [
              Container(
                width: 42.w,
                height: 42.w,
                decoration: BoxDecoration(
                  color: AppColors.white.withValues(alpha: 0.82),
                  shape: BoxShape.circle,
                ),
                alignment: Alignment.center,
                child: Image.asset(
                  ImgPath.myVehicleIcon,
                  color: AppColors.primary,
                  height: 23.w,
                  width: 23.w,
                ),
              ),
              SizedBox(width: 12.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: const Color(0xFF102C3E),
                        fontSize: AppTypography.cardTitleSize.sp,
                        fontWeight: AppTypography.bold,
                      ),
                    ),
                    3.verticalSpace,
                    Text(
                      "${Strings.licensePlate}: $plate",
                      style: TextStyle(
                        color: const Color(0xFF536873),
                        fontSize: AppTypography.captionSize.sp,
                        fontWeight: AppTypography.regular,
                      ),
                    ),
                    Text(
                      "${Strings.model}: $model",
                      style: TextStyle(
                        color: const Color(0xFF536873),
                        fontSize: AppTypography.captionSize.sp,
                        fontWeight: AppTypography.regular,
                      ),
                    ),
                  ],
                ),
              ),
              _actionButton(
                icon: ImgPath.editIcon,
                color: AppColors.primary,
                onTap: onEdit,
              ),
              SizedBox(width: 6.w),
              _actionButton(
                icon: ImgPath.deleteIcon,
                color: AppColors.redColor,
                onTap: onDelete,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _actionButton({
    required String icon,
    required Color color,
    required VoidCallback onTap,
  }) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        customBorder: const CircleBorder(),
        child: Container(
          width: 34.w,
          height: 34.w,
          decoration: BoxDecoration(
            color: AppColors.white.withValues(alpha: 0.82),
            shape: BoxShape.circle,
          ),
          alignment: Alignment.center,
          child: Image.asset(
            icon,
            color: color,
            height: 17.w,
            width: 17.w,
          ),
        ),
      ),
    );
  }
}
