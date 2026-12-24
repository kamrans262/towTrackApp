import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:http/http.dart';
import 'package:image_picker/image_picker.dart';
import 'package:towtrackwhiz/Core/Common/Widgets/toasts.dart';
import 'package:towtrackwhiz/Core/Common/Widgets/towtrack_overlay_widgets.dart';
import 'package:towtrackwhiz/Core/Common/helper.dart';
import 'package:towtrackwhiz/Core/Constants/app_strings.dart';
import 'package:towtrackwhiz/Core/Utils/log_util.dart';
import 'package:towtrackwhiz/Model/phase2/ExplainSign/explain_sign_model.dart';
import 'package:towtrackwhiz/Model/phase2/ExplainSign/explanation_history_model.dart';
import 'package:towtrackwhiz/Model/phase2/ExplainSign/req_explain_sign_model.dart';
import 'package:towtrackwhiz/Repository/dashboard_repo.dart';
import 'package:towtrackwhiz/View/Dashboard/ExplainSign/sign_explanation_screen.dart';

class ExplainSignController extends GetxController {
  TextEditingController promptController = TextEditingController();
  RxString imagePath = Strings.attachFile.obs;
  DashboardRepo? dashboardRepo;
  Rx<ExplainSignModel> explainSignModel = ExplainSignModel().obs;
  Rx<ExplanationHistoryModel> explanationHistoryModel = ExplanationHistoryModel().obs;
  final RxBool isHistoryLoading = true.obs;
  final RxString historyError = ''.obs;
  Rx<SignExplanationUIModel?> currentExplanation = Rx<SignExplanationUIModel?>(null);
  RxBool isLoading = false.obs;
  int _historyRequestId = 0;

  RxString displayedText = "".obs;
  String fullResponse = "";

  void startTypingEffect() {
    fullResponse = currentExplanation.value?.explanation ?? '';
    displayedText.value = fullResponse;
  }

  @override
  void onInit() {
    dashboardRepo = DashboardRepo();
    getExplanationHistory();
    super.onInit();
  }

  @override
  void onClose() {
    promptController.dispose();
    super.onClose();
  }

  Future<void> getExplanationHistory() async {
    final requestId = ++_historyRequestId;
    isHistoryLoading.value = true;
    historyError.value = '';
    try {
      final result = await dashboardRepo!
          .getExplanationHistory()
          .timeout(const Duration(seconds: 20));
      if (requestId != _historyRequestId) return;
      if (result == null) {
        throw StateError('Explanation history response was empty');
      }
      explanationHistoryModel.value = result;
    } catch (e, s) {
      if (requestId == _historyRequestId) {
        historyError.value = 'Could not load explanations. Tap to try again.';
        Log.d('getExplanationHistory - ExplainSignController', '$e & $s');
      }
    } finally {
      if (requestId == _historyRequestId) {
        isHistoryLoading.value = false;
      }
    }
  }

  void openHistoryItem(ExplanationHistoryData item) {
    currentExplanation.value = SignExplanationUIModel(
      question: item.question,
      explanation: item.explanation,
      imagePath: item.imagePath,
      disclaimer: null, // history doesn't have it
      createdAt: item.createdAt,
    );

    startTypingEffect();
    Get.to(() => SignExplanationScreen());
  }

  Future<void> deleteExplanationById({required int id}) async {
    try {
      ToastAndDialog.progressIndicator();
      final result = await dashboardRepo?.deleteExplanationHistory(id: id);
      if (result != null) {
        explanationHistoryModel.value.data?.removeWhere((element) => element.id == id);
        explanationHistoryModel.refresh();
        ToastAndDialog.showCustomSnackBar(result);
      }
    } catch (e, s) {
      if (e is ClientException) {
        ToastAndDialog.showCustomSnackBar(e.message);
      } else {
        ToastAndDialog.showCustomSnackBar(e.toString());
      }
      Log.d("deleteExplanationById - ExplainSignController", '$e & $s');
    } finally {
      if (Get.isDialogOpen ?? false) {
        Get.back();
      }
    }
  }

  Future<void> explainSign() async {
    try {
      isLoading.value = true;

      ReqExplainSignModel reqExplainSignModel = ReqExplainSignModel();
      if (imagePath.value != Strings.attachFile) {
        reqExplainSignModel.image = imagePath.value;
      }
      reqExplainSignModel.question = promptController.text.trim();
      explainSignModel.value = ExplainSignModel();
      final result = await dashboardRepo?.explainSignApi(
        model: reqExplainSignModel,
      );

      explainSignModel.value = result ?? ExplainSignModel();

    } catch (e, s) {
      Log.d("explainSignData - ExplainSignController", '$e & $s');
    } finally {
      isLoading.value = false;
    }
  }

  void goToExplanationScreen() async {
    if (promptController.text.trim().isEmpty &&
        imagePath.value == Strings.attachFile) {
      ToastAndDialog.errorDialog(ToastMsg.enterPromptOrSelectImage);
      return;
    }
    await explainSign();
    currentExplanation.value = SignExplanationUIModel(
      question: promptController.text,
      explanation: explainSignModel.value.data?.explanation,
      imagePath: explainSignModel.value.data?.imagePath,
      disclaimer: explainSignModel.value.data?.disclaimer,
      createdAt: explainSignModel.value.data?.createdAt,
    );

    if (explainSignModel.value.data != null) {
      startTypingEffect();
      Get.to(() => SignExplanationScreen());
      promptController.clear();
      imagePath.value = Strings.attachFile;
      await getExplanationHistory();
    } else {
      ToastAndDialog.errorDialog(ToastMsg.failedToGetExplanation);
    }
  }

  void showAvatarPicker(BuildContext context) {
    Get.bottomSheet(
      TowTrackSheetShell(
        title: Strings.chooseImg,
        subtitle: "Select a source for the sign photo",
        icon: Icons.add_a_photo_outlined,
        child: Column(
          children: [
            TowTrackActionTile(
              icon: Icons.photo_camera_outlined,
              title: Strings.camera,
              subtitle: "Take a new photo",
              onTap: () {
                Get.back();
                pickImageFromSource(ImageSource.camera);
              },
            ),
            SizedBox(height: 10.h),
            TowTrackActionTile(
              icon: Icons.photo_library_outlined,
              title: Strings.gallery,
              subtitle: "Choose from your gallery",
              onTap: () {
                Get.back();
                pickImageFromSource(ImageSource.gallery);
              },
            ),
          ],
        ),
      ),
      isScrollControlled: true,
    );
  }

  Future<void> pickImageFromSource(ImageSource source) async {
    try {
      final picked = await ImagePicker().pickImage(
        source: source,
        imageQuality: 70,
      );

      if (picked != null) {
        final file = await Helper.compressMedia(picked);
        imagePath.value = file!.path;
      }
    } catch (e) {
      if (Get.isDialogOpen == true) {
        Get.back();
      }
      ToastAndDialog.errorDialog(e);
    }
  }

  void clearImage() {
    imagePath.value = Strings.attachFile;
  }

}

class SignExplanationUIModel {
  final String? question;
  final String? explanation;
  final String? imagePath;
  final String? disclaimer;
  final String? createdAt;

  SignExplanationUIModel({
    this.question,
    this.explanation,
    this.imagePath,
    this.disclaimer,
    this.createdAt,
  });
}