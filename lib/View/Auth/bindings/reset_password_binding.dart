import 'package:get/get.dart';
import 'package:towtrackwhiz/Controller/Auth/reset_password_controller.dart';

class ResetPasswordBinding implements Bindings {
  @override
  void dependencies() {
    Get.lazyPut(() => ResetPasswordController());
  }
}
