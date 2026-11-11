import 'package:flutter/widgets.dart';

/// Centralized responsive layout tokens and viewport breakpoints.
abstract final class AppLayoutTokens {
  /// The minimum shortest side dimension (in logical pixels) to consider a device a tablet.
  static const double tabletBreakpoint = 600.0;

  /// The minimum viewport width required to split content into multiple side-by-side columns.
  static const double multiColumnBreakpoint = 720.0;

  /// The standard content width constraint for compact phone viewports.
  static const double compactContentMaxWidth = 480.0;

  /// Slightly wider single-column content width for forms/detail views on tablets.
  static const double wideSingleColumnContentMaxWidth = 640.0;

  /// The standard content width constraint for single-column tablet viewports.
  static const double maxSingleColumnContentWidth = 520.0;

  /// The standard content width constraint for expanded multi-column tablet viewports.
  static const double expandedContentMaxWidth = 1200.0;

  /// Standard width for a side filter or navigation rail on wide screens.
  static const double filterRailWidth = 280.0;

  /// Bottom clearance reserved for floating action buttons in scrollable lists.
  static const double fabClearance = 88.0;

  /// 4dp base spacing token.
  static const double space4 = 4.0;

  /// 8dp base spacing token.
  static const double space8 = 8.0;

  /// 12dp base spacing token.
  static const double space12 = 12.0;

  /// 16dp base spacing token.
  static const double space16 = 16.0;

  /// 20dp base spacing token.
  static const double space20 = 20.0;

  /// 24dp base spacing token.
  static const double space24 = 24.0;

  /// 32dp base spacing token.
  static const double space32 = 32.0;
}

/// Convenience extensions on [BuildContext] for responsive layout queries.
extension ContextLayout on BuildContext {
  /// Returns `true` when the current viewport shortest side is >= [AppLayoutTokens.tabletBreakpoint].
  bool get isTablet =>
      MediaQuery.sizeOf(this).shortestSide >= AppLayoutTokens.tabletBreakpoint;

  /// Returns `true` when the current viewport supports multi-column tablet layouts.
  bool get isMultiColumn =>
      isTablet &&
      MediaQuery.sizeOf(this).width >= AppLayoutTokens.multiColumnBreakpoint;

  /// Returns standard horizontal padding for content areas:
  /// - 16dp on phones
  /// - 24dp on tablets in multi-column layout (landscape >= 720dp)
  /// - 40dp on tablets in single-column layout (portrait < 720dp)
  double get contentHorizontalPadding {
    if (!isTablet) {
      return 16.0;
    }
    if (isMultiColumn) {
      return 24.0;
    }
    return 40.0;
  }

  /// Returns the standard maximum content width based on whether the device is a tablet.
  double get standardContentMaxWidth {
    if (isMultiColumn) {
      return AppLayoutTokens.expandedContentMaxWidth;
    }
    if (isTablet) {
      return AppLayoutTokens.maxSingleColumnContentWidth;
    }
    return AppLayoutTokens.compactContentMaxWidth;
  }
}
