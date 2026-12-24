import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import '../utils/app_colors.dart';
import 'package:towtrackwhiz/Core/Theme/app_typography.dart';

class AppTheme {
  static ThemeData lightTheme = ThemeData(
    brightness: Brightness.light,
    primaryColor: AppColors.primary,
    scaffoldBackgroundColor: AppColors.scaffoldBgColor,
    fontFamily: GoogleFonts.poppins().fontFamily,
    useMaterial3: true,
    cardTheme: CardThemeData(
      color: AppColors.white,
      surfaceTintColor: AppColors.white,
      shadowColor: AppColors.scaffoldBgColor,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10.r)),
    ),

    appBarTheme: AppBarTheme(
      backgroundColor: AppColors.primary,
      surfaceTintColor: AppColors.primary,
      titleTextStyle: GoogleFonts.poppins(
        color: Colors.white,
        fontWeight: FontWeight.w700,
        fontSize: AppTypography.sectionTitleSize.sp,
      ),
      // systemOverlayStyle: SystemUiOverlayStyle(
      //   statusBarColor: AppColors.primary,
      //   statusBarBrightness: Brightness.light,
      //   statusBarIconBrightness: Brightness.light,
      //   systemNavigationBarColor: Colors.white,
      //   systemNavigationBarIconBrightness: Brightness.dark,
      // ),
      iconTheme: IconThemeData(color: Colors.white),
    ),

    // Text Theme
    textTheme: GoogleFonts.poppinsTextTheme(
      TextTheme(
        displayLarge: TextStyle(fontSize: AppTypography.displayLargeSize.sp, fontWeight: AppTypography.bold),
        displayMedium: TextStyle(fontSize: AppTypography.displayMediumSize.sp, fontWeight: AppTypography.bold),
        displaySmall: TextStyle(fontSize: AppTypography.displaySmallSize.sp, fontWeight: AppTypography.bold),

        headlineLarge: TextStyle(fontSize: AppTypography.pageTitleSize.sp, fontWeight: AppTypography.bold),
        headlineMedium: TextStyle(fontSize: AppTypography.sectionTitleSize.sp, fontWeight: AppTypography.bold),
        headlineSmall: TextStyle(fontSize: AppTypography.cardTitleSize.sp, fontWeight: AppTypography.bold),

        titleLarge: TextStyle(fontSize: AppTypography.cardTitleSize.sp, fontWeight: AppTypography.bold),
        titleMedium: TextStyle(fontSize: AppTypography.bodySize.sp, fontWeight: AppTypography.bold),
        titleSmall: TextStyle(fontSize: AppTypography.bodySize.sp, fontWeight: AppTypography.bold),

        bodyLarge: TextStyle(fontSize: AppTypography.bodySize.sp, fontWeight: AppTypography.regular),
        bodyMedium: TextStyle(fontSize: AppTypography.bodySize.sp, fontWeight: AppTypography.regular),
        bodySmall: TextStyle(fontSize: AppTypography.supportingSize.sp, fontWeight: AppTypography.regular),

        labelLarge: TextStyle(fontSize: AppTypography.bodySize.sp, fontWeight: AppTypography.bold),
        labelMedium: TextStyle(fontSize: AppTypography.supportingSize.sp, fontWeight: AppTypography.bold),
        labelSmall: TextStyle(fontSize: AppTypography.eyebrowSize.sp, fontWeight: AppTypography.bold),
      ),
    ),
    // Elevated Button
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: AppColors.primary,
        surfaceTintColor: AppColors.primary,
        foregroundColor: Colors.white,
        padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 15.w),
        textStyle: TextStyle(
          fontSize: AppTypography.buttonSize.sp,
          fontWeight: AppTypography.semibold,
          color: Colors.white,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10.r),
        ),
      ),
    ),

    // Outlined Button
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        side: BorderSide(color: AppColors.primary, width: 1.5.w),
        padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 15.w),
        backgroundColor: Colors.white,
        surfaceTintColor: AppColors.primary,
        foregroundColor: AppColors.primary,
        textStyle: TextStyle(
          fontSize: AppTypography.buttonSize.sp,
          fontWeight: AppTypography.semibold,
          color: AppColors.primary,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10.r),
          side: BorderSide(color: AppColors.primary, width: 1.5.w),
        ),
      ),
    ),

    // Text Button
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: AppColors.primary,
        surfaceTintColor: AppColors.primary,
        textStyle: TextStyle(
          fontSize: AppTypography.buttonSize.sp,
          fontWeight: AppTypography.semibold,
          color: AppColors.primary,
        ),
      ),
    ),

    // Progress Indicator
    progressIndicatorTheme: const ProgressIndicatorThemeData(
      color: AppColors.primary,
      circularTrackColor: AppColors.secondary,
      linearTrackColor: AppColors.secondary,
    ),

    inputDecorationTheme: InputDecorationTheme(
      contentPadding: EdgeInsets.symmetric(horizontal: 5.w, vertical: 3.w),
      labelStyle: TextStyle(
        fontSize: AppTypography.bodySize.sp,
        color: AppColors.primary,
        fontWeight: AppTypography.bold,
      ),
      floatingLabelStyle: TextStyle(
        fontSize: AppTypography.bodySize.sp,
        color: AppColors.primary,
        fontWeight: AppTypography.bold,
      ),
      floatingLabelBehavior: FloatingLabelBehavior.always,
      focusedBorder: OutlineInputBorder(
        borderSide: BorderSide(color: AppColors.primary, width: 2),
        borderRadius: BorderRadius.circular(10.r),
      ),
      fillColor: AppColors.white,
      filled: true,
      enabledBorder: OutlineInputBorder(
        borderSide: BorderSide(color: AppColors.white, width: 1),
        borderRadius: BorderRadius.circular(10.r),
      ),
      disabledBorder: OutlineInputBorder(
        borderSide: BorderSide(color: AppColors.greyColor, width: 1),
        borderRadius: BorderRadius.circular(10.r),
      ),
      errorBorder: OutlineInputBorder(
        borderSide: BorderSide(color: AppColors.redColor, width: 1),
        borderRadius: BorderRadius.circular(10.r),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderSide: BorderSide(color: AppColors.redColor, width: 2),
        borderRadius: BorderRadius.circular(10.r),
      ),
    ),
  );
}
