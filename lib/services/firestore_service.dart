import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'package:firebase_storage/firebase_storage.dart';
import '../models/result_model.dart';
import '../models/subject_model.dart';
import '../models/quiz_model.dart';
import '../models/question_model.dart';

class FirestoreService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseStorage _storage = FirebaseStorage.instance;

  /// Mengambil stream hasil kuis untuk seorang user.
  // ===========================================================================
  // USER & RESULT METHODS
  // ===========================================================================
  Stream<List<ResultModel>> getResults(String userId) {
    return _firestore
        .collection('users')
        .doc(userId)
        .collection('results')
        .orderBy('finishedAt', descending: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs
          .map((doc) => ResultModel.fromMap(doc.data(), doc.id))
          .toList();
    });
  }

  /// Mengunggah foto profil ke Firebase Storage.
  /// Mengembalikan URL download dari foto yang diunggah.
  Future<String?> uploadProfilePhoto(File imageFile, String userId) async {
    try {
      // Membuat path unik untuk file di storage
      String filePath =
          'profile_photos/$userId/${DateTime.now().millisecondsSinceEpoch}.jpg';
      Reference ref = _storage.ref().child(filePath);

      // Mengunggah file
      UploadTask uploadTask = ref.putFile(imageFile);
      TaskSnapshot snapshot = await uploadTask;

      // Mendapatkan URL download
      String downloadUrl = await snapshot.ref.getDownloadURL();
      return downloadUrl;
    } catch (e) {
      debugPrint('Error uploading profile photo: $e');
      return null;
    }
  }

  /// Memperbarui data profil user di Firestore.
  Future<void> updateUserProfile(String userId,
      {String? name, String? photoUrl}) async {
    Map<String, dynamic> dataToUpdate = {};
    if (name != null) dataToUpdate['name'] = name;
    if (photoUrl != null) dataToUpdate['photoUrl'] = photoUrl;
    if (dataToUpdate.isNotEmpty) {
      await _firestore.collection('users').doc(userId).update(dataToUpdate);
    }
  }

  /// Menyimpan hasil kuis ke Firestore.
  Future<void> saveResult({
    required String userId,
    required String subjectId,
    required String quizId,
    required String quizTitle,
    required int correctAnswers,
    required int totalQuestions,
  }) async {
    try {
      // Hitung skor (0 jika tidak ada soal untuk menghindari pembagian dengan nol)
      final score = totalQuestions > 0
          ? (correctAnswers / totalQuestions * 100).round()
          : 0;

      await _firestore
          .collection('users')
          .doc(userId)
          .collection('results')
          .add({
        'userId': userId,
        'subjectId': subjectId,
        'quizId': quizId,
        'quizTitle': quizTitle,
        'correctAnswers': correctAnswers,
        'totalQuestions': totalQuestions,
        'score': score,
        'finishedAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      debugPrint('Error saving result: $e');
    }
  }

  // ===========================================================================
  // SUBJECT METHODS
  // ===========================================================================

  /// Menambahkan mata pelajaran baru.
  Future<void> addSubject(String name, String teacherId) async {
    await _firestore.collection('subjects').add({
      'name': name,
      'createdBy': teacherId,
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  /// Mengambil stream semua mata pelajaran.
  Stream<List<SubjectModel>> getSubjects() {
    return _firestore
        .collection('subjects')
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs
          .map((doc) => SubjectModel.fromMap(doc.data(), doc.id))
          .toList();
    });
  }

  /// 🔵 EDIT SUBJECT
  Future<void> updateSubject(String subjectId, String newName) async {
    await FirebaseFirestore.instance
        .collection('subjects')
        .doc(subjectId)
        .update({'name': newName});
  }

  ///DELETE SUBJECT
  Future<void> deleteSubject(String subjectId) async {
    await _firestore.collection('subjects').doc(subjectId).delete();
  }

  // ===========================================================================
  // QUIZ METHODS
  // ===========================================================================

  /// Menambahkan kuis baru ke sebuah mata pelajaran.
  Future<void> addQuiz({
    required String subjectId,
    required String title,
    required String description,
    required String teacherId,
  }) async {
    await _firestore
        .collection('subjects')
        .doc(subjectId)
        .collection('quizzes')
        .add({
      'title': title,
      'description': description,
      'createdBy':
          teacherId, // Menggunakan 'createdBy' agar konsisten dengan model
      'totalQuestions': 0, // Default, akan diupdate saat soal ditambahkan
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  /// Mengambil stream kuis dari sebuah mata pelajaran.
  Stream<List<QuizModel>> getQuizzes(String subjectId) {
    return _firestore
        .collection('subjects')
        .doc(subjectId)
        .collection('quizzes')
        .orderBy('createdAt', descending: false)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs
          .map((doc) => QuizModel.fromMap(doc.data(), doc.id))
          .toList();
    });
  }

  ///DELETE QUIZ
  Future<void> deleteQuiz({
    required String subjectId,
    required String quizId,
  }) async {
    await FirebaseFirestore.instance
        .collection('subjects')
        .doc(subjectId)
        .collection('quizzes')
        .doc(quizId)
        .delete();
  }

  // ===========================================================================
  // QUESTION METHODS
  // ===========================================================================

  /// Menambahkan soal baru ke sebuah kuis.
  Future<void> addQuestion({
    required String subjectId,
    required String quizId,
    required String question,
    required List<String> options,
    required String correctAnswer,
    required String teacherId,
  }) async {
    // Referensi ke dokumen kuis dan koleksi soal
    final quizRef = _firestore
        .collection('subjects')
        .doc(subjectId)
        .collection('quizzes')
        .doc(quizId);
    final questionRef = quizRef.collection('questions').doc();

    // Menggunakan batch write untuk memastikan kedua operasi (tambah soal dan update count)
    // berhasil atau gagal bersamaan.
    WriteBatch batch = _firestore.batch();

    // 1. Set data untuk soal baru
    batch.set(questionRef, {
      'question': question,
      'options': options,
      'correctAnswer': correctAnswer,
      'createdBy': teacherId,
      'createdAt': FieldValue.serverTimestamp(),
    });

    // 2. Update field 'totalQuestions' di dokumen kuis
    batch.update(quizRef, {
      'totalQuestions': FieldValue.increment(1),
    });

    // Jalankan batch write
    await batch.commit();
  }

  /// Mengambil stream soal dari sebuah kuis.
  Stream<List<QuestionModel>> getQuestions(String subjectId, String quizId) {
    return _firestore
        .collection('subjects')
        .doc(subjectId)
        .collection('quizzes')
        .doc(quizId)
        .collection('questions')
        .snapshots()
        .map((snapshot) {
      return snapshot.docs
          .map((doc) => QuestionModel.fromMap(doc.data(), doc.id))
          .toList();
    });
  }

  Future<void> updateQuestion({
    required String subjectId,
    required String quizId,
    required String questionId,
    required String question,
    required List<String> options,
    required String correctAnswer,
  }) async {
    await FirebaseFirestore.instance
        .collection('subjects')
        .doc(subjectId)
        .collection('quizzes')
        .doc(quizId)
        .collection('questions')
        .doc(questionId)
        .update({
      'question': question,
      'options': options,
      'correctAnswer': correctAnswer,
    });
  }
}
