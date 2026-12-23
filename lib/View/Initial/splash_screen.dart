import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:towtrackwhiz/Core/Utils/app_colors.dart';

import '../../Controller/initial_controller.dart';

class SplashScreen extends GetView<InitialController> {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Scaffold(
        backgroundColor: AppColors.scaffoldBgColor,
        body: Center(
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 45.w),
            child: Image.asset(controller.appLogo, height: 100.w),
          ),
        ),
      ),
    );
  }
}
