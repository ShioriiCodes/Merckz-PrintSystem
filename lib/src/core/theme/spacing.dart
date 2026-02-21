import 'package:flutter/widgets.dart';

class AppSpacing {
  AppSpacing._();

  static const double x1 = 4;
  static const double x2 = 8;
  static const double x3 = 12;
  static const double x4 = 16;
  static const double x5 = 20;
  static const double x6 = 24;
  static const double x8 = 32;
  static const double x10 = 40;

  static EdgeInsets all(double v) => EdgeInsets.all(v);
  static EdgeInsets h(double v) => EdgeInsets.symmetric(horizontal: v);
  static EdgeInsets v(double v) => EdgeInsets.symmetric(vertical: v);
  static EdgeInsets hv(double h, double v) =>
      EdgeInsets.symmetric(horizontal: h, vertical: v);
}

class AppRadii {
  AppRadii._();
  static const double s = 12;
  static const double m = 16;
}

