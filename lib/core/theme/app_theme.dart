import 'package:flutter/material.dart';

import '../constants/app_colors.dart';
import '../constants/app_layout.dart';

class AppTheme {
  const AppTheme._();

  static const _fontFamily = 'Inter';
  static const _controlSize = Size(48, AppLayout.controlHeight);
  static const _buttonText = TextStyle(
    fontFamily: _fontFamily,
    fontSize: 15,
    fontWeight: FontWeight.w700,
  );
  static final _controlShape = RoundedRectangleBorder(
    borderRadius: BorderRadius.circular(AppLayout.controlRadius),
  );
  static final _cardShape = RoundedRectangleBorder(
    borderRadius: BorderRadius.circular(AppLayout.cardRadius),
    side: const BorderSide(color: AppColors.border),
  );

  static ThemeData get light {
    return ThemeData(
      colorScheme: _colorScheme,
      scaffoldBackgroundColor: AppColors.background,
      useMaterial3: true,
      fontFamily: _fontFamily,
      textTheme: _textTheme,
      appBarTheme: const AppBarTheme(
        backgroundColor: AppColors.background,
        foregroundColor: AppColors.textPrimary,
        surfaceTintColor: Colors.transparent,
        centerTitle: false,
        elevation: 0,
        scrolledUnderElevation: 0,
        titleTextStyle: TextStyle(
          fontFamily: _fontFamily,
          color: AppColors.textPrimary,
          fontSize: 19,
          fontWeight: FontWeight.w700,
        ),
      ),
      cardTheme: CardThemeData(
        color: AppColors.surface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        margin: EdgeInsets.zero,
        clipBehavior: Clip.antiAlias,
        shape: _cardShape,
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: _controlSize,
          shape: _controlShape,
          textStyle: _buttonText,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: _controlSize,
          shape: _controlShape,
          side: const BorderSide(color: AppColors.inputBorder),
          backgroundColor: AppColors.surface,
          textStyle: _buttonText,
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          textStyle: _buttonText.copyWith(fontSize: 14),
        ),
      ),
      tabBarTheme: const TabBarThemeData(
        labelColor: AppColors.primary,
        unselectedLabelColor: AppColors.textSecondary,
        indicatorColor: AppColors.primary,
        indicatorSize: TabBarIndicatorSize.tab,
        dividerColor: AppColors.border,
        labelStyle: _buttonText,
        unselectedLabelStyle: _buttonText,
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: AppColors.surface,
        surfaceTintColor: Colors.transparent,
        indicatorColor: AppColors.primarySoft,
        iconTheme: WidgetStateProperty.resolveWith(
          (states) => IconThemeData(color: _navigationColor(states)),
        ),
        labelTextStyle: WidgetStateProperty.resolveWith(
          (states) =>
              _textTheme.labelMedium?.copyWith(color: _navigationColor(states)),
        ),
      ),
      dividerTheme: const DividerThemeData(
        color: AppColors.border,
        space: 1,
        thickness: 1,
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: AppColors.surface,
        surfaceTintColor: Colors.transparent,
        shape: _cardShape,
        titleTextStyle: _textTheme.titleLarge?.copyWith(
          fontFamily: _fontFamily,
        ),
        contentTextStyle: _textTheme.bodyMedium?.copyWith(
          fontFamily: _fontFamily,
        ),
      ),
      popupMenuTheme: PopupMenuThemeData(
        color: AppColors.surface,
        surfaceTintColor: Colors.transparent,
        shape: _cardShape,
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: AppColors.textPrimary,
        shape: _controlShape,
      ),
      inputDecorationTheme: _inputTheme,
    );
  }

  static Color _navigationColor(Set<WidgetState> states) {
    return states.contains(WidgetState.selected)
        ? AppColors.primary
        : AppColors.textSecondary;
  }

  static final _colorScheme = ColorScheme.fromSeed(
    seedColor: AppColors.primary,
    primary: AppColors.primary,
    onPrimary: Colors.white,
    secondary: AppColors.primaryLight,
    surface: AppColors.surface,
    onSurface: AppColors.textPrimary,
    onSurfaceVariant: AppColors.textSecondary,
    error: AppColors.error,
  );

  static const _textTheme = TextTheme(
    headlineMedium: TextStyle(
      fontSize: 28,
      height: 1.2,
      letterSpacing: -0.4,
      fontWeight: FontWeight.w800,
      color: AppColors.textPrimary,
    ),
    titleLarge: TextStyle(
      fontSize: 19,
      height: 1.3,
      letterSpacing: -0.1,
      fontWeight: FontWeight.w700,
      color: AppColors.textPrimary,
    ),
    titleMedium: TextStyle(
      fontSize: 16,
      height: 1.35,
      letterSpacing: 0,
      fontWeight: FontWeight.w700,
      color: AppColors.textPrimary,
    ),
    bodyLarge: TextStyle(
      fontSize: 16,
      height: 1.4,
      letterSpacing: 0,
      color: AppColors.textPrimary,
    ),
    bodyMedium: TextStyle(
      fontSize: 14,
      height: 1.45,
      letterSpacing: 0,
      color: AppColors.textPrimary,
    ),
    bodySmall: TextStyle(
      fontSize: 13,
      height: 1.4,
      letterSpacing: 0,
      color: AppColors.textSecondary,
    ),
    labelMedium: TextStyle(
      fontSize: 12,
      height: 1.3,
      letterSpacing: 0,
      fontWeight: FontWeight.w600,
      color: AppColors.textSecondary,
    ),
  );

  static final _inputTheme = InputDecorationTheme(
    filled: true,
    fillColor: AppColors.surface,
    prefixIconColor: AppColors.textSecondary,
    suffixIconColor: AppColors.textSecondary,
    helperMaxLines: 3,
    errorMaxLines: 3,
    border: _inputBorder(AppColors.inputBorder),
    enabledBorder: _inputBorder(AppColors.inputBorder),
    disabledBorder: _inputBorder(AppColors.border),
    focusedBorder: _inputBorder(AppColors.primary, width: 1.6),
    errorBorder: _inputBorder(AppColors.error),
    focusedErrorBorder: _inputBorder(AppColors.error, width: 1.6),
  );

  static OutlineInputBorder _inputBorder(Color color, {double width = 1}) {
    return OutlineInputBorder(
      borderRadius: BorderRadius.circular(AppLayout.controlRadius),
      borderSide: BorderSide(color: color, width: width),
    );
  }
}
