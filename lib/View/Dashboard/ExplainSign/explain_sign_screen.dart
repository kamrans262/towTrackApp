import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:towtrackwhiz/Controller/Dashboard/explain_sign_controller.dart';
import 'package:towtrackwhiz/Core/Common/Widgets/toasts.dart';
import 'package:towtrackwhiz/Core/Constants/app_strings.dart';
import 'package:towtrackwhiz/View/Dashboard/ExplainSign/sign_explanation_screen.dart';

import '../../../Core/utils/app_colors.dart';

class ExplainSignScreen extends StatelessWidget {
  ExplainSignScreen({super.key});
  final ExplainSignController controller = Get.put(ExplainSignController(), permanent: false);

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 15.w,
      children: [
        20.verticalSpace,
        Text(
          AppHeadings.signExplanation,
          style: context.textTheme.displaySmall,
        ),
        // Expanded(
        //   child: Center(
        //     child: Container(
        //       padding: EdgeInsets.symmetric(horizontal: 10),
        //       margin: EdgeInsets.symmetric(horizontal: 18, vertical: 10),
        //       decoration: BoxDecoration(
        //         color: Colors.white,
        //         borderRadius: BorderRadius.circular(12),
        //         boxShadow: [
        //           BoxShadow(
        //             color: Colors.black12,
        //             blurRadius: 5,
        //           )
        //         ],
        //       ),
        //       child: Row(
        //         children: [
        //           GestureDetector(
        //             onTap: () => controller.showAvatarPicker(context),
        //             child: Icon(Icons.add),
        //           ),
        //           SizedBox(width: 8),
        //           Expanded(
        //             child: TextField(
        //               controller: controller.promptController,
        //               onTapOutside: (event) => FocusManager.instance.primaryFocus?.unfocus(),
        //               cursorColor: Colors.black,
        //               textInputAction: TextInputAction.done,
        //               minLines: 1,
        //               maxLines: 5,
        //               decoration: InputDecoration(
        //                 hintText: "Type here...",
        //                 border: InputBorder.none,
        //               ),
        //             ),
        //           ),
        //           Obx(() => GestureDetector(
        //             onTap: controller.isLoading.value
        //                 ? null
        //                 : () {
        //               controller.goToExplanationScreen();
        //             },
        //             child: controller.isLoading.value
        //                 ? SizedBox(
        //               height: 28,
        //               width: 28,
        //               child: CircularProgressIndicator(
        //                 strokeWidth: 2,
        //                 color: Colors.black,
        //               ),
        //             )
        //                 : Image.asset(
        //               ImgPath.sendIcon,
        //               width: 34,
        //               height: 34,
        //             ),
        //           )),
        //         ],
        //       ),
        //     ),
        //   ),
        // ),
        Center(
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
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Obx(() {
                  if (controller.imagePath.value.isEmpty) {
                    return SizedBox.shrink();
                  }

                  return Container(
                    margin: EdgeInsets.symmetric(vertical: 6),
                    padding: EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: AppColors.white,
                      borderRadius: BorderRadius.circular(12),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black12,
                          blurRadius: 4,
                        ),
                      ],
                    ),
                    child: Stack(
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(12),
                          child: Image.file(
                            File(controller.imagePath.value),
                            height: 120,
                            width: 120,
                            fit: BoxFit.cover,
                          ),
                        ),
                        Positioned(
                          right: 0,
                          top: 0,
                          child: GestureDetector(
                            onTap: () => controller.clearImage(),
                            child: Container(
                              decoration: BoxDecoration(
                                color: Colors.black.withOpacity(0.7),
                                shape: BoxShape.circle,
                              ),
                              padding: EdgeInsets.all(4),
                              child: Icon(
                                Icons.close,
                                color: Colors.white,
                                size: 18,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                }),
                Row(
                  children: [
                    GestureDetector(
                      onTap: () => controller.showAvatarPicker(context),
                      child: Icon(Icons.add),
                    ),
                    SizedBox(width: 8),
                    Expanded(
                      child: TextField(
                        controller: controller.promptController,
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
                    Obx(() => GestureDetector(
                      onTap: controller.isLoading.value
                          ? null
                          : () {
                        controller.goToExplanationScreen();
                      },
                      child: controller.isLoading.value
                          ? SizedBox(
                        height: 28,
                        width: 28,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.black,
                        ),
                      )
                          : Image.asset(
                        ImgPath.sendIcon,
                        width: 34,
                        height: 34,
                      ),
                    )),
                  ],
                ),
              ],
            ),
          ),
        ),
        Expanded(
          child: Obx(() {
            final history = controller.explanationHistoryModel.value.data;

            if (history == null || history.isEmpty) {
              return Center(
                child: Text("No History Found"),
              );
            }

            return RefreshIndicator(
              backgroundColor: AppColors.white,
              color: AppColors.primary,
              onRefresh: () => controller.getExplanationHistory(),
              child: ListView.builder(
                physics: AlwaysScrollableScrollPhysics(),
                padding: EdgeInsets.symmetric(horizontal: 18, vertical: 10),
                itemCount: history.length,
                itemBuilder: (context, index) {
                  final item = history[index];

                  return GestureDetector(
                    onTap: ()=>controller.openHistoryItem(item),
                    child: Container(
                      margin: const EdgeInsets.only(bottom: 12),
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(14),
                        boxShadow: const [
                          BoxShadow(
                            color: Colors.black12,
                            blurRadius: 6,
                          )
                        ],
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  item.question ?? "",
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                SizedBox(height: 4),
                                Text(
                                  DateFormat('MMM dd, yyyy • hh:mm a').format(DateTime.parse(item.createdAt.toString()).toLocal()),
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: Colors.grey,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          GestureDetector(
                            onTap: () async {
                              var response = await ToastAndDialog.confirmation(
                                title: ToastMsg.deleteExplanation,
                                message: ToastMsg.areYouSureToDelExplanation,
                              );
                              if (response) {
                                controller.deleteExplanationById(id: item.id!.toInt());
                              }
                            },
                            child: Image.asset(
                              ImgPath.deleteIcon,
                              color: AppColors.redColor,
                              height: 20.w,
                              width: 20.w,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            );
          }),
        ),
      ],
    );
  }
}
