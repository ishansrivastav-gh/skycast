import 'package:flutter/material.dart';
import 'package:skycast/core/utils/date_formatters.dart';
import 'package:skycast/features/weather/domain/entities/weather_forecast.dart';

/// "Updated 5 min ago" or, when served from cache, an offline warning.
class StatusBanner extends StatelessWidget {
  const StatusBanner({super.key, required this.forecast});

  final WeatherForecast forecast;

  @override
  Widget build(BuildContext context) {
    final ago = DateFormatters.relative(forecast.fetchedAt, DateTime.now());
    if (!forecast.isFromCache) {
      return Center(
        child: Text(
          'Updated $ago · pull down to refresh',
          style: const TextStyle(color: Colors.white60, fontSize: 12),
        ),
      );
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: const Color(0xFFF59E0B).withValues(alpha: 0.3),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFFCD34D)),
      ),
      child: Row(
        children: [
          const Icon(Icons.cloud_off_rounded, color: Colors.white, size: 18),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              'Offline · showing data from $ago',
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
