import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:towtrackwhiz/Core/Common/Widgets/toasts.dart';
import 'package:towtrackwhiz/View/Dashboard/AIExplainer/ai_explaination_screen.dart';

class AiExplainerController extends GetxController {
  TextEditingController promptController = TextEditingController();

  Rxn<XFile> selectedImage = Rxn<XFile>();

  Future<void> pickImageFromSource(ImageSource source) async {
    try {
      final picked = await ImagePicker().pickImage(
        source: source,
        imageQuality: 70,
      );

      if (picked != null) {
        selectedImage.value = picked;
      }
    } catch (e) {
      ToastAndDialog.errorDialog(e);
    }
  }

  void goToExplanationScreen() {
    if (promptController.text.trim().isEmpty &&
        selectedImage.value == null) {
      ToastAndDialog.errorDialog("Please enter prompt or select image");
      return;
    }

    Get.to(() => AiExplanationScreen(
      prompt: promptController.text,
      image: selectedImage.value,
    ));
  }
}