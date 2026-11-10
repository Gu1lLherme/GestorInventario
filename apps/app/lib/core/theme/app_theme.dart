import 'package:flutter/material.dart';

abstract final class AppColors {
  static const background = Color(0xFFF8FAFC);
  static const surface = Colors.white;
  static const surfaceLow = Color(0xFFEFF4FF);
  static const surfaceContainer = Color(0xFFE5EEFF);
  static const border = Color(0xFFE2E8F0);
  static const hover = Color(0xFFF1F5F9);
  static const primary = Color(0xFF0F172A);
  static const secondary = Color(0xFF059669);
  static const secondarySoft = Color(0xFFECFDF5);
  static const tertiary = Color(0xFFD97706);
  static const tertiarySoft = Color(0xFFFEF3C7);
  static const neutral = Color(0xFF0A2540);
  static const onSurface = Color(0xFF001C37);
  static const onSurfaceVariant = Color(0xFF45464D);
  static const danger = Color(0xFFBE123C);
  static const dangerSoft = Color(0xFFFFE4E6);
  static const muted = Color(0xFF64748B);
  static const pending = Color(0xFF475569);
}

abstract final class AppSpacing {
  static const xs = 8.0;
  static const sm = 12.0;
  static const md = 20.0;
  static const lg = 24.0;
  static const xl = 40.0;
  static const mobileMargin = 24.0;
  static const wideMargin = 32.0;
  static const maxContentWidth = 1280.0;
}

abstract final class AppBreakpoints {
  static const compact = 600.0;
  static const expanded = 1024.0;

  static bool isCompact(double width) => width < compact;
  static bool isMedium(double width) => width >= compact && width < expanded;
  static bool isExpanded(double width) => width >= expanded;
}

abstract final class AppMotion {
  static const fast = Duration(milliseconds: 160);
  static const standard = Duration(milliseconds: 240);
  static const slow = Duration(milliseconds: 300);
  static const curve = Curves.easeOutCubic;
}

abstract final class AppRadius {
  static const control = 12.0;
  static const card = 16.0;
  static const sheet = 24.0;
}

abstract final class AppShadows {
  static const card = <BoxShadow>[
    BoxShadow(color: Color(0x0D0A2540), offset: Offset(0, 4), blurRadius: 12),
  ];

  static const modal = <BoxShadow>[
    BoxShadow(color: Color(0x1F0A2540), offset: Offset(0, 20), blurRadius: 30),
  ];
}

abstract final class AppTheme {
  static final _tabularFeatures = <FontFeature>[
    FontFeature.tabularFigures(),
    FontFeature.stylisticSet(5),
  ];

