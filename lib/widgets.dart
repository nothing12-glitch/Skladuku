import 'package:flutter/material.dart';

class TapTile extends StatefulWidget {
  const TapTile({super.key, required this.onTap, required this.child, this.color});
  final VoidCallback onTap;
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
      onTapUp: (_) {
        setState(() => _down = false);
        widget.onTap();
      },
      child: AnimatedScale(
        scale: _down ? 0.88 : 1,
        duration: const Duration(milliseconds: 120),
        curve: Curves.easeOut,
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
