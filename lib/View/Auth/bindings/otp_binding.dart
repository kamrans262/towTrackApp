import 'package:get/get.dart';
import 'package:towtrackwhiz/Controller/Auth/otp_controller.dart';

class OtpBinding implements Bindings {
  @override
  void dependencies() {
    Get.lazyPut(() => OtpController());
  }
}