  static ThemeData get light {
    final body = ThemeData.light().textTheme.apply(fontFamily: 'Inter');
    final textTheme = body.copyWith(
      displayLarge: TextStyle(
        fontFamily: 'Plus Jakarta Sans',
        fontSize: 36,
        height: 44 / 36,
        letterSpacing: -0.72,
        fontWeight: FontWeight.w700,
        color: AppColors.onSurface,
        fontFeatures: _tabularFeatures,
      ),
      displayMedium: TextStyle(
        fontFamily: 'Plus Jakarta Sans',
        fontSize: 28,
        height: 36 / 28,
        letterSpacing: -0.56,
        fontWeight: FontWeight.w700,
        color: AppColors.onSurface,
        fontFeatures: _tabularFeatures,
      ),
      headlineMedium: TextStyle(
        fontFamily: 'Plus Jakarta Sans',
        fontSize: 28,
        height: 36 / 28,
        letterSpacing: -0.56,
        fontWeight: FontWeight.w700,
        color: AppColors.onSurface,
        fontFeatures: _tabularFeatures,
      ),
      headlineSmall: TextStyle(
        fontFamily: 'Plus Jakarta Sans',
        fontSize: 22,
        height: 30 / 22,
        letterSpacing: -0.33,
        fontWeight: FontWeight.w700,
        color: AppColors.onSurface,
        fontFeatures: _tabularFeatures,
      ),
      titleLarge: TextStyle(
        fontFamily: 'Plus Jakarta Sans',
        fontSize: 20,
        height: 28 / 20,
        letterSpacing: -0.2,
        fontWeight: FontWeight.w600,
        color: AppColors.onSurface,
        fontFeatures: _tabularFeatures,
      ),
      titleMedium: TextStyle(
        fontFamily: 'Plus Jakarta Sans',
        fontSize: 16,
        height: 1.5,
        letterSpacing: -0.08,
        fontWeight: FontWeight.w600,
        color: AppColors.onSurface,
        fontFeatures: _tabularFeatures,
      ),
      bodyLarge: TextStyle(
        fontFamily: 'Inter',
        fontSize: 16,
        height: 26 / 16,
        letterSpacing: -0.08,
        color: AppColors.onSurfaceVariant,
      ),
      bodyMedium: TextStyle(
        fontFamily: 'Inter',
        fontSize: 14,
        height: 22 / 14,
        color: AppColors.onSurfaceVariant,
      ),
      bodySmall: TextStyle(
        fontFamily: 'Inter',
        fontSize: 13,
        height: 18 / 13,
        letterSpacing: 0.065,
        color: AppColors.muted,
      ),
      labelLarge: TextStyle(
        fontFamily: 'Inter',
        fontSize: 15,
        height: 20 / 15,
        fontWeight: FontWeight.w500,
      ),
      labelMedium: TextStyle(
        fontFamily: 'Inter',
        fontSize: 14,
        height: 20 / 14,
        fontWeight: FontWeight.w500,
      ),
      labelSmall: TextStyle(
        fontFamily: 'Inter',
        fontSize: 11,
        height: 14 / 11,
        letterSpacing: 0.44,
        fontWeight: FontWeight.w600,
      ),
    );
    const scheme = ColorScheme.light(
      primary: AppColors.primary,
      onPrimary: Colors.white,
      secondary: AppColors.secondary,
      onSecondary: Colors.white,
      tertiary: AppColors.tertiary,
      surface: AppColors.surface,
      onSurface: AppColors.onSurface,
      error: AppColors.danger,
      onError: Colors.white,
      outline: AppColors.muted,
      outlineVariant: AppColors.border,
    );
    final border = OutlineInputBorder(
      borderRadius: BorderRadius.circular(AppRadius.control),
      borderSide: const BorderSide(color: AppColors.border),
    );
    final controlShape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(AppRadius.control),
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: AppColors.background,
      textTheme: textTheme,
      splashFactory: InkSparkle.splashFactory,
      focusColor: AppColors.primary.withValues(alpha: 0.08),
      hoverColor: AppColors.hover,
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.surface,
        constraints: const BoxConstraints(minHeight: 52),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 15,
        ),
        labelStyle: textTheme.labelMedium?.copyWith(color: AppColors.muted),
        floatingLabelStyle: textTheme.labelMedium?.copyWith(
          color: AppColors.primary,
          fontWeight: FontWeight.w600,
        ),
        prefixStyle: textTheme.bodyLarge?.copyWith(
          color: AppColors.neutral.withValues(alpha: 0.5),
          fontFeatures: _tabularFeatures,
        ),
        enabledBorder: border,
        border: border,
        focusedBorder: border.copyWith(
          borderSide: const BorderSide(color: AppColors.primary, width: 2),
        ),
        errorBorder: border.copyWith(
          borderSide: const BorderSide(color: AppColors.danger),
        ),
        focusedErrorBorder: border.copyWith(
          borderSide: const BorderSide(color: AppColors.danger, width: 2),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ButtonStyle(
          minimumSize: const WidgetStatePropertyAll(Size(0, 52)),
          padding: const WidgetStatePropertyAll(
            EdgeInsets.symmetric(horizontal: 20),
          ),
          backgroundColor: const WidgetStatePropertyAll(AppColors.primary),
          foregroundColor: const WidgetStatePropertyAll(Colors.white),
          overlayColor: WidgetStateProperty.resolveWith(
            (states) => states.contains(WidgetState.hovered)
                ? Colors.white.withValues(alpha: 0.08)
                : null,
          ),
          shape: WidgetStatePropertyAll(controlShape),
          textStyle: WidgetStatePropertyAll(textTheme.labelLarge),
          elevation: const WidgetStatePropertyAll(0),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: ButtonStyle(
          minimumSize: const WidgetStatePropertyAll(Size(0, 52)),
          padding: const WidgetStatePropertyAll(
            EdgeInsets.symmetric(horizontal: 20),
          ),
          foregroundColor: const WidgetStatePropertyAll(AppColors.neutral),
          backgroundColor: WidgetStateProperty.resolveWith(
            (states) => states.contains(WidgetState.hovered)
                ? AppColors.hover
                : Colors.transparent,
          ),
          side: const WidgetStatePropertyAll(
            BorderSide(color: AppColors.border),
          ),
          shape: WidgetStatePropertyAll(controlShape),
          textStyle: WidgetStatePropertyAll(textTheme.labelLarge),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: AppColors.neutral,
          minimumSize: const Size(44, 44),
          textStyle: textTheme.labelMedium,
        ),
      ),
      segmentedButtonTheme: SegmentedButtonThemeData(
        style: ButtonStyle(
          minimumSize: const WidgetStatePropertyAll(Size(0, 52)),
          shape: WidgetStatePropertyAll(controlShape),
          side: const WidgetStatePropertyAll(
            BorderSide(color: AppColors.border),
          ),
          textStyle: WidgetStatePropertyAll(textTheme.labelMedium),
        ),
      ),
      cardTheme: CardThemeData(
        color: AppColors.surface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        margin: EdgeInsets.zero,
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.card),
          side: const BorderSide(color: AppColors.border),
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: AppColors.hover,
        selectedColor: AppColors.secondarySoft,
        side: BorderSide.none,
        shape: const StadiumBorder(),
        padding: const EdgeInsets.symmetric(horizontal: 10),
        labelStyle: textTheme.labelSmall,
      ),
      navigationBarTheme: NavigationBarThemeData(
        height: 72,
        elevation: 0,
        backgroundColor: AppColors.surface,
        indicatorColor: AppColors.surfaceLow,
        iconTheme: const WidgetStatePropertyAll(IconThemeData(size: 24)),
        labelTextStyle: WidgetStatePropertyAll(textTheme.labelSmall),
      ),
      appBarTheme: AppBarTheme(
        centerTitle: false,
        elevation: 0,
        scrolledUnderElevation: 0,
        backgroundColor: AppColors.background,
        surfaceTintColor: Colors.transparent,
        iconTheme: const IconThemeData(color: AppColors.neutral, size: 24),
        titleTextStyle: textTheme.titleLarge,
      ),
      bottomSheetTheme: const BottomSheetThemeData(
        backgroundColor: AppColors.surface,
        surfaceTintColor: Colors.transparent,
        modalBarrierColor: Color(0x4D0F172A),
        elevation: 20,
        shadowColor: Color(0x1F0A2540),
        showDragHandle: true,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(AppRadius.sheet),
          ),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: AppColors.surface,
        surfaceTintColor: Colors.transparent,
        elevation: 20,
        shadowColor: const Color(0x1F0A2540),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.card),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: AppColors.neutral,
        contentTextStyle: textTheme.bodyMedium?.copyWith(color: Colors.white),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.control),
        ),
      ),
      dividerTheme: const DividerThemeData(
        color: AppColors.hover,
        thickness: 1,
        space: 1,
      ),
      iconTheme: const IconThemeData(color: AppColors.neutral, size: 20),
    );
  }
}

TextStyle moneyStyle(BuildContext context, {double size = 24, Color? color}) =>
    TextStyle(
      fontFamily: 'Plus Jakarta Sans',
      fontSize: size,
      height: 1.25,
      letterSpacing: -0.02 * size,
      fontWeight: FontWeight.w700,
      color: color ?? AppColors.primary,
      fontFeatures: [FontFeature.tabularFigures(), FontFeature.stylisticSet(5)],
    );
