import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:towtrackwhiz/Controller/Dashboard/explain_sign_controller.dart';
import 'package:towtrackwhiz/View/Dashboard/ExplainSign/can_i_park_here_screen.dart';
import 'package:towtrackwhiz/Core/Common/Widgets/toasts.dart';
import 'package:towtrackwhiz/Core/Constants/app_strings.dart';

import '../../../Core/Utils/app_colors.dart';

class ExplainSignScreen extends StatelessWidget {
  ExplainSignScreen({super.key});
  final ExplainSignController controller = Get.put(ExplainSignController(), permanent: false);

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 15.w,
      children: [
        Padding(
          padding: EdgeInsets.fromLTRB(18.w, 8.h, 18.w, 0),
          child: InkWell(
            borderRadius: BorderRadius.circular(18),
            onTap: () => Get.to(() => const CanIParkHereScreen()),
            child: Container(
              padding: EdgeInsets.all(15.w),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF0AD1DB), Color(0xFF12B7C2)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(18),
                boxShadow: const [
                  BoxShadow(color: Color(0x2200AEB8), blurRadius: 14, offset: Offset(0, 5)),
                ],
              ),
              child: Row(
                children: [
                  Container(
                    width: 44.w,
                    height: 44.w,
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Icon(Icons.local_parking_rounded, color: Colors.white, size: 24.sp),
                  ),
                  SizedBox(width: 12.w),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Can I Park Here?',
                          style: TextStyle(color: Colors.white, fontSize: 15.sp, fontWeight: FontWeight.w800)),
                        SizedBox(height: 3.h),
                        Text('Scan nearby signs for a right-now answer',
                          style: TextStyle(color: Colors.white.withValues(alpha: 0.92), fontSize: 11.sp)),
                      ],
                    ),
                  ),
                  Icon(Icons.arrow_forward_ios_rounded, color: Colors.white, size: 17.sp),
                ],
              ),
            ),
          ),
        ),
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 18.w),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Try a demo sign',
                style: context.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              SizedBox(height: 6.h),
              Wrap(
                spacing: 8.w,
                runSpacing: 4.h,
                children: [
                  ActionChip(
                    label: const Text('No parking schedule'),
                    onPressed: () => controller.openDemoExplanation(
                      question: 'What does a weekday no-parking sign mean?',
                      explanation:
                          'This example sign prohibits parking during the days and hours printed on it. Outside those hours, parking may still be restricted by another sign, curb marking, permit rule, or local regulation. Check the full sign, including arrows and any nearby panels.',
                    ),
                  ),
                  ActionChip(
                    label: const Text('2-hour parking'),
                    onPressed: () => controller.openDemoExplanation(
                      question: 'How long can I park in a 2-hour zone?',
                      explanation:
                          'A 2-hour limit generally means a vehicle may stay for up to two hours during the posted enforcement period. Check when the limit applies and whether permits, meters, street cleaning, or other nearby signs add restrictions.',
                    ),
                  ),
                  ActionChip(
                    label: const Text('Tow-away zone'),
                    onPressed: () => controller.openDemoExplanation(
                      question: 'What does a tow-away sign mean?',
                      explanation:
                          'A tow-away notice warns that stopping or parking in the signed area may lead to the vehicle being removed. Look for the exact hours, direction arrows, exceptions, and contact details shown on the sign before deciding where to park.',
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        Obx(() {
          final history = controller.explanationHistoryModel.value.data;

          if (history == null) {
            return SizedBox.shrink();
          }

          return Expanded(
            child: history.isEmpty
                ? Center(
              child: Text(
                Strings.noHistoryFound,
                style: context.textTheme.titleLarge,
              ),
            ) : RefreshIndicator(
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
                    onTap: () => controller.openHistoryItem(item),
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
                              crossAxisAlignment:
                              CrossAxisAlignment.start,
                              children: [
                                Text(
                                  item.question.toString(),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  DateFormat('MMM dd, yyyy • hh:mm a')
                                      .format(DateTime.parse(
                                      item.createdAt.toString())
                                      .toLocal()),
                                  style: const TextStyle(
                                    fontSize: 12,
                                    color: Colors.grey,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          GestureDetector(
                            onTap: () async {
                              var response =
                              await ToastAndDialog.confirmation(
                                title: ToastMsg.deleteExplanation,
                                message:
                                ToastMsg.areYouSureToDelExplanation,
                              );
                              if (response) {
                                controller.deleteExplanationById(
                                    id: item.id!.toInt());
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
            ),
          );
        }),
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
              mainAxisSize: MainAxisSize.min,
              children: [
                Obx(() {
                  if (controller.imagePath.value.isEmpty || controller.imagePath.value == Strings.attachFile) {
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
                                color: Colors.black.withAlpha(180),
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
      ],
    );
  }
}
