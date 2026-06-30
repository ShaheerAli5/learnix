import 'package:flutter/material.dart';

import '../constants/app_dimensions.dart';

/// Responsive layout utilities.
abstract final class ResponsiveUtils {
  static bool isTablet(BuildContext context) =>
      MediaQuery.sizeOf(context).width >= AppDimensions.tabletBreakpoint;

  static bool isDesktop(BuildContext context) =>
      MediaQuery.sizeOf(context).width >= AppDimensions.desktopBreakpoint;

  static bool isLandscape(BuildContext context) =>
      MediaQuery.orientationOf(context) == Orientation.landscape;

  static double contentWidth(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    return width > AppDimensions.maxContentWidth
        ? AppDimensions.maxContentWidth
        : width;
  }

  static int gridCrossAxisCount(BuildContext context, {int phone = 2}) {
    if (isDesktop(context)) return 4;
    if (isTablet(context)) return 3;
    return phone;
  }

  static EdgeInsets pagePadding(BuildContext context) {
    final horizontal = isTablet(context)
        ? AppDimensions.spacingXxl
        : AppDimensions.spacingLg;
    return EdgeInsets.symmetric(horizontal: horizontal);
  }
}
