import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tugas_kuliah_app/models/app_user.dart';
import 'package:tugas_kuliah_app/repositories/auth_repository.dart';
import 'package:tugas_kuliah_app/viewmodels/auth_viewmodel.dart';
import 'package:tugas_kuliah_app/views/screens/login_screen.dart';

class _FakeAuthRepository implements AuthRepository {
  final Map<String, AppUser> _usersByEmail = {};
  int _nextId = 1;

  @override
  Future<AppUser?> getUserByEmail(String email) async {
    return _usersByEmail[email.trim().toLowerCase()];
  }

  @override
  Future<int> createUser(AppUser user) async {
    final id = _nextId++;
    _usersByEmail[user.email.toLowerCase()] = user.copyWith(id: id);
    return id;
  }

  @override
  Future<int> updateUser(AppUser user) async {
    _usersByEmail[user.email.toLowerCase()] = user;
    return 1;
  }
}

void main() {
  group('AuthViewModel (Offline-First)', () {
    late _FakeAuthRepository repository;
    late AuthViewModel authVm;

    setUp(() {
      SharedPreferences.setMockInitialValues({});
      repository = _FakeAuthRepository();
      authVm = AuthViewModel(repository);
    });

    tearDown(() => authVm.dispose());

    test('register membuat akun pending dan verifyAccount mengaktifkan sesi', () async {
      final regErr = await authVm.register(
        name: 'Endra Gustin',
        email: 'endra@poliwangi.ac.id',
        password: 'Password123',
      );

      expect(regErr, isNull);
      expect(authVm.isAuthenticated, isFalse);
      expect(authVm.pendingVerificationUser, isNotNull);

      final wrongCodeErr = await authVm.verifyAccount('000000');
      expect(wrongCodeErr, 'Kode verifikasi tidak cocok.');
      expect(authVm.isAuthenticated, isFalse);

      final code = authVm.pendingVerificationCode!;
      final verifyErr = await authVm.verifyAccount(code);
      expect(verifyErr, isNull);
      expect(authVm.isAuthenticated, isTrue);
      expect(authVm.currentUser?.email, 'endra@poliwangi.ac.id');
    });

    test('login memvalidasi password dan restoreSession memulihkan sesi', () async {
      await authVm.register(
        name: 'Mahasiswa Uji',
        email: 'mhs@poliwangi.ac.id',
        password: 'Password123',
      );
      await authVm.verifyAccount(authVm.pendingVerificationCode!);
      await authVm.logout();
      expect(authVm.isAuthenticated, isFalse);

      final badPass = await authVm.login(
        email: 'mhs@poliwangi.ac.id',
        password: 'salah',
      );
      expect(badPass, 'Email atau password tidak sesuai.');

      final ok = await authVm.login(
        email: 'mhs@poliwangi.ac.id',
        password: 'Password123',
      );
      expect(ok, isNull);
      expect(authVm.isAuthenticated, isTrue);

      final restoredVm = AuthViewModel(repository);
      await restoredVm.restoreSession();
      expect(restoredVm.isAuthenticated, isTrue);
      expect(restoredVm.currentUser?.email, 'mhs@poliwangi.ac.id');
      restoredVm.dispose();
    });

    test('loginAsDemoDosen langsung masuk sebagai Dosen Pengampu TRPL', () async {
      final err = await authVm.loginAsDemoDosen();

      expect(err, isNull);
      expect(authVm.isAuthenticated, isTrue);
      expect(authVm.currentUser?.email, AuthViewModel.demoDosenEmail);
      expect(authVm.currentUser?.role, 'Dosen Pengampu');

      await authVm.logout();
      expect(authVm.isAuthenticated, isFalse);
      expect(authVm.currentUser, isNull);
    });
  });

  group('Widget Test LoginScreen', () {
    testWidgets('Tombol Masuk Akun Demo Dosen mengautentikasi pengguna', (tester) async {
      SharedPreferences.setMockInitialValues({});
      final authVm = AuthViewModel(_FakeAuthRepository());

      await tester.pumpWidget(
        ChangeNotifierProvider.value(
          value: authVm,
          child: const MaterialApp(home: LoginScreen()),
        ),
      );

      final demoButton = find.text('Masuk Akun Demo Dosen');
      expect(demoButton, findsOneWidget);

      await tester.ensureVisible(demoButton);
      await tester.tap(demoButton);
      await tester.pump();

      expect(authVm.isAuthenticated, isTrue);
      expect(authVm.currentUser?.email, AuthViewModel.demoDosenEmail);
      authVm.dispose();
    });

    testWidgets('Alur Daftar menampilkan halaman Verifikasi Akun offline', (tester) async {
      SharedPreferences.setMockInitialValues({});
      final authVm = AuthViewModel(_FakeAuthRepository());

      await tester.pumpWidget(
        ChangeNotifierProvider.value(
          value: authVm,
          child: const MaterialApp(home: LoginScreen()),
        ),
      );

      await tester.tap(find.text('Daftar'));
      await tester.pump();

      final fields = find.byType(TextFormField);
      await tester.enterText(fields.at(0), 'Endra Gustin');
      await tester.enterText(fields.at(1), 'endra@poliwangi.ac.id');
      await tester.enterText(fields.at(2), 'Rahasia123');

      final registerBtn = find.text('Daftar & Verifikasi');
      await tester.ensureVisible(registerBtn);
      await tester.tap(registerBtn);
      await tester.pump();

      expect(find.text('Verifikasi Akun'), findsOneWidget);
      expect(find.textContaining('Simulasi Kode Offline:'), findsOneWidget);
      authVm.dispose();
    });
  });
}