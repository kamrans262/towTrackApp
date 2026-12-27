import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:towtrackwhiz/Controller/Auth/auth_controller.dart';
import 'package:towtrackwhiz/Core/Common/Widgets/app_button.dart';
import 'package:towtrackwhiz/Core/Common/Widgets/base_scaffold.dart';
import 'package:towtrackwhiz/Core/Common/Widgets/common_app_bar.dart';
import 'package:towtrackwhiz/Core/Utils/app_colors.dart';
import 'package:towtrackwhiz/Core/Theme/app_typography.dart';
import 'package:towtrackwhiz/Repository/dashboard_repo.dart';

class DisputeTowScreen extends StatefulWidget {
  const DisputeTowScreen({super.key});

  @override
  State<DisputeTowScreen> createState() => _DisputeTowScreenState();
}

class _DisputeTowScreenState extends State<DisputeTowScreen> {
  static const fallbackQuestions = [
    'Was a tow-away or parking restriction sign clearly posted?',
    'Did the posted sign explain the restriction that led to the tow?',
    'Were you charged more than the rate shown or quoted?',
    'Were you given an itemized receipt or written explanation?',
    'Do you have photos, notices, receipts, or other records?',
    'Have you asked the city or tow company for the reason and review process?',
  ];

  static const fallbackStates = [
    'Washington DC',
    'Georgia',
    'Texas',
    'Illinois',
    'New York',
    'California',
  ];

  List<String> questions = List<String>.from(fallbackQuestions);
  List<String> states = List<String>.from(fallbackStates);
  Map<String, dynamic> _content = {};
  bool _isContentLoading = true;

  late String? stateName = _defaultTowLocation();
  String? towType;
  int step = 0;
  int _transitionDirection = 1;
  double _progressFrom = 0;
  final answers = <int, String>{};

  @override
  void initState() {
    super.initState();
    _loadDisputeContent();
  }

  Future<void> _loadDisputeContent() async {
    try {
      final content = await DashboardRepo().getDisputeTowContent();
      if (!mounted || content == null) return;
      final configuredQuestions = content['questions'];
      final configuredStates = content['states'];

      setState(() {
        _content = content;
        if (configuredQuestions is List &&
            configuredQuestions.whereType<String>().isNotEmpty) {
          questions = configuredQuestions.whereType<String>().toList();
        }
        if (configuredStates is List &&
            configuredStates.whereType<String>().isNotEmpty) {
          states = configuredStates.whereType<String>().toList();
          if (!states.contains(stateName)) stateName = states.first;
        }
      });
    } catch (_) {
      // Keep the built-in checklist and Unclear result if the API is unavailable.
    } finally {
      if (mounted) setState(() => _isContentLoading = false);
    }
  }

  String _resolveOutcome() {
    final scoringRules = _content['scoring_rules'];
    final stateRules = scoringRules is Map ? scoringRules[stateName] : null;
    final rules = stateRules is Map ? stateRules[towType] : null;
    if (rules is! List) return 'unclear';

    for (final rule in rules) {
      if (rule is! Map) continue;
      final conditions = rule['answers'];
      if (conditions is! Map || conditions.isEmpty) continue;

      final matches = conditions.entries.every((entry) {
        final questionIndex = int.tryParse(entry.key.toString());
        if (questionIndex == null ||
            questionIndex < 0 ||
            questionIndex >= questions.length) {
          return false;
        }
        return answers[questionIndex] == entry.value.toString();
      });
      if (!matches) continue;

      final outcomeKey = rule['outcome']?.toString() ?? '';
      final outcomes = _content['outcomes'];
      if (outcomes is Map && outcomes[outcomeKey] is Map) {
        return outcomeKey;
      }
    }

    return 'unclear';
  }

  Map<String, dynamic> _outcomeContent(String outcomeKey) {
    final outcomes = _content['outcomes'];
    final outcome = outcomes is Map ? outcomes[outcomeKey] : null;
    return outcome is Map
        ? Map<String, dynamic>.from(outcome)
        : <String, dynamic>{};
  }

  String _defaultTowLocation() {
    final user = Get.isRegistered<AuthController>()
        ? Get.find<AuthController>().authInfo?.user
        : null;
    final locations = <String>[
      user?.location?.toString() ?? '',
      user?.streetAddress?.toString() ?? '',
    ].map((value) => value.trim().toLowerCase()).where((value) => value.isNotEmpty);

    for (final location in locations) {
      for (final option in states) {
        if (location.contains(option.toLowerCase())) return option;
      }
    }
    return states.first;
  }

