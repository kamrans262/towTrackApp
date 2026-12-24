import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:towtrackwhiz/Core/Common/Widgets/app_button.dart';
import 'package:towtrackwhiz/Core/Constants/app_strings.dart';
import 'package:towtrackwhiz/Core/Utils/app_colors.dart';
import 'package:towtrackwhiz/Model/lookup_res_model.dart';
import 'package:towtrackwhiz/View/Dashboard/LookUp/dispute_tow_screen.dart';

import '../../../Controller/Dashboard/lookup_controller.dart';
import '../../../Core/Common/Widgets/app_web_view.dart';
import 'package:towtrackwhiz/Core/Theme/app_typography.dart';

class LookupScreen extends StatelessWidget {
  const LookupScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<LookupController>(
      init: LookupController(),
      builder: (controller) {
        return RefreshIndicator(
          backgroundColor: AppColors.scaffoldBgColor,
          color: AppColors.primary,
          onRefresh: controller.getLookupData,
          child: Obx(() {
            if (controller.isLookupLoading.value) {
              return Center(
                child: CircularProgressIndicator(color: AppColors.primary),
              );
            }

            final selectedCity = controller.selectedCity.value;
            final hasCity = selectedCity != null &&
                selectedCity.cityName != Strings.chooseYourCity;

            return SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: EdgeInsets.only(bottom: 100.h),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _buildDatabaseCard(context, controller, selectedCity),
                  SizedBox(height: 14.h),
                  InkWell(
                    borderRadius: BorderRadius.circular(18.r),
                    onTap: () => Get.to(() => const DisputeTowScreen()),
                    child: Container(
                      padding: EdgeInsets.all(15.w),
                      decoration: BoxDecoration(
                        color: AppColors.white,
                        borderRadius: BorderRadius.circular(18.r),
                        border: Border.all(color: const Color(0xFFD8E3E2)),
                        boxShadow: const [
                          BoxShadow(color: Color(0x100C5157), blurRadius: 12, offset: Offset(0, 4)),
                        ],
                      ),
                      child: Row(children: [
                        _iconBadge(Icons.fact_check_outlined),
                        SizedBox(width: 12.w),
                        Expanded(child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Dispute a Tow', style: GoogleFonts.poppins(
                              color: const Color(0xFF102C3E), fontSize: AppTypography.cardTitleSize.sp, fontWeight: AppTypography.bold)),
                            SizedBox(height: 3.h),
                            Text('Answer a few questions and organize your next steps.',
                              style: GoogleFonts.poppins(color: const Color(0xFF536873), fontSize: AppTypography.supportingSize.sp, height: 1.3)),
                          ],
                        )),
                        Icon(Icons.arrow_forward_ios_rounded, color: AppColors.primary, size: 17.sp),
                      ]),
                    ),
                  ),
                  if (hasCity) ...[
                    SizedBox(height: 14.h),
                    _buildReadyCard(),
                    SizedBox(height: 14.h),
                    _buildOpenSiteButton(selectedCity),
                    SizedBox(height: 14.h),
                    _buildNotesCard(),
                    if (selectedCity.tips?.isNotEmpty == true) ...[
                      SizedBox(height: 14.h),
                      _buildTipsCard(selectedCity.tips!),
                    ],
                  ],
                ],
              ),
            );
          }),
        );
      },
    );
  }

  Widget _buildDatabaseCard(
    BuildContext context,
    LookupController controller,
    LookupResModel? selectedCity,
  ) {
    return Container(
      padding: EdgeInsets.fromLTRB(14.w, 14.h, 14.w, 15.h),
      decoration: BoxDecoration(
        color: const Color(0xFFE9FAF8),
        borderRadius: BorderRadius.circular(20.r),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _iconBadge(Icons.open_in_new_rounded),
              SizedBox(width: 12.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "Search Official Towed Car Database",
                      style: GoogleFonts.poppins(
                        color: const Color(0xFF102C3E),
                        fontSize: AppTypography.cardTitleSize.sp,
                        fontWeight: AppTypography.bold,
                      ),
                    ),
                    SizedBox(height: 3.h),
                    Text(
                      "Select your city to be redirected to the official towing website",
                      style: GoogleFonts.poppins(
                        color: const Color(0xFF536873),
                        fontSize: AppTypography.supportingSize.sp,
                        height: 1.25,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          SizedBox(height: 15.h),
          Text(
            "Select Your City",
            style: GoogleFonts.poppins(
              color: const Color(0xFF102C3E),
              fontSize: AppTypography.bodySize.sp,
              fontWeight: FontWeight.w700,
            ),
          ),
          SizedBox(height: 7.h),
          Theme(
            data: Theme.of(context).copyWith(
              canvasColor: AppColors.white,
              highlightColor: AppColors.lightPrimary,
              hoverColor: AppColors.lightPrimary,
              splashColor: AppColors.lightPrimary,
            ),
            child: DropdownButtonFormField<LookupResModel>(
              key: ValueKey(selectedCity?.cityName),
              initialValue: selectedCity,
              dropdownColor: AppColors.white,
              items: controller.lookupList.map((city) {
                return DropdownMenuItem(
                  value: city,
                  child: Text(
                    "${city.cityName} ${city.cityCode != null && city.cityCode!.isNotEmpty ? "(${city.cityCode})" : ""}",
                    style: GoogleFonts.poppins(
                      color: const Color(0xFF102C3E),
                      fontSize: AppTypography.bodySize.sp,
                      fontWeight: AppTypography.semibold,
                    ),
                  ),
                );
              }).toList(),
              onChanged: (value) {
                controller.selectedCity.value = value;
              },
              decoration: InputDecoration(
                contentPadding: EdgeInsets.symmetric(
                  horizontal: 14.w,
                  vertical: 12.h,
                ),
                filled: true,
                fillColor: AppColors.white,
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14.r),
                  borderSide: const BorderSide(color: Color(0xFFD0D9DA)),
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14.r),
                  borderSide: const BorderSide(color: Color(0xFFD0D9DA)),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14.r),
                  borderSide: BorderSide(color: AppColors.primary, width: 1.4),
                ),
              ),
              icon: Icon(
                Icons.keyboard_arrow_down_rounded,
                color: AppColors.primary,
                size: 25.sp,
              ),
              isExpanded: true,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildReadyCard() {
    const details = [
      "License plate number (most reliable)",
      "Vehicle Identification Number (VIN)",
      "Vehicle Year, Make and Model",
      "Location where vehicle was towed from",
      "Approximate tow date",
    ];

    return _softCard(
      color: const Color(0xFFE9FAF8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              _iconBadge(Icons.assignment_outlined),
              SizedBox(width: 12.w),
              Expanded(
                child: Text(
                  "Have this information ready:",
                  style: GoogleFonts.poppins(
                    color: const Color(0xFF102C3E),
                    fontSize: AppTypography.cardTitleSize.sp,
                    fontWeight: AppTypography.bold,
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: 12.h),
          ...details.map(
            (detail) => Padding(
              padding: EdgeInsets.only(bottom: 8.h),
              child: _checkRow(detail),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildOpenSiteButton(LookupResModel city) {
    final url = city.lookupUrl;
    final title = city.buttonText?.trim().isNotEmpty == true
        ? city.buttonText!.trim()
        : "Go to ${city.cityName ?? "city"} towed car site";

    return AppButton(
      onPressed: url == null || url.isEmpty
          ? null
          : () {
              Get.to(
                () => AppWebView(
                  fileUrl: url,
                  barTitle: city.cityName ?? "",
                ),
              );
            },
      title: title,
      width: double.infinity,
      height: 50.h,
      cornerRadius: 25.r,
      btnColor: AppColors.primary,
      textColor: AppColors.white,
      fontSize: AppTypography.cardTitleSize.sp,
    );
  }

  Widget _buildNotesCard() {
    const notes = [
      "Allow 2 hours from tow time for records to appear in the system",
      "Vehicles that have been released are not searchable",
      "At least one search parameter is required",
    ];

    return _softCard(
      color: const Color(0xFFFFF5D9),
      borderColor: const Color(0xFFF3C85B),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.info_outline_rounded,
                color: const Color(0xFFB87800),
                size: 24.sp,
              ),
              SizedBox(width: 10.w),
              Text(
                "Important Notes",
                style: GoogleFonts.poppins(
                  color: const Color(0xFF9C6500),
                  fontSize: AppTypography.cardTitleSize.sp,
                  fontWeight: AppTypography.bold,
                ),
              ),
            ],
          ),
          SizedBox(height: 11.h),
          ...notes.map(
            (note) => Padding(
              padding: EdgeInsets.only(bottom: 8.h),
              child: _checkRow(
                note,
                color: const Color(0xFFB87800),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTipsCard(List<String> tips) {
    return _softCard(
      color: const Color(0xFFE9FAF8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _iconBadge(Icons.directions_car_filled_rounded),
              SizedBox(width: 12.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "Other Quick Ways to Find Your Car",
                      style: GoogleFonts.poppins(
                        color: const Color(0xFF102C3E),
                        fontSize: AppTypography.cardTitleSize.sp,
                        fontWeight: AppTypography.bold,
                      ),
                    ),
                    SizedBox(height: 3.h),
                    Text(
                      "Don't want to go through the site? Try this instead:",
                      style: GoogleFonts.poppins(
                        color: const Color(0xFF536873),
                        fontSize: AppTypography.supportingSize.sp,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          SizedBox(height: 12.h),
          ...tips.map(
            (tip) => Padding(
              padding: EdgeInsets.only(bottom: 7.h),
              child: Container(
                padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 8.h),
                decoration: BoxDecoration(
                  color: AppColors.white,
                  borderRadius: BorderRadius.circular(13.r),
                ),
                child: _checkRow(
                  tip,
                  color: const Color(0xFF38B84A),
                  compact: true,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _softCard({
    required Color color,
    required Widget child,
    Color? borderColor,
  }) {
    return Container(
      padding: EdgeInsets.all(14.w),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(20.r),
        border: borderColor == null
            ? null
            : Border.all(color: borderColor, width: 1.2),
      ),
      child: child,
    );
  }

  Widget _iconBadge(IconData icon) {
    return Container(
      width: 45.w,
      height: 45.w,
      decoration: BoxDecoration(
        color: AppColors.white.withValues(alpha: 0.72),
        shape: BoxShape.circle,
      ),
      child: Icon(icon, color: AppColors.primary, size: 25.sp),
    );
  }

  Widget _checkRow(
    String text, {
    Color color = const Color(0xFF38B84A),
    bool compact = false,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(
          Icons.check_circle_outline_rounded,
          color: color,
          size: compact ? 19.sp : 20.sp,
        ),
        SizedBox(width: 8.w),
        Expanded(
          child: Text(
            text,
            style: GoogleFonts.poppins(
              color: const Color(0xFF102C3E),
              fontSize: compact ? 12.sp : 13.sp,
              height: 1.22,
              fontWeight: AppTypography.regular,
            ),
          ),
        ),
      ],
    );
  }
}
