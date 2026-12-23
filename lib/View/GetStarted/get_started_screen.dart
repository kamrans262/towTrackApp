import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:towtrackwhiz/Core/Common/Widgets/app_button.dart';
import 'package:towtrackwhiz/Core/Common/Widgets/towtrack_auth_widgets.dart';
import 'package:towtrackwhiz/Core/Constants/app_strings.dart';
import 'package:towtrackwhiz/Core/Routes/app_route.dart';
import 'package:towtrackwhiz/Core/Utils/app_colors.dart';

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
                fontSize: 29.sp,
                letterSpacing: -0.8,
                fontWeight: FontWeight.w800,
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
  static const _loadDuration = 3600;
  static const _travelDuration = 2000;
  static const _totalDuration = _loadDuration + (_travelDuration * 2);
  static const _imageAspectRatio = 312 / 114;

  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: _totalDuration),
    )..forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 18.h),
      child: AspectRatio(
        aspectRatio: _imageAspectRatio,
        child: LayoutBuilder(
          builder: (context, constraints) {
            return ClipRect(
              child: AnimatedBuilder(
                animation: _controller,
                builder: (context, child) {
                  if (_controller.isCompleted) {
                    return SizedBox(
                      width: constraints.maxWidth,
                      height: constraints.maxHeight,
                      child: Image.asset(
                        ImgPath.towTruckFinal,
                        fit: BoxFit.fill,
                        filterQuality: FilterQuality.high,
                      ),
                    );
                  }

                  final elapsed = _controller.value * _totalDuration;
                  final frame = elapsed < _loadDuration
                      ? (elapsed / (_loadDuration / _frameCount))
                          .floor()
                          .clamp(0, _frameCount - 1)
                          .toInt()
                      : _frameCount - 1;

                  var horizontalOffset = 0.0;
                  if (elapsed >= _loadDuration &&
                      elapsed < _loadDuration + _travelDuration) {
                    final progress =
                        (elapsed - _loadDuration) / _travelDuration;
                    horizontalOffset =
                        -(constraints.maxWidth + 24.w) * progress;
                  } else if (elapsed >= _loadDuration + _travelDuration) {
                    final progress = ((elapsed - _loadDuration - _travelDuration) /
                            _travelDuration)
                        .clamp(0.0, 1.0)
                        .toDouble();
                    horizontalOffset =
                        (constraints.maxWidth + 24.w) * (1 - progress);
                  }

                  return Transform.translate(
                    offset: Offset(
                      horizontalOffset - (constraints.maxWidth * frame),
                      0,
                    ),
                    child: SizedBox(
                      width: constraints.maxWidth * _frameCount,
                      height: constraints.maxHeight,
                      child: Image.asset(
                        ImgPath.towTruckSprite,
                        fit: BoxFit.fill,
                        filterQuality: FilterQuality.high,
                      ),
                    ),
                  );
                },
              ),
            );
          },
        ),
      ),
    );
  }
}
