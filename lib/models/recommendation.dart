import 'package:cloud_firestore/cloud_firestore.dart';

class Recommendation {
  final String id;
  final String userId;
  final String exerciseId;
  final DateTime recommendedAt;
  final int priority;
  final String reason;
  final bool completed;
  final double progressScore;
  final String type;       // <-- new field
  final int duration;      // <-- new field (in minutes, for example)

  Recommendation({
    required this.id,
    required this.userId,
    required this.exerciseId,
    required this.recommendedAt,
    required this.priority,
    required this.reason,
    required this.completed,
    required this.progressScore,
    required this.type,       // <-- added
    required this.duration,   // <-- added
  });

  factory Recommendation.fromMap(String id, Map<String, dynamic> data) {
    return Recommendation(
      id: id,
      userId: data['userId'] ?? '',
      exerciseId: data['exerciseId'] ?? '',
      recommendedAt: (data['recommendedAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      priority: data['priority'] ?? 1,
      reason: data['reason'] ?? '',
      completed: data['completed'] ?? false,
      progressScore: (data['progressScore'] ?? 0).toDouble(),
      type: data['type'] ?? '',           // <-- added
      duration: data['duration'] ?? 0,    // <-- added
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'userId': userId,
      'exerciseId': exerciseId,
      'recommendedAt': recommendedAt,
      'priority': priority,
      'reason': reason,
      'completed': completed,
      'progressScore': progressScore,
      'type': type,           // <-- added
      'duration': duration,   // <-- added
    };
  }
}
