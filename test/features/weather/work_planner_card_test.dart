import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:skycast/features/settings/domain/app_settings.dart';
import 'package:skycast/features/weather/domain/usecases/find_best_work_window.dart';
import 'package:skycast/features/weather/presentation/widgets/work_planner_card.dart';

void main() {
  Widget wrap(Widget child) => MaterialApp(
        home: Scaffold(backgroundColor: Colors.blue, body: child),
      );

  testWidgets('shows the best window and a verdict', (tester) async {
    await tester.pumpWidget(
      wrap(
        WorkPlannerCard(
          unit: TemperatureUnit.celsius,
          window: WorkWindow(
            start: DateTime(2026, 12, 3, 16),
            end: DateTime(2026, 12, 3, 19),
            averageRainChance: 8,
            averageTemperature: 27.4,
          ),
        ),
      ),
    );

    expect(find.text('4 PM - 7 PM'), findsOneWidget);
    expect(find.text('8% rain'), findsOneWidget);
    expect(find.text('27°'), findsOneWidget);
    expect(find.textContaining('Great conditions'), findsOneWidget);
  });

  testWidgets('handles missing data', (tester) async {
    await tester.pumpWidget(
      wrap(const WorkPlannerCard(window: null, unit: TemperatureUnit.celsius)),
    );
    expect(find.text('Not enough forecast data yet.'), findsOneWidget);
  });
}
