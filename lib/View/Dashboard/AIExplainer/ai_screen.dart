import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:towtrackwhiz/Controller/Dashboard/ai_explainer_controller.dart';
import 'package:towtrackwhiz/Core/Constants/app_strings.dart';

class AiScreen extends StatelessWidget {
  AiScreen({super.key});
  final AiExplainerController aiExplainerController = Get.put(AiExplainerController());

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 15.w,
      children: [
        20.verticalSpace,
        Text(
          AppHeadings.aiSignExplainer,
          style: context.textTheme.displaySmall,
        ),
        Expanded(
          child: Center(
            child: Container(
              padding: EdgeInsets.symmetric(horizontal: 10),
              margin: EdgeInsets.symmetric(horizontal: 18, vertical: 10),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black12,
                    blurRadius: 5,
                  )
                ],
              ),
              child: Row(
                children: [
                  GestureDetector(
                    onTap: () => _showAvatarPicker(context),
                    child: Icon(Icons.add),
                  ),
                  SizedBox(width: 8),
                  Expanded(
                    child: TextField(
                      controller: aiExplainerController.promptController,
                      onTapOutside: (event) => FocusManager.instance.primaryFocus?.unfocus(),
                      cursorColor: Colors.black,
                      textInputAction: TextInputAction.done,
                      minLines: 1,
                      maxLines: 5,
                      decoration: InputDecoration(
                        hintText: "Type here...",
                        border: InputBorder.none,
                      ),
                    ),
                  ),
                  GestureDetector(
                    onTap: () {
                      aiExplainerController.goToExplanationScreen();
                    },
                    child: Image.asset(
                      ImgPath.sendIcon,
                      // color: AppColors.primary,
                      width: 34,
                      height: 34,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  void _showAvatarPicker(BuildContext context) {
    Get.bottomSheet(
      Container(
        padding: EdgeInsets.symmetric(vertical: 16.h, horizontal: 20.w),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(16.r)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(Strings.chooseImg, style: TextStyle(fontSize: 16.sp)),
            ListTile(
              leading: Icon(Icons.camera_alt),
              title: Text(Strings.camera),
              onTap: () {
                Get.back();
                aiExplainerController.pickImageFromSource(ImageSource.camera);
              },
            ),
            ListTile(
              leading: Icon(Icons.photo),
              title: Text(Strings.gallery),
              onTap: () {
                Get.back();
                aiExplainerController.pickImageFromSource(ImageSource.gallery);
              },
            ),
          ],
        ),
      ),
    );
  }
}
