import 'package:cloud_firestore/cloud_firestore.dart';

class ResultModel {
  final String id;
  final String userId;
  final String subjectId;
  final String quizTitle; // Tambahkan ini
  final String quizId;
  final int score;
  final int correctAnswers;
  final int totalQuestions;
  final DateTime finishedAt;

  ResultModel({
    required this.id,
    required this.userId,
    required this.subjectId,
    required this.quizTitle,
    required this.quizId,
    required this.score,
    required this.correctAnswers,
    required this.totalQuestions,
    required this.finishedAt,
  });

  factory ResultModel.fromMap(Map<String, dynamic> map, String id) {
    return ResultModel(
      id: id,
      userId: map['userId'] ?? '',
      subjectId: map['subjectId'] ?? '',
      quizTitle: map['quizTitle'] ?? '',
      quizId: map['quizId'] ?? '',
      score: map['score'] ?? 0,
      correctAnswers: map['correctAnswers'] ?? 0,
      totalQuestions: map['totalQuestions'] ?? 0,
      finishedAt: (map['finishedAt'] as Timestamp).toDate(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'userId': userId,
      'subjectId': subjectId,
      'quizId': quizId,
      'quizTitle': quizTitle,
      'score': score,
      'correctAnswers': correctAnswers,
      'totalQuestions': totalQuestions,
      'finishedAt': finishedAt,
      'reviewed': false,
    };
  }
}
