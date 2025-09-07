import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/user.dart';
import '../models/knee_data.dart';
import '../models/exercise.dart';
import '../models/recommendation.dart';

class FirestoreService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  // Users
  Future<void> setUser(UserModel user) async {
    await _db.collection('users').doc(user.id).set(user.toMap());
  }
  Future<UserModel?> getUser(String id) async {
    final doc = await _db.collection('users').doc(id).get();
    if (doc.exists) {
      return UserModel.fromMap(doc.id, doc.data()!);
    }
    return null;
  }

  // KneeData
  Future<void> addKneeData(KneeData data) async {
    await _db.collection('kneeData').add(data.toMap());
  }
  Stream<List<KneeData>> getKneeDataForUser(String userId) {
    return _db.collection('kneeData').where('userId', isEqualTo: userId).orderBy('timestamp', descending: true).snapshots().map(
      (snap) => snap.docs.map((doc) => KneeData.fromMap(doc.id, doc.data())).toList(),
    );
  }

  // Exercises
  Future<List<Exercise>> getExercises() async {
    final snap = await _db.collection('exercises').get();
    return snap.docs.map((doc) => Exercise.fromMap(doc.id, doc.data())).toList();
  }

  // Recommendations
  Future<void> addRecommendation(Recommendation rec) async {
    await _db.collection('recommendations').add(rec.toMap());
  }
  Stream<List<Recommendation>> getRecommendationsForUser(String userId) {
    return _db.collection('recommendations').where('userId', isEqualTo: userId).orderBy('recommendedAt', descending: true).snapshots().map(
      (snap) => snap.docs.map((doc) => Recommendation.fromMap(doc.id, doc.data())).toList(),
    );
  }
  Future<void> updateRecommendationCompleted(String recId, bool completed) async {
    await _db.collection('recommendations').doc(recId).update({'completed': completed});
  }
}
