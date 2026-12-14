import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../data/database_helper.dart';
import '../models/app_user.dart';
import '../repositories/auth_repository.dart';

class AuthViewModel extends ChangeNotifier {
  static const String _sessionEmailKey = 'logged_in_user_email';
  static const String demoDosenEmail = 'dosen.trpl@poliwangi.ac.id';

  final AuthRepository _repository;

  AuthViewModel(this._repository);

  AppUser? _currentUser;
  AppUser? _pendingVerificationUser;
  bool _isLoading = false;
  bool _isInitializing = true;
  String? _errorMessage;

  AppUser? get currentUser => _currentUser;
  AppUser? get pendingVerificationUser => _pendingVerificationUser;
  bool get isAuthenticated =>
      _currentUser != null && _currentUser!.isVerified;
  bool get isLoading => _isLoading;
  bool get isInitializing => _isInitializing;
  String? get errorMessage => _errorMessage;
  String? get pendingVerificationCode =>
      _pendingVerificationUser?.verificationCode;

  Future<void> restoreSession() async {
    _isInitializing = true;
    notifyListeners();

    try {
      final prefs = await SharedPreferences.getInstance();
      final savedEmail = prefs.getString(_sessionEmailKey);
      if (savedEmail != null && savedEmail.isNotEmpty) {
        final user = await _repository.getUserByEmail(savedEmail);
        if (user != null && user.isVerified) {
          _currentUser = user;
        } else {
          await prefs.remove(_sessionEmailKey);
        }
      }
    } catch (_) {
      _currentUser = null;
    } finally {
      _isInitializing = false;
      notifyListeners();
    }
  }

  Future<String?> login({
    required String email,
    required String password,
  }) async {
    final normalizedEmail = email.trim().toLowerCase();
    if (normalizedEmail.isEmpty || !normalizedEmail.contains('@')) {
      return 'Masukkan alamat email yang valid.';
    }
    if (password.isEmpty) {
      return 'Password wajib diisi.';
    }

    _setLoading(true);
    try {
      final user = await _repository.getUserByEmail(normalizedEmail);
      if (user == null ||
          user.passwordHash != DatabaseHelper.hashPassword(password)) {
        return 'Email atau password tidak sesuai.';
      }

      if (!user.isVerified) {
        _pendingVerificationUser = user;
        notifyListeners();
        return 'Akun belum diverifikasi. Masukkan kode verifikasi 6 digit.';
      }

      await _saveSession(user.email);
      _currentUser = user;
      _pendingVerificationUser = null;
      return null;
    } catch (e) {
      return 'Gagal masuk: $e';
    } finally {
      _setLoading(false);
    }
  }

  Future<String?> register({
    required String name,
    required String email,
    required String password,
    String role = 'Mahasiswa',
  }) async {
    final normalizedName = name.trim();
    final normalizedEmail = email.trim().toLowerCase();

    if (normalizedName.isEmpty) {
      return 'Nama lengkap wajib diisi.';
    }
    if (normalizedEmail.isEmpty ||
        !normalizedEmail.contains('@') ||
        !normalizedEmail.contains('.')) {
      return 'Masukkan alamat email yang valid.';
    }
    if (password.length < 6) {
      return 'Password minimal 6 karakter.';
    }

    _setLoading(true);
    try {
      final existing = await _repository.getUserByEmail(normalizedEmail);
      if (existing != null) {
        return 'Email "$normalizedEmail" sudah terdaftar.';
      }

      final code = (100000 + Random().nextInt(900000)).toString();
      final newUser = AppUser(
        name: normalizedName,
        email: normalizedEmail,
        passwordHash: DatabaseHelper.hashPassword(password),
        role: role,
        isVerified: false,
        verificationCode: code,
        authProvider: 'local',
        createdAt: DateTime.now(),
      );

      final id = await _repository.createUser(newUser);
      _pendingVerificationUser = newUser.copyWith(id: id);
      return null;
    } catch (e) {
      return 'Gagal mendaftarkan akun: $e';
    } finally {
      _setLoading(false);
    }
  }

  Future<String?> verifyAccount(String code) async {
    final pending = _pendingVerificationUser;
    if (pending == null) {
      return 'Tidak ada akun yang menunggu verifikasi.';
    }
    if (code.trim() != pending.verificationCode) {
      return 'Kode verifikasi tidak cocok.';
    }

    _setLoading(true);
    try {
      final verified = pending.copyWith(isVerified: true);
      await _repository.updateUser(verified);
      await _saveSession(verified.email);
      _currentUser = verified;
      _pendingVerificationUser = null;
      return null;
    } catch (e) {
      return 'Gagal memverifikasi akun: $e';
    } finally {
      _setLoading(false);
    }
  }

  void cancelPendingVerification() {
    _pendingVerificationUser = null;
    notifyListeners();
  }

  Future<String?> loginAsDemoDosen() async {
    _setLoading(true);
    try {
      var dosen = await _repository.getUserByEmail(demoDosenEmail);
      if (dosen == null) {
        final fallback = AppUser(
          name: 'Dosen Pengampu TRPL',
          email: demoDosenEmail,
          passwordHash: DatabaseHelper.hashPassword('Dosen123!'),
          role: 'Dosen Pengampu',
          isVerified: true,
          verificationCode: '000000',
          authProvider: 'demo_dosen',
          createdAt: DateTime.now(),
        );
        final id = await _repository.createUser(fallback);
        dosen = fallback.copyWith(id: id);
      }

      await _saveSession(dosen.email);
      _currentUser = dosen;
      _pendingVerificationUser = null;
      return null;
    } catch (e) {
      return 'Gagal masuk sebagai akun demo dosen: $e';
    } finally {
      _setLoading(false);
    }
  }

  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_sessionEmailKey);
    _currentUser = null;
    _pendingVerificationUser = null;
    _errorMessage = null;
    notifyListeners();
  }

  Future<void> _saveSession(String email) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_sessionEmailKey, email);
  }

  void _setLoading(bool loading) {
    _isLoading = loading;
    notifyListeners();
  }
}