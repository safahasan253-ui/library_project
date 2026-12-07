
import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class AnimatedBackground extends StatefulWidget {
  final Widget child;

  const AnimatedBackground({
    super.key,
    required this.child,
  });

  @override
  State<AnimatedBackground> createState() =>
      _AnimatedBackgroundState();
}

class _AnimatedBackgroundState extends State<AnimatedBackground>
    with SingleTickerProviderStateMixin {

  late AnimationController _controller;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds:2),
    );

    _controller.repeat(reverse: true);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Widget _buildCircle({
    required double size,
    required double opacity,
    required Alignment alignment,
    required double movement,
  }) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return Align(
          alignment: alignment,
          child: Transform.translate(
            offset: Offset(
              0,
              movement * (_controller.value - 0.5),
            ),
            child: Container(
              width: size,
              height: size,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withOpacity(opacity),
              ),
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: AppTheme.backgroundGradient,
      ),
      child: Stack(
        children: [
          Positioned.fill(
            child: IgnorePointer(
              child: Stack(
                children: [
                  _buildCircle(
                    size: 180,
                    opacity: 0.09,
                    alignment: const Alignment(-1.2, -0.7),
                    movement: 35,
                  ),

                  _buildCircle(
                    size: 130,
                    opacity: 0.07,
                    alignment: const Alignment(1.2, 0.1),
                    movement: 45,
                  ),

                  _buildCircle(
                    size: 210,
                    opacity: 0.06,
                    alignment: const Alignment(-0.8, 1.2),
                    movement: 30,
                  ),
                ],
              ),
            ),
          ),

          Positioned.fill(
            child: widget.child,
          ),
        ],
      ),
    );
  }
}
