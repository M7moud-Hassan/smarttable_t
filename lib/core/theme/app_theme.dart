import 'package:flutter/material.dart';
import 'package:smart_table_app/core/constants/constants.dart';

class AppThemes {
  ThemeData appTheme() {
    final baseTheme = ThemeData.light(useMaterial3: true);
    final colorScheme = ColorScheme.fromSeed(
      seedColor: AppColors.primaryColor,
      primary: AppColors.primaryColor,
      onPrimary: AppColors.surface,
      secondary: AppColors.secondryColor,
      onSecondary: AppColors.surface,
      surface: AppColors.surface,
      onSurface: AppColors.textPrimary,
      onSurfaceVariant: AppColors.textSecondary,
      outline: AppColors.textMuted,
      outlineVariant: AppColors.border,
      error: AppColors.error,
      onError: AppColors.surface,
      errorContainer: AppColors.errorSurface,
      primaryContainer: AppColors.primarySurface,
      onPrimaryContainer: AppColors.secondryColor,
    );
    final textTheme = baseTheme.textTheme
        .copyWith(
          headlineLarge:
              baseTheme.textTheme.headlineLarge?.copyWith(fontSize: 32),
          titleLarge: baseTheme.textTheme.titleLarge?.copyWith(fontSize: 24),
          bodyLarge: baseTheme.textTheme.bodyLarge?.copyWith(fontSize: 17),
        )
        .apply(
          fontFamily: AppAssets.arFont,
          bodyColor: AppColors.textPrimary,
          displayColor: AppColors.textPrimary,
        );
    final controlShape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(AppDimensions.controlRadius),
    );
    OutlineInputBorder inputBorder(Color color, {double width = 1}) =>
        OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppDimensions.controlRadius),
          borderSide: BorderSide(color: color, width: width),
        );
    final buttonTextStyle = textTheme.titleMedium?.copyWith(
      fontSize: 16,
      fontWeight: FontWeight.w600,
    );

    return baseTheme.copyWith(
      colorScheme: colorScheme,
      textTheme: textTheme,
      primaryTextTheme:
          baseTheme.primaryTextTheme.apply(fontFamily: AppAssets.arFont),
      scaffoldBackgroundColor: AppColors.surface,
      canvasColor: AppColors.surface,
      disabledColor: AppColors.textDisabled,
      dividerColor: AppColors.divider,
      hintColor: AppColors.textMuted,
      iconTheme: const IconThemeData(color: AppColors.secondryColor),
      appBarTheme: AppBarTheme(
        iconTheme: const IconThemeData(color: AppColors.secondryColor),
        backgroundColor: AppColors.surface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: true,
        titleTextStyle: textTheme.titleLarge?.copyWith(
          color: AppColors.secondryColor,
          fontSize: 20,
          fontWeight: FontWeight.bold,
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.surface,
        contentPadding: const EdgeInsetsDirectional.fromSTEB(14, 16, 14, 16),
        hintStyle: textTheme.bodyMedium?.copyWith(color: AppColors.textMuted),
        labelStyle:
            textTheme.bodyMedium?.copyWith(color: AppColors.textSecondary),
        errorStyle: textTheme.bodySmall?.copyWith(color: AppColors.error),
        errorMaxLines: 3,
        prefixIconColor: AppColors.textMuted,
        suffixIconColor: AppColors.secondryColor,
        border: inputBorder(AppColors.border),
        enabledBorder: inputBorder(AppColors.border),
        disabledBorder: inputBorder(AppColors.border),
        focusedBorder: inputBorder(AppColors.primaryColor, width: 2),
        errorBorder: inputBorder(AppColors.error),
        focusedErrorBorder: inputBorder(AppColors.error, width: 2),
      ),
      cardTheme: CardThemeData(
        color: AppColors.surface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppDimensions.cardRadius),
          side: const BorderSide(color: AppColors.border),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: AppColors.surface,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppDimensions.dialogRadius),
        ),
      ),
      bottomSheetTheme: const BottomSheetThemeData(
        backgroundColor: AppColors.surface,
        modalBackgroundColor: AppColors.surface,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(AppDimensions.dialogRadius),
          ),
        ),
      ),
      popupMenuTheme: PopupMenuThemeData(
        color: AppColors.surface,
        surfaceTintColor: Colors.transparent,
        shape: controlShape,
        textStyle: textTheme.bodyMedium,
      ),
      dropdownMenuTheme: const DropdownMenuThemeData(
        menuStyle: MenuStyle(
          backgroundColor: WidgetStatePropertyAll<Color>(AppColors.surface),
          surfaceTintColor: WidgetStatePropertyAll<Color>(Colors.transparent),
        ),
      ),
      dividerTheme:
          const DividerThemeData(color: AppColors.divider, thickness: 1),
      progressIndicatorTheme:
          const ProgressIndicatorThemeData(color: AppColors.primaryColor),
      radioTheme: RadioThemeData(
        fillColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.disabled)) {
            return AppColors.textDisabled;
          }
          return states.contains(WidgetState.selected)
              ? AppColors.primaryColor
              : AppColors.textMuted;
        }),
      ),
      checkboxTheme: CheckboxThemeData(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
        fillColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.disabled)) return AppColors.border;
          return states.contains(WidgetState.selected)
              ? AppColors.primaryColor
              : null;
        }),
        checkColor: const WidgetStatePropertyAll(AppColors.surface),
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.disabled)) {
            return AppColors.textDisabled;
          }
          return states.contains(WidgetState.selected)
              ? AppColors.surface
              : AppColors.textMuted;
        }),
        trackColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.disabled)) return AppColors.border;
          return states.contains(WidgetState.selected)
              ? AppColors.primaryColor
              : AppColors.surfaceMuted;
        }),
        trackOutlineColor: WidgetStateProperty.resolveWith((states) =>
            states.contains(WidgetState.selected)
                ? Colors.transparent
                : AppColors.border),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: AppColors.surfaceMuted,
        selectedColor: AppColors.primarySurfaceStrong,
        disabledColor: AppColors.border,
        checkmarkColor: AppColors.secondryColor,
        side: const BorderSide(color: AppColors.border),
        shape: controlShape,
        labelStyle:
            textTheme.labelLarge?.copyWith(color: AppColors.textSecondary),
        secondaryLabelStyle:
            textTheme.labelLarge?.copyWith(color: AppColors.secondryColor),
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
      ),
      datePickerTheme: DatePickerThemeData(
        backgroundColor: AppColors.surface,
        surfaceTintColor: Colors.transparent,
        headerForegroundColor: AppColors.secondryColor,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppDimensions.dialogRadius),
        ),
      ),
      timePickerTheme: TimePickerThemeData(
        backgroundColor: AppColors.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppDimensions.dialogRadius),
        ),
      ),
      floatingActionButtonTheme: const FloatingActionButtonThemeData(
        backgroundColor: AppColors.primaryColor,
        foregroundColor: AppColors.surface,
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          // Retain full-width form actions, but allow height to grow for text scaling.
          minimumSize: const Size(500, AppDimensions.controlHeight),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          shape: controlShape,
          backgroundColor: AppColors.primaryColor,
          foregroundColor: AppColors.surface,
          disabledBackgroundColor: AppColors.border,
          disabledForegroundColor: AppColors.textMuted,
          elevation: 0,
          textStyle: buttonTextStyle,
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size(0, AppDimensions.controlHeight),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          shape: controlShape,
          backgroundColor: AppColors.primaryColor,
          foregroundColor: AppColors.surface,
          disabledBackgroundColor: AppColors.border,
          disabledForegroundColor: AppColors.textMuted,
          textStyle: buttonTextStyle,
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: AppColors.secondryColor,
          minimumSize: const Size(48, 48),
          shape: controlShape,
          textStyle: buttonTextStyle,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(500, AppDimensions.controlHeight),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          shape: controlShape,
          foregroundColor: AppColors.secondryColor,
          disabledForegroundColor: AppColors.textDisabled,
          side: const BorderSide(color: AppColors.border),
          textStyle: buttonTextStyle,
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        shape: controlShape,
        contentTextStyle:
            textTheme.bodyMedium?.copyWith(color: AppColors.surface),
      ),
      bottomNavigationBarTheme: const BottomNavigationBarThemeData(
        backgroundColor: AppColors.surface,
        selectedItemColor: AppColors.secondryColor,
        unselectedItemColor: AppColors.textMuted,
        elevation: 8,
        selectedLabelStyle: TextStyle(fontSize: 15),
        unselectedLabelStyle: TextStyle(fontSize: 15),
      ),
    );
  }
}
