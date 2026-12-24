import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:towtrackwhiz/Controller/Dashboard/profile_controller.dart';
import 'package:towtrackwhiz/Core/Utils/app_colors.dart';
import 'package:towtrackwhiz/Core/Theme/app_typography.dart';

class EarningProgressCard extends GetView<ProfileController> {
  const EarningProgressCard({super.key});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final earningResModel = controller.earningResModel.value;
      if (earningResModel.cycleEarning == null) {
        return const SizedBox.shrink();
      }

      final amount = '\$${earningResModel.cycleEarning!.toStringAsFixed(2)}';

      return Container(
        width: double.infinity,
        padding: EdgeInsets.symmetric(horizontal: 11.w, vertical: 9.h),
        decoration: BoxDecoration(
          color: AppColors.primary,
          borderRadius: BorderRadius.circular(15.r),
        ),
        child: Row(
          children: [
            Container(
              width: 36.w,
              height: 36.w,
              decoration: BoxDecoration(
                color: AppColors.white.withValues(alpha: 0.18),
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.account_balance_wallet_outlined,
                color: AppColors.white,
                size: 20.sp,
              ),
            ),
            SizedBox(width: 9.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    "Payout Balance",
                    style: TextStyle(
                      color: AppColors.white,
                      fontSize: AppTypography.cardTitleSize.sp,
                      fontWeight: AppTypography.bold,
                      height: 1.1,
                    ),
                  ),
                  SizedBox(height: 3.h),
                  Text(
                    'Next payout at \$10',
                    style: TextStyle(
                      color: AppColors.white.withValues(alpha: 0.86),
                      fontSize: AppTypography.eyebrowSize.sp,
                      fontWeight: AppTypography.regular,
                      height: 1.1,
                    ),
                  ),
                ],
              ),
            ),
            Container(
              height: 32.h,
              padding: EdgeInsets.symmetric(horizontal: 12.w),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: AppColors.white,
                borderRadius: BorderRadius.circular(18.r),
              ),
              child: Text(
                amount,
                style: TextStyle(
                  color: const Color(0xFF102C3E),
                  fontSize: AppTypography.bodySize.sp,
                  fontWeight: AppTypography.semibold,
                ),
              ),
            ),
          ],
        ),
      );
    });
  }
}
