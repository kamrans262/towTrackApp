import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:towtrackwhiz/core/Constants/app_strings.dart';
import 'Core/Common/Widgets/toasts.dart';

import 'Controller/Other/connectivity_controller.dart';
import 'Core/Notify/notification_service.dart';
import 'Core/Utils/app_colors.dart';
import 'app_config.dart';
import 'core/Routes/app_pages.dart';
import 'core/Routes/app_route.dart';
import 'core/Theme/app_theme.dart';
import 'firebase_options.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setSystemUIOverlayStyle(
    SystemUiOverlayStyle(
      statusBarColor: AppColors.scaffoldBgColor,
      statusBarIconBrightness: Brightness.dark,
      statusBarBrightness: Brightness.light,
      systemNavigationBarColor: AppColors.white,
      systemNavigationBarIconBrightness: Brightness.dark,
      systemNavigationBarDividerColor: AppColors.white,
      systemNavigationBarContrastEnforced: false,
    ),
  );
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  await AppConfig.initialize();
  Get.find<ConnectionManagerController>();
  // Get.put(SchedulerController());
  FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);
  runApp(const MyApp());
  NotificationService().init();
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ScreenUtilInit(
      designSize: const Size(375, 812),
      builder:
          (_, child) => GetMaterialApp(
            navigatorKey: Get.key,
            scaffoldMessengerKey: ToastAndDialog.scaffoldMessengerKey,
            title: AppInfo.appTitle,
            getPages: AppPages.pages,
            initialRoute: AppRoute.initial,
            debugShowCheckedModeBanner: false,
            scrollBehavior: ScrollConfiguration.of(context).copyWith(
              overscroll: false,
              physics: const BouncingScrollPhysics(),
            ),
            // Paint the Android gesture-navigation inset behind every route.
            // On Android 15+ the OS ignores systemNavigationBarColor in edge-to-edge mode.
            builder: (context, child) => ColoredBox(
              color: AppColors.white,
              child: child ?? const SizedBox.expand(),
            ),
            theme: AppTheme.lightTheme,
            darkTheme: AppTheme.lightTheme,
            themeMode: ThemeMode.light,
          ),
    );
  }
}
