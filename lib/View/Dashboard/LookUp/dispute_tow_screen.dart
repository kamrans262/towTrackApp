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
  static const states = ['Washington DC', 'Georgia', 'Texas', 'Illinois', 'New York', 'California'];
  String? stateName;
  String? towType;
  int step = 0;
  final answers = <int, String>{};

  @override
  Widget build(BuildContext context) => BaseScaffold(
    appBar: profileSectionAppBar('Dispute a Tow'),
    body: ListView(
      padding: EdgeInsets.all(18.w),
      children: [
        if (step == 0) _start(),
        if (step > 0 && step <= questions.length) _question(),
        if (step > questions.length) _summary(),
      ],
    ),
  );

  Widget _start() => Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
    _card('Answer a few questions to organize the details that may matter. This guide is educational and does not decide whether a tow is legally disputable.'),
    SizedBox(height: 18.h),
    Text('State or district', style: _heading()),
    SizedBox(height: 7.h),
    DropdownButtonFormField<String>(
      value: stateName,
      decoration: _decoration('Select location'),
      items: states.map((s) => DropdownMenuItem(value: s, child: Text(s))).toList(),
      onChanged: (v) => setState(() => stateName = v),
    ),
    SizedBox(height: 16.h),
    Text('Tow type', style: _heading()),
    Wrap(spacing: 8.w, children: ['City', 'Private company'].map((s) => ChoiceChip(
      label: Text(s), selected: towType == s,
      onSelected: (_) => setState(() => towType = s),
      selectedColor: AppColors.lightPrimary,
    )).toList()),
    SizedBox(height: 18.h),
    AppButton(title: 'Start questions', height: 50.h,
      onPressed: stateName == null || towType == null ? null : () => setState(() => step = 1)),
    SizedBox(height: 14.h),
    _disclaimer(),
  ]);

  Widget _question() {
    final i = step - 1;
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Text('Question '+(i + 1).toString()+' of '+questions.length.toString(),
        style: TextStyle(color: AppColors.primary, fontWeight: FontWeight.w800, fontSize: 13.sp)),
      SizedBox(height: 8.h),
      ClipRRect(borderRadius: BorderRadius.circular(8.r),
        child: LinearProgressIndicator(value: (i + 1) / questions.length, minHeight: 6.h, color: AppColors.primary, backgroundColor: AppColors.lightPrimary)),
      SizedBox(height: 18.h),
      _card(questions[i]),
      SizedBox(height: 14.h),
      for (final value in ['Yes', 'No', 'Not sure'])
        Padding(padding: EdgeInsets.only(bottom: 8.h), child: OutlinedButton(
          onPressed: () => setState(() => answers[i] = value),
          style: OutlinedButton.styleFrom(
            alignment: Alignment.centerLeft,
            foregroundColor: AppColors.black,
            backgroundColor: answers[i] == value ? AppColors.lightPrimary : AppColors.white,
            side: BorderSide(color: answers[i] == value ? AppColors.primary : AppColors.lightGreyColor),
            padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 13.h),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14.r)),
          ),
          child: Text(value),
        )),
      SizedBox(height: 10.h),
      Row(children: [
        if (step > 1) Expanded(child: OutlinedButton(onPressed: () => setState(() => step--), child: const Text('Back'))),
        if (step > 1) SizedBox(width: 8.w),
        Expanded(child: AppButton(
          title: i == questions.length - 1 ? 'Review answers' : 'Continue',
          height: 48.h,
          onPressed: answers.containsKey(i) ? () => setState(() => step++) : null,
        )),
      ]),
      SizedBox(height: 12.h),
      _disclaimer(),
    ]);
  }

  Widget _summary() => Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
    _card('Your answers are a starting point for gathering information. They do not establish whether you have grounds to dispute the tow.'),
    SizedBox(height: 14.h),
    Text('General next steps', style: _heading()),
    SizedBox(height: 10.h),
    _step('Keep the tow receipt, notices, and payment records.'),
    _step('Photograph signs, curb markings, and the location if possible.'),
    _step('Ask the city or tow company for the reason, fee breakdown, and review process.'),
    _step('Check official '+(stateName ?? 'local')+' rules and deadlines before filing.'),
    SizedBox(height: 12.h),
    _disclaimer(),
    SizedBox(height: 14.h),
    AppButton(title: 'Edit answers', height: 48.h, onPressed: () => setState(() => step = 1)),
    TextButton(onPressed: () => Get.back(), child: const Text('Done')),
  ]);

  Widget _card(String text) => Container(
    padding: EdgeInsets.all(15.w),
    decoration: BoxDecoration(color: AppColors.lightPrimary, borderRadius: BorderRadius.circular(18.r)),
    child: Text(text, style: TextStyle(color: const Color(0xFF173443), fontSize: 13.sp, height: 1.4)),
  );

  Widget _step(String text) => Padding(
    padding: EdgeInsets.only(bottom: 9.h),
    child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Icon(Icons.check_circle_outline, color: AppColors.primary, size: 18.sp),
      SizedBox(width: 8.w),
      Expanded(child: Text(text, style: TextStyle(fontSize: 13.sp, height: 1.35, color: AppColors.black))),
    ]),
  );

  Widget _disclaimer() => Text(
    'General information only, not legal advice. Rules vary by location. Check official sources or speak with a legal professional.',
    style: TextStyle(color: AppColors.hintColor, fontSize: 11.sp, height: 1.35),
  );

  TextStyle _heading() => TextStyle(color: const Color(0xFF102C3E), fontSize: 15.sp, fontWeight: FontWeight.w800);

  InputDecoration _decoration(String hint) => InputDecoration(
    hintText: hint, filled: true, fillColor: AppColors.white,
    border: OutlineInputBorder(borderRadius: BorderRadius.circular(14.r)),
  );
}
