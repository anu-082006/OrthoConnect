import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../app_state.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final appState = Provider.of<AppState>(context);
    return Scaffold(
      appBar: AppBar(title: const Text('Dashboard')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Progress Circle
            Center(
              child: SizedBox(
                width: 180,
                height: 180,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    CircularProgressIndicator(
                      value: appState.targetROM > 0 ? (appState.currentROM / appState.targetROM).clamp(0.0, 1.0) : 0.0,
                      strokeWidth: 12,
                      backgroundColor: Colors.grey[300],
                    ),
                    Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          '${appState.currentROM.toStringAsFixed(1)}°',
                          style: const TextStyle(fontSize: 32, fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 4),
                        Text('of ${appState.targetROM.toStringAsFixed(1)}°', style: const TextStyle(fontSize: 16)),
                        const SizedBox(height: 4),
                        const Text('Current ROM', style: TextStyle(fontSize: 14)),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),
            // Real-time Angle Display
            Card(
              color: Colors.blue[50],
              child: ListTile(
                leading: const Icon(Icons.rotate_right, color: Colors.blue),
                title: const Text('Latest Knee Angle'),
                trailing: Text('${appState.latestAngle.toStringAsFixed(1)}°', style: const TextStyle(fontSize: 20)),
              ),
            ),
            const SizedBox(height: 16),
            // Alert Banner (fall detection)
            if (appState.isConnected && appState.currentSession == 'walking')
              Card(
                color: Colors.red[100],
                child: const ListTile(
                  leading: Icon(Icons.warning, color: Colors.red),
                  title: Text('Fall Detected!', style: TextStyle(color: Colors.red)),
                ),
              ),
            const SizedBox(height: 16),
            // Quick Stats Cards
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _StatCard(label: 'ROM', value: '${appState.currentROM.toStringAsFixed(1)}°'),
                _StatCard(label: 'Quality', value: appState.progressScore.toStringAsFixed(1)),
                _StatCard(label: 'Session', value: appState.currentSession.isNotEmpty ? appState.currentSession : 'N/A'),
              ],
            ),
            const SizedBox(height: 24),
            // Placeholder for future charts/analytics
            Card(
              child: Container(
                height: 120,
                alignment: Alignment.center,
                child: const Text('ROM Progress Chart (coming soon)', style: TextStyle(color: Colors.grey)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final String label;
  final String value;
  const _StatCard({required this.label, required this.value});
  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 18),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(value, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            const SizedBox(height: 4),
            Text(label, style: const TextStyle(fontSize: 14, color: Colors.grey)),
          ],
        ),
      ),
    );
  }
}
