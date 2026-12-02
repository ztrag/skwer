import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart';
import 'package:skwer/colors.dart';

class MenuBackground extends StatelessWidget {
  final double radius;
  final Color color;

  const MenuBackground({
    Key? key,
    this.radius = 0.5,
    this.color = skRed,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        gradient: RadialGradient(
          radius: radius,
          stops: const [0.3, 0.75, 1],
          colors: [
            Color.lerp(
              Color.lerp(color, skRed, 0.2)!,
              skBlack,
              0.5,
            )!,
            Colors.transparent,
            Colors.transparent,
            // Color.lerp(color, skBlack, 0.85)!,
          ],
        ),
      ),
    );
  }
}
