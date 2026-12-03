import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';

/// Shimmer placeholder shaped like the city page.
class WeatherLoadingSkeleton extends StatelessWidget {
  const WeatherLoadingSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    Widget box(double height, {double? width, double radius = 20}) => Container(
          height: height,
          width: width,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(radius),
          ),
        );

    return Shimmer.fromColors(
      baseColor: Colors.white.withValues(alpha: 0.15),
      highlightColor: Colors.white.withValues(alpha: 0.35),
      child: ListView(
        physics: const NeverScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(16, 24, 16, 16),
        children: [
          Center(child: box(28, width: 160, radius: 8)),
          const SizedBox(height: 16),
          Center(child: box(90, width: 200, radius: 12)),
          const SizedBox(height: 12),
          Center(child: box(18, width: 220, radius: 8)),
          const SizedBox(height: 28),
          box(140),
          const SizedBox(height: 16),
          box(150),
          const SizedBox(height: 16),
          box(260),
        ],
      ),
    );
  }
}
