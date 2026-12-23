import 'package:towtrackwhiz/Core/Network/api_client.dart';
import 'package:towtrackwhiz/Model/Auth/login_req_model.dart';
import 'package:http/http.dart' as http;
import 'package:towtrackwhiz/Model/Auth/signup_req_model.dart';
import '../Core/Utils/log_util.dart';
import '../Model/Auth/auth_response_model.dart';

class AuthRepo extends ApiClient {
  Future<AuthResponseModel?> login({LoginReqModel? model}) async {
    try {
      var response = await post("login", body: model?.toJson());

      AuthResponseModel authResponseModel;
      if (response.data != null) {
        authResponseModel = AuthResponseModel.fromJson(response.data);
      } else {
        throw http.ClientException(response.message!);
      }
      return authResponseModel;
    } catch (e) {
      Log.e("login: AuthRepo- ", e.toString());

      rethrow;
    }
  }

  Future<AuthResponseModel?> socialLogin({SignupReqModel? model}) async {
    try {
      var response = await post("social/login", body: model?.toJson());

      AuthResponseModel authResponseModel;
      if (response.data != null) {
        authResponseModel = AuthResponseModel.fromJson(response.data);
      } else {
        throw http.ClientException(response.message!);
      }
      return authResponseModel;
    } catch (e) {
      Log.e("socialLogin: AuthRepo- ", e.toString());

      rethrow;
    }
  }

  Future<AuthResponseModel?> appleLoginApi({SignupReqModel? model}) async {
    try {
      var response = await post("apple/login", body: model?.toJson());

      AuthResponseModel authResponseModel;
      if (response.data != null) {
        authResponseModel = AuthResponseModel.fromJson(response.data);
      } else {
        throw http.ClientException(response.message!);
      }
      return authResponseModel;
    } catch (e) {
      Log.e("appleLoginApi: AuthRepo- ", e.toString());

      rethrow;
    }
  }

  Future<String?> toggleNotification({int toggleValue = 0}) async {
    try {
      var response = await post(
        "toggle-notification",
        body: {"is_notify": toggleValue},
      );

      String message;
      if (response.data != null) {
        message = response.data["message"];
      } else {
        throw http.ClientException(response.message!);
      }
      return message;
    } catch (e) {
      Log.e("toggleNotification: AuthRepo- ", e.toString());

      rethrow;
    }
  }

  Future<AuthResponseModel?> signUp({SignupReqModel? model}) async {
    try {
      var response = await post("register", body: model?.toJson());

      AuthResponseModel authResponseModel;
      if (response.data != null) {
        authResponseModel = AuthResponseModel.fromJson(response.data);
      } else {
        throw http.ClientException(response.message!);
      }
      return authResponseModel;
    } catch (e) {
      Log.e("signUp: AuthRepo- ", e.toString());

      rethrow;
    }
  }

  Future<Map<String, dynamic>?> requestSignupOtp({
    required String name,
    required String email,
    required String password,
    required String confirmPassword,
  }) async {
    final response = await post<Map<String, dynamic>>(
      "register",
      body: {
        "name": name,
        "email": email,
        "password": password,
        "confirm_password": confirmPassword,
      },
    );
    if (response.data != null) return response.data;
    throw http.ClientException(response.message ?? 'Unable to send OTP.');
  }

  Future<Map<String, dynamic>?> requestForgotPasswordCode({
    required String email,
  }) async {
    final response = await post<Map<String, dynamic>>(
      "forgot-password",
      body: {"email": email},
    );
    if (response.data != null) return response.data;
    throw http.ClientException(response.message ?? 'Unable to send OTP.');
  }

  Future<Map<String, dynamic>?> verifyCode({
    required String email,
    required String code,
    required String purpose,
    String? name,
    String? password,
    String? confirmPassword,
    String? deviceToken,
  }) async {
    final response = await post<Map<String, dynamic>>(
      "verify-code",
      body: {
        "email": email,
        "code": code,
        "purpose": purpose,
        if (name != null) "name": name,
        if (password != null) "password": password,
        if (confirmPassword != null) "confirm_password": confirmPassword,
        if (deviceToken != null) "device_token": deviceToken,
      },
    );
    if (response.data != null) return response.data;
    throw http.ClientException(response.message ?? 'Invalid OTP.');
  }

  Future<Map<String, dynamic>?> resetPassword({
    required String email,
    required String code,
    required String password,
    required String confirmPassword,
  }) async {
    final response = await post<Map<String, dynamic>>(
      "reset-password",
      body: {
        "email": email,
        "code": code,
        "password": password,
        "confirm_password": confirmPassword,
      },
    );
    if (response.data != null) return response.data;
    throw http.ClientException(response.message ?? 'Unable to reset password.');
  }

  Future<String?> deleteProfile() async {
    try {
      var response = await post("delete/profile");

      String message;
      if (response.data != null) {
        message = response.data["message"];
      } else {
        throw http.ClientException(response.message!);
      }
      return message;
    } catch (e) {
      Log.e("deleteProfile: AuthRepo- ", e.toString());

      rethrow;
    }
  }

  Future<UserModel?> getProfile() async {
    try {
      var response = await get("user");

      UserModel? userModel;
      if (response.data != null) {
        userModel = UserModel.fromJson(response.data);
      } else {
        throw http.ClientException(response.message!);
      }
      return userModel;
    } catch (e) {
      Log.e("getProfile: AuthRepo- ", e.toString());

      rethrow;
    }
  }

  Future<UpdateProfileResModel?> updateProfile({
    UpdateUserReqModel? model,
  }) async {
    try {
      var response = await multipartPost(
        endpoint: "profile/update",
        fields: model!.toJson(),
      );

      UpdateProfileResModel userModel;
      if (response.data != null) {
        userModel = UpdateProfileResModel.fromJson(response.data);
      } else {
        throw http.ClientException(response.message!);
      }
      return userModel;
    } catch (e) {
      Log.e("login: AuthRepo- ", e.toString());

      rethrow;
    }
  }
}
