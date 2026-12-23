import 'package:get/get.dart';
import 'package:towtrackwhiz/Controller/Auth/forgot_password_controller.dart';

class ForgotPasswordBinding implements Bindings {
  @override
  void dependencies() {
    Get.lazyPut(() => ForgotPasswordController());
  }
}
