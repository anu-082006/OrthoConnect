import 'package:cloud_firestore/cloud_firestore.dart';

class UserModel {
  final String id;
  final String name;
  final int age;
  final String injuryType;
  final double currentROM;
  final double targetROM;
  final int rehabWeek;
  final DateTime lastAssessment;

  UserModel({
    required this.id,
    required this.name,
    required this.age,
    required this.injuryType,
    required this.currentROM,
    required this.targetROM,
    required this.rehabWeek,
    required this.lastAssessment,
  });

  factory UserModel.fromMap(String id, Map<String, dynamic> data) {
    return UserModel(
      id: id,
      name: data['name'] ?? '',
      age: data['age'] ?? 0,
      injuryType: data['injuryType'] ?? '',
      currentROM: (data['currentROM'] ?? 0).toDouble(),
      targetROM: (data['targetROM'] ?? 0).toDouble(),
      rehabWeek: data['rehabWeek'] ?? 0,
      lastAssessment: (data['lastAssessment'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'age': age,
      'injuryType': injuryType,
      'currentROM': currentROM,
      'targetROM': targetROM,
      'rehabWeek': rehabWeek,
      'lastAssessment': lastAssessment,
    };
  }
}
