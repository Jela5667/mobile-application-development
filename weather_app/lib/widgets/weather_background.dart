import 'package:flutter/material.dart';
import '../core/utils/weather_utils.dart';

class WeatherBackground extends StatelessWidget {
  final String conditionText;
  final bool isDay;
  final Widget child;

  const WeatherBackground({
    super.key,
    required this.conditionText,
    this.isDay = true,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    final colors = WeatherUtils.getBackgroundGradient(conditionText, isDay: isDay);

    return AnimatedContainer(
      duration: const Duration(seconds: 1),
      curve: Curves.easeInOut,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: colors,
        ),
      ),
      child: Stack(
        children: [
          Positioned(
            top: -50,
            right: -50,
            child: Container(
              width: 250,
              height: 250,
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white10,
              ),
            ),
          ),
          SafeArea(child: child),
        ],
      ),
    );
  }
}
