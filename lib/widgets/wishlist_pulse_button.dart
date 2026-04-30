import 'package:flutter/material.dart';

class WishlistPulseButton extends StatefulWidget {
  const WishlistPulseButton({
    super.key,
    required this.isWishlisted,
    required this.label,
    required this.onPressed,
  }) : iconOnly = false;

  const WishlistPulseButton.iconOnly({
    super.key,
    required this.isWishlisted,
    required this.onPressed,
  })  : label = '',
        iconOnly = true;

  final bool isWishlisted;
  final String label;
  final VoidCallback onPressed;
  final bool iconOnly;

  @override
  State<WishlistPulseButton> createState() => _WishlistPulseButtonState();
}

class _WishlistPulseButtonState extends State<WishlistPulseButton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _scale;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 280),
    );
    _scale = TweenSequence<double>([
      TweenSequenceItem(tween: Tween(begin: 1, end: 1.35), weight: 55),
      TweenSequenceItem(tween: Tween(begin: 1.35, end: 1), weight: 45),
    ]).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOut));
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _handleTap() async {
    await _controller.forward(from: 0);
    widget.onPressed();
  }

  @override
  Widget build(BuildContext context) {
    final icon = AnimatedBuilder(
      animation: _scale,
      builder: (_, child) => Transform.scale(scale: _scale.value, child: child),
      child: Icon(
        widget.isWishlisted ? Icons.favorite : Icons.favorite_border,
        color: Colors.red,
      ),
    );

    if (widget.iconOnly) {
      return GestureDetector(onTap: _handleTap, child: icon);
    }

    return OutlinedButton.icon(
      onPressed: _handleTap,
      icon: icon,
      label: Text(widget.label),
    );
  }
}
