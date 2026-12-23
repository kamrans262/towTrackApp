                        child: Text(
                          label,
                          style: TextStyle(
                            color: AppColors.white,
                            fontSize: 9.sp,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      );
    });
  }


  Widget _buildBottomNavigationBar(DashboardController controller) {
    final selectedIndex = controller.currentIndex.value;

    return Container(
      decoration: const BoxDecoration(
        color: AppColors.scaffoldBgColor,
        border: Border(
          top: BorderSide(color: Color(0xFFE8EEEE), width: 1),
        ),
      ),
      child: SafeArea(
        top: false,
        child: BottomNavigationBar(
          currentIndex: selectedIndex,
          onTap: controller.changeTab,
          type: BottomNavigationBarType.fixed,
          elevation: 0,
          selectedItemColor: AppColors.primary,
          unselectedItemColor: AppColors.greyColor,
          backgroundColor: AppColors.white,
          selectedFontSize: 11.sp,
          unselectedFontSize: 11.sp,
          selectedLabelStyle: const TextStyle(fontWeight: FontWeight.w700),
          unselectedLabelStyle: const TextStyle(fontWeight: FontWeight.w500),
          items: [
            BottomNavigationBarItem(
              icon: _navigationIcon(
                asset: selectedIndex == 0
                    ? ImgPath.filledHomeIcon
                    : ImgPath.homeIcon,
                selected: selectedIndex == 0,
              ),
              label: AppHeadings.home,
            ),
            BottomNavigationBarItem(
              icon: _navigationIcon(
                asset: selectedIndex == 1
                    ? ImgPath.alertIcon
                    : ImgPath.outlinedAlertIcon,
                selected: selectedIndex == 1,
                color: selectedIndex == 1 ? AppColors.primary : null,
              ),
              label: AppHeadings.alert,
            ),
            BottomNavigationBarItem(
              icon: _navigationIcon(
                asset: selectedIndex == 2
                    ? ImgPath.filledAiIcon
                    : ImgPath.aiIcon,
                selected: selectedIndex == 2,
                color: selectedIndex == 2
                    ? AppColors.primary
                    : AppColors.greyColor,
              ),
              label: AppHeadings.explain,
            ),
            BottomNavigationBarItem(
              icon: _navigationIcon(
                asset: selectedIndex == 3
                    ? ImgPath.filledLookupIcon
                    : ImgPath.lookupIcon,
                selected: selectedIndex == 3,
              ),
              label: AppHeadings.lookUp,
            ),
            BottomNavigationBarItem(
              icon: _navigationIcon(
                asset: selectedIndex == 4
                    ? ImgPath.filledProfileIcon
                    : ImgPath.profileIcon,
                selected: selectedIndex == 4,
              ),
              label: AppHeadings.profile,
            ),
          ],
        ),
      ),
    );
  }

  Widget _navigationIcon({
    required String asset,
    required bool selected,
    Color? color,
  }) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 220),
      curve: Curves.easeOut,
      padding: EdgeInsets.symmetric(
        horizontal: selected ? 13.w : 8.w,
        vertical: 5.h,
      ),
      decoration: BoxDecoration(
        color: selected ? AppColors.lightPrimary : Colors.transparent,
        borderRadius: BorderRadius.circular(14.r),
      ),
      child: Image.asset(
        asset,
        height: 23.w,
        width: 23.w,
        color: color,
      ),
    );
  }
}