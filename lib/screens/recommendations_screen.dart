import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../app_state.dart';
import '../services/firestore_service.dart';
import '../models/recommendation.dart';

class RecommendationsScreen extends StatefulWidget {
  const RecommendationsScreen({Key? key}) : super(key: key);
  @override
  State<RecommendationsScreen> createState() => _RecommendationsScreenState();
}

class _RecommendationsScreenState extends State<RecommendationsScreen> {
  String selectedDifficulty = 'All';
  String selectedType = 'All';
  String selectedDuration = 'All';
  final FirestoreService _firestoreService = FirestoreService();

  Future<void> _toggleCompleted(Recommendation rec, bool? value) async {
    // Update completed status in Firestore
    await _firestoreService.updateRecommendationCompleted(rec.id, value ?? false);
  }

  @override
  Widget build(BuildContext context) {
    final appState = Provider.of<AppState>(context);
    if (appState.userId.isEmpty) {
      return const Center(child: Text('User not set.'));
    }
    return Scaffold(
      appBar: AppBar(title: const Text('Exercise Recommendations')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Filter Chips
            Wrap(
              spacing: 8,
              children: [
                FilterChip(
                  label: const Text('All'),
                  selected: selectedDifficulty == 'All',
                  onSelected: (_) => setState(() => selectedDifficulty = 'All'),
                ),
                ...List.generate(5, (i) => FilterChip(
                  label: Text('Difficulty ${i + 1}'),
                  selected: selectedDifficulty == '${i + 1}',
                  onSelected: (_) => setState(() => selectedDifficulty = '${i + 1}'),
                )),
              ],
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              children: [
                FilterChip(
                  label: const Text('All Types'),
                  selected: selectedType == 'All',
                  onSelected: (_) => setState(() => selectedType = 'All'),
                ),
                FilterChip(
                  label: const Text('General'),
                  selected: selectedType == 'general',
                  onSelected: (_) => setState(() => selectedType = 'general'),
                ),
                FilterChip(
                  label: const Text('Strength'),
                  selected: selectedType == 'strength',
                  onSelected: (_) => setState(() => selectedType = 'strength'),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              children: [
                FilterChip(
                  label: const Text('All Durations'),
                  selected: selectedDuration == 'All',
                  onSelected: (_) => setState(() => selectedDuration = 'All'),
                ),
                ...[60, 90, 120].map((d) => FilterChip(
                  label: Text('$d sec'),
                  selected: selectedDuration == '$d',
                  onSelected: (_) => setState(() => selectedDuration = '$d'),
                )),
              ],
            ),
            const SizedBox(height: 16),
            // Recommendations List (Firestore stream)
            Expanded(
              child: StreamBuilder<List<Recommendation>>(
                stream: _firestoreService.getRecommendationsForUser(appState.userId),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  if (!snapshot.hasData || snapshot.data!.isEmpty) {
                    return const Center(child: Text('No recommendations found.'));
                  }
                  // Filtering logic
                  final filtered = snapshot.data!.where((rec) {
                    final diffMatch = selectedDifficulty == 'All' || rec.priority.toString() == selectedDifficulty;
                    final typeMatch = selectedType == 'All' || rec.type == selectedType;
                    final durMatch = selectedDuration == 'All' || rec.duration.toString() == selectedDuration;
                    return diffMatch && typeMatch && durMatch;
                  }).toList();
                  return ListView.builder(
                    itemCount: filtered.length,
                    itemBuilder: (context, idx) {
                      final rec = filtered[idx];
                      return Card(
                        margin: const EdgeInsets.symmetric(vertical: 8),
                        child: ListTile(
                          title: Text(rec.exerciseId), // You may want to fetch exercise name by ID
                          subtitle: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('Target Angle: ${rec.progressScore}°'),
                              Text('Priority: ${rec.priority}'),
                              Text('Reason: ${rec.reason}'),
                              Text('Completed: ${rec.completed ? "Yes" : "No"}'),
                            ],
                          ),
                          trailing: Checkbox(
                            value: rec.completed,
                            onChanged: (val) => _toggleCompleted(rec, val),
                          ),
                        ),
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
