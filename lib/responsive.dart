import 'package:flutter/material.dart';

enum ScreenSize { compact, medium, expanded }

ScreenSize screenSizeOf(BuildContext context) {
  final w = MediaQuery.sizeOf(context).width;
  if (w < 600) return ScreenSize.compact;
  if (w < 1024) return ScreenSize.medium;
  return ScreenSize.expanded;
}

bool isWide(BuildContext context) => screenSizeOf(context) != ScreenSize.compact;

bool isLandscape(BuildContext context) =>
    MediaQuery.sizeOf(context).width > MediaQuery.sizeOf(context).height;

int gridColumns(
  BuildContext context, {
  required int compact,
  required int medium,
  required int expanded,
}) {
  switch (screenSizeOf(context)) {
    case ScreenSize.compact:
      return compact;
    case ScreenSize.medium:
      return medium;
    case ScreenSize.expanded:
      return expanded;
  }
}

class AdaptiveWidth extends StatelessWidget {
  const AdaptiveWidth({
    super.key,
    this.maxWidth = 1000,
    required this.child,
  });

  final double maxWidth;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth),
        child: SizedBox(width: double.infinity, child: child),
      ),
    );
  }
}
