import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:towtrackwhiz/Core/Common/Widgets/app_button.dart';
import 'package:towtrackwhiz/Core/Common/Widgets/base_scaffold.dart';
import 'package:towtrackwhiz/Core/Common/Widgets/common_app_bar.dart';
import 'package:towtrackwhiz/Core/Utils/app_colors.dart';

class DisputeTowScreen extends StatefulWidget {
  const DisputeTowScreen({super.key});

  @override
  State<DisputeTowScreen> createState() => _DisputeTowScreenState();
}

class _DisputeTowScreenState extends State<DisputeTowScreen> {
  static const questions = [
    'Was a tow-away or parking restriction sign clearly posted?',
    'Did the posted sign explain the restriction that led to the tow?',
    'Were you charged more than the rate shown or quoted?',
    'Were you given an itemized receipt or written explanation?',
    'Do you have photos, notices, receipts, or other records?',
    'Have you asked the city or tow company for the reason and review process?',
  ];

  static const states = [
    'Washington DC',
    'Georgia',
    'Texas',
    'Illinois',
    'New York',
    'California',
  ];

  String? stateName;
  String? towType;
  int step = 0;
  int _transitionDirection = 1;
  double _progressFrom = 0;
  final answers = <int, String>{};

  void _goToStep(int nextStep) {
    setState(() {
      _transitionDirection = nextStep >= step ? 1 : -1;
      _progressFrom = step / questions.length;
      step = nextStep;
    });
  }

