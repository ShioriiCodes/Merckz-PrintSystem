import 'package:flutter/material.dart';
import '../../core/responsive/responsive.dart';
import 'app_appbar.dart';

/// Standard scaffold with safe area, padding, and optional max width on tablet.
class AppScaffold extends StatelessWidget {
  const AppScaffold({
    super.key,
    required this.child,
    this.title,
    this.actions,
    this.floatingActionButton,
    this.resizeToAvoidBottomInset = true,
  });

  final Widget child;
  final String? title;
  final List<Widget>? actions;
  final Widget? floatingActionButton;
  final bool resizeToAvoidBottomInset;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: resizeToAvoidBottomInset,
      appBar: title != null ? AppAppBar(title: title!, actions: actions) : null,
      body: SafeArea(
        child: Responsive.responsiveScaffold(context: context, child: child),
      ),
      floatingActionButton: floatingActionButton,
    );
  }
}
