// ============================================
// FILE: models/subject_model.dart
// ============================================
import 'package:cloud_firestore/cloud_firestore.dart';

class SubjectModel {
  final String id;
  final String name;
  final String createdBy;
  final DateTime createdAt;

  SubjectModel({
    required this.id,
    required this.name,
    required this.createdBy,
    required this.createdAt,
  });

  factory SubjectModel.fromMap(Map<String, dynamic> map, String id) {
    return SubjectModel(
      id: id,
      name: map['name'] ?? '',
      createdBy: map['createdBy'] ?? '',
      createdAt: (map['createdAt'] as Timestamp).toDate(),
    );
  }

  Map<String, dynamic> toMap() {
    return {'name': name, 'createdBy': createdBy, 'createdAt': createdAt};
  }
}