  @override
  Widget build(BuildContext context) => BaseScaffold(
        appBar: profileSectionAppBar('Dispute a Tow'),
        body: ListView(
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          padding: EdgeInsets.fromLTRB(18.w, 14.h, 18.w, 24.h),
          children: [
            if (step > 0 && step <= questions.length) _progressHeader(),
            if (step > questions.length) _summaryHeader(),
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 320),
              switchInCurve: Curves.easeOutCubic,
              switchOutCurve: Curves.easeInCubic,
              transitionBuilder: (child, animation) {
                final slide = Tween<Offset>(
                  begin: Offset(_transitionDirection * 0.045, 0),
                  end: Offset.zero,
                ).animate(CurvedAnimation(parent: animation, curve: Curves.easeOutCubic));
                return FadeTransition(
                  opacity: animation,
                  child: SlideTransition(position: slide, child: child),
                );
              },
              child: KeyedSubtree(
                key: ValueKey(step),
                child: step == 0
                    ? _start()
                    : step <= questions.length
                        ? _question()
                        : _summary(),
              ),
            ),
          ],
        ),
      );

  Widget _start() => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _heroCard(),
          SizedBox(height: 22.h),
          _sectionTitle('Where did the tow happen?', icon: Icons.location_on_outlined),
          SizedBox(height: 10.h),
          DropdownButtonFormField<String>(
            initialValue: stateName,
            isExpanded: true,
            icon: Icon(Icons.keyboard_arrow_down_rounded, color: AppColors.primary, size: 24.sp),
            decoration: _fieldDecoration('Select your state or district').copyWith(
              prefixIcon: Icon(Icons.map_outlined, color: AppColors.primary, size: 20.sp),
            ),
            items: states
                .map((value) => DropdownMenuItem(value: value, child: Text(value)))
                .toList(),
            onChanged: (value) => setState(() => stateName = value),
          ),
          SizedBox(height: 22.h),
          _sectionTitle('Who arranged the tow?', icon: Icons.local_shipping_outlined),
          SizedBox(height: 10.h),
          Row(
            children: [
              Expanded(
                child: _choiceCard(
                  icon: Icons.account_balance_outlined,
                  title: 'City',
                  subtitle: 'Public authority',
                  selected: towType == 'City',
                  onTap: () => setState(() => towType = 'City'),
                ),
              ),
              SizedBox(width: 10.w),
              Expanded(
                child: _choiceCard(
                  icon: Icons.business_outlined,
                  title: 'Private company',
                  subtitle: 'Property or business',
                  selected: towType == 'Private company',
                  onTap: () => setState(() => towType = 'Private company'),
                ),
              ),
            ],
          ),
          SizedBox(height: 22.h),
          AppButton(
            title: 'Start questions',
            onPressed: stateName == null || towType == null ? null : () => _goToStep(1),
            height: 50.h,
            cornerRadius: 999.r,
            fontSize: 15.sp,
          ),
          SizedBox(height: 16.h),
          _disclaimer(),
        ],
      );

  Widget _heroCard() => Container(
        padding: EdgeInsets.all(17.w),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [Color(0xFF0AD1DB), Color(0xFF12B7C2)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(22.r),
          boxShadow: const [
            BoxShadow(
              color: Color(0x2000AEB8),
              blurRadius: 16,
              offset: Offset(0, 6),
            ),
          ],
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 46.w,
              height: 46.w,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.2),
                borderRadius: BorderRadius.circular(15.r),
              ),
              child: Icon(Icons.fact_check_outlined, color: Colors.white, size: 24.sp),
            ),
            SizedBox(width: 13.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Understand your next steps',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 16.sp,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  SizedBox(height: 5.h),
                  Text(
                    'A short guided review helps you organize the facts and documents related to your tow.',
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.94),
                      fontSize: 12.sp,
                      height: 1.35,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      );

  Widget _progressHeader() => Padding(
        padding: EdgeInsets.only(bottom: 20.h),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 11.w, vertical: 6.h),
                  decoration: BoxDecoration(
                    color: AppColors.lightPrimary,
                    borderRadius: BorderRadius.circular(30.r),
                  ),
                  child: Text(
                    'STEP ${step.toString().padLeft(2, '0')}',
                    style: TextStyle(
                      color: const Color(0xFF087F87),
                      fontSize: 10.sp,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 0.7,
                    ),
                  ),
                ),
                const Spacer(),
                Text(
                  '$step OF ${questions.length}',
                  style: TextStyle(
                    color: AppColors.hintColor,
                    fontSize: 11.sp,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.3,
                  ),
                ),
              ],
            ),
            SizedBox(height: 10.h),
            ClipRRect(
              borderRadius: BorderRadius.circular(8.r),
              child: TweenAnimationBuilder<double>(
                tween: Tween(begin: _progressFrom, end: step / questions.length),
                duration: const Duration(milliseconds: 380),
                curve: Curves.easeOutCubic,
                builder: (context, value, _) => LinearProgressIndicator(
                  value: value,
                  minHeight: 6.h,
                  color: AppColors.primary,
                  backgroundColor: AppColors.lightPrimary,
                ),
              ),
            ),
          ],
        ),
      );

  Widget _question() {
    final index = step - 1;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          padding: EdgeInsets.all(18.w),
          decoration: BoxDecoration(
            color: AppColors.white,
            borderRadius: BorderRadius.circular(20.r),
            border: Border.all(color: const Color(0xFFE3ECEC)),
            boxShadow: const [
              BoxShadow(color: Color(0x0C102C3E), blurRadius: 14, offset: Offset(0, 4)),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(Icons.help_outline_rounded, color: AppColors.primary, size: 20.sp),
                  SizedBox(width: 7.w),
                  Text(
                    'TOW DETAILS',
                    style: TextStyle(
                      color: AppColors.hintColor,
                      fontSize: 10.sp,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 0.8,
                    ),
                  ),
                ],
              ),
              SizedBox(height: 14.h),
              Text(
                questions[index],
                style: TextStyle(
                  color: const Color(0xFF102C3E),
                  fontSize: 18.sp,
                  height: 1.28,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
        SizedBox(height: 18.h),
        for (final option in const ['Yes', 'No', 'Not sure'])
          Padding(
            padding: EdgeInsets.only(bottom: 10.h),
            child: _answerCard(
              value: option,
              selected: answers[index] == option,
              onTap: () => setState(() => answers[index] = option),
            ),
          ),
        SizedBox(height: 10.h),
        Row(
          children: [
            if (step > 1)
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => _goToStep(step - 1),
                  icon: const Icon(Icons.arrow_back_rounded),
                  label: const Text('Back'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: const Color(0xFF102C3E),
                    side: const BorderSide(color: Color(0xFFD8E3E2)),
                    padding: EdgeInsets.symmetric(vertical: 13.h),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(999.r)),
                  ),
                ),
              ),
            if (step > 1) SizedBox(width: 10.w),
            Expanded(
              child: AppButton(
                title: index == questions.length - 1 ? 'Review answers' : 'Continue',
                onPressed: answers.containsKey(index) ? () => _goToStep(step + 1) : null,
                height: 48.h,
                cornerRadius: 999.r,
                fontSize: 14.sp,
              ),
            ),
          ],
        ),
        SizedBox(height: 14.h),
        _disclaimer(),
      ],
    );
  }

  Widget _answerCard({
    required String value,
    required bool selected,
    required VoidCallback onTap,
  }) =>
      AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        curve: Curves.easeOut,
        decoration: BoxDecoration(
          color: selected ? AppColors.lightPrimary : AppColors.white,
          borderRadius: BorderRadius.circular(16.r),
          border: Border.all(
            color: selected ? AppColors.primary : const Color(0xFFE2E8E9),
            width: selected ? 1.5 : 1,
          ),
          boxShadow: selected
              ? const [BoxShadow(color: Color(0x1000AEB8), blurRadius: 10, offset: Offset(0, 3))]
              : const [],
        ),
        child: Material(
          color: Colors.transparent,
          borderRadius: BorderRadius.circular(16.r),
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(16.r),
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 13.h),
              child: Row(
                children: [
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 180),
                    width: 23.w,
                    height: 23.w,
                    decoration: BoxDecoration(
                      color: selected ? AppColors.primary : AppColors.white,
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: selected ? AppColors.primary : const Color(0xFFCBD4D6),
                        width: 1.5,
                      ),
                    ),
                    child: AnimatedSwitcher(
                      duration: const Duration(milliseconds: 160),
                      child: selected
                          ? Icon(Icons.check_rounded, key: const ValueKey('selected'), color: Colors.white, size: 15.sp)
                          : const SizedBox.shrink(key: ValueKey('unselected')),
                    ),
                  ),
                  SizedBox(width: 11.w),
                  Expanded(
                    child: Text(
                      value,
                      style: TextStyle(
                        color: const Color(0xFF102C3E),
                        fontSize: 14.sp,
                        fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                      ),
                    ),
                  ),
                  Icon(
                    Icons.chevron_right_rounded,
                    color: selected ? AppColors.primary : const Color(0xFFADB8BB),
                    size: 21.sp,
                  ),
                ],
              ),
            ),
          ),
        ),
      );

  Widget _summaryHeader() => Padding(
        padding: EdgeInsets.only(bottom: 16.h),
        child: Row(
          children: [
            Container(
              width: 42.w,
              height: 42.w,
              decoration: BoxDecoration(
                color: AppColors.lightPrimary,
                borderRadius: BorderRadius.circular(14.r),
              ),
              child: Icon(Icons.checklist_rounded, color: AppColors.primary, size: 23.sp),
            ),
            SizedBox(width: 12.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Review your answers',
                    style: TextStyle(
                      color: const Color(0xFF102C3E),
                      fontSize: 18.sp,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  SizedBox(height: 3.h),
                  Text(
                    'Use this checklist to prepare your next conversation.',
                    style: TextStyle(color: AppColors.hintColor, fontSize: 11.sp),
                  ),
                ],
              ),
            ),
          ],
        ),
      );

  Widget _summary() => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            padding: EdgeInsets.all(16.w),
            decoration: BoxDecoration(
              color: AppColors.lightPrimary,
              borderRadius: BorderRadius.circular(18.r),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Icons.info_outline_rounded, color: const Color(0xFF087F87), size: 20.sp),
                SizedBox(width: 9.w),
                Expanded(
                  child: Text(
                    'Your answers organize the details you shared. They do not determine whether the tow can be disputed.',
                    style: TextStyle(
                      color: const Color(0xFF173443),
                      fontSize: 12.sp,
                      height: 1.4,
                    ),
                  ),
                ),
              ],
            ),
          ),
          SizedBox(height: 18.h),
          _sectionTitle('Your answers', icon: Icons.fact_check_outlined),
          SizedBox(height: 10.h),
          for (final entry in answers.entries.toList()..sort((a, b) => a.key.compareTo(b.key)))
            _answerSummary(questions[entry.key], entry.value),
          SizedBox(height: 16.h),
          _sectionTitle('General next steps', icon: Icons.task_alt_rounded),
          SizedBox(height: 10.h),
          _nextStep('Keep the tow receipt, notices, and payment records.', 1),
          _nextStep('Photograph signs, curb markings, and the location if possible.', 2),
          _nextStep('Ask the city or tow company for the reason, fee breakdown, and review process.', 3),
          _nextStep('Check official ${stateName ?? 'local'} rules and deadlines before filing.', 4),
          SizedBox(height: 8.h),
          _disclaimer(),
          SizedBox(height: 18.h),
          AppButton(
            title: 'Edit answers',
            onPressed: () => _goToStep(1),
            height: 48.h,
            cornerRadius: 999.r,
            fontSize: 14.sp,
          ),
          Center(
            child: TextButton.icon(
              onPressed: () => Get.back(),
              icon: const Icon(Icons.close_rounded),
              label: const Text('Done'),
              style: TextButton.styleFrom(foregroundColor: AppColors.hintColor),
            ),
          ),
        ],
      );

  Widget _answerSummary(String question, String answer) => Container(
        margin: EdgeInsets.only(bottom: 9.h),
        padding: EdgeInsets.symmetric(horizontal: 13.w, vertical: 11.h),
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(14.r),
          border: Border.all(color: const Color(0xFFE3ECEC)),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(Icons.check_circle_rounded, color: AppColors.primary, size: 18.sp),
            SizedBox(width: 9.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    question,
                    style: TextStyle(
                      color: const Color(0xFF102C3E),
                      fontSize: 11.sp,
                      height: 1.3,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  SizedBox(height: 4.h),
                  Text(
                    answer,
                    style: TextStyle(
                      color: const Color(0xFF087F87),
                      fontSize: 12.sp,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      );

  Widget _nextStep(String text, int number) => Container(
        margin: EdgeInsets.only(bottom: 9.h),
        padding: EdgeInsets.symmetric(horizontal: 13.w, vertical: 11.h),
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(14.r),
          border: Border.all(color: const Color(0xFFE3ECEC)),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 24.w,
              height: 24.w,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: AppColors.lightPrimary,
                borderRadius: BorderRadius.circular(8.r),
              ),
              child: Text(
                '$number',
                style: TextStyle(
                  color: const Color(0xFF087F87),
                  fontSize: 11.sp,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            SizedBox(width: 10.w),
            Expanded(
              child: Text(
                text,
                style: TextStyle(
                  color: const Color(0xFF102C3E),
                  fontSize: 12.sp,
                  height: 1.35,
                ),
              ),
            ),
          ],
        ),
      );

  Widget _choiceCard({
    required IconData icon,
    required String title,
    required String subtitle,
    required bool selected,
    required VoidCallback onTap,
  }) =>
      AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        decoration: BoxDecoration(
          color: selected ? AppColors.lightPrimary : AppColors.white,
          borderRadius: BorderRadius.circular(16.r),
          border: Border.all(
            color: selected ? AppColors.primary : const Color(0xFFE2E8E9),
            width: selected ? 1.5 : 1,
          ),
        ),
        child: Material(
          color: Colors.transparent,
          borderRadius: BorderRadius.circular(16.r),
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(16.r),
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 13.h),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(icon, color: selected ? AppColors.primary : AppColors.hintColor, size: 22.sp),
                  SizedBox(height: 11.h),
                  Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: const Color(0xFF102C3E),
                      fontSize: 12.sp,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  SizedBox(height: 3.h),
                  Text(
                    subtitle,
                    maxLines: 2,
                    style: TextStyle(color: AppColors.hintColor, fontSize: 9.sp, height: 1.25),
                  ),
                ],
              ),
            ),
          ),
        ),
      );

  Widget _sectionTitle(String title, {required IconData icon}) => Row(
        children: [
          Icon(icon, color: AppColors.primary, size: 19.sp),
          SizedBox(width: 7.w),
          Expanded(
            child: Text(
              title,
              style: TextStyle(
                color: const Color(0xFF102C3E),
                fontSize: 15.sp,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      );

  Widget _disclaimer() => Container(
        padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 10.h),
        decoration: BoxDecoration(
          color: const Color(0xFFF6F8F8),
          borderRadius: BorderRadius.circular(13.r),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(Icons.shield_outlined, color: AppColors.hintColor, size: 17.sp),
            SizedBox(width: 8.w),
            Expanded(
              child: Text(
                'General information only, not legal advice. Rules vary by location. Check official sources or speak with a legal professional.',
                style: TextStyle(color: AppColors.hintColor, fontSize: 10.sp, height: 1.35),
              ),
            ),
          ],
        ),
      );

  InputDecoration _fieldDecoration(String hint) => InputDecoration(
        hintText: hint,
        filled: true,
        fillColor: AppColors.white,
        contentPadding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 14.h),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(15.r),
          borderSide: const BorderSide(color: Color(0xFFE0E8E9)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(15.r),
          borderSide: BorderSide(color: AppColors.primary, width: 1.4.w),
        ),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(15.r)),
      );
}
