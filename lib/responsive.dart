import 'package:flutter/material.dart';

enum ScreenSize { compact, medium, expanded }

ScreenSize screenSizeOf(BuildContext context) {
  final width = MediaQuery.sizeOf(context).width;
  if (width < 600) return ScreenSize.compact;
  if (width < 1024) return ScreenSize.medium;
  return ScreenSize.expanded;
}

double contentMaxWidth(BuildContext context) => switch (screenSizeOf(context)) {
      ScreenSize.compact => double.infinity,
      ScreenSize.medium => 720,
      ScreenSize.expanded => 1000,
    };

class AdaptiveWidth extends StatelessWidget {
  const AdaptiveWidth({super.key, required this.child, this.maxWidth});
  final Widget child;
  final double? maxWidth;

  @override
  Widget build(BuildContext context) {
    final w = maxWidth ?? contentMaxWidth(context);
    if (w == double.infinity) return child;
    return Center(
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: w),
        child: child,
      ),
    );
  }
}

int gridColumns(
  BuildContext context, {
  int compact = 2,
  int medium = 3,
  int expanded = 4,
}) =>
    switch (screenSizeOf(context)) {
      ScreenSize.compact => compact,
      ScreenSize.medium => medium,
      ScreenSize.expanded => expanded,
    };
