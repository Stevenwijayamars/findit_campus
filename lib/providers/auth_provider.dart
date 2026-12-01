import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import '../services/auth_service.dart';

class AuthProvider extends ChangeNotifier {
  final AuthService _service = AuthService();
  bool _loading = false;

  bool get loading => _loading;
  String get uid => _service.currentUser?.uid ?? '';
  String get email => _service.currentUser?.email ?? '';

  String get displayName {
    final u = _service.currentUser;
    if (u == null) return 'Pengguna';
    final n = u.displayName;
    if (n != null && n.isNotEmpty) return n;
    return u.email ?? 'Pengguna';
  }

  Future<String?> register(String name, String email, String password) {
    return _run(() => _service.register(
          name: name,
          email: email,
          password: password,
        ));
  }

  Future<String?> login(String email, String password) {
    return _run(() => _service.login(email: email, password: password));
  }

  Future<void> logout() async {
    await _service.logout();
    notifyListeners();
  }

  /// Mengembalikan null kalau sukses, atau pesan error kalau gagal
  Future<String?> _run(Future<void> Function() action) async {
    _loading = true;
    notifyListeners();
    try {
      await action();
      return null;
    } on FirebaseAuthException catch (e) {
      return _message(e.code);
    } catch (e) {
      return 'Terjadi kesalahan: $e';
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  String _message(String code) {
    switch (code) {
      case 'invalid-email':
        return 'Format email tidak valid';
      case 'user-not-found':
      case 'wrong-password':
      case 'invalid-credential':
        return 'Email atau password salah';
      case 'email-already-in-use':
        return 'Email sudah terdaftar';
      case 'weak-password':
        return 'Password terlalu lemah';
      case 'network-request-failed':
        return 'Tidak ada koneksi internet';
      case 'too-many-requests':
        return 'Terlalu banyak percobaan, coba lagi nanti';
      default:
        return 'Autentikasi gagal ($code)';
    }
  }
}