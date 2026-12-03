import 'package:flutter/material.dart';
import 'package:skycast/core/theme/weather_visuals.dart';
import 'package:skycast/features/weather/domain/entities/weather_condition.dart';

/// Animated full-screen gradient that matches the weather and time of day.
class WeatherBackground extends StatelessWidget {
  const WeatherBackground({
    super.key,
    required this.child,
    this.condition = WeatherCondition.unknown,
    this.isDay = true,
  });

  final Widget child;
  final WeatherCondition condition;
  final bool isDay;

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 600),
      curve: Curves.easeInOut,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: WeatherVisuals.gradient(condition, isDay: isDay),
        ),
      ),
      child: child,
    );
  }
}
