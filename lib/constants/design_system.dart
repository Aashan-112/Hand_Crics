import 'package:flutter/material.dart';

/// Modern Design System for WicketWhiz Flutter App
/// Provides consistent spacing, typography, colors, and component styles
class DesignSystem {
  // =============================================================================
  // SPACING SYSTEM - Mobile-First Approach
  // =============================================================================
  
  /// Base spacing unit - all spacing should be multiples of this
  static const double _baseUnit = 4.0;
  
  /// Extra small spacing (4px)
  static const double spaceXS = _baseUnit * 1;
  
  /// Small spacing (8px)
  static const double spaceSM = _baseUnit * 2;
  
  /// Medium spacing (12px)
  static const double spaceMD = _baseUnit * 3;
  
  /// Large spacing (16px)
  static const double spaceLG = _baseUnit * 4;
  
  /// Extra large spacing (20px)
  static const double spaceXL = _baseUnit * 5;
  
  /// 2X large spacing (24px)
  static const double space2XL = _baseUnit * 6;
  
  /// 3X large spacing (32px)
  static const double space3XL = _baseUnit * 8;
  
  /// 4X large spacing (40px)
  static const double space4XL = _baseUnit * 10;
  
  /// 5X large spacing (48px)
  static const double space5XL = _baseUnit * 12;

  // =============================================================================
  // RESPONSIVE BREAKPOINTS
  // =============================================================================
  
  static const double breakpointSmall = 360.0;
  static const double breakpointMedium = 768.0;
  static const double breakpointLarge = 1024.0;
  static const double mobileBreakpoint = 768.0;
  
  // =============================================================================
  // LEGACY SPACING CONSTANTS (for compatibility)
  // =============================================================================
  
  static const double spacingXS = spaceXS;
  static const double spacingSM = spaceSM;
  static const double spacingMD = spaceMD;
  static const double spacingLG = spaceLG;
  static const double spacingXL = spaceXL;
  
  // =============================================================================
  // TYPOGRAPHY SYSTEM
  // =============================================================================
  
  /// Get responsive font size based on screen width
  static double getResponsiveFontSize(double baseSize, BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    if (screenWidth < breakpointSmall) {
      return baseSize * 0.85; // 15% smaller on very small screens
    } else if (screenWidth < breakpointMedium) {
      return baseSize * 0.9; // 10% smaller on small screens
    }
    return baseSize;
  }
  
  /// Display text styles
  static TextStyle displayLarge(BuildContext context) => TextStyle(
    fontSize: getResponsiveFontSize(32, context),
    fontWeight: FontWeight.w900,
    letterSpacing: -0.5,
    height: 1.1,
  );
  
  static TextStyle displayMedium(BuildContext context) => TextStyle(
    fontSize: getResponsiveFontSize(28, context),
    fontWeight: FontWeight.w800,
    letterSpacing: -0.3,
    height: 1.2,
  );
  
  static TextStyle displaySmall(BuildContext context) => TextStyle(
    fontSize: getResponsiveFontSize(24, context),
    fontWeight: FontWeight.w700,
    letterSpacing: -0.2,
    height: 1.2,
  );
  
  /// Headline text styles
  static TextStyle headlineLarge(BuildContext context) => TextStyle(
    fontSize: getResponsiveFontSize(22, context),
    fontWeight: FontWeight.w700,
    height: 1.3,
  );
  
  static TextStyle headlineMedium(BuildContext context) => TextStyle(
    fontSize: getResponsiveFontSize(20, context),
    fontWeight: FontWeight.w600,
    height: 1.3,
  );
  
  static TextStyle headlineSmall(BuildContext context) => TextStyle(
    fontSize: getResponsiveFontSize(18, context),
    fontWeight: FontWeight.w600,
    height: 1.3,
  );
  
  /// Body text styles
  static TextStyle bodyLarge(BuildContext context) => TextStyle(
    fontSize: getResponsiveFontSize(16, context),
    fontWeight: FontWeight.w500,
    height: 1.4,
  );
  
  static TextStyle bodyMedium(BuildContext context) => TextStyle(
    fontSize: getResponsiveFontSize(14, context),
    fontWeight: FontWeight.w500,
    height: 1.4,
  );
  
  static TextStyle bodySmall(BuildContext context) => TextStyle(
    fontSize: getResponsiveFontSize(12, context),
    fontWeight: FontWeight.w500,
    height: 1.4,
  );
  
