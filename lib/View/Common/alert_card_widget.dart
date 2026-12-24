import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:towtrackwhiz/Core/Common/Widgets/common_cache_image.dart';
import 'package:towtrackwhiz/Core/Common/Widgets/enlarge_image_view.dart';
import 'package:towtrackwhiz/Core/Common/helper.dart';
import 'package:towtrackwhiz/Core/Constants/app_strings.dart';
import 'package:towtrackwhiz/Core/Utils/app_colors.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:towtrackwhiz/Core/Theme/app_typography.dart';

class AlertCardWidget extends StatelessWidget {
  final String status;
  final String title;
  final String location;
  final String latitude;
  final String longitude;
  final String imgUrl;
  final String time;
  final String upVote;
  final String downVote;
  final Color? tileColor;
  final Function()? onTapUpVote;
  final Function()? onTapDownVote;

  const AlertCardWidget({
    super.key,
    required this.status,
    required this.title,
    required this.location,
    required this.imgUrl,
    required this.time,
    this.upVote = "0",
    this.downVote = "0",
    this.onTapUpVote,
    this.onTapDownVote,
    required this.latitude,
    required this.longitude,
    this.tileColor,
  });

  @override
  Widget build(BuildContext context) {
    final bool isVerified = status.toLowerCase() == "verified";

    return Container(
      margin: EdgeInsets.symmetric(vertical: 7.h),
      decoration: BoxDecoration(
        color: tileColor ?? AppColors.white,
        borderRadius: BorderRadius.circular(18.r),
        border: Border.all(color: AppColors.primary.withValues(alpha: 0.18)),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withValues(alpha: 0.09),
            blurRadius: 16.r,
            offset: Offset(0, 6.h),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(18.r),
        child: Stack(
          children: [
            Padding(
              padding: EdgeInsets.only(left: 5.w),
              child: Padding(
                padding: EdgeInsets.fromLTRB(14.w, 13.h, 14.w, 12.h),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 34.w,
                          height: 34.w,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color:
                                isVerified
                                    ? AppColors.lightGreenColor
                                    : AppColors.lightRed.withValues(alpha: 0.35),
                            shape: BoxShape.circle,
                          ),
                          child:
                              isVerified
                                  ? Icon(
                                    Icons.check_rounded,
                                    color: AppColors.greenColor,
                                    size: 21.w,
                                  )
                                  : Image.asset(
                                    ImgPath.alertIcon,
                                    height: 19.w,
                                    width: 19.w,
                                  ),
                        ),
                        SizedBox(width: 8.w),
                        Container(
                          padding: EdgeInsets.symmetric(
                            horizontal: 11.w,
                            vertical: 5.h,
                          ),
                          decoration: BoxDecoration(
                            color:
                                isVerified
                                    ? AppColors.lightGreenColor
                                    : AppColors.lightRed.withValues(alpha: 0.28),
                            borderRadius: BorderRadius.circular(20.r),
                          ),
                          child: Text(
                            isVerified ? Strings.verified : Strings.emergency,
                            style: Get.textTheme.bodyMedium?.copyWith(
                              color:
                                  isVerified
                                      ? AppColors.greenColor
                                      : AppColors.redColor,
                              fontWeight: AppTypography.semibold,
                            ),
                          ),
                        ),
                        const Spacer(),
                        Text(
                          Helper.timeAgo(time),
                          style: Get.textTheme.bodySmall?.copyWith(
                            color: AppColors.greyColor,
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 10.h),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                TowEventExtension.fromValue(title)?.label ??
                                    title,
                                style: Get.textTheme.titleMedium?.copyWith(
                                  color: const Color(0xFF122536),
                                  fontWeight: AppTypography.semibold,
                                ),
                              ),
                              SizedBox(height: 3.h),
                              GestureDetector(
                                onTap: () {
                                  openMap(
                                    double.parse(latitude),
                                    double.parse(longitude),
                                  );
                                },
                                child: Text(
                                  location,
                                  style: Get.textTheme.bodyMedium?.copyWith(
                                    color: const Color(0xFF344054),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        SizedBox(width: 10.w),
                        if (imgUrl.isNotEmpty)
                          GestureDetector(
                            onTap: () {
                              Get.to(() => EnlargeImageView(path: imgUrl));
                            },
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(14.r),
                              child: CommonCacheImage(
                                imgUrl: imgUrl,
                                height: 48.w,
                                width: 48.w,
                              ),
                            ),
                          )
                        else
                          Material(
                            color: AppColors.lightPrimary,
                            borderRadius: BorderRadius.circular(14.r),
                            child: InkWell(
                              borderRadius: BorderRadius.circular(14.r),
                              onTap: () {
                                openMap(
                                  double.parse(latitude),
                                  double.parse(longitude),
                                );
                              },
                              child: SizedBox(
                                height: 48.w,
                                width: 48.w,
                                child: Icon(
                                  Icons.location_on_rounded,
                                  color: AppColors.redColor,
                                  size: 27.w,
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                    SizedBox(height: 12.h),
                    Material(
                      color: AppColors.white,
                      borderRadius: BorderRadius.circular(24.r),
                      child: InkWell(
                        onTap: onTapUpVote,
                        borderRadius: BorderRadius.circular(24.r),
                        child: Container(
                          height: 40.h,
                          width: double.infinity,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(24.r),
                            border: Border.all(
                              color: AppColors.primary,
                              width: 1.5.w,
                            ),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.thumb_up_alt_rounded,
                                color: AppColors.primary,
                                size: 19.w,
                              ),
                              SizedBox(width: 8.w),
                              Text(
                                upVote,
                                style: Get.textTheme.titleSmall?.copyWith(
                                  color: const Color(0xFF122536),
                                  fontWeight: AppTypography.semibold,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Positioned(
              left: 0,
              top: 0,
              bottom: 0,
              width: 5.w,
              child: const DecoratedBox(
                decoration: BoxDecoration(color: AppColors.primary),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> openMap(double latitude, double longitude) async {
    final String googleUrl =
        'https://www.google.com/maps/search/?api=1&query=$latitude,$longitude';
    final String appleUrl = 'https://maps.apple.com/?q=$latitude,$longitude';

    final Uri url = Uri.parse(Platform.isIOS ? appleUrl : googleUrl);

    if (await canLaunchUrl(url)) {
      await launchUrl(url, mode: LaunchMode.externalApplication);
    } else {
      throw 'Could not open the map.';
    }
  }
}
