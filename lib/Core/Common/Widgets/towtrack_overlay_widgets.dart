import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../Utils/app_colors.dart';
import 'package:towtrackwhiz/Core/Theme/app_typography.dart';

class TowTrackPanelHeader extends StatelessWidget {
  const TowTrackPanelHeader({
    super.key,
    required this.title,
    this.subtitle,
    this.icon = Icons.tune_rounded,
    this.onClose,
  });

  final String title;
  final String? subtitle;
  final IconData icon;
  final VoidCallback? onClose;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Container(
          width: 42.w,
          height: 42.w,
          decoration: BoxDecoration(
            color: AppColors.lightPrimary,
            shape: BoxShape.circle,
          ),
          child: Icon(icon, color: AppColors.primary, size: 22.sp),
        ),
        SizedBox(width: 12.w),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: TextStyle(
                  color: AppColors.black,
                  fontSize: AppTypography.pageTitleSize.sp,
                  fontWeight: AppTypography.bold,
                  letterSpacing: -0.2,
                ),
              ),
              if (subtitle != null) ...[
                SizedBox(height: 3.h),
                Text(
                  subtitle!,
                  style: TextStyle(
                    color: AppColors.hintColor,
                    fontSize: AppTypography.supportingSize.sp,
                    height: 1.25,
                  ),
                ),
              ],
            ],
          ),
        ),
        if (onClose != null)
          Material(
            color: AppColors.scaffoldBgColor,
            shape: const CircleBorder(),
            child: InkWell(
              onTap: onClose,
              customBorder: const CircleBorder(),
              child: Padding(
                padding: EdgeInsets.all(8.w),
                child: Icon(
                  Icons.close_rounded,
                  color: AppColors.black,
                  size: 20.sp,
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class TowTrackSheetShell extends StatelessWidget {
  const TowTrackSheetShell({
    super.key,
    required this.title,
    required this.child,
    this.subtitle,
    this.icon = Icons.tune_rounded,
    this.onClose,
  });

  final String title;
  final String? subtitle;
  final IconData icon;
  final VoidCallback? onClose;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(30.r)),
        boxShadow: const [
          BoxShadow(
            color: Color(0x300C5157),
            blurRadius: 24,
            offset: Offset(0, -6),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: EdgeInsets.fromLTRB(20.w, 8.h, 20.w, 6.h),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 42.w,
                  height: 4.h,
                  decoration: BoxDecoration(
                    color: const Color(0xFFD4DEDE),
                    borderRadius: BorderRadius.circular(99.r),
                  ),
                ),
              ),
              SizedBox(height: 16.h),
              TowTrackPanelHeader(
                title: title,
                subtitle: subtitle,
                icon: icon,
                onClose: onClose ?? () => Navigator.of(context).maybePop(),
              ),
              SizedBox(height: 14.h),
              child,
            ],
          ),
        ),
      ),
    );
  }
}

class TowTrackFieldLabel extends StatelessWidget {
  const TowTrackFieldLabel({
    super.key,
    required this.label,
    required this.icon,
    this.optional = false,
  });

  final String label;
  final IconData icon;
  final bool optional;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, color: AppColors.primary, size: 18.sp),
        SizedBox(width: 7.w),
        Text(
          label,
          style: TextStyle(
            color: AppColors.black,
            fontSize: AppTypography.bodySize.sp,
            fontWeight: AppTypography.bold,
          ),
        ),
        if (optional) ...[
          SizedBox(width: 4.w),
          Text(
            "Optional",
            style: TextStyle(
              color: AppColors.hintColor,
              fontSize: AppTypography.captionSize.sp,
              fontWeight: AppTypography.regular,
            ),
          ),
        ],
      ],
    );
  }
}


class TowTrackSectionCard extends StatelessWidget {
  const TowTrackSectionCard({
    super.key,
    required this.title,
    required this.icon,
    required this.child,
  });

  final String title;
  final IconData icon;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.fromLTRB(12.w, 12.h, 12.w, 12.h),
      decoration: BoxDecoration(
        color: const Color(0xFFE9FAF8),
        borderRadius: BorderRadius.circular(20.r),
        border: Border(
          left: BorderSide(color: AppColors.primary, width: 4.w),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: AppColors.primary, size: 21.sp),
              SizedBox(width: 9.w),
              Text(
                title,
                style: TextStyle(
                  color: const Color(0xFF102C3E),
                  fontSize: AppTypography.cardTitleSize.sp,
                  fontWeight: AppTypography.bold,
                ),
              ),
            ],
          ),
          SizedBox(height: 12.h),
          child,
        ],
      ),
    );
  }
}

class TowTrackActionTile extends StatelessWidget {
  const TowTrackActionTile({
    super.key,
    required this.icon,
    required this.title,
    this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String? subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.scaffoldBgColor,
      borderRadius: BorderRadius.circular(14.r),
      clipBehavior: Clip.antiAlias,
      child: ListTile(
        contentPadding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 2.h),
        leading: Container(
          width: 38.w,
          height: 38.w,
          decoration: BoxDecoration(
            color: AppColors.lightPrimary,
            shape: BoxShape.circle,
          ),
          child: Icon(icon, color: AppColors.primary, size: 20.sp),
        ),
        title: Text(
          title,
          style: TextStyle(
            color: AppColors.black,
            fontSize: AppTypography.cardTitleSize.sp,
            fontWeight: AppTypography.bold,
          ),
        ),
        subtitle: subtitle == null
            ? null
            : Text(
                subtitle!,
                style: TextStyle(
                  color: AppColors.hintColor,
                  fontSize: AppTypography.captionSize.sp,
                ),
              ),
        trailing: Icon(
          Icons.chevron_right_rounded,
          color: AppColors.hintColor,
          size: 21.sp,
        ),
        onTap: onTap,
      ),
    );
  }
}

class TowTrackLegendEntry {
  const TowTrackLegendEntry({
    required this.color,
    required this.label,
    required this.value,
  });

  final Color color;
  final String label;
  final String value;
}

class TowTrackLegendSheet extends StatelessWidget {
  const TowTrackLegendSheet({
    super.key,
    required this.title,
    required this.entries,
    this.footerNote,
  });

  final String title;
  final List<TowTrackLegendEntry> entries;
  final String? footerNote;

  @override
  Widget build(BuildContext context) {
    return TowTrackSheetShell(
      title: title,
      subtitle: "A quick guide to the activity levels on the map",
      icon: Icons.legend_toggle_rounded,
      child: Column(
        children: [
          for (final entry in entries) ...[
            Container(
              padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 11.h),
              decoration: BoxDecoration(
                color: entry.color.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(14.r),
              ),
              child: Row(
                children: [
                  Container(
                    width: 14.w,
                    height: 14.w,
                    decoration: BoxDecoration(
                      color: entry.color,
                      borderRadius: BorderRadius.circular(4.r),
                    ),
                  ),
                  SizedBox(width: 11.w),
                  Expanded(
                    child: Text(
                      entry.label,
                      style: TextStyle(
                        color: AppColors.black,
                        fontSize: AppTypography.bodySize.sp,
                        fontWeight: AppTypography.bold,
                      ),
                    ),
                  ),
                  Text(
                    entry.value,
                    style: TextStyle(
                      color: AppColors.black,
                      fontSize: AppTypography.bodySize.sp,
                      fontWeight: AppTypography.semibold,
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(height: 8.h),
          ],
          if (footerNote != null) ...[
            SizedBox(height: 4.h),
            Align(
              alignment: Alignment.centerLeft,
              child: Text(
                footerNote!,
                style: TextStyle(color: AppColors.hintColor, fontSize: AppTypography.captionSize.sp, height: 1.35),
              ),
            ),
          ],
        ],
      ),
    );
  }
}