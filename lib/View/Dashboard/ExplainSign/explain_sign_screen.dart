import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:towtrackwhiz/Controller/Dashboard/explain_sign_controller.dart';
import 'package:towtrackwhiz/Core/Common/Widgets/toasts.dart';
import 'package:towtrackwhiz/Core/Constants/app_strings.dart';
import 'package:towtrackwhiz/Core/Utils/app_colors.dart';
import 'package:towtrackwhiz/Model/phase2/ExplainSign/explanation_history_model.dart';
import 'package:towtrackwhiz/View/Dashboard/ExplainSign/can_i_park_here_screen.dart';
import 'package:towtrackwhiz/Core/Theme/app_typography.dart';

class ExplainSignScreen extends StatelessWidget {
  ExplainSignScreen({super.key});

  final ExplainSignController controller =
      Get.put(ExplainSignController(), permanent: false);

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _parkingCheckCard(),
        SizedBox(height: 14.h),
        Row(
          children: [
            Expanded(
              child: Text(
                'Your Explanations',
                style: GoogleFonts.poppins(
                  color: const Color(0xFF102C3E),
                  fontSize: AppTypography.cardTitleSize.sp,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            Obx(() {
              final count =
                  controller.explanationHistoryModel.value.data?.length ?? 0;
              if (count == 0) return const SizedBox.shrink();
              return Container(
                padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 5.h),
                decoration: BoxDecoration(
                  color: AppColors.lightPrimary,
                  borderRadius: BorderRadius.circular(20.r),
                ),
                child: Text(
                  count == 1 ? '1 Saved' : '$count Saved',
                  style: TextStyle(
                    color: const Color(0xFF087F87),
                    fontSize: AppTypography.eyebrowSize.sp,
                    fontWeight: AppTypography.semibold,
                  ),
                ),
              );
            }),
          ],
        ),
        SizedBox(height: 8.h),
        Expanded(child: _historyContent()),
        SizedBox(height: 10.h),
        _composer(context),
      ],
    );
  }

  Widget _parkingCheckCard() {
    return Material(
      color: Colors.transparent,
      borderRadius: BorderRadius.circular(18.r),
      child: InkWell(
        borderRadius: BorderRadius.circular(18.r),
        onTap: () => Get.to(() => const CanIParkHereScreen()),
        child: Ink(
          padding: EdgeInsets.all(14.w),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(0xFF0AD1DB), Color(0xFF12B7C2)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(18.r),
            boxShadow: const [
              BoxShadow(
                color: Color(0x2200AEB8),
                blurRadius: 12,
                offset: Offset(0, 4),
              ),
            ],
          ),
          child: Row(
            children: [
              Container(
                width: 44.w,
                height: 44.w,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(14.r),
                ),
                child: Icon(
                  Icons.local_parking_rounded,
                  color: Colors.white,
                  size: 24.sp,
                ),
              ),
              SizedBox(width: 12.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 3.h),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.18),
                        borderRadius: BorderRadius.circular(20.r),
                      ),
                      child: Text(
                        'PARKING ASSISTANT',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: AppTypography.eyebrowSize.sp,
                          fontWeight: AppTypography.semibold,
                          letterSpacing: 0.7,
                        ),
                      ),
                    ),
                    SizedBox(height: 5.h),
                    Text(
                      'Can I Park Here?',
                      style: GoogleFonts.poppins(
                        color: Colors.white,
                        fontSize: AppTypography.cardTitleSize.sp,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    SizedBox(height: 3.h),
                    Text(
                      'Check nearby signs for a right-now answer',
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.94),
                        fontSize: AppTypography.captionSize.sp,
                        height: 1.25,
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(width: 8.w),
              Icon(
                Icons.arrow_forward_ios_rounded,
                color: Colors.white,
                size: 17.sp,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _historyContent() {
    return Obx(() {
      if (controller.isHistoryLoading.value) {
        return Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox(
                width: 28.w,
                height: 28.w,
                child: CircularProgressIndicator(
                  strokeWidth: 2.5,
                  color: AppColors.primary,
                ),
              ),
              SizedBox(height: 10.h),
              Text(
                'Loading your saved explanations…',
                style: TextStyle(
                  color: const Color(0xFF66747C),
                  fontSize: AppTypography.captionSize.sp,
                  fontWeight: AppTypography.regular,
                ),
              ),
            ],
          ),
        );
      }

      if (controller.historyError.value.isNotEmpty) {
        return Center(
          child: InkWell(
            borderRadius: BorderRadius.circular(18.r),
            onTap: controller.getExplanationHistory,
            child: Container(
              padding: EdgeInsets.symmetric(horizontal: 18.w, vertical: 20.h),
              decoration: BoxDecoration(
                color: AppColors.lightPrimary,
                borderRadius: BorderRadius.circular(18.r),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.cloud_off_rounded,
                    color: AppColors.primary,
                    size: 28.sp,
                  ),
                  SizedBox(height: 8.h),
                  Text(
                    controller.historyError.value,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: const Color(0xFF102C3E),
                      fontSize: AppTypography.supportingSize.sp,
                      fontWeight: AppTypography.regular,
                    ),
                  ),
                  SizedBox(height: 5.h),
                  Text(
                    'Tap here to retry',
                    style: TextStyle(
                      color: const Color(0xFF087F87),
                      fontSize: AppTypography.eyebrowSize.sp,
                      fontWeight: AppTypography.semibold,
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      }

      final history =
          controller.explanationHistoryModel.value.data ?? const [];
      if (history.isEmpty) {
        return Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 54.w,
                height: 54.w,
                decoration: BoxDecoration(
                  color: AppColors.lightPrimary,
                  borderRadius: BorderRadius.circular(18.r),
                ),
                child: Icon(
                  Icons.auto_awesome_outlined,
                  color: AppColors.primary,
                  size: 28.sp,
                ),
              ),
              SizedBox(height: 10.h),
              Text(
                'No explanations yet',
                style: TextStyle(
                  color: const Color(0xFF102C3E),
                  fontSize: AppTypography.bodySize.sp,
                  fontWeight: AppTypography.bold,
                ),
              ),
              SizedBox(height: 4.h),
              Text(
                'Ask about a sign or add a photo below.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: AppColors.hintColor,
                  fontSize: AppTypography.captionSize.sp,
                ),
              ),
            ],
          ),
        );
      }

      return RefreshIndicator(
        backgroundColor: AppColors.white,
        color: AppColors.primary,
        onRefresh: controller.getExplanationHistory,
        child: ListView.separated(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: EdgeInsets.only(bottom: 4.h),
          itemCount: history.length,
          separatorBuilder: (_, __) => SizedBox(height: 8.h),
          itemBuilder: (context, index) => _historyCard(history[index]),
        ),
      );
    });
  }

  Widget _historyCard(ExplanationHistoryData item) {
    final imageUrl = item.imagePath?.toString() ?? '';
    final question = item.question?.trim();
    final explanation = item.explanation?.trim();

    return Material(
      color: AppColors.white,
      borderRadius: BorderRadius.circular(16.r),
      child: InkWell(
        borderRadius: BorderRadius.circular(16.r),
        onTap: () => controller.openHistoryItem(item),
        child: Container(
          padding: EdgeInsets.all(10.w),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16.r),
            border: Border.all(color: const Color(0xFFE2EAE9)),
            boxShadow: const [
              BoxShadow(
                color: Color(0x0D102C3E),
                blurRadius: 9,
                offset: Offset(0, 3),
              ),
            ],
          ),
          child: Row(
            children: [
              _historyImage(imageUrl),
              SizedBox(width: 10.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      question?.isNotEmpty == true
                          ? question!
                          : 'Sign explanation',
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.poppins(
                        color: const Color(0xFF102C3E),
                        fontSize: AppTypography.cardTitleSize.sp,
                        height: 1.25,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    if (explanation?.isNotEmpty == true) ...[
                      SizedBox(height: 3.h),
                      Text(
                        explanation!,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: AppColors.hintColor,
                          fontSize: AppTypography.eyebrowSize.sp,
                        ),
                      ),
                    ],
                    SizedBox(height: 5.h),
                    Text(
                      _formatDate(item.createdAt),
                      style: TextStyle(
                        color: AppColors.hintColor,
                        fontSize: AppTypography.eyebrowSize.sp,
                        fontWeight: AppTypography.regular,
                      ),
                    ),
                  ],
                ),
              ),
              IconButton(
                tooltip: 'Delete explanation',
                visualDensity: VisualDensity.compact,
                onPressed: () async {
                  final confirmed = await ToastAndDialog.confirmation(
                    title: ToastMsg.deleteExplanation,
                    message: ToastMsg.areYouSureToDelExplanation,
                  );
                  if (confirmed && item.id != null) {
                    await controller.deleteExplanationById(
                      id: item.id!.toInt(),
                    );
                  }
                },
                icon: Icon(
                  Icons.delete_outline_rounded,
                  color: AppColors.redColor,
                  size: 20.sp,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _historyImage(String imageUrl) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(12.r),
      child: SizedBox(
        width: 52.w,
        height: 52.w,
        child: imageUrl.isEmpty
            ? Container(
                color: AppColors.lightPrimary,
                child: Icon(
                  Icons.lightbulb_outline_rounded,
                  color: AppColors.primary,
                  size: 24.sp,
                ),
              )
            : Image.network(
                imageUrl,
                fit: BoxFit.cover,
                loadingBuilder: (context, child, progress) {
                  if (progress == null) return child;
                  return Container(
                    color: AppColors.lightPrimary,
                    alignment: Alignment.center,
                    child: SizedBox(
                      width: 17.w,
                      height: 17.w,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: AppColors.primary,
                      ),
                    ),
                  );
                },
                errorBuilder: (_, __, ___) => Container(
                  color: AppColors.lightPrimary,
                  child: Icon(
                    Icons.broken_image_outlined,
                    color: AppColors.hintColor,
                    size: 22.sp,
                  ),
                ),
              ),
      ),
    );
  }

  String _formatDate(String? value) {
    final date = DateTime.tryParse(value ?? '');
    if (date == null) return 'Saved explanation';
    return DateFormat('MMM d • h:mm a').format(date.toLocal());
  }

  Widget _composer(BuildContext context) {
    return Obx(() {
      final hasImage = controller.imagePath.value.isNotEmpty &&
          controller.imagePath.value != Strings.attachFile;
      final isLoading = controller.isLoading.value;

      return Container(
        padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(999.r),
          boxShadow: const [
            BoxShadow(
              color: Color(0x1A102C3E),
              blurRadius: 14,
              offset: Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (hasImage) ...[
              _attachedImage(),
              SizedBox(height: 7.h),
            ],
            Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Material(
                  color: AppColors.lightPrimary,
                  shape: const CircleBorder(),
                  child: IconButton(
                    tooltip: 'Add a sign photo',
                    visualDensity: VisualDensity.compact,
                    padding: EdgeInsets.zero,
                    constraints: BoxConstraints.tightFor(width: 44.w, height: 44.w),
                    onPressed: isLoading
                        ? null
                        : () => controller.showAvatarPicker(context),
                    icon: Icon(
                      Icons.add_a_photo_outlined,
                      color: AppColors.primary,
                      size: 20.sp,
                    ),
                  ),
                ),
                SizedBox(width: 7.w),
                Expanded(
                  child: TextField(
                    controller: controller.promptController,
                    enabled: !isLoading,
                    onTapOutside: (_) =>
                        FocusManager.instance.primaryFocus?.unfocus(),
                    textInputAction: TextInputAction.send,
                    minLines: 1,
                    maxLines: 4,
                    onSubmitted: (_) {
                      if (!isLoading) controller.goToExplanationScreen();
                    },
                    style: TextStyle(
                      color: const Color(0xFF102C3E),
                      fontSize: AppTypography.bodySize.sp,
                    ),
                    decoration: InputDecoration(
                      hintText: 'Ask about a sign…',
                      hintStyle: TextStyle(
                        color: AppColors.hintColor,
                        fontSize: AppTypography.bodySize.sp,
                      ),
                      border: InputBorder.none,
                      enabledBorder: InputBorder.none,
                      focusedBorder: InputBorder.none,
                      isDense: true,
                      contentPadding: EdgeInsets.symmetric(vertical: 10.h),
                    ),
                  ),
                ),
                SizedBox(width: 7.w),
                Material(
                  color: isLoading ? AppColors.lightPrimary : AppColors.primary,
                  shape: const CircleBorder(),
                  child: IconButton(
                    tooltip: 'Explain sign',
                    visualDensity: VisualDensity.compact,
                    padding: EdgeInsets.zero,
                    constraints: BoxConstraints.tightFor(width: 44.w, height: 44.w),
                    onPressed:
                        isLoading ? null : controller.goToExplanationScreen,
                    icon: isLoading
                        ? SizedBox(
                            width: 19.w,
                            height: 19.w,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: AppColors.primary,
                            ),
                          )
                        : Icon(
                            Icons.arrow_upward_rounded,
                            color: AppColors.white,
                            size: 20.sp,
                          ),
                  ),
                ),
              ],
            ),
          ],
        ),
      );
    });
  }

  Widget _attachedImage() {
    final path = controller.imagePath.value;
    return Align(
      alignment: Alignment.centerLeft,
      child: Container(
        padding: EdgeInsets.all(5.w),
        decoration: BoxDecoration(
          color: AppColors.lightPrimary,
          borderRadius: BorderRadius.circular(13.r),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(9.r),
              child: Image.file(
                File(path),
                width: 48.w,
                height: 48.w,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => Container(
                  width: 48.w,
                  height: 48.w,
                  color: AppColors.white,
                  child: Icon(
                    Icons.image_not_supported_outlined,
                    color: AppColors.hintColor,
                    size: 20.sp,
                  ),
                ),
              ),
            ),
            SizedBox(width: 8.w),
            Text(
              'Sign photo added',
              style: TextStyle(
                color: const Color(0xFF102C3E),
                fontSize: AppTypography.eyebrowSize.sp,
                fontWeight: AppTypography.semibold,
              ),
            ),
            IconButton(
              tooltip: 'Remove photo',
              visualDensity: VisualDensity.compact,
              onPressed: controller.clearImage,
              icon: Icon(
                Icons.close_rounded,
                color: AppColors.hintColor,
                size: 17.sp,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
