class Exercise {
  final String id;
  final String name;
  final String description;
  final int difficulty;
  final double targetROM;
  final int duration;
  final List<String> instructions;
  final String? videoUrl;
  final double requiredROM;

  Exercise({
    required this.id,
    required this.name,
    required this.description,
    required this.difficulty,
    required this.targetROM,
    required this.duration,
    required this.instructions,
    this.videoUrl,
    required this.requiredROM,
  });

  factory Exercise.fromMap(String id, Map<String, dynamic> data) {
    return Exercise(
      id: id,
      name: data['name'] ?? '',
      description: data['description'] ?? '',
      difficulty: data['difficulty'] ?? 1,
      targetROM: (data['targetROM'] ?? 0).toDouble(),
      duration: data['duration'] ?? 0,
      instructions: List<String>.from(data['instructions'] ?? []),
      videoUrl: data['videoUrl'],
      requiredROM: (data['requiredROM'] ?? 0).toDouble(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'description': description,
      'difficulty': difficulty,
      'targetROM': targetROM,
      'duration': duration,
      'instructions': instructions,
      'videoUrl': videoUrl,
      'requiredROM': requiredROM,
    };
  }
}
