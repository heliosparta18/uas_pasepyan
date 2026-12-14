import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../viewmodels/auth_viewmodel.dart';
import '../widgets/liquid_glass.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _otpController = TextEditingController();

  bool _isRegisterMode = false;
  bool _obscurePassword = true;
  String? _feedbackMessage;
  bool _isErrorFeedback = false;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _otpController.dispose();
    super.dispose();
  }

  Future<void> _submitAuth() async {
    if (!_formKey.currentState!.validate()) return;

    final authVm = context.read<AuthViewModel>();
    String? error;

    if (_isRegisterMode) {
      error = await authVm.register(
        name: _nameController.text,
        email: _emailController.text,
        password: _passwordController.text,
      );
      if (!mounted) return;
      setState(() {
        _feedbackMessage = error ??
            'Akun dibuat! Masukkan kode verifikasi 6 digit di bawah.';
        _isErrorFeedback = error != null;
      });
      return;
    }

    error = await authVm.login(
      email: _emailController.text,
      password: _passwordController.text,
    );
    if (!mounted) return;
    if (error != null) {
      setState(() {
        _feedbackMessage = error;
        _isErrorFeedback = true;
      });
    }
  }

  Future<void> _submitVerification() async {
    final authVm = context.read<AuthViewModel>();
    final error = await authVm.verifyAccount(_otpController.text);
    if (!mounted) return;
    if (error != null) {
      setState(() {
        _feedbackMessage = error;
        _isErrorFeedback = true;
      });
    }
  }

  Future<void> _loginDemoDosen() async {
    final error = await context.read<AuthViewModel>().loginAsDemoDosen();
    if (!mounted) return;
    if (error != null) {
      setState(() {
        _feedbackMessage = error;
        _isErrorFeedback = true;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final authVm = context.watch<AuthViewModel>();
    final pendingUser = authVm.pendingVerificationUser;

    return LiquidGlassBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 440),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    LiquidGlassContainer(
                      borderRadius: 24,
                      padding: const EdgeInsets.all(24),
                      child: pendingUser != null
                          ? _buildVerificationView(authVm)
                          : _buildAuthForm(authVm),
                    ),
                    const SizedBox(height: 14),
                    _buildDemoDosenCard(authVm),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildAuthForm(AuthViewModel authVm) {
    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Icon(
            Icons.school_rounded,
            size: 42,
            color: Color(0xFF7DD3FC),
          ),
          const SizedBox(height: 10),
          const Text(
            'Pengelola Tugas Kuliah',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w800,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            _isRegisterMode
                ? 'Daftar akun offline baru'
                : 'Masuk untuk mengelola mata kuliah & tugas',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 13,
              color: Colors.white.withValues(alpha: 0.8),
            ),
          ),
          const SizedBox(height: 18),
          Row(
            children: [
              Expanded(
                child: _ModeTabButton(
                  label: 'Masuk',
                  selected: !_isRegisterMode,
                  onTap: () => setState(() {
                    _isRegisterMode = false;
                    _feedbackMessage = null;
                  }),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _ModeTabButton(
                  label: 'Daftar',
                  selected: _isRegisterMode,
                  onTap: () => setState(() {
                    _isRegisterMode = true;
                    _feedbackMessage = null;
                  }),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          if (_feedbackMessage != null) ...[
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: _isErrorFeedback
                    ? const Color(0x66B91C1C)
                    : const Color(0x550284C7),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                  color: _isErrorFeedback
                      ? const Color(0xFFFCA5A5)
                      : const Color(0xFF7DD3FC),
                ),
              ),
              child: Text(
                _feedbackMessage!,
                style: const TextStyle(color: Colors.white, fontSize: 13),
              ),
            ),
            const SizedBox(height: 12),
          ],
          if (_isRegisterMode) ...[
            TextFormField(
              controller: _nameController,
              style: const TextStyle(color: Colors.white),
              textCapitalization: TextCapitalization.words,
              decoration: const InputDecoration(
                labelText: 'Nama Lengkap',
                prefixIcon: Icon(Icons.person_outline, color: Colors.white70),
              ),
              validator: (v) =>
                  (v == null || v.trim().isEmpty) ? 'Nama wajib diisi' : null,
            ),
            const SizedBox(height: 12),
          ],
          TextFormField(
            controller: _emailController,
            style: const TextStyle(color: Colors.white),
            keyboardType: TextInputType.emailAddress,
            decoration: const InputDecoration(
              labelText: 'Email',
              hintText: 'nama@poliwangi.ac.id',
              prefixIcon: Icon(Icons.email_outlined, color: Colors.white70),
            ),
            validator: (v) {
              if (v == null || v.trim().isEmpty || !v.contains('@')) {
                return 'Masukkan email yang valid';
              }
              return null;
            },
          ),
          const SizedBox(height: 12),
          TextFormField(
            controller: _passwordController,
            style: const TextStyle(color: Colors.white),
            obscureText: _obscurePassword,
            decoration: InputDecoration(
              labelText: 'Password',
              prefixIcon: const Icon(Icons.lock_outline, color: Colors.white70),
              suffixIcon: IconButton(
                onPressed: () =>
                    setState(() => _obscurePassword = !_obscurePassword),
                icon: Icon(
                  _obscurePassword
                      ? Icons.visibility_outlined
                      : Icons.visibility_off_outlined,
                  color: Colors.white70,
                ),
              ),
            ),
            validator: (v) {
              if (v == null || v.isEmpty) return 'Password wajib diisi';
              if (_isRegisterMode && v.length < 6) {
                return 'Minimal 6 karakter';
              }
              return null;
            },
          ),
          const SizedBox(height: 18),
          SizedBox(
            height: 48,
            child: FilledButton(
              onPressed: authVm.isLoading ? null : _submitAuth,
              child: Text(
                authVm.isLoading
                    ? 'Memproses...'
                    : (_isRegisterMode ? 'Daftar & Verifikasi' : 'Masuk'),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildVerificationView(AuthViewModel authVm) {
    final code = authVm.pendingVerificationCode ?? '';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Icon(
          Icons.verified_user_outlined,
          size: 42,
          color: Color(0xFF86EFAC),
        ),
        const SizedBox(height: 10),
        const Text(
          'Verifikasi Akun',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w800,
            color: Colors.white,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          'Masukkan kode 6 digit untuk mengaktifkan akun ${authVm.pendingVerificationUser?.email ?? ''}.',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 13,
            color: Colors.white.withValues(alpha: 0.85),
          ),
        ),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: const Color(0x440284C7),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: const Color(0xFF7DD3FC)),
          ),
          child: Text(
            'Simulasi Kode Offline: $code',
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w700,
              letterSpacing: 1.5,
            ),
          ),
        ),
        const SizedBox(height: 14),
        if (_feedbackMessage != null && _isErrorFeedback) ...[
          Text(
            _feedbackMessage!,
            textAlign: TextAlign.center,
            style: const TextStyle(color: Color(0xFFFCA5A5), fontSize: 13),
          ),
          const SizedBox(height: 10),
        ],
        TextField(
          controller: _otpController,
          keyboardType: TextInputType.number,
          maxLength: 6,
          style: const TextStyle(
            color: Colors.white,
            letterSpacing: 4,
            fontWeight: FontWeight.w700,
          ),
          textAlign: TextAlign.center,
          decoration: const InputDecoration(
            labelText: 'Kode Verifikasi',
            counterText: '',
          ),
        ),
        const SizedBox(height: 14),
        SizedBox(
          height: 46,
          child: FilledButton(
            onPressed: authVm.isLoading ? null : _submitVerification,
            child: const Text('Verifikasi & Masuk'),
          ),
        ),
        const SizedBox(height: 8),
        TextButton(
          onPressed: () {
            _otpController.clear();
            setState(() => _feedbackMessage = null);
            authVm.cancelPendingVerification();
          },
          child: const Text(
            'Kembali',
            style: TextStyle(color: Colors.white70),
          ),
        ),
      ],
    );
  }

  Widget _buildDemoDosenCard(AuthViewModel authVm) {
    return LiquidGlassContainer(
      borderRadius: 18,
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text(
            'Akun Demo Dosen (Offline-First)',
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Email: ${AuthViewModel.demoDosenEmail}  •  Pass: Dosen123!',
            style: TextStyle(
              fontSize: 12,
              color: Colors.white.withValues(alpha: 0.8),
            ),
          ),
          const SizedBox(height: 10),
          OutlinedButton.icon(
            style: OutlinedButton.styleFrom(
              foregroundColor: Colors.white,
              side: BorderSide(color: Colors.white.withValues(alpha: 0.4)),
            ),
            onPressed: authVm.isLoading ? null : _loginDemoDosen,
            icon: const Icon(Icons.badge_outlined, size: 18),
            label: const Text('Masuk Akun Demo Dosen'),
          ),
        ],
      ),
    );
  }
}

class _ModeTabButton extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _ModeTabButton({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          color: selected
              ? Colors.white.withValues(alpha: 0.25)
              : Colors.white.withValues(alpha: 0.08),
          border: Border.all(
            color: selected
                ? const Color(0xFF7DD3FC)
                : Colors.white.withValues(alpha: 0.2),
          ),
        ),
        child: Text(
          label,
          textAlign: TextAlign.center,
          style: TextStyle(
            color: Colors.white,
            fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
          ),
        ),
      ),
    );
  }
}