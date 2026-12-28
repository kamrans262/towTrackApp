import 'dart:io';

import 'package:flutter/widgets.dart';
import 'package:get/get.dart';
import 'package:path_provider/path_provider.dart' as path_provider;
import 'package:towtrackwhiz/Controller/Dashboard/home_controller.dart';
import 'package:towtrackwhiz/View/Common/report_tow_activity_dialog.dart';
import 'package:towtrackwhiz/View/Dashboard/ExplainSign/explain_sign_screen.dart';

import '../../../View/Dashboard/Alert/alert_screen.dart';
import '../../../View/Dashboard/Home/home_screen.dart';
import '../../../View/Dashboard/LookUp/lookup_screen.dart';
import '../../Core/Common/permission_manager.dart';
import '../../View/Profile/profile_screen.dart';
import '../Scheduler/scheduler_controller.dart';

class DashboardController extends GetxController {
  var currentIndex = 0.obs;

  HomeController? homeController;
  RxBool isDashboardLoading = false.obs;
  Directory? tempDirectory;

  @override
  void onInit() {
    homeController = Get.find<HomeController>();
    setTempDevicePath();
    firstApiCall();
    super.onInit();
  }

  Future<void> firstApiCall() async {
    isDashboardLoading.value = true;
    try {
      await PermissionManager.requestNeedyPermissions();
      if (!Get.isRegistered<SchedulerController>()) {
        Get.put(SchedulerController());
      }

      final home = homeController;
      if (home != null) {
        await home.firstApiCall().timeout(const Duration(seconds: 20));
      }
    } catch (error, stackTrace) {
      debugPrint('Dashboard startup did not finish: $error');
      debugPrintStack(stackTrace: stackTrace);
    } finally {
      // Keep the dashboard navigation available if location or a startup API
      // fails, so the user can retry or open another screen.
      isDashboardLoading.value = false;
    }
  }

  late final List<Widget> pages = [
    HomeScreen(onReportTow: showReportTowActivityDialog),
    AlertScreen(),
    ExplainSignScreen(),
    LookupScreen(),
    ProfileScreen(),
  ];

  void changeTab(int index) {
    currentIndex.value = index;
  }

  Future<void> setTempDevicePath() async {
    tempDirectory = await path_provider.getTemporaryDirectory();
  }

  Future<void> showReportTowActivityDialog() async {
    // if (!homeController!.isLocServiceEnabled.value ||
    //     !homeController!.isLocPermissionGranted.value) {
    //   ToastAndDialog.showCustomSnackBar(
    //     "Please enable location services and allow location access",
    //     duration: 5,
    //   );
    //   return;
    // }
    homeController?.resetDialogData();
    // Prefill from the actual GPS marker, not the camera's last panned position.
    // A user may still open the map picker to report a different location.
    homeController?.prefillReportLocation();
    Get.dialog(const ReportTowActivityDialog(), barrierDismissible: false);
  }
}
