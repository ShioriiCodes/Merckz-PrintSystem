import 'package:flutter/material.dart';

/// Responsive helpers for phone and tablet.
class Responsive {
  Responsive._();

  /// Tablet when shortest side >= 600.
  static bool isTablet(BuildContext context) {
    return MediaQuery.sizeOf(context).shortestSide >= 600;
  }

  /// Max content width on tablet (clamped 900–1100).
  static double get contentMaxWidth => 1000;

  /// Horizontal padding for content on tablet.
  static double tabletHorizontalPadding(BuildContext context) {
    return isTablet(context) ? 32 : 16;
  }

  /// Standard content padding.
  static EdgeInsets contentPadding(BuildContext context) {
    final h = tabletHorizontalPadding(context);
    return EdgeInsets.fromLTRB(h, 16, h, 24);
  }

  /// Wraps [child] in a centered, max-width container with padding (for tablet).
  static Widget responsiveScaffold({
    required BuildContext context,
    required Widget child,
  }) {
    if (isTablet(context)) {
      return Center(
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: contentMaxWidth),
          child: Padding(
            padding: contentPadding(context),
            child: child,
          ),
        ),
      );
    }
    return Padding(
      padding: contentPadding(context),
      child: child,
    );
  }
}
