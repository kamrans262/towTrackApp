import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:towtrackwhiz/Controller/Dashboard/community_alert_controller.dart';
import 'package:towtrackwhiz/Core/Constants/app_strings.dart';
import 'package:towtrackwhiz/Core/Utils/app_colors.dart';

import '../../Common/alert_card_widget.dart';

class AlertScreen extends GetView<CommunityAlertController> {
  const AlertScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Obx(() => _buildFilters()),
        SizedBox(height: 10.h),
        Expanded(
          child: RefreshIndicator(
            backgroundColor: AppColors.white,
            color: AppColors.primary,
            onRefresh: () => controller.getCommunityAlertScreenList(),
            child: Obx(() {
              if (controller.isCommunityAlertLoading.value) {
                return const Center(child: CircularProgressIndicator());
              }
              if (controller.communityAlertsList.isEmpty) {
                return _buildEmptyState(context, Strings.noRecordFound);
              }
              final alerts = controller.filteredCommunityAlerts;
              if (alerts.isEmpty) {
                return _buildEmptyState(
                  context,
                  'No alerts match these filters.',
                );
              }
              return ListView.builder(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: EdgeInsets.only(bottom: 100.h),
                itemCount: alerts.length,
                itemBuilder: (context, index) {
                  final alert = alerts[index];
                  final myUserId =
                      controller.authController?.authInfo?.user?.id.toString();

                  final isUpVoted = alert.isUpVoted(myUserId ?? '');
                  final isDownVoted = alert.isDownVoted(myUserId ?? '');

                  return AlertCardWidget(
                    status: alert.status ?? '',
                    title: alert.alertType ?? '',
                    location: alert.location ?? '',
                    imgUrl: alert.imagePath ?? '',
                    time: alert.createdAt ?? '',
                    upVote: alert.upVoteCount.toString(),
                    downVote: alert.downVoteCount.toString(),
                    onTapUpVote: () async {
                      if (isUpVoted || isDownVoted) return;
                      await controller.submitAlertVote(
                        type: 'upvote',
                        id: alert.id,
                      );
                    },
                    onTapDownVote: () async {
                      if (isUpVoted || isDownVoted) return;
                      await controller.submitAlertVote(
                        type: 'downvote',
                        id: alert.id,
                      );
                    },
                    latitude: alert.latitude ?? '0',
                    longitude: alert.longitude ?? '0',
                  );
                },
              );
            }),
          ),
        ),
      ],
    );
  }

  Widget _buildFilters() {
    return Padding(
      padding: EdgeInsets.fromLTRB(14.w, 12.h, 14.w, 0),
      child: Row(
        children: [
          Expanded(
            child: _filterDropdown(
              icon: Icons.local_shipping_outlined,
              value: controller.selectedAlertType.value,
              items: [
                const DropdownMenuItem(
                  value: 'all',
                  child: Text('All types'),
                ),
                ...TowEvent.values.map(
                  (event) => DropdownMenuItem(
                    value: event.apiValue,
                    child: Text(event.label),
                  ),
                ),
              ],
              onChanged: (value) {
                if (value != null) controller.selectedAlertType.value = value;
              },
            ),
          ),
          SizedBox(width: 8.w),
          Expanded(
            child: _filterDropdown(
              icon: Icons.schedule_rounded,
              value: controller.selectedAlertTime.value,
              items: const [
                DropdownMenuItem(value: 'any', child: Text('Any time')),
                DropdownMenuItem(value: '24h', child: Text('Past 24 hours')),
                DropdownMenuItem(value: '7d', child: Text('Past 7 days')),
                DropdownMenuItem(value: '30d', child: Text('Past 30 days')),
              ],
              onChanged: (value) {
                if (value != null) controller.selectedAlertTime.value = value;
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _filterDropdown({
    required IconData icon,
    required String value,
    required List<DropdownMenuItem<String>> items,
    required ValueChanged<String?> onChanged,
  }) {
    return Container(
      height: 42.h,
      padding: EdgeInsets.symmetric(horizontal: 9.w),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(14.r),
        border: Border.all(color: AppColors.primary.withValues(alpha: 0.28)),
      ),
      child: Row(
        children: [
          Icon(icon, color: AppColors.primary, size: 17.sp),
          SizedBox(width: 5.w),
          Expanded(
            child: DropdownButtonHideUnderline(
              child: DropdownButton<String>(
                value: value,
                isExpanded: true,
                icon: Icon(
                  Icons.keyboard_arrow_down_rounded,
                  color: AppColors.primary,
                  size: 20.sp,
                ),
                style: TextStyle(
                  color: const Color(0xFF122536),
                  fontSize: 11.5.sp,
                  fontWeight: FontWeight.w600,
                ),
                dropdownColor: AppColors.white,
                items: items,
                onChanged: onChanged,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context, String message) {
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: EdgeInsets.only(bottom: 100.h),
      children: [
        SizedBox(
          height: context.height * 0.62,
          child: Center(
            child: Text(
              message,
              textAlign: TextAlign.center,
              style: context.textTheme.titleLarge,
            ),
          ),
        ),
      ],
    );
  }
}
