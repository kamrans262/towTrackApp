import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:towtrackwhiz/Core/Constants/app_strings.dart';
import 'package:towtrackwhiz/Controller/Other/connectivity_controller.dart';
import 'package:towtrackwhiz/Core/Utils/app_colors.dart';

/// Reusable pieces of the TowTrackWhiz light authentication design.
class TowTrackAuthStyle {
  static const Color ink = Color(0xFF102C3E);
  static const Color yellow = Color(0xFFFFD928);
  static const Color aqua = Color(0xFFE9FAF8);
  static const Color page = Color(0xFFFFFEFC);
}

class TowTrackAuthPage extends StatelessWidget {
  const TowTrackAuthPage({
    super.key,
    required this.children,
    this.mainAxisAlignment = MainAxisAlignment.start,
  });

  final List<Widget> children;
  final MainAxisAlignment mainAxisAlignment;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: TowTrackAuthStyle.page,
      body: SafeArea(
        child: Stack(
          children: [
            const Positioned.fill(child: IgnorePointer(child: _AuthBackdrop())),
            LayoutBuilder(
              builder: (context, constraints) => SingleChildScrollView(
                keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
                child: ConstrainedBox(
                  constraints: BoxConstraints(minHeight: constraints.maxHeight),
                  child: Padding(
                    padding: EdgeInsets.fromLTRB(24.w, 16.h, 24.w, 24.h),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      mainAxisAlignment: mainAxisAlignment,
                      children: children,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AuthBackdrop extends StatelessWidget {
  const _AuthBackdrop();

  @override
  Widget build(BuildContext context) {
    return CustomPaint(painter: _AuthBackdropPainter());
  }
}

class _AuthBackdropPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final arc = Paint()
      ..color = AppColors.primary.withValues(alpha: 0.72)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 44;
    canvas.drawCircle(Offset(size.width + 12, -35), 91, arc);

    final aqua = Paint()..color = TowTrackAuthStyle.aqua;
    final path = Path()
      ..moveTo(0, size.height * 0.48)
      ..quadraticBezierTo(
        size.width * 0.52,
        size.height * 0.35,
        size.width,
        size.height * 0.34,
      )
      ..lineTo(size.width, size.height * 0.81)
      ..quadraticBezierTo(
        size.width * 0.56,
        size.height * 0.73,
        0,
        size.height * 0.79,
      )
      ..close();
    canvas.drawPath(path, aqua);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class TowTrackAuthHeader extends StatefulWidget {
  const TowTrackAuthHeader({super.key, required this.title});

  /// Existing app heading: the line after the newline is the subtitle.
  final String title;

  @override
  State<TowTrackAuthHeader> createState() => _TowTrackAuthHeaderState();
}

class _TowTrackAuthHeaderState extends State<TowTrackAuthHeader>
    with SingleTickerProviderStateMixin {
  late final AnimationController _motionController = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2200),
  )..repeat();

  @override
  void dispose() {
    _motionController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final lines = widget.title.split('\n');
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Center(
          child: Image.asset(
            ImgPath.appLogo,
            height: 78.h,
            fit: BoxFit.contain,
            semanticLabel: AppInfo.appTitle,
          ),
        ),
        SizedBox(height: 32.h),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 3.w,
              height: 89.h,
              margin: EdgeInsets.only(right: 14.w, top: 3.h),
              child: AnimatedBuilder(
                animation: _motionController,
                builder: (context, child) => CustomPaint(
                  painter: _AuthVerticalLinePainter(
                    progress: _motionController.value,
                  ),
                ),
              ),
            ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    lines.first,
                    style: TextStyle(
                      fontSize: 27.sp,
                      height: 1.12,
                      letterSpacing: -0.8,
                      fontWeight: FontWeight.w800,
                      color: TowTrackAuthStyle.ink,
                    ),
                  ),
                  if (lines.length > 1) ...[
                    SizedBox(height: 8.h),
                    Text(
                      lines.skip(1).join(' '),
                      style: TextStyle(
                        fontSize: 14.sp,
                        height: 1.35,
                        color: TowTrackAuthStyle.ink,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
        SizedBox(height: 11.h),
        SizedBox(
          width: 118.w,
          height: 16.h,
          child: AnimatedBuilder(
            animation: _motionController,
            builder: (context, child) => CustomPaint(
              painter: _AuthSignalPainter(progress: _motionController.value),
            ),
          ),
        ),
      ],
    );
  }
}

class _AuthVerticalLinePainter extends CustomPainter {
  const _AuthVerticalLinePainter({required this.progress});

  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    final x = size.width / 2;
    final reveal = Curves.easeInOut.transform(progress);
    final endY = size.height * (1 - reveal);
    final glowPaint = Paint()
      ..color = AppColors.primary.withValues(alpha: 0.25)
      ..strokeWidth = size.width + 2
      ..strokeCap = StrokeCap.round
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 2.5);
    canvas.drawLine(
      Offset(x, size.height),
      Offset(x, endY),
      glowPaint,
    );

    final linePaint = Paint()
      ..color = AppColors.primary
      ..strokeWidth = size.width
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(
      Offset(x, size.height),
      Offset(x, endY),
      linePaint,
    );
  }

  @override
  bool shouldRepaint(covariant _AuthVerticalLinePainter oldDelegate) {
    return oldDelegate.progress != progress;
  }
}

class _AuthSignalPainter extends CustomPainter {
  const _AuthSignalPainter({required this.progress});

  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    final centerY = size.height / 2;
    final startX = 4.0;
    final endX = size.width - 4.0;
    final trackPaint = Paint()
      ..color = AppColors.primary.withValues(alpha: 0.18)
      ..strokeWidth = 1.2
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(
      Offset(0, centerY),
      Offset(size.width, centerY),
      trackPaint,
    );

    final endpointPaint = Paint()
      ..color = AppColors.primary.withValues(alpha: 0.6)
      ..style = PaintingStyle.fill;
    canvas.drawCircle(Offset(2, centerY), 2.4, endpointPaint);
    canvas.drawCircle(Offset(size.width - 2, centerY), 2.4, endpointPaint);

    for (var index = 0; index < 2; index++) {
      final phase = (progress + index * 0.5) % 1.0;
      final x = startX + ((endX - startX) * phase);
      final glow = math.sin(phase * math.pi);
      final trailPaint = Paint()
        ..color = AppColors.primary.withValues(alpha: 0.42 * glow)
        ..strokeWidth = 2.2
        ..strokeCap = StrokeCap.round;
      canvas.drawLine(
        Offset(x - 15, centerY),
        Offset(x, centerY),
        trailPaint,
      );

      final dotPaint = Paint()
        ..color = AppColors.primary.withValues(alpha: 0.35 + (0.65 * glow));
      canvas.drawCircle(Offset(x, centerY), 3.2, dotPaint);

      final highlightPaint = Paint()
        ..color = Colors.white.withValues(alpha: 0.7 * glow);
      canvas.drawCircle(Offset(x - 0.8, centerY - 0.8), 1.0, highlightPaint);
    }
  }

  @override
  bool shouldRepaint(covariant _AuthSignalPainter oldDelegate) {
    return oldDelegate.progress != progress;
  }
}

class TowTrackAuthField extends StatelessWidget {
  const TowTrackAuthField({
    super.key,
    required this.heading,
    required this.hintText,
    required this.controller,
    this.validator,
    this.obscureText = false,
    this.onVisibilityPressed,
    this.keyboardType,
    this.textInputAction,
    this.autofillHints,
  });

  final String heading;
  final String hintText;
  final TextEditingController controller;
  final FormFieldValidator<String>? validator;
  final bool obscureText;
  final VoidCallback? onVisibilityPressed;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final Iterable<String>? autofillHints;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: const Color(0xFFE4ECEB)),
        boxShadow: const [
          BoxShadow(
            color: Color(0x140C5157),
            blurRadius: 14,
            offset: Offset(0, 5),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Container(
            width: 3.w,
            height: 36.h,
            margin: EdgeInsets.only(left: 15.w, right: 15.w),
            decoration: BoxDecoration(
              color: AppColors.primary,
              borderRadius: BorderRadius.circular(2.r),
            ),
          ),
          Expanded(
            child: TextFormField(
              controller: controller,
              validator: validator,
              obscureText: obscureText,
              keyboardType: keyboardType,
              textInputAction: textInputAction ?? TextInputAction.next,
              autofillHints: autofillHints,
              cursorColor: AppColors.primary,
              style: TextStyle(fontSize: 15.sp, color: TowTrackAuthStyle.ink),
              decoration: InputDecoration(
                isDense: true,
                filled: false,
                contentPadding: EdgeInsets.symmetric(vertical: 10.h),
                labelText: heading,
                floatingLabelBehavior: FloatingLabelBehavior.always,
                labelStyle: TextStyle(
                  fontSize: 13.sp,
                  fontWeight: FontWeight.w700,
                  color: TowTrackAuthStyle.ink,
                ),
                floatingLabelStyle: TextStyle(
                  fontSize: 13.sp,
                  fontWeight: FontWeight.w700,
                  color: TowTrackAuthStyle.ink,
                ),
                hintText: hintText,
                hintStyle: TextStyle(fontSize: 14.sp, color: AppColors.hintColor),
                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
                errorBorder: InputBorder.none,
                focusedErrorBorder: InputBorder.none,
              ),
            ),
          ),
          if (onVisibilityPressed != null)
            IconButton(
              onPressed: onVisibilityPressed,
              icon: Icon(
                obscureText ? Icons.visibility_off_outlined : Icons.visibility_outlined,
                color: TowTrackAuthStyle.ink,
                size: 20.sp,
              ),
              tooltip: obscureText ? 'Show password' : 'Hide password',
            )
          else
            SizedBox(width: 16.w),
        ],
      ),
    );
  }
}

