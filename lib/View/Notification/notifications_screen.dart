import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:towtrackwhiz/Core/Common/Widgets/base_scaffold.dart';
import 'package:towtrackwhiz/Core/Common/Widgets/common_app_bar.dart';
import 'package:towtrackwhiz/Core/Notify/notification_service.dart';
import 'package:towtrackwhiz/Core/Utils/app_colors.dart';
import 'package:towtrackwhiz/Core/Theme/app_typography.dart';

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  final NotificationService notificationService = NotificationService();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      notificationService.markAllAsRead();
    });
  }

  @override
  Widget build(BuildContext context) {
    return BaseScaffold(
      bodyPadding: EdgeInsets.zero,
      appBar: profileSectionAppBar("Notifications"),
      body: Obx(() {
        final notifications = notificationService.notifications;

        if (notifications.isEmpty) {
          return Center(
            child: Text(
              "No notifications yet",
              style: TextStyle(
                color: AppColors.hintColor,
                fontSize: AppTypography.cardTitleSize.sp,
              ),
            ),
          );
        }

        return ListView.separated(
          padding: EdgeInsets.fromLTRB(16.w, 14.h, 16.w, 20.h),
          itemCount: notifications.length,
          separatorBuilder: (_, __) => SizedBox(height: 10.h),
          itemBuilder: (context, index) {
            final item = notifications[index];

            return Material(
              color: AppColors.white,
              borderRadius: BorderRadius.circular(14.r),
              clipBehavior: Clip.antiAlias,
              child: ListTile(
                contentPadding: EdgeInsets.symmetric(
                  horizontal: 14.w,
                  vertical: 5.h,
                ),
                leading: Container(
                  width: 40.w,
                  height: 40.w,
                  decoration: BoxDecoration(
                    color: AppColors.lightPrimary,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.notifications_none_rounded,
                    color: AppColors.primary,
                    size: 21.sp,
                  ),
                ),
                title: Text(
                  item.title,
                  style: TextStyle(
                    color: AppColors.black,
                    fontSize: AppTypography.bodySize.sp,
                    fontWeight: AppTypography.bold,
                  ),
                ),
                subtitle: Padding(
                  padding: EdgeInsets.only(top: 4.h),
                  child: Text(
                    "${item.body}\n${DateFormat('MMM d, h:mm a').format(item.receivedAt)}",
                    style: TextStyle(
                      color: AppColors.hintColor,
                      fontSize: AppTypography.supportingSize.sp,
                      height: 1.35,
                    ),
                  ),
                ),
              ),
            );
          },
        );
      }),
    );
  }
}
