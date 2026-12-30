import 'package:flutter/material.dart';

import 'theme.dart';

class TapTile extends StatefulWidget {
  const TapTile(
      {super.key,
      required this.onTap,
      required this.child,
      this.color,
      this.onLongPress});
  final VoidCallback onTap;
  final VoidCallback? onLongPress;
  final Widget child;
  final Color? color;

  @override
  State<TapTile> createState() => _TapTileState();
}

class _TapTileState extends State<TapTile> {
  bool _down = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => setState(() => _down = true),
      onTapCancel: () => setState(() => _down = false),
      onLongPress: widget.onLongPress,
      onTapUp: (_) {
        setState(() => _down = false);
        widget.onTap();
      },
      child: ValueListenableBuilder<bool>(
        valueListenable: calmEffects,
        builder: (context, calm, child) => AnimatedScale(
          scale: !_down || calm ? 1 : 0.88,
          duration: calm ? Duration.zero : const Duration(milliseconds: 120),
          curve: Curves.easeOut,
          child: child,
        ),
        child: Container(
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: widget.color ?? Theme.of(context).colorScheme.surfaceContainerHighest,
            borderRadius: BorderRadius.circular(20),
          ),
          child: widget.child,
        ),
      ),
    );
  }
}
