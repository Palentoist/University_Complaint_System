import 'package:flutter/material.dart';

class ResponsiveLayout extends StatelessWidget {
  final Widget mobile;
  final Widget? tablet;
  final Widget desktop;

  const ResponsiveLayout({
    super.key,
    required this.mobile,
    this.tablet,
    required this.desktop,
  });

  static bool isMobile(BuildContext c) =>
      MediaQuery.of(c).size.width < 650;

  static bool isTablet(BuildContext c) =>
      MediaQuery.of(c).size.width >= 650 &&
      MediaQuery.of(c).size.width < 1100;

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    if (width < 650) return mobile;
    if (width < 1100) return tablet ?? mobile;
    return desktop;
  }
}