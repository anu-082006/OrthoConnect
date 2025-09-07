import '../models/exercise.dart';

class RecommendationService {
  List<Map<String, dynamic>> generateRecommendations(
    double currentROM,
    double targetROM,
    int rehabWeek,
    String injuryType,
    double qualityScore,
    List<Exercise> allExercises,
  ) {
    // Example logic: recommend exercises within currentROM + 10, progressive difficulty, filter by requiredROM
    List<Map<String, dynamic>> recs = [];
    for (var ex in allExercises) {
      if (ex.requiredROM <= currentROM + 10) {
        recs.add({
          'exercise': ex.name,
          'exerciseId': ex.id,
          'targetAngle': ex.targetROM,
          'duration': ex.duration,
          'priority': ex.difficulty,
          'reason': 'Within safe ROM',
        });
      }
    }
    // Sort by priority (difficulty)
    recs.sort((a, b) => (a['priority'] as int).compareTo(b['priority'] as int));
    return recs;
  }
}