  /// Label text styles
  static TextStyle labelLarge(BuildContext context) => TextStyle(
    fontSize: getResponsiveFontSize(14, context),
    fontWeight: FontWeight.w600,
    letterSpacing: 0.1,
  );
  
  static TextStyle labelMedium(BuildContext context) => TextStyle(
    fontSize: getResponsiveFontSize(12, context),
    fontWeight: FontWeight.w600,
    letterSpacing: 0.2,
  );
  
  static TextStyle labelSmall(BuildContext context) => TextStyle(
    fontSize: getResponsiveFontSize(10, context),
    fontWeight: FontWeight.w600,
    letterSpacing: 0.3,
  );
  
  /// Caption text styles
  static TextStyle captionLarge(BuildContext context) => TextStyle(
    fontSize: getResponsiveFontSize(14, context),
    fontWeight: FontWeight.w500,
    letterSpacing: 0.1,
    height: 1.3,
  );
  
  static TextStyle captionMedium(BuildContext context) => TextStyle(
    fontSize: getResponsiveFontSize(12, context),
    fontWeight: FontWeight.w500,
    letterSpacing: 0.2,
    height: 1.3,
  );
  
  static TextStyle captionSmall(BuildContext context) => TextStyle(
    fontSize: getResponsiveFontSize(10, context),
    fontWeight: FontWeight.w500,
    letterSpacing: 0.3,
    height: 1.3,
  );
  
  // =============================================================================
  // LEGACY TEXT STYLE CONSTANTS (for compatibility)
  // =============================================================================
  
  // Display styles
  static TextStyle get displayLG => TextStyle(
    fontSize: 32,
    fontWeight: FontWeight.w900,
    letterSpacing: -0.5,
    height: 1.1,
  );
  
  static TextStyle get displaySM => TextStyle(
    fontSize: 24,
    fontWeight: FontWeight.w700,
    letterSpacing: -0.2,
    height: 1.2,
  );
  
  // Heading styles
  static TextStyle get headingLG => TextStyle(
    fontSize: 22,
    fontWeight: FontWeight.w700,
    height: 1.3,
  );
  
  static TextStyle get headingMD => TextStyle(
    fontSize: 20,
    fontWeight: FontWeight.w600,
    height: 1.3,
  );
  
  // Body styles
  static TextStyle get bodyLG => TextStyle(
    fontSize: 16,
    fontWeight: FontWeight.w500,
    height: 1.4,
  );
  
  static TextStyle get bodyMD => TextStyle(
    fontSize: 14,
    fontWeight: FontWeight.w500,
    height: 1.4,
  );
  
  // Caption styles
  static TextStyle get captionMD => TextStyle(
    fontSize: 12,
    fontWeight: FontWeight.w500,
    letterSpacing: 0.2,
    height: 1.3,
  );
  
  static TextStyle get captionSM => TextStyle(
    fontSize: 10,
    fontWeight: FontWeight.w500,
    letterSpacing: 0.3,
    height: 1.3,
  );

  // =============================================================================
  // BORDER RADIUS SYSTEM
  // =============================================================================
  
  static const double radiusXS = 4.0;
  static const double radiusSM = 8.0;
  static const double radiusMD = 12.0;
  static const double radiusLG = 16.0;
  static const double radiusXL = 20.0;
  static const double radius2XL = 24.0;
  static const double radiusFull = 999.0;

  // =============================================================================
  // SHADOW SYSTEM
  // =============================================================================
  
  static List<BoxShadow> shadowSM = [
    BoxShadow(
      color: Colors.black.withOpacity(0.05),
      blurRadius: 2,
      offset: const Offset(0, 1),
    ),
  ];
  
  static List<BoxShadow> shadowMD = [
    BoxShadow(
      color: Colors.black.withOpacity(0.08),
      blurRadius: 6,
      offset: const Offset(0, 2),
    ),
    BoxShadow(
      color: Colors.black.withOpacity(0.04),
      blurRadius: 12,
      offset: const Offset(0, 4),
    ),
  ];
  
  static List<BoxShadow> shadowLG = [
    BoxShadow(
      color: Colors.black.withOpacity(0.1),
      blurRadius: 15,
      offset: const Offset(0, 4),
    ),
    BoxShadow(
      color: Colors.black.withOpacity(0.06),
      blurRadius: 25,
      offset: const Offset(0, 8),
    ),
  ];
  
  static List<BoxShadow> shadowXL = [
    BoxShadow(
      color: Colors.black.withOpacity(0.12),
      blurRadius: 20,
      offset: const Offset(0, 6),
    ),
    BoxShadow(
      color: Colors.black.withOpacity(0.08),
      blurRadius: 35,
      offset: const Offset(0, 12),
    ),
  ];