  void _goToStep(int nextStep) {
    setState(() {
      _transitionDirection = nextStep >= step ? 1 : -1;
      _progressFrom = step / questions.length;
      step = nextStep;
    });
  }

  Future<void> _copyDisputeSummary() async {
    final outcomeKey = _resolveOutcome();
    final outcome = _outcomeContent(outcomeKey);
    final lines = <String>[
      'Tow dispute preparation checklist',
      'Location: ${stateName ?? 'Not selected'}',
      'Tow type: ${towType ?? 'Not selected'}',
      'Result: ${outcome['label']?.toString() ?? 'Unclear'}',
      '',
      for (final entry in answers.entries.toList()..sort((a, b) => a.key.compareTo(b.key)))
        '${questions[entry.key]} — ${entry.value}',
    ];
    await Clipboard.setData(ClipboardData(text: lines.join('\n')));
    if (mounted) {
      Get.snackbar('Summary copied', 'You can paste it into a message or note.');
    }
  }

  @override
  Widget build(BuildContext context) => BaseScaffold(
        appBar: profileSectionAppBar('Dispute a Tow'),
        body: Column(
          children: [
            Expanded(
              child: ListView(
                keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
                padding: EdgeInsets.only(top: 12.h, bottom: 10.h),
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
      ),
      if (step == 0)
        Padding(
          padding: EdgeInsets.only(top: 10.h, bottom: 2.h),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _disclaimer(),
              SizedBox(height: 12.h),
              AppButton(
                title: _isContentLoading ? 'Loading questions...' : 'Start questions',
                onPressed: _isContentLoading || towType == null
                    ? null
                    : () => _goToStep(1),
                height: 50.h,
                cornerRadius: 999.r,
                fontSize: AppTypography.buttonSize.sp,
              ),
            ],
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
          _stateField(),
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
        ],
      );

  Future<void> _openStatePicker() async {
    final value = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      barrierColor: const Color(0x660E2735),
      builder: (context) => _StatePickerSheet(
        states: states,
        selectedState: stateName,
      ),
    );
    if (value != null && mounted) setState(() => stateName = value);
  }

  Widget _stateField() => Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: _openStatePicker,
          borderRadius: BorderRadius.circular(16.r),
          child: Container(
            padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 10.h),
            decoration: BoxDecoration(
              color: AppColors.lightPrimary,
              borderRadius: BorderRadius.circular(16.r),
              border: Border.all(color: const Color(0xFFBDEDEF)),
            ),
            child: Row(
              children: [
                Container(
                  width: 36.w,
                  height: 36.w,
                  decoration: BoxDecoration(
                    color: AppColors.white,
                    borderRadius: BorderRadius.circular(12.r),
                  ),
                  child: Icon(Icons.location_on_rounded, color: AppColors.primary, size: 21.sp),
                ),
                SizedBox(width: 11.w),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'TOW LOCATION',
                        style: GoogleFonts.poppins(
                          color: const Color(0xFF087F87),
                          fontSize: AppTypography.eyebrowSize.sp,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0.6,
                        ),
                      ),
                      SizedBox(height: 2.h),
                      Text(
                        stateName ?? 'Choose state or district',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.poppins(
                          color: stateName == null ? AppColors.hintColor : const Color(0xFF102C3E),
                          fontSize: AppTypography.bodySize.sp,
                          fontWeight: AppTypography.semibold,
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  width: 32.w,
                  height: 32.w,
                  decoration: BoxDecoration(color: AppColors.white, shape: BoxShape.circle),
                  child: Icon(Icons.keyboard_arrow_down_rounded, color: const Color(0xFF087F87), size: 22.sp),
                ),
              ],
            ),
          ),
        ),
      );

  Widget _heroCard() => Container(
        padding: EdgeInsets.all(17.w),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [Color(0xFF087F87), Color(0xFF0B9FAA)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(22.r),
          boxShadow: const [
            BoxShadow(color: Color(0x26087F87), blurRadius: 16, offset: Offset(0, 6)),
          ],
        ),
        child: Stack(
          children: [
            Positioned(
              right: -28.w,
              top: -26.h,
              child: Container(
                width: 116.w,
                height: 116.w,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.primary.withValues(alpha: 0.18),
                ),
              ),
            ),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 52.w,
                  height: 52.w,
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.18),
                    borderRadius: BorderRadius.circular(16.r),
                    border: Border.all(color: Colors.white.withValues(alpha: 0.28)),
                  ),
                  child: Icon(Icons.local_shipping_rounded, color: Colors.white, size: 27.sp),
                ),
                SizedBox(width: 13.w),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        padding: EdgeInsets.symmetric(horizontal: 9.w, vertical: 5.h),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.17),
                          borderRadius: BorderRadius.circular(30.r),
                        ),
                        child: Text(
                          'TOW REVIEW GUIDE',
                          style: GoogleFonts.poppins(
                            color: Colors.white,
                            fontSize: AppTypography.eyebrowSize.sp,
                            fontWeight: AppTypography.semibold,
                            letterSpacing: 0.7,
                          ),
                        ),
                      ),
                      SizedBox(height: 9.h),
                      Text(
                        'Get your tow details in order',
                        style: GoogleFonts.poppins(
                          color: Colors.white,
                          fontSize: AppTypography.cardTitleSize.sp,
                          height: 1.2,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      SizedBox(height: 5.h),
                      Text(
                        'Answer a few quick questions and get a useful checklist for what to do next.',
                        style: GoogleFonts.poppins(
                          color: Colors.white.withValues(alpha: 0.94),
                          fontSize: AppTypography.captionSize.sp,
                          height: 1.35,
                        ),
                      ),
                      SizedBox(height: 12.h),
                      Row(
                        children: [
                          Icon(Icons.checklist_rounded, color: const Color(0xFFB9F36B), size: 15.sp),
                          SizedBox(width: 5.w),
                          Text(
                            '6 quick checks',
                            style: GoogleFonts.poppins(color: Colors.white, fontSize: AppTypography.eyebrowSize.sp, fontWeight: AppTypography.semibold),
                          ),
                          SizedBox(width: 12.w),
                          Icon(Icons.schedule_rounded, color: const Color(0xFFB9F36B), size: 14.sp),
                          SizedBox(width: 4.w),
                          Text(
                            'about 2 min',
                            style: GoogleFonts.poppins(color: Colors.white, fontSize: AppTypography.eyebrowSize.sp, fontWeight: AppTypography.semibold),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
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
                    color: const Color(0xFF087F87),
                    borderRadius: BorderRadius.circular(30.r),
                  ),
                  child: Text(
                    'STEP ${step.toString().padLeft(2, '0')}',
                    style: GoogleFonts.poppins(
                      color: Colors.white,
                      fontSize: AppTypography.eyebrowSize.sp,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.7,
                    ),
                  ),
                ),
                const Spacer(),
                Text(
                  '$step OF ${questions.length}',
                  style: GoogleFonts.poppins(
                    color: AppColors.hintColor,
                    fontSize: AppTypography.captionSize.sp,
                    fontWeight: AppTypography.semibold,
                    letterSpacing: 0.3,
                  ),
                ),
              ],
            ),
            SizedBox(height: 10.h),
            TweenAnimationBuilder<double>(
              tween: Tween(begin: _progressFrom, end: step / questions.length),
              duration: const Duration(milliseconds: 380),
              curve: Curves.easeOutCubic,
              builder: (context, value, _) => Container(
                height: 8.h,
                decoration: BoxDecoration(
                  color: AppColors.lightPrimary,
                  borderRadius: BorderRadius.circular(8.r),
                ),
                child: FractionallySizedBox(
                  widthFactor: value.clamp(0.0, 1.0).toDouble(),
                  alignment: Alignment.centerLeft,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Color(0xFF0AD1DB), Color(0xFF50C878)],
                      ),
                      borderRadius: BorderRadius.circular(8.r),
                    ),
                    child: const SizedBox.expand(),
                  ),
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
            color: const Color(0xFFEAFBFC),
            borderRadius: BorderRadius.circular(20.r),
            border: Border.all(color: const Color(0xFFBDEDEF)),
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
                    style: GoogleFonts.poppins(
                      color: AppColors.hintColor,
                      fontSize: AppTypography.eyebrowSize.sp,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.8,
                    ),
                  ),
                ],
              ),
              SizedBox(height: 14.h),
              Text(
                questions[index],
                style: GoogleFonts.poppins(
                  color: const Color(0xFF102C3E),
                  fontSize: AppTypography.sectionTitleSize.sp,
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
        SizedBox(height: 18.h),
        Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                onPressed: () => _goToStep(step - 1),
                icon: Icon(Icons.arrow_back_rounded, size: 17.sp),
                label: Text('Back', style: GoogleFonts.poppins(fontSize: AppTypography.bodySize.sp, fontWeight: AppTypography.semibold)),
                style: OutlinedButton.styleFrom(
                  foregroundColor: const Color(0xFF102C3E),
                  side: const BorderSide(color: Color(0xFFBDEDEF)),
                  backgroundColor: AppColors.white,
                  padding: EdgeInsets.symmetric(vertical: 13.h),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(999.r)),
                ),
              ),
            ),
            SizedBox(width: 10.w),
            Expanded(
              child: AppButton(
                title: index == questions.length - 1 ? 'Review answers' : 'Continue',
                onPressed: answers.containsKey(index) ? () => _goToStep(step + 1) : null,
                height: 48.h,
                cornerRadius: 999.r,
                fontSize: AppTypography.buttonSize.sp,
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
  }) {
    final accent = _answerAccent(value);
    final tint = _answerTint(value);
    final icon = value == 'Yes'
        ? Icons.check_rounded
        : value == 'No'
            ? Icons.close_rounded
            : Icons.help_outline_rounded;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      curve: Curves.easeOutCubic,
      decoration: BoxDecoration(
        color: selected ? tint : AppColors.white,
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(
          color: selected ? accent : const Color(0xFFE2E8E9),
          width: selected ? 1.6 : 1,
        ),
        boxShadow: selected
            ? [BoxShadow(color: accent.withValues(alpha: 0.16), blurRadius: 10, offset: const Offset(0, 3))]
            : const [],
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(16.r),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(16.r),
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 12.h),
            child: Row(
              children: [
                AnimatedContainer(
                  duration: const Duration(milliseconds: 180),
                  width: 30.w,
                  height: 30.w,
                  decoration: BoxDecoration(
                    color: selected ? accent : tint,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(icon, color: selected ? Colors.white : accent, size: 17.sp),
                ),
                SizedBox(width: 11.w),
                Expanded(
                  child: Text(
                    value,
                    style: GoogleFonts.poppins(
                      color: const Color(0xFF102C3E),
                      fontSize: AppTypography.bodySize.sp,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 160),
                  child: selected
                      ? Icon(Icons.check_circle_rounded, key: const ValueKey('picked'), color: accent, size: 21.sp)
                      : Icon(Icons.chevron_right_rounded, key: const ValueKey('open'), color: accent, size: 22.sp),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Color _answerAccent(String value) {
    if (value == 'Yes') return const Color(0xFF36A873);
    if (value == 'No') return const Color(0xFFE66A62);
    return const Color(0xFFE2A52C);
  }

  Color _answerTint(String value) {
    if (value == 'Yes') return const Color(0xFFEAF8EE);
    if (value == 'No') return const Color(0xFFFFEFED);
    return const Color(0xFFFFF7DF);
  }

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
                    style: GoogleFonts.poppins(
                      color: const Color(0xFF102C3E),
                      fontSize: AppTypography.sectionTitleSize.sp,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  SizedBox(height: 3.h),
                  Text(
                    'Use this checklist to prepare your next conversation.',
                    style: GoogleFonts.poppins(color: AppColors.hintColor, fontSize: AppTypography.captionSize.sp),
                  ),
                ],
              ),
            ),
          ],
        ),
      );

  Widget _summary() {
    final outcomeKey = _resolveOutcome();
    final outcome = _outcomeContent(outcomeKey);
    final resultLabel = outcome['label']?.toString() ?? 'Unclear';
    final resultDescription = outcome['description']?.toString() ??
        'No matching reviewed result rule is configured for this location and tow type, so this checklist cannot determine whether the tow can be disputed.';

    final stateInstructions = _content['state_instructions'];
    final selectedStateInstructions = stateInstructions is Map
        ? stateInstructions[stateName]
        : null;
    final configuredSteps = selectedStateInstructions is Map
        ? selectedStateInstructions[towType]
        : null;
    final hasStateSteps = configuredSteps is List &&
        configuredSteps.whereType<String>().isNotEmpty;
    final generalSteps = _content['general_next_steps'];
    final steps = hasStateSteps
        ? configuredSteps.whereType<String>().toList()
        : generalSteps is List
            ? generalSteps.whereType<String>().toList()
            : <String>[];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          padding: EdgeInsets.all(16.w),
          decoration: BoxDecoration(
            color: const Color(0xFFFFF5DF),
            borderRadius: BorderRadius.circular(18.r),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(Icons.info_outline_rounded,
                      color: const Color(0xFFCC8E20), size: 20.sp),
                  SizedBox(width: 8.w),
                  Text(
                    resultLabel,
                    style: GoogleFonts.poppins(
                      color: const Color(0xFF76551A),
                      fontSize: AppTypography.cardTitleSize.sp,
                      fontWeight: AppTypography.bold,
                    ),
                  ),
                ],
              ),
              SizedBox(height: 8.h),
              Text(
                resultDescription,
                style: GoogleFonts.poppins(
                  color: const Color(0xFF5E523B),
                  fontSize: AppTypography.supportingSize.sp,
                  height: 1.4,
                ),
              ),
              SizedBox(height: 10.h),
              Text(
                '${stateName ?? 'Location not selected'} · ${towType ?? 'Tow type not selected'} tow',
                style: GoogleFonts.poppins(
                  color: const Color(0xFF76551A),
                  fontSize: AppTypography.captionSize.sp,
                  fontWeight: AppTypography.semibold,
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
        _sectionTitle(
          hasStateSteps ? 'Next steps for ${stateName ?? 'your location'}' : 'General next steps',
          icon: Icons.task_alt_rounded,
        ),
        SizedBox(height: 10.h),
        if (!hasStateSteps)
          Padding(
            padding: EdgeInsets.only(bottom: 10.h),
            child: Text(
              'State-specific filing instructions and deadlines are not configured yet. Check the official local source before filing.',
              style: GoogleFonts.poppins(
                color: AppColors.hintColor,
                fontSize: AppTypography.supportingSize.sp,
                height: 1.4,
              ),
            ),
          ),
        for (var index = 0; index < steps.length; index++)
          _nextStep(steps[index], index + 1),
        SizedBox(height: 8.h),
        _disclaimer(),
        SizedBox(height: 18.h),
        OutlinedButton.icon(
          onPressed: _copyDisputeSummary,
          icon: const Icon(Icons.copy_rounded),
          label: Text(
            'Copy answer summary',
            style: GoogleFonts.poppins(
              fontSize: AppTypography.supportingSize.sp,
              fontWeight: AppTypography.semibold,
            ),
          ),
          style: OutlinedButton.styleFrom(
            foregroundColor: const Color(0xFF087F87),
            side: const BorderSide(color: Color(0xFFBDEDEF)),
            backgroundColor: AppColors.white,
            padding: EdgeInsets.symmetric(vertical: 12.h),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(999.r)),
          ),
        ),
        SizedBox(height: 10.h),
        Row(
          children: [
            Expanded(
              child: OutlinedButton(
                onPressed: () => _goToStep(1),
                style: OutlinedButton.styleFrom(
                  foregroundColor: const Color(0xFF087F87),
                  side: const BorderSide(color: Color(0xFFBDEDEF)),
                  backgroundColor: AppColors.white,
                  padding: EdgeInsets.symmetric(vertical: 13.h),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(999.r)),
                ),
                child: Text('Edit answers', style: GoogleFonts.poppins(fontSize: AppTypography.supportingSize.sp, fontWeight: AppTypography.semibold)),
              ),
            ),
            SizedBox(width: 10.w),
            Expanded(
              child: AppButton(
                title: 'Done',
                onPressed: () => Get.back(),
                height: 48.h,
                cornerRadius: 999.r,
                fontSize: AppTypography.buttonSize.sp,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _answerSummary(String question, String answer) {
    final accent = _answerAccent(answer);
    final tint = _answerTint(answer);

    return Container(
      margin: EdgeInsets.only(bottom: 9.h),
      padding: EdgeInsets.symmetric(horizontal: 13.w, vertical: 11.h),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(14.r),
        border: Border.all(color: accent.withValues(alpha: 0.28)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.check_circle_rounded, color: accent, size: 18.sp),
          SizedBox(width: 9.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  question,
                  style: GoogleFonts.poppins(
                    color: const Color(0xFF102C3E),
                    fontSize: AppTypography.captionSize.sp,
                    height: 1.3,
                    fontWeight: AppTypography.regular,
                  ),
                ),
                SizedBox(height: 6.h),
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 9.w, vertical: 4.h),
                  decoration: BoxDecoration(color: tint, borderRadius: BorderRadius.circular(20.r)),
                  child: Text(
                    answer,
                    style: GoogleFonts.poppins(color: accent, fontSize: AppTypography.captionSize.sp, fontWeight: AppTypography.semibold),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _nextStep(String text, int number) {
    const accents = [
      Color(0xFF3288E8),
      Color(0xFFE69A24),
      Color(0xFF36A873),
      Color(0xFF8E65D3),
    ];
    const tints = [
      Color(0xFFEAF3FF),
      Color(0xFFFFF5DF),
      Color(0xFFEAF8EE),
      Color(0xFFF4EEFF),
    ];
    final accent = accents[(number - 1) % accents.length];
    final tint = tints[(number - 1) % tints.length];

    return Container(
      margin: EdgeInsets.only(bottom: 9.h),
      padding: EdgeInsets.symmetric(horizontal: 13.w, vertical: 11.h),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(14.r),
        border: Border.all(color: accent.withValues(alpha: 0.22)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 27.w,
            height: 27.w,
            alignment: Alignment.center,
            decoration: BoxDecoration(color: tint, borderRadius: BorderRadius.circular(9.r)),
            child: Text(
              '$number',
              style: GoogleFonts.poppins(color: accent, fontSize: AppTypography.captionSize.sp, fontWeight: AppTypography.semibold),
            ),
          ),
          SizedBox(width: 10.w),
          Expanded(
            child: Text(
              text,
              style: GoogleFonts.poppins(
                color: const Color(0xFF102C3E),
                fontSize: AppTypography.supportingSize.sp,
                height: 1.35,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _choiceCard({
    required IconData icon,
    required String title,
    required String subtitle,
    required bool selected,
    required VoidCallback onTap,
  }) {
    final accent = title == 'City' ? const Color(0xFF3288E8) : const Color(0xFFE69A24);
    final tint = title == 'City' ? const Color(0xFFEAF3FF) : const Color(0xFFFFF5DF);

    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      curve: Curves.easeOutCubic,
      decoration: BoxDecoration(
        color: selected ? tint : AppColors.white,
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(
          color: selected ? accent : const Color(0xFFE2E8E9),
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
            padding: EdgeInsets.symmetric(horizontal: 11.w, vertical: 12.h),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      width: 37.w,
                      height: 37.w,
                      decoration: BoxDecoration(color: tint, borderRadius: BorderRadius.circular(12.r)),
                      child: Icon(icon, color: accent, size: 21.sp),
                    ),
                    const Spacer(),
                    if (selected) Icon(Icons.check_circle_rounded, color: accent, size: 19.sp),
                  ],
                ),
                SizedBox(height: 10.h),
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.poppins(
                    color: const Color(0xFF102C3E),
                    fontSize: AppTypography.bodySize.sp,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                SizedBox(height: 3.h),
                Text(
                  subtitle,
                  maxLines: 2,
                  style: GoogleFonts.poppins(color: AppColors.hintColor, fontSize: AppTypography.eyebrowSize.sp, height: 1.25),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _sectionTitle(String title, {required IconData icon}) => Row(
        children: [
          Icon(icon, color: AppColors.primary, size: 19.sp),
          SizedBox(width: 7.w),
          Expanded(
            child: Text(
              title,
              style: GoogleFonts.poppins(
                color: const Color(0xFF102C3E),
                fontSize: AppTypography.cardTitleSize.sp,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      );

  Widget _disclaimer() => Container(
        padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 10.h),
        decoration: BoxDecoration(
          color: const Color(0xFFFFF5DF),
          borderRadius: BorderRadius.circular(13.r),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(Icons.shield_outlined, color: const Color(0xFFCC8E20), size: 17.sp),
            SizedBox(width: 8.w),
            Expanded(
              child: Text(
                _content['disclaimer']?.toString() ??
                    'General information only, not legal advice. Rules vary by location. Check official sources or speak with a legal professional.',
                style: GoogleFonts.poppins(color: const Color(0xFF806B42), fontSize: AppTypography.eyebrowSize.sp, height: 1.35),
              ),
            ),
          ],
        ),
      );

}

class _StatePickerSheet extends StatelessWidget {
  const _StatePickerSheet({
    required this.states,
    required this.selectedState,
  });

  final List<String> states;
  final String? selectedState;

  @override
  Widget build(BuildContext context) => SafeArea(
        top: false,
        child: FractionallySizedBox(
          heightFactor: 0.76,
          child: Container(
            decoration: BoxDecoration(
              color: AppColors.scaffoldBgColor,
              borderRadius: BorderRadius.vertical(top: Radius.circular(28.r)),
              boxShadow: const [
                BoxShadow(color: Color(0x240E2735), blurRadius: 22, offset: Offset(0, -6)),
              ],
            ),
            child: Column(
              children: [
                SizedBox(height: 10.h),
                Container(
                  width: 42.w,
                  height: 5.h,
                  decoration: BoxDecoration(
                    color: const Color(0xFFBCC9CA),
                    borderRadius: BorderRadius.circular(8.r),
                  ),
                ),
                Padding(
                  padding: EdgeInsets.fromLTRB(18.w, 17.h, 18.w, 13.h),
                  child: Row(
                    children: [
                      Container(
                        width: 44.w,
                        height: 44.w,
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [Color(0xFF0AD1DB), Color(0xFF087F87)],
                          ),
                          borderRadius: BorderRadius.circular(15.r),
                        ),
                        child: Icon(Icons.location_on_rounded, color: Colors.white, size: 24.sp),
                      ),
                      SizedBox(width: 12.w),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Choose tow location',
                              style: GoogleFonts.poppins(
                                color: const Color(0xFF102C3E),
                                fontSize: AppTypography.cardTitleSize.sp,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            SizedBox(height: 3.h),
                            Text(
                              'Select the state or district where it happened.',
                              style: GoogleFonts.poppins(color: AppColors.hintColor, fontSize: AppTypography.captionSize.sp),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        tooltip: 'Close',
                        onPressed: () => Navigator.of(context).pop(),
                        icon: Icon(Icons.close_rounded, color: AppColors.hintColor, size: 20.sp),
                      ),
                    ],
                  ),
                ),
                Divider(height: 1, color: const Color(0xFFE4EEEE)),
                Expanded(
                  child: ListView.separated(
                    padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 18.h),
                    itemCount: states.length,
                    separatorBuilder: (_, __) => SizedBox(height: 8.h),
                    itemBuilder: (context, index) {
                      final state = states[index];
                      final selected = state == selectedState;
                      final accent = index.isEven
                          ? const Color(0xFF087F87)
                          : const Color(0xFF3288E8);
                      final tint = index.isEven
                          ? const Color(0xFFEAFBFC)
                          : const Color(0xFFEAF3FF);

                      return AnimatedContainer(
                        duration: const Duration(milliseconds: 180),
                        decoration: BoxDecoration(
                          color: selected ? tint : AppColors.white,
                          borderRadius: BorderRadius.circular(15.r),
                          border: Border.all(
                            color: selected ? accent : const Color(0xFFE4EEEE),
                            width: selected ? 1.4 : 1,
                          ),
                        ),
                        child: Material(
                          color: Colors.transparent,
                          borderRadius: BorderRadius.circular(15.r),
                          child: InkWell(
                            borderRadius: BorderRadius.circular(15.r),
                            onTap: () => Navigator.of(context).pop(state),
                            child: Padding(
                              padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 10.h),
                              child: Row(
                                children: [
                                  Container(
                                    width: 36.w,
                                    height: 36.w,
                                    decoration: BoxDecoration(
                                      color: tint,
                                      borderRadius: BorderRadius.circular(11.r),
                                    ),
                                    child: Icon(Icons.place_rounded, color: accent, size: 20.sp),
                                  ),
                                  SizedBox(width: 12.w),
                                  Expanded(
                                    child: Text(
                                      state,
                                      style: GoogleFonts.poppins(
                                        color: const Color(0xFF102C3E),
                                        fontSize: AppTypography.bodySize.sp,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ),
                                  Icon(
                                    selected ? Icons.check_circle_rounded : Icons.arrow_forward_ios_rounded,
                                    color: selected ? accent : const Color(0xFF9BAEB0),
                                    size: selected ? 20.sp : 15.sp,
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
      );
}
