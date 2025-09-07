import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../app_state.dart';
import '../services/firestore_service.dart';
import '../models/knee_data.dart';
import '../models/recommendation.dart';
import 'package:fl_chart/fl_chart.dart';

class ProgressTrackingScreen extends StatelessWidget {
  const ProgressTrackingScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final appState = Provider.of<AppState>(context);
    final firestoreService = FirestoreService();
    if (appState.userId.isEmpty) {
      return const Center(child: Text('User not set.'));
    }
    return Scaffold(
      appBar: AppBar(title: const Text('Progress Tracking')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // ROM Progress Line Chart
            const Text('ROM Progress', style: TextStyle(fontWeight: FontWeight.bold)),
            SizedBox(
              height: 180,
              child: StreamBuilder<List<KneeData>>(
                stream: firestoreService.getKneeDataForUser(appState.userId),
                builder: (context, snapshot) {
                  if (!snapshot.hasData || snapshot.data!.isEmpty) {
                    return const Center(child: Text('No data'));
                  }
                  final data = snapshot.data!;
                  final spots = List.generate(
                    data.length,
                    (i) => FlSpot(i.toDouble(), data[data.length - 1 - i].kneeAngleX),
                  );
                  return LineChart(
                    LineChartData(
                      lineBarsData: [
                        LineChartBarData(
                          spots: spots,
                          isCurved: true,
                          color: Colors.blue,
                          barWidth: 3,
                          dotData: FlDotData(show: false),
                        ),
                      ],
                      titlesData: FlTitlesData(show: false),
                      borderData: FlBorderData(show: false),
                      gridData: FlGridData(show: false),
                      minY: spots.map((e) => e.y).reduce((a, b) => a < b ? a : b) - 5,
                      maxY: spots.map((e) => e.y).reduce((a, b) => a > b ? a : b) + 5,
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 16),
            // Exercise Completion Bar Chart
            const Text('Exercise Completion', style: TextStyle(fontWeight: FontWeight.bold)),
            SizedBox(
              height: 120,
              child: StreamBuilder<List<Recommendation>>(
                stream: firestoreService.getRecommendationsForUser(appState.userId),
                builder: (context, snapshot) {
                  if (!snapshot.hasData || snapshot.data!.isEmpty) {
                    return const Center(child: Text('No recommendations'));
                  }
                  final data = snapshot.data!;
                  final completed = data.where((r) => r.completed).length;
                  final total = data.length;
                  return BarChart(
                    BarChartData(
                      barGroups: [
                        BarChartGroupData(x: 0, barRods: [BarChartRodData(toY: completed.toDouble(), color: Colors.green)]),
                        BarChartGroupData(x: 1, barRods: [BarChartRodData(toY: (total - completed).toDouble(), color: Colors.red)]),
                      ],
                      titlesData: FlTitlesData(
                        leftTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                        rightTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                        topTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                        bottomTitles: AxisTitles(
                          sideTitles: SideTitles(
                            showTitles: true,
                            getTitlesWidget: (value, meta) {
                              switch (value.toInt()) {
                                case 0:
                                  return const Text('Completed');
                                case 1:
                                  return const Text('Incomplete');
                                default:
                                  return const Text('');
                              }
                            },
                          ),
                        ),
                      ),
                      borderData: FlBorderData(show: false),
                      gridData: FlGridData(show: false),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 16),
            // Summary Stats
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Summary', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                    const SizedBox(height: 8),
                    Text('Current ROM: ${appState.currentROM.toStringAsFixed(1)}°'),
                    Text('Target ROM: ${appState.targetROM.toStringAsFixed(1)}°'),
                    Text('Progress Score: ${appState.progressScore.toStringAsFixed(1)}'),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
