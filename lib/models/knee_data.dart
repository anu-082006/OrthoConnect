import 'package:cloud_firestore/cloud_firestore.dart';

class KneeData {
  final String id;
  final String userId;
  final DateTime timestamp;
  final double kneeAngleX;
  final double kneeAngleY;
  final double fsrValue;
  final double accelX;
  final double accelY;
  final double accelZ;
  final double gyroX;
  final double gyroY;
  final double gyroZ;
  final bool fallDetected;
  final String sessionType;

  KneeData({
    required this.id,
    required this.userId,
    required this.timestamp,
    required this.kneeAngleX,
    required this.kneeAngleY,
    required this.fsrValue,
    required this.accelX,
    required this.accelY,
    required this.accelZ,
    required this.gyroX,
    required this.gyroY,
    required this.gyroZ,
    required this.fallDetected,
    required this.sessionType,
  });

  factory KneeData.fromMap(String id, Map<String, dynamic> data) {
    return KneeData(
      id: id,
      userId: data['userId'] ?? '',
      timestamp: (data['timestamp'] as Timestamp?)?.toDate() ?? DateTime.now(),
      kneeAngleX: (data['kneeAngleX'] ?? 0).toDouble(),
      kneeAngleY: (data['kneeAngleY'] ?? 0).toDouble(),
      fsrValue: (data['fsrValue'] ?? 0).toDouble(),
      accelX: (data['accelX'] ?? 0).toDouble(),
      accelY: (data['accelY'] ?? 0).toDouble(),
      accelZ: (data['accelZ'] ?? 0).toDouble(),
      gyroX: (data['gyroX'] ?? 0).toDouble(),
      gyroY: (data['gyroY'] ?? 0).toDouble(),
      gyroZ: (data['gyroZ'] ?? 0).toDouble(),
      fallDetected: data['fallDetected'] ?? false,
      sessionType: data['sessionType'] ?? '',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'userId': userId,
      'timestamp': timestamp,
      'kneeAngleX': kneeAngleX,
      'kneeAngleY': kneeAngleY,
      'fsrValue': fsrValue,
      'accelX': accelX,
      'accelY': accelY,
      'accelZ': accelZ,
      'gyroX': gyroX,
      'gyroY': gyroY,
      'gyroZ': gyroZ,
      'fallDetected': fallDetected,
      'sessionType': sessionType,
    };
  }
}
