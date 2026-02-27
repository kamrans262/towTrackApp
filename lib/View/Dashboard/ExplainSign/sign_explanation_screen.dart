import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:towtrackwhiz/Controller/Dashboard/explain_sign_controller.dart';
import 'package:towtrackwhiz/Core/Constants/app_strings.dart';

class SignExplanationScreen extends StatelessWidget {
  SignExplanationScreen({super.key});
  final ExplainSignController controller = Get.find<ExplainSignController>();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        title: Text(Strings.aiSignExplanation),
        elevation: 0,
      ),
      body: Obx(() {
        final data = controller.currentExplanation.value;

        if (data == null) {
          return Center(
            child: Text(
              Strings.noExplanation,
              style: context.textTheme.titleLarge,
            ),
          );
        }
        return SingleChildScrollView(
          padding: EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (data.imagePath != null)
                Container(
                  height: 220,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(16),
                    image: DecorationImage(
                      image: NetworkImage(data.imagePath!),
                      fit: BoxFit.cover,
                    ),
                  ),
                ),
              SizedBox(height: 20.w),
              Text(
                "${Strings.question}:",
                style: context.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
              ),
              SizedBox(height: 6.w),
              Text(
                data.question.toString(),
                style: context.textTheme.bodyMedium,
              ),
              SizedBox(height: 24.w),
              Container(
                padding: EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black12,
                      blurRadius: 6,
                    )
                  ],
                ),
                child: Text(
                  controller.displayedText.value,
                  style: TextStyle(
                    fontSize: 15.sp,
                    height: 1.6,
                  ),
                ),
              ),
              SizedBox(height: 16.w),
              if (data.disclaimer != null)
                Text(
                  data.disclaimer!,
                  style: TextStyle(
                    fontSize: 12.sp,
                    color: Colors.grey,
                  ),
                ),
            ],
          ),
        );
      }),
    );
  }
}