  // =============================================================================
  // RESPONSIVE HELPER METHODS
  // =============================================================================
  
  /// Get responsive padding for different screen sizes
  static EdgeInsets getResponsivePadding(BuildContext context, {
    double? horizontal,
    double? vertical,
    double? all,
  }) {
    final screenWidth = MediaQuery.of(context).size.width;
    final multiplier = screenWidth < breakpointSmall ? 0.8 : 1.0;
    
    if (all != null) {
      return EdgeInsets.all(all * multiplier);
    }
    
    return EdgeInsets.symmetric(
      horizontal: (horizontal ?? spaceLG) * multiplier,
      vertical: (vertical ?? spaceLG) * multiplier,
    );
  }
  
  /// Get responsive margin
  static EdgeInsets getResponsiveMargin(BuildContext context, {
    double? horizontal,
    double? vertical,
    double? all,
  }) {
    return getResponsivePadding(context, 
        horizontal: horizontal, vertical: vertical, all: all);
  }
  
  /// Check if screen is small
  static bool isSmallScreen(BuildContext context) {
    return MediaQuery.of(context).size.width < breakpointSmall;
  }
  
  /// Check if screen is medium
  static bool isMediumScreen(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    return width >= breakpointSmall && width < breakpointMedium;
  }
  
  /// Check if screen is large
  static bool isLargeScreen(BuildContext context) {
    return MediaQuery.of(context).size.width >= breakpointMedium;
  }

  // =============================================================================
  // MODERN COMPONENT STYLES
  // =============================================================================
  
  /// Modern card decoration
  static BoxDecoration modernCard({
    Color? color,
    double? radius,
    List<BoxShadow>? shadows,
    Border? border,
  }) => BoxDecoration(
    color: color ?? Colors.white,
    borderRadius: BorderRadius.circular(radius ?? radiusLG),
    boxShadow: shadows ?? shadowMD,
    border: border,
  );
  
  /// Modern button style
  static ButtonStyle modernButtonStyle({
    Color? backgroundColor,
    Color? foregroundColor,
    EdgeInsets? padding,
    double? radius,
    Size? minimumSize,
  }) => ElevatedButton.styleFrom(
    backgroundColor: backgroundColor,
    foregroundColor: foregroundColor,
    padding: padding ?? const EdgeInsets.symmetric(
      horizontal: space3XL, 
      vertical: spaceLG,
    ),
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(radius ?? radiusMD),
    ),
    minimumSize: minimumSize,
    elevation: 0,
    shadowColor: Colors.transparent,
  );
  
  /// Modern input decoration
  static InputDecoration modernInputDecoration({
    String? hintText,
    String? labelText,
    Widget? prefixIcon,
    Widget? suffixIcon,
    double? radius,
  }) => InputDecoration(
    hintText: hintText,
    labelText: labelText,
    prefixIcon: prefixIcon,
    suffixIcon: suffixIcon,
    filled: true,
    fillColor: Colors.grey[50],
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(radius ?? radiusMD),
      borderSide: BorderSide(color: Colors.grey[300]!),
    ),
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(radius ?? radiusMD),
      borderSide: BorderSide(color: Colors.grey[300]!),
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(radius ?? radiusMD),
      borderSide: const BorderSide(color: Color(0xFF0EA5E9), width: 2),
    ),
    contentPadding: const EdgeInsets.symmetric(
      horizontal: spaceLG,
      vertical: spaceLG,
    ),
  );
  
  // =============================================================================
  // BUTTON STYLES
  // =============================================================================
  
  static ButtonStyle get primaryButtonStyle => ElevatedButton.styleFrom(
    backgroundColor: const Color(0xFF0EA5E9),
    foregroundColor: Colors.white,
    padding: const EdgeInsets.symmetric(
      horizontal: space3XL, 
      vertical: spaceLG,
    ),
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(radiusMD),
    ),
    elevation: 0,
    shadowColor: Colors.transparent,
  );
  
  static ButtonStyle get secondaryButtonStyle => ElevatedButton.styleFrom(
    backgroundColor: Colors.grey[100],
    foregroundColor: Colors.grey[800],
    padding: const EdgeInsets.symmetric(
      horizontal: space3XL, 
      vertical: spaceLG,
    ),
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(radiusMD),
      side: BorderSide(color: Colors.grey[300]!),
    ),
    elevation: 0,
    shadowColor: Colors.transparent,
  );
}
