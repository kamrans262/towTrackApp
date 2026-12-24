import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:towtrackwhiz/Core/Common/Widgets/app_button.dart';
import 'package:towtrackwhiz/Core/Common/Widgets/towtrack_auth_widgets.dart';
import 'package:towtrackwhiz/Core/Constants/app_strings.dart';
import 'package:towtrackwhiz/Core/Routes/app_route.dart';
import 'package:towtrackwhiz/Core/Utils/app_colors.dart';
import 'package:towtrackwhiz/Core/Theme/app_typography.dart';

class GetStartedScreen extends StatelessWidget {
  const GetStartedScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return TowTrackAuthPage(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Column(
          children: [
            SizedBox(height: 28.h),
            Image.asset(
              ImgPath.appLogo,
              width: 235.w,
              fit: BoxFit.contain,
              semanticLabel: AppInfo.appTitle,
            ),
            SizedBox(height: 26.h),
            Text(
              AppHeadings.letGetStarted,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: AppTypography.displayMediumSize.sp,
                letterSpacing: -0.8,
                fontWeight: AppTypography.bold,
                color: TowTrackAuthStyle.ink,
              ),
            ),
            SizedBox(height: 10.h),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(width: 32.w, height: 2, color: AppColors.primary),
                SizedBox(width: 6.w),
                CircleAvatar(
                  radius: 4.r,
                  backgroundColor: TowTrackAuthStyle.yellow,
                ),
              ],
            ),
          ],
        ),
        const _TowTruckAnimation(),
        Column(
          children: [
            TowTrackAuthButton(
              title: ActionText.signIn,
              onPressed: () => Get.toNamed(AppRoute.loginScreen),
            ),
            SizedBox(height: 12.h),
            AppButton(
              onPressed: () => Get.toNamed(AppRoute.signUpScreen),
              title: ActionText.singUp,
              height: 48.h,
              cornerRadius: 14.r,
              isOutlined: true,
              btnColor: AppColors.primary,
              textColor: TowTrackAuthStyle.ink,
            ),
            SizedBox(height: 12.h),
          ],
        ),
      ],
    );
  }
}

class _TowTruckAnimation extends StatefulWidget {
  const _TowTruckAnimation();

  @override
  State<_TowTruckAnimation> createState() => _TowTruckAnimationState();
}

class _TowTruckAnimationState extends State<_TowTruckAnimation>
    with SingleTickerProviderStateMixin {
  static const _frameCount = 16;
  static const _loadDuration = 3200;
  static const _travelDuration = 2200;
  static const _totalDuration = _loadDuration + (_travelDuration * 2);
  static const _aspectRatio = 392 / 114;
  static const _scale = 1.3;

  late final AnimationController _controller;
  bool _preloading = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: _totalDuration),
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_preloading) return;
    _preloading = true;

    Future.wait(
      List.generate(
        _frameCount,
        (index) => precacheImage(
          AssetImage(ImgPath.towTruckFrame(index)),
          context,
        ),
      ),
    ).whenComplete(() {
      if (mounted) _controller.forward();
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.sizeOf(context).width;
    final imageWidth = screenWidth * _scale;
    final imageHeight = imageWidth / _aspectRatio;

    return SizedBox(
      width: double.infinity,
      height: imageHeight + 36.h,
      child: Padding(
        padding: EdgeInsets.symmetric(vertical: 18.h),
        child: OverflowBox(
          minWidth: screenWidth,
          maxWidth: screenWidth,
          minHeight: imageHeight,
          maxHeight: imageHeight,
          alignment: Alignment.center,
          child: SizedBox(
            width: screenWidth,
            height: imageHeight,
            child: AnimatedBuilder(
            animation: _controller,
            builder: (context, child) {
              final elapsed = _controller.value * _totalDuration;
              final isLoading = elapsed < _loadDuration;
              final frame = isLoading
                  ? (elapsed / (_loadDuration / _frameCount))
                      .floor()
                      .clamp(0, _frameCount - 1)
                      .toInt()
                  : _frameCount - 1;

              final centeredOffset = -(imageWidth - screenWidth) / 2;
              var offset = centeredOffset;
              if (!isLoading && elapsed < _loadDuration + _travelDuration) {
                final progress = (elapsed - _loadDuration) / _travelDuration;
                offset = centeredOffset + (-imageWidth - centeredOffset) * progress;
              } else if (elapsed >= _loadDuration + _travelDuration &&
                  !_controller.isCompleted) {
                final progress = ((elapsed - _loadDuration - _travelDuration) /
                        _travelDuration)
                    .clamp(0.0, 1.0)
                    .toDouble();
                offset = screenWidth + (centeredOffset - screenWidth) * progress;
              }

              return ClipRect(
                child: Stack(
                  clipBehavior: Clip.hardEdge,
                  children: [
                    Positioned(
                      left: offset,
                      top: 0,
                      width: imageWidth,
                      height: imageHeight,
                      child: Image.asset(
                        ImgPath.towTruckFrame(frame),
                        fit: BoxFit.fill,
                        filterQuality: FilterQuality.high,
                      ),
                    ),
                  ],
                ),
              );
            },
            ),
          ),
        ),
      ),
    );
  }
}
