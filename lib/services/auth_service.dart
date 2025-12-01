import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/user_model.dart';

class AuthService extends ChangeNotifier {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  UserModel? _currentUser;
  UserModel? get currentUser => _currentUser;

  // REGISTER
  Future<String?> register({
    required String email,
    required String password,
    required String name,
    required String role,
    String? classLevel,
    String? gender,
  }) async {
    try {
      // Buat akun baru di Firebase Auth
      UserCredential credential = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      // Simpan data user di Firestore
      await _firestore.collection('users').doc(credential.user!.uid).set({
        'name': name,
        'email': email,
        'role': role,
        'gender': gender,
        'createdAt': FieldValue.serverTimestamp(),
      });

      return null; // Sukses
    } on FirebaseAuthException catch (e) {
      if (e.code == 'email-already-in-use') {
        return 'Email sudah digunakan';
      } else if (e.code == 'weak-password') {
        return 'Password terlalu lemah';
      }
      return e.message;
    } catch (e) {
      return e.toString();
    }
  }

  // LOGIN
  Future<String?> login(String email, String password) async {
    try {
      UserCredential credential = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );

      // Ambil data user dari Firestore
      final doc =
          await _firestore.collection('users').doc(credential.user!.uid).get();

      if (!doc.exists || doc.data() == null) {
        return 'Data user tidak ditemukan di database.';
      }

      _currentUser = UserModel.fromMap(
        doc.data() as Map<String, dynamic>,
        doc.id,
      );

      notifyListeners();
      return null;
    } on FirebaseAuthException catch (e) {
      switch (e.code) {
        case 'user-not-found':
          return 'Email tidak terdaftar';
        case 'wrong-password':
          return 'Password salah';
        case 'invalid-email':
          return 'Format email tidak valid';
        case 'too-many-requests':
          return 'Terlalu banyak percobaan. Coba beberapa saat lagi.';
        default:
          return 'Login gagal, periksa kembali email dan password.';
      }
    } catch (e) {
      return 'Terjadi kesalahan. Coba lagi.';
    }
  }

  // LOGOUT
  Future<void> logout() async {
    await _auth.signOut();
    _currentUser = null;
    notifyListeners();
  }

  // CHECK USER LOGIN
  Future<bool> checkAuth() async {
    User? user = _auth.currentUser;
    if (user != null) {
      final doc = await _firestore.collection('users').doc(user.uid).get();
      if (doc.exists && doc.data() != null) {
        _currentUser = UserModel.fromMap(
          doc.data() as Map<String, dynamic>,
          doc.id,
        );
        notifyListeners();
        return true;
      }
    }
    return false;
  }

  // REFRESH CURRENT USER DATA
  Future<void> refreshCurrentUser() async {
    User? user = _auth.currentUser;
    if (user != null) {
      final doc = await _firestore.collection('users').doc(user.uid).get();
      if (doc.exists && doc.data() != null) {
        _currentUser = UserModel.fromMap(
          doc.data() as Map<String, dynamic>,
          doc.id,
        );
        notifyListeners();
      }
    }
  }
}
