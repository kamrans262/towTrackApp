import 'package:towtrackwhiz/Core/Common/Widgets/progress_indicator.dart';
import 'package:towtrackwhiz/Core/Constants/app_strings.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:get/get.dart';

import '../../Utils/app_colors.dart';
import '../Dialog/confirmation_dialog.dart';
import '../Dialog/error_dialoge.dart';
import 'package:towtrackwhiz/Core/Theme/app_typography.dart';

class ToastAndDialog {
  static progressIndicator({RxString? text}) {
    text ??= ToastMsg.pleaseWait.obs;

    Get.dialog(ProgressDialog(text: text), barrierDismissible: false);
  }

  static Future<bool> confirmation({
    String? title,
    String? message,
    okText = ActionText.yes,
    cancelText = ActionText.no,
  }) async {
    return await Get.dialog(
      ConfirmationDialog(
        title: title,
        message: message,
        okText: okText,
        cancelText: cancelText,
      ),
      barrierDismissible: false,
    );
  }

  static Future<bool?> errorDialog(
    dynamic error, {
    Function? ok,
    String messageError = ToastMsg.unknownError,
    String title = "",
    bool authError = false,
  }) async {
    String message = messageError;
    if (error != null) {
      if (error is String) {
        message = error;
      } else if (error.message != null) {
        message = error.message;
      }
    }

    if (message == ErrorCode.connectionAbort ||
        message.contains(ErrorCode.failedHost)) {
      message = ToastMsg.unableToConnect;
    }

    if (message.contains(ErrorCode.invalidHtml)) {
      message = ToastMsg.internalServerError;
    }

    if (message == ToastMsg.internetNotAvailable) {
      return false;
    }
    return await Get.dialog(
      ErrorDialogBody(ok: ok, title: title, message: message),
      barrierDismissible: false,
    );
  }

  static final GlobalKey<ScaffoldMessengerState> scaffoldMessengerKey =
      GlobalKey<ScaffoldMessengerState>();

  static void showCustomSnackBar(
    String message, {
    String? title,
    Color? backgroundColor,
    double borderRadius = 10,
    Widget? titleWidget,
    // Kept for compatibility; ScaffoldMessenger controls the app-wide position.
    ToastGravity? gravity,
    Color textColor = Colors.white,
  }) {
    final messenger = scaffoldMessengerKey.currentState;
    if (messenger == null) return;

    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (titleWidget != null)
                titleWidget
              else if (title != null && title.isNotEmpty)
                Text(
                  title,
                  style: TextStyle(
                    color: textColor,
                    fontWeight: AppTypography.semibold,
                  ),
                ),
              Text(message, style: TextStyle(color: textColor, fontSize: AppTypography.bodySize.sp)),
            ],
          ),
          behavior: SnackBarBehavior.fixed,
          backgroundColor: backgroundColor ?? AppColors.primary,
          duration: const Duration(seconds: 3),
          dismissDirection: DismissDirection.down,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(borderRadius),
          ),
        ),
      );
  }
}