class TowTrackAuthButton extends StatelessWidget {
  const TowTrackAuthButton({super.key, required this.title, required this.onPressed});

  final String title;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final connectionController = Get.find<ConnectionManagerController>();
    final radius = BorderRadius.circular(14.r);

    return Obx(() {
      final isConnected = connectionController.isConnected.value;
      final colors = isConnected
          ? const [Color(0xFF6FF3FA), AppColors.primary, Color(0xFF00A8B4)]
          : const [Color(0xFFB9C4C6), Color(0xFF9CA9AB), Color(0xFF879496)];

      return SizedBox(
        height: 48.h,
        width: double.infinity,
        child: Material(
          color: Colors.transparent,
          child: Ink(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: colors,
              ),
              borderRadius: radius,
              border: Border.all(
                color: Colors.white.withValues(alpha: isConnected ? 0.42 : 0.2),
                width: 1,
              ),
              boxShadow: [
                BoxShadow(
                  color: AppColors.primary.withValues(
                    alpha: isConnected ? 0.32 : 0.08,
                  ),
                  blurRadius: 14,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: InkWell(
              onTap: isConnected ? onPressed : null,
              borderRadius: radius,
              splashColor: Colors.white.withValues(alpha: 0.2),
              highlightColor: Colors.white.withValues(alpha: 0.08),
              child: ClipRRect(
                borderRadius: radius,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    Positioned(
                      top: 1.h,
                      left: 14.w,
                      right: 14.w,
                      height: 17.h,
                      child: IgnorePointer(
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.only(
                              topLeft: Radius.circular(12.r),
                              topRight: Radius.circular(12.r),
                            ),
                            gradient: LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: [
                                Colors.white.withValues(
                                  alpha: isConnected ? 0.44 : 0.16,
                                ),
                                Colors.white.withValues(alpha: 0.06),
                                Colors.transparent,
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                    Center(
                      child: Text(
                        title,
                        style: TextStyle(
                          color: TowTrackAuthStyle.ink,
                          fontSize: 15.sp,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 0.1,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
    });
  }
}

class TowTrackSocialButtons extends StatelessWidget {
  const TowTrackSocialButtons({
    super.key,
    required this.onGoogle,
    required this.onApple,
  });

  final VoidCallback onGoogle;
  final VoidCallback onApple;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _SocialButton(
            iconPath: ImgPath.googleIcon,
            label: 'Google',
            onPressed: onGoogle,
          ),
        ),
        if (GetPlatform.isIOS) ...[
          SizedBox(width: 10.w),
          Expanded(
            child: _SocialButton(
              iconPath: ImgPath.appleIcon,
              label: 'Apple',
              onPressed: onApple,
            ),
          ),
        ],
      ],
    );
  }
}

class _SocialButton extends StatelessWidget {
  const _SocialButton({
    required this.iconPath,
    required this.label,
    required this.onPressed,
  });

  final String iconPath;
  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => OutlinedButton(
    onPressed: onPressed,
    style: OutlinedButton.styleFrom(
      minimumSize: Size.fromHeight(48.h),
      backgroundColor: AppColors.white,
      foregroundColor: TowTrackAuthStyle.ink,
      side: const BorderSide(color: Color(0xFFBBC5C8)),
      padding: EdgeInsets.symmetric(horizontal: 8.w),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(13.r)),
    ),
    child: Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Image.asset(iconPath, height: 20.w, width: 20.w, fit: BoxFit.contain),
        SizedBox(width: 8.w),
        Flexible(
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(fontSize: 14.sp, fontWeight: FontWeight.w600),
          ),
        ),
      ],
    ),
  );
}

class TowTrackAuthSwitch extends StatelessWidget {
  const TowTrackAuthSwitch({
    super.key,
    required this.prompt,
    required this.action,
    required this.onTap,
  });

  final String prompt;
  final String action;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Center(
    child: Wrap(
      crossAxisAlignment: WrapCrossAlignment.center,
      alignment: WrapAlignment.center,
      children: [
        Text(prompt, style: TextStyle(fontSize: 13.sp, color: TowTrackAuthStyle.ink)),
        TextButton(
          onPressed: onTap,
          style: TextButton.styleFrom(
            padding: EdgeInsets.symmetric(horizontal: 3.w),
            minimumSize: const Size(0, 44),
          ),
          child: Text(action, style: TextStyle(fontSize: 13.sp, fontWeight: FontWeight.w700)),
        ),
      ],
    ),
  );
}
