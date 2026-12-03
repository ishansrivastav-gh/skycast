import 'package:flutter/material.dart';
import 'package:skycast/core/utils/date_formatters.dart';
import 'package:skycast/core/utils/unit_converter.dart';
import 'package:skycast/core/widgets/glass_card.dart';
import 'package:skycast/features/settings/domain/app_settings.dart';
import 'package:skycast/features/weather/domain/usecases/find_best_work_window.dart';

/// "Gig Work Planner": best 3-hour window to ride / deliver.
class WorkPlannerCard extends StatelessWidget {
  const WorkPlannerCard({super.key, required this.window, required this.unit});

  final WorkWindow? window;
  final TemperatureUnit unit;

  String _verdict(WorkWindow w) {
    if (w.averageRainChance < 20) return 'Great conditions to be on the road.';
    if (w.averageRainChance < 50) {
      return 'Some rain risk - keep a raincoat handy.';
    }
    return 'Wet day ahead - this is the driest stretch.';
  }

  @override
  Widget build(BuildContext context) {
    final w = window;
    return GlassCard(
      title: 'Gig work planner',
      icon: Icons.delivery_dining_rounded,
      child: w == null
          ? const Text(
              'Not enough forecast data yet.',
              style: TextStyle(color: Colors.white),
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Best time to ride (next 12 h)',
                  style: TextStyle(color: Colors.white70),
                ),
                const SizedBox(height: 4),
                Text(
                  '${DateFormatters.hour(w.start)} - ${DateFormatters.hour(w.end)}',
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.w700,
                      ),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    _Pill(
                      icon: Icons.water_drop_outlined,
                      text: '${w.averageRainChance.round()}% rain',
                    ),
                    _Pill(
                      icon: Icons.thermostat_rounded,
                      text:
                          UnitConverter.temperature(w.averageTemperature, unit),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  _verdict(w),
                  style: const TextStyle(color: Colors.white),
                ),
              ],
            ),
    );
  }
}

class _Pill extends StatelessWidget {
  const _Pill({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.18),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: Colors.white),
          const SizedBox(width: 4),
          Text(text, style: const TextStyle(color: Colors.white)),
        ],
      ),
    );
  }
}
