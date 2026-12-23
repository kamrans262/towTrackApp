import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:android_alarm_manager_plus/android_alarm_manager_plus.dart';
import 'package:flutter/widgets.dart';
import 'package:geolocator/geolocator.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:http/http.dart' as http;
import 'package:towtrackwhiz/Core/Common/helper.dart';
import 'package:towtrackwhiz/app_config.dart';

import '../../Core/Constants/app_strings.dart';
import '../../Core/Utils/log_util.dart';
import '../../Model/Auth/auth_response_model.dart';

@pragma('vm:entry-point')
Future<void> locationCallbackTopLevel() async {
  try {
    WidgetsFlutterBinding.ensureInitialized();
    await GetStorage.init();
    final pos =
        SchedulerController.positionStreamIos ??
        await Geolocator.getCurrentPosition();

    if (SchedulerController.positionStreamIos != null) {
      Log.d(
        "Position Stream Ios",
        "📍 ${SchedulerController.positionStreamIos?.latitude}",
      );
    }

    final storage = GetStorage();
    final authData = storage.read(GetStorageKeys.authInfo);

    if (authData != null) {
      final authInfo = AuthResponseModel.fromJson(authData);

      if (authInfo.user?.id != null) {
        final configured = AppConfig.rootURL;
        final base = (configured == null || configured.trim().isEmpty)
            ? "https://1.dynamicdev.tech/api/"
            : configured.trim();
        final baseWithSlash = base.endsWith('/') ? base : '$base/';
        final locationUrl = '${baseWithSlash}location';

        var response = await http.post(
          Uri.parse(locationUrl),
          headers: {
            'Content-Type': 'application/json',
            'Accept': 'application/json',
            'Authorization': 'Bearer ${authInfo.token}',
          },
          body: json.encode({
            "user_id": authInfo.user?.id,
            "latitude": pos.latitude,
            "longitude": pos.longitude,
          }),
        );

        Map<String, dynamic> responseData = json.decode(response.body);
        String message = responseData['message'];

        if (response.statusCode == 200) {
          Log.d("📍 Updated location", message);
        } else {
          throw http.ClientException(message);
        }
      }
    }
  } catch (e) {
    Log.e("Location", "❌ Error updating location: $e");
  }
}

class SchedulerController extends GetxController with WidgetsBindingObserver {
  Timer? _foregroundTimer;
  StreamSubscription<Position>? _iosBackgroundStream;
  static Position? positionStreamIos;

  @override
  void onInit() {
    super.onInit();
    WidgetsBinding.instance.addObserver(this);
    _startForegroundUpdates(); // start immediately when app is open
    _initializeBackgroundManagers();
  }

  @override
  void onClose() {
    WidgetsBinding.instance.removeObserver(this);
    _stopForegroundUpdates();
    _stopiOSBackgroundUpdates();
    super.onClose();
  }

  /// 🔹 Lifecycle handler
  @override