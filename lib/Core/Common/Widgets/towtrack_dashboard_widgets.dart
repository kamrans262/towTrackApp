import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../Constants/app_strings.dart';
import '../../Utils/app_colors.dart';

class TowTrackDashboardHeader extends StatelessWidget
    implements PreferredSizeWidget {
  const TowTrackDashboardHeader({
    super.key,
    this.title = 'TowTrackWhiz',
    this.subtitle = 'Community towing intelligence',
    this.actions = const <Widget>[],
    this.onTap,
  });

  final String title;
  final String subtitle;
  final List<Widget> actions;
  final VoidCallback? onTap;

  @override
  Size get preferredSize => Size.fromHeight(78.h);

  @override
  Widget build(BuildContext context) {
    final titleStart = title.indexOf('Whiz');

    return AppBar(
      automaticallyImplyLeading: false,
      toolbarHeight: preferredSize.height,
      backgroundColor: AppColors.scaffoldBgColor,
      surfaceTintColor: AppColors.scaffoldBgColor,
      elevation: 0,
      scrolledUnderElevation: 0,
      titleSpacing: 16.w,
      title: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16.r),
        child: Row(
          children: [
            Container(
              width: 46.w,
              height: 46.w,
              padding: EdgeInsets.all(5.w),
              decoration: BoxDecoration(
                color: AppColors.white,
                borderRadius: BorderRadius.circular(15.r),
                border: Border.all(color: const Color(0xFFE5EEEE)),
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x140C5157),
                    blurRadius: 12,
                    offset: Offset(0, 4),
                  ),
                ],
              ),
              child: Image.asset(
                ImgPath.appMark,
                fit: BoxFit.contain,
              ),
            ),
            SizedBox(width: 11.w),
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  titleStart < 0
                      ? Text(
                          title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: const Color(0xFF102C3E),
                            fontSize: 18.sp,
                            fontWeight: FontWeight.w800,
                            letterSpacing: -0.3,
                          ),
                        )
                      : Text.rich(
                          TextSpan(
                            children: [
                              TextSpan(
                                text: title.substring(0, titleStart),
                                style: TextStyle(
                                  color: const Color(0xFF102C3E),
                                  fontSize: 18.sp,
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: -0.3,
                                ),
                              ),
                              TextSpan(
                                text: 'Whiz',
                                style: TextStyle(
                                  color: AppColors.primary,
                                  fontSize: 18.sp,
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: -0.3,
                                ),
                              ),
                              TextSpan(
                                text: title.substring(titleStart + 4),
                                style: TextStyle(
                                  color: const Color(0xFF102C3E),
                                  fontSize: 18.sp,
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: -0.3,
                                ),
                              ),
                            ],
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                  SizedBox(height: 2.h),
                  Text(
                    subtitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: AppColors.hintColor,
                      fontSize: 11.sp,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      actions: [
        ...actions,
        SizedBox(width: 10.w),
      ],
    );
  }
}

class TowTrackBottomNavigationBar extends StatelessWidget {
  const TowTrackBottomNavigationBar({
    super.key,
    required this.currentIndex,
    required this.onTap,
  });

  final int currentIndex;
  final ValueChanged<int> onTap;

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.white,
      padding: EdgeInsets.fromLTRB(12.w, 8.h, 12.w, 6.h),
      child: SafeArea(
        top: false,
        child: Container(
          decoration: BoxDecoration(
            color: AppColors.white,
            borderRadius: BorderRadius.circular(22.r),
            border: Border.all(color: const Color(0xFFE5EEEE)),
            boxShadow: const [
              BoxShadow(
                color: Color(0x1A102C3E),
                blurRadius: 18,
                offset: Offset(0, -4),
              ),
            ],
          ),
          clipBehavior: Clip.antiAlias,
          child: NavigationBar(
            selectedIndex: currentIndex,
            onDestinationSelected: onTap,
            height: 70.h,
            elevation: 0,
            backgroundColor: Colors.transparent,
            indicatorColor: AppColors.lightPrimary,
            labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
            labelTextStyle: WidgetStateProperty.resolveWith((states) {
              final selected = states.contains(WidgetState.selected);
              return TextStyle(
                color: selected ? AppColors.primary : AppColors.greyColor,
                fontSize: 10.5.sp,
                fontWeight: selected ? FontWeight.w800 : FontWeight.w500,
              );
            }),
            destinations: [
              NavigationDestination(
                icon: _icon(ImgPath.homeIcon),
                selectedIcon: _icon(ImgPath.filledHomeIcon),
                label: AppHeadings.home,
              ),
              NavigationDestination(
                icon: _icon(ImgPath.outlinedAlertIcon),
                selectedIcon: _icon(ImgPath.alertIcon),
                label: AppHeadings.alert,
              ),
              NavigationDestination(
                icon: _icon(ImgPath.aiIcon, color: AppColors.greyColor),
                selectedIcon: _icon(ImgPath.filledAiIcon, color: AppColors.primary),
                label: AppHeadings.explain,
              ),
              NavigationDestination(
                icon: _icon(ImgPath.lookupIcon),
                selectedIcon: _icon(ImgPath.filledLookupIcon),
                label: AppHeadings.lookUp,
              ),
              NavigationDestination(
                icon: _icon(ImgPath.profileIcon),
                selectedIcon: _icon(ImgPath.filledProfileIcon),
                label: AppHeadings.profile,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _icon(String asset, {Color? color}) {
    return Image.asset(asset, height: 23.w, width: 23.w, color: color);
  }
}
