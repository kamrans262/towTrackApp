import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:towtrackwhiz/Controller/Dashboard/explain_sign_controller.dart';
import 'package:towtrackwhiz/Core/Common/Widgets/base_scaffold.dart';
import 'package:towtrackwhiz/Core/Common/Widgets/common_app_bar.dart';
import 'package:towtrackwhiz/Core/Constants/app_strings.dart';
import 'package:towtrackwhiz/Core/Utils/app_colors.dart';

class SignExplanationScreen extends StatelessWidget {
  SignExplanationScreen({super.key});

  final ExplainSignController controller = Get.find<ExplainSignController>();

  @override
  Widget build(BuildContext context) {
    return BaseScaffold(
      appBar: profileSectionAppBar(Strings.aiSignExplanation),
      body: Obx(() {
        final data = controller.currentExplanation.value;
        if (data == null) {
          return Center(
            child: _emptyState(
              title: 'Explanation unavailable',
              message: 'Return to Explain and try your question again.',
              icon: Icons.lightbulb_outline_rounded,
            ),
          );
        }

        final explanation = controller.displayedText.value.isNotEmpty
            ? controller.displayedText.value
            : data.explanation ?? '';

        return SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (data.imagePath?.isNotEmpty == true) ...[
                _signImage(data.imagePath!),
                SizedBox(height: 14.h),
              ],
              _questionCard(data.question),
              SizedBox(height: 12.h),
              _answerCard(explanation),
              SizedBox(height: 12.h),
              _disclaimerCard(data.disclaimer),
              if (data.createdAt?.isNotEmpty == true) ...[
                SizedBox(height: 12.h),
                _dateLabel(data.createdAt!),
              ],
              SizedBox(height: 8.h),
            ],
          ),
        );
      }),
    );
  }

  Widget _signImage(String imagePath) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(18.r),
      child: Image.network(
        imagePath,
        height: 190.h,
        width: double.infinity,
        fit: BoxFit.cover,
        loadingBuilder: (context, child, progress) {
          if (progress == null) return child;
          return Container(
            height: 190.h,
            color: AppColors.lightPrimary,
            alignment: Alignment.center,
            child: CircularProgressIndicator(
              color: AppColors.primary,
              value: progress.expectedTotalBytes == null
                  ? null
                  : progress.cumulativeBytesLoaded /
                      progress.expectedTotalBytes!,
            ),
          );
        },
        errorBuilder: (_, __, ___) => Container(
          height: 150.h,
          decoration: BoxDecoration(
            color: AppColors.lightPrimary,
            borderRadius: BorderRadius.circular(18.r),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.broken_image_outlined,
                color: AppColors.hintColor,
                size: 28.sp,
              ),
              SizedBox(height: 6.h),
              Text(
                'Sign photo could not be loaded',
                style: TextStyle(
                  color: AppColors.hintColor,
                  fontSize: 11.sp,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _questionCard(String? question) {
    return Container(
      padding: EdgeInsets.all(14.w),
      decoration: BoxDecoration(
        color: AppColors.lightPrimary,
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: const Color(0xFFD8F2EF)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 34.w,
            height: 34.w,
            decoration: BoxDecoration(
              color: AppColors.white,
              borderRadius: BorderRadius.circular(11.r),
            ),
            child: Icon(
              Icons.chat_bubble_outline_rounded,
              color: AppColors.primary,
              size: 18.sp,
            ),
          ),
          SizedBox(width: 10.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  Strings.question,
                  style: TextStyle(
                    color: const Color(0xFF087F87),
                    fontSize: 10.sp,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                SizedBox(height: 3.h),
                Text(
                  question?.trim().isNotEmpty == true
                      ? question!
                      : 'Parking sign explanation',
                  style: TextStyle(
                    color: const Color(0xFF102C3E),
                    fontSize: 13.sp,
                    height: 1.35,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _answerCard(String explanation) {
    return Container(
      padding: EdgeInsets.all(15.w),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(18.r),
        border: Border.all(color: const Color(0xFFE2EAE9)),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0D102C3E),
            blurRadius: 12,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 34.w,
                height: 34.w,
                decoration: BoxDecoration(
                  color: AppColors.lightPrimary,
                  borderRadius: BorderRadius.circular(11.r),
                ),
                child: Icon(
                  Icons.auto_awesome_rounded,
                  color: AppColors.primary,
                  size: 19.sp,
                ),
              ),
              SizedBox(width: 9.w),
              Expanded(
                child: Text(
                  'Sign explanation',
                  style: TextStyle(
                    color: const Color(0xFF102C3E),
                    fontSize: 14.sp,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: 12.h),
          if (explanation.trim().isEmpty)
            Text(
              'No explanation was returned. Please try again.',
              style: TextStyle(
                color: AppColors.hintColor,
                fontSize: 13.sp,
              ),
            )
          else
            _formattedExplanation(explanation),
        ],
      ),
    );
  }

  Widget _formattedExplanation(String value) {
    final lines = value.split('\n');
    final numberPattern = RegExp(r'^(\d+)[.)]\s+(.*)$');

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final rawLine in lines)
          if (rawLine.trim().isEmpty)
            SizedBox(height: 6.h)
          else
            _answerLine(rawLine.trim(), numberPattern),
      ],
    );
  }

  Widget _answerLine(String line, RegExp numberPattern) {
    final isBullet =
        line.startsWith('- ') || line.startsWith('* ') || line.startsWith('• ');
    final numberMatch = numberPattern.firstMatch(line);

    if (isBullet) {
      return Padding(
        padding: EdgeInsets.only(bottom: 6.h),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: EdgeInsets.only(top: 6.h, right: 8.w),
              child: Container(
                width: 6.w,
                height: 6.w,
                decoration: BoxDecoration(
                  color: AppColors.primary,
                  shape: BoxShape.circle,
                ),
              ),
            ),
            Expanded(child: _answerText(line.substring(2).trim())),
          ],
        ),
      );
    }

    if (numberMatch != null) {
      return Padding(
        padding: EdgeInsets.only(bottom: 7.h),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 22.w,
              height: 22.w,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: AppColors.lightPrimary,
                borderRadius: BorderRadius.circular(7.r),
              ),
              child: Text(
                numberMatch.group(1)!,
                style: TextStyle(
                  color: const Color(0xFF087F87),
                  fontSize: 9.sp,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            SizedBox(width: 8.w),
            Expanded(child: _answerText(numberMatch.group(2)!)),
          ],
        ),
      );
    }

    return Padding(
      padding: EdgeInsets.only(bottom: 5.h),
      child: _answerText(line),
    );
  }

  Widget _answerText(String value) {
    return Text(
      value,
      style: TextStyle(
        color: const Color(0xFF243A45),
        fontSize: 12.sp,
        height: 1.5,
      ),
    );
  }

  Widget _disclaimerCard(String? disclaimer) {
    final text = disclaimer?.trim().isNotEmpty == true
        ? disclaimer!.trim()
        : 'AI generated information can be incomplete. Check the full sign, nearby signs, and official local rules.';

    return Container(
      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 11.h),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF5DF),
        borderRadius: BorderRadius.circular(14.r),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            Icons.shield_outlined,
            color: const Color(0xFFB87800),
            size: 18.sp,
          ),
          SizedBox(width: 8.w),
          Expanded(
            child: Text(
              text,
              style: TextStyle(
                color: const Color(0xFF725C2F),
                fontSize: 10.sp,
                height: 1.4,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _dateLabel(String value) {
    final date = DateTime.tryParse(value);
    if (date == null) return const SizedBox.shrink();

    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(
          Icons.schedule_rounded,
          color: AppColors.hintColor,
          size: 13.sp,
        ),
        SizedBox(width: 5.w),
        Text(
          DateFormat('MMM d, yyyy • h:mm a').format(date.toLocal()),
          style: TextStyle(
            color: AppColors.hintColor,
            fontSize: 10.sp,
          ),
        ),
      ],
    );
  }

  Widget _emptyState({
    required String title,
    required String message,
    required IconData icon,
  }) {
    return Container(
      padding: EdgeInsets.all(18.w),
      decoration: BoxDecoration(
        color: AppColors.lightPrimary,
        borderRadius: BorderRadius.circular(18.r),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: AppColors.primary, size: 30.sp),
          SizedBox(height: 8.h),
          Text(
            title,
            style: TextStyle(
              color: const Color(0xFF102C3E),
              fontSize: 15.sp,
              fontWeight: FontWeight.w700,
            ),
          ),
          SizedBox(height: 4.h),
          Text(
            message,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: AppColors.hintColor,
              fontSize: 11.sp,
              height: 1.35,
            ),
          ),
        ],
      ),
    );
  }
}
);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final rawLine in lines)
          if (rawLine.trim().isEmpty)
            SizedBox(height: 6.h)
          else
            _answerLine(rawLine.trim(), numberPattern),
      ],
    );
  }

  Widget _answerLine(String line, RegExp numberPattern) {
    final isBullet =
        line.startsWith('- ') || line.startsWith('* ') || line.startsWith('• ');
    final numberMatch = numberPattern.firstMatch(line);

    if (isBullet) {
      return Padding(
        padding: EdgeInsets.only(bottom: 6.h),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: EdgeInsets.only(top: 6.h, right: 8.w),
              child: Container(
                width: 6.w,
                height: 6.w,
                decoration: BoxDecoration(
                  color: AppColors.primary,
                  shape: BoxShape.circle,
                ),
              ),
            ),
            Expanded(child: _answerText(line.substring(2).trim())),
          ],
        ),
      );
    }

    if (numberMatch != null) {
      return Padding(
        padding: EdgeInsets.only(bottom: 7.h),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 22.w,
              height: 22.w,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: AppColors.lightPrimary,
                borderRadius: BorderRadius.circular(7.r),
              ),
              child: Text(
                numberMatch.group(1)!,
                style: TextStyle(
                  color: const Color(0xFF087F87),
                  fontSize: 9.sp,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            SizedBox(width: 8.w),
            Expanded(child: _answerText(numberMatch.group(2)!)),
          ],
        ),
      );
    }

    return Padding(
      padding: EdgeInsets.only(bottom: 5.h),
      child: _answerText(line),
    );
  }

  Widget _answerText(String value) {
    return Text(
      value,
      style: TextStyle(
        color: const Color(0xFF243A45),
        fontSize: 12.sp,
        height: 1.5,
      ),
    );
  }

  Widget _disclaimerCard(String? disclaimer) {
    final text = disclaimer?.trim().isNotEmpty == true
        ? disclaimer!.trim()
        : 'AI generated information can be incomplete. Check the full sign, nearby signs, and official local rules.';

    return Container(
      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 11.h),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF5DF),
        borderRadius: BorderRadius.circular(14.r),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            Icons.shield_outlined,
            color: const Color(0xFFB87800),
            size: 18.sp,
          ),
          SizedBox(width: 8.w),
          Expanded(
            child: Text(
              text,
              style: TextStyle(
                color: const Color(0xFF725C2F),
                fontSize: 10.sp,
                height: 1.4,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _dateLabel(String value) {
    final date = DateTime.tryParse(value);
    if (date == null) return const SizedBox.shrink();

    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(
          Icons.schedule_rounded,
          color: AppColors.hintColor,
          size: 13.sp,
        ),
        SizedBox(width: 5.w),
        Text(
          DateFormat('MMM d, yyyy • h:mm a').format(date.toLocal()),
          style: TextStyle(
            color: AppColors.hintColor,
            fontSize: 10.sp,
          ),
        ),
      ],
    );
  }

  Widget _emptyState({
    required String title,
    required String message,
    required IconData icon,
  }) {
    return Container(
      padding: EdgeInsets.all(18.w),
      decoration: BoxDecoration(
        color: AppColors.lightPrimary,
        borderRadius: BorderRadius.circular(18.r),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: AppColors.primary, size: 30.sp),
          SizedBox(height: 8.h),
          Text(
            title,
            style: TextStyle(
              color: const Color(0xFF102C3E),
              fontSize: 15.sp,
              fontWeight: FontWeight.w700,
            ),
          ),
          SizedBox(height: 4.h),
          Text(
            message,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: AppColors.hintColor,
              fontSize: 11.sp,
              height: 1.35,
            ),
          ),
        ],
      ),
    );
  }
}
