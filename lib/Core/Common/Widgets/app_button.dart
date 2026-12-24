import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:towtrackwhiz/Controller/Other/connectivity_controller.dart';
import 'package:towtrackwhiz/Core/Theme/app_typography.dart';

class AppButton extends StatelessWidget {
  final Function()? onPressed;
  final String title;
  final double? height;
  final double? width;
  final double? cornerRadius;
  final bool isOutlined;
  final Color? btnColor;
  final Color? textColor;
  final double? fontSize;
  final bool fitText;

  AppButton({
    super.key,
    required this.onPressed,
    required this.title,
    this.height,
    this.width,
    this.cornerRadius,
    this.isOutlined = false,
    this.btnColor,
    this.textColor,
    this.fontSize,
    this.fitText = true,
  });

  final ConnectionManagerController controller = Get.find();

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      return SizedBox(
        height: height ?? 50.w,
        width: width ?? Get.width,
        child:
            isOutlined
                ? OutlinedButton(
                  onPressed: controller.isConnected.value ? onPressed : null,
                  style: Get.theme.outlinedButtonTheme.style?.copyWith(
                    side: WidgetStatePropertyAll(
                      btnColor != null
                          ? BorderSide(color: btnColor!)
                          : BorderSide.none,
                    ),
                    foregroundColor:
                        textColor == null && btnColor == null
                            ? null
                            : WidgetStatePropertyAll(textColor ?? btnColor),
                    textStyle:
                        fontSize == null
                            ? null
                            : WidgetStatePropertyAll(
                              TextStyle(
                                fontSize: fontSize,
                                fontWeight: AppTypography.semibold,
                              ),
                            ),
                    shape: WidgetStatePropertyAll(
                      RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(
                          cornerRadius ?? 10.r,
                        ),
                      ),
                    ),
                  ),
                  child: fitText ? FittedBox(child: Text(title)) : Text(title),
                )
                : ElevatedButton(
                  onPressed: controller.isConnected.value ? onPressed : null,
                  style: Get.theme.elevatedButtonTheme.style?.copyWith(
                    backgroundColor:
                        btnColor == null
                            ? null
                            : WidgetStatePropertyAll(btnColor),
                    foregroundColor:
                        textColor == null
                            ? null
                            : WidgetStatePropertyAll(textColor),
                    textStyle:
                        fontSize == null
                            ? null
                            : WidgetStatePropertyAll(
                              TextStyle(
                                fontSize: fontSize,
                                fontWeight: AppTypography.semibold,
                              ),
                            ),
                    shape: WidgetStatePropertyAll(
                      RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(
                          cornerRadius ?? 10.r,
                        ),
                      ),
                    ),
                  ),
                  child: fitText ? FittedBox(child: Text(title)) : Text(title),
                ),
      );
    });
  }
}
