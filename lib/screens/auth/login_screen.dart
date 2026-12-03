
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../shell/main_shell.dart';
import '../../providers/auth_provider.dart';
import '../../services/api_exception.dart';
import '../../widgets/app_snackbar.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  bool isLogin = true;
  bool isLoading = false;
  bool obscurePassword = true;
  bool obscureConfirmPassword = true;

  final _loginEmail = TextEditingController();
  final _loginPassword = TextEditingController();

  final _registerName = TextEditingController();
  final _registerEmail = TextEditingController();
  final _registerPassword = TextEditingController();
  final _confirmPassword = TextEditingController();

  @override
  void dispose() {
    _loginEmail.dispose();
    _loginPassword.dispose();
    _registerName.dispose();
    _registerEmail.dispose();
    _registerPassword.dispose();
    _confirmPassword.dispose();
    super.dispose();
  }

  Future<void> _submitLogin() async {
    if (_loginEmail.text.trim().isEmpty ||
        _loginPassword.text.isEmpty) {
      showSnack(context, 'Email dan password wajib diisi.', error: true);
      return;
    }

    setState(() => isLoading = true);

    try {
      final auth = context.read<AuthProvider>();

      await auth.login(
        _loginEmail.text.trim(),
        _loginPassword.text,
      );

      if (!mounted) return;

      if (auth.isLoggedIn) {
        Navigator.of(context, rootNavigator: true).pushAndRemoveUntil(
          MaterialPageRoute(
            builder: (_) => const MainShell(),
          ),
          (route) => false,
        );
      } else {
        showSnack(
          context,
          'Login belum berhasil. Periksa kembali data akun.',
          error: true,
        );
      }
    } on ApiException catch (e) {
      if (mounted) {
        showSnack(context, e.message, error: true);
      }
    } catch (e) {
      debugPrint('LOGIN ERROR: $e');

      if (mounted) {
        showSnack(context, 'Terjadi kesalahan: $e', error: true);
      }
    } finally {
      if (mounted) {
        setState(() => isLoading = false);
      }
    }
  }

  Future<void> _submitRegister() async {
    if (_registerName.text.trim().isEmpty ||
        _registerEmail.text.trim().isEmpty ||
        _registerPassword.text.isEmpty ||
        _confirmPassword.text.isEmpty) {
      showSnack(context, 'Semua kolom wajib diisi.', error: true);
      return;
    }

    if (!_registerEmail.text.trim().contains('@')) {
      showSnack(context, 'Format email tidak valid.', error: true);
      return;
    }

    if (_registerPassword.text.length < 6) {
      showSnack(context, 'Password minimal 6 karakter.', error: true);
      return;
    }

    if (_registerPassword.text != _confirmPassword.text) {
      showSnack(context, 'Konfirmasi password tidak sama.', error: true);
      return;
    }

    setState(() => isLoading = true);

    try {
      await context.read<AuthProvider>().register(
            _registerName.text.trim(),
            _registerEmail.text.trim(),
            _registerPassword.text,
          );

      if (mounted) {
        showSnack(context, 'Registrasi berhasil. Silakan login.');

        setState(() {
          isLogin = true;
          _loginEmail.text = _registerEmail.text.trim();
          _loginPassword.clear();
        });
      }
    } on ApiException catch (e) {
      if (mounted) {
        showSnack(context, e.message, error: true);
      }
    } catch (e) {
      debugPrint('REGISTER ERROR: $e');

      if (mounted) {
        showSnack(context, 'Terjadi kesalahan: $e', error: true);
      }
    } finally {
      if (mounted) {
        setState(() => isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFFE9D9),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(
              horizontal: 24,
              vertical: 20,
            ),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 430),
              child: Column(
                children: [
                  _fruitHeader(),
                  const SizedBox(height: 12),
                  Text(
                    isLogin ? 'Welcome Back!' : 'Create Account',
                    style: const TextStyle(
                      fontSize: 29,
                      fontWeight: FontWeight.w800,
                      color: Color(0xFF344D38),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    isLogin
                        ? 'Masuk dan temukan buah favoritmu.'
                        : 'Daftar untuk mulai belanja buah segar.',
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 14,
                      color: Color(0xFF78866B),
                    ),
                  ),
                  const SizedBox(height: 25),
                  _authCard(),
                  const SizedBox(height: 22),
                  const Text(
                    'FRESHORA  •  FRESH EVERY DAY',
                    style: TextStyle(
                      fontSize: 11,
                      letterSpacing: 2,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF78866B),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _authCard() {
    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(28),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFFB97850).withOpacity(0.12),
            blurRadius: 25,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            padding: const EdgeInsets.all(5),
            decoration: BoxDecoration(
              color: const Color(0xFFFFF1E8),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(
              children: [
                Expanded(child: _tabButton('Log In', isLogin)),
                Expanded(child: _tabButton('Sign Up', !isLogin)),
              ],
            ),
          ),
          const SizedBox(height: 25),
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 250),
            child: isLogin ? _loginFields() : _registerFields(),
          ),
        ],
      ),
    );
  }

  Widget _tabButton(String title, bool selected) {
    return GestureDetector(
      onTap: isLoading
          ? null
          : () {
              setState(() {
                isLogin = title == 'Log In';
              });
            },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(vertical: 13),
        decoration: BoxDecoration(
          color: selected ? const Color(0xFFE97835) : Colors.transparent,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Text(
          title,
          textAlign: TextAlign.center,
          style: TextStyle(
            color: selected ? Colors.white : const Color(0xFF78866B),
            fontWeight: FontWeight.w700,
            fontSize: 14,
          ),
        ),
      ),
    );
  }

  Widget _loginFields() {
    return Column(
      key: const ValueKey('login'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _label('Email'),
        const SizedBox(height: 8),
        _field(
          controller: _loginEmail,
          hint: 'Masukkan email',
          icon: Icons.email_outlined,
          keyboardType: TextInputType.emailAddress,
        ),
        const SizedBox(height: 18),
        _label('Password'),
        const SizedBox(height: 8),
        _field(
          controller: _loginPassword,
          hint: 'Masukkan password',
          icon: Icons.lock_outline,
          obscure: obscurePassword,
          suffix: IconButton(
            onPressed: () {
              setState(() => obscurePassword = !obscurePassword);
            },
            icon: Icon(
              obscurePassword
                  ? Icons.visibility_off_outlined
                  : Icons.visibility_outlined,
              color: const Color(0xFF9A9A8A),
              size: 20,
            ),
          ),
        ),
        const SizedBox(height: 26),
        _mainButton('Log In', _submitLogin),
        const SizedBox(height: 17),
        Center(
          child: GestureDetector(
            onTap: () {
              setState(() => isLogin = false);
            },
            child: const Text.rich(
              TextSpan(
                text: "Don't have an account? ",
                style: TextStyle(color: Color(0xFF78866B)),
                children: [
                  TextSpan(
                    text: 'Sign Up',
                    style: TextStyle(
                      color: Color(0xFFE97835),
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _registerFields() {
    return Column(
      key: const ValueKey('register'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _label('Nama Lengkap'),
        const SizedBox(height: 8),
        _field(
          controller: _registerName,
          hint: 'Masukkan nama lengkap',
          icon: Icons.person_outline,
        ),
        const SizedBox(height: 16),
        _label('Email'),
        const SizedBox(height: 8),
        _field(
          controller: _registerEmail,
          hint: 'Masukkan email',
          icon: Icons.email_outlined,
          keyboardType: TextInputType.emailAddress,
        ),
        const SizedBox(height: 16),
        _label('Password'),
        const SizedBox(height: 8),
        _field(
          controller: _registerPassword,
          hint: 'Buat password',
          icon: Icons.lock_outline,
          obscure: obscurePassword,
          suffix: IconButton(
            onPressed: () {
              setState(() => obscurePassword = !obscurePassword);
            },
            icon: Icon(
              obscurePassword
                  ? Icons.visibility_off_outlined
                  : Icons.visibility_outlined,
              color: const Color(0xFF9A9A8A),
              size: 20,
            ),
          ),
        ),
        const SizedBox(height: 16),
        _label('Konfirmasi Password'),
        const SizedBox(height: 8),
        _field(
          controller: _confirmPassword,
          hint: 'Ulangi password',
          icon: Icons.lock_outline,
          obscure: obscureConfirmPassword,
          suffix: IconButton(
            onPressed: () {
              setState(() {
                obscureConfirmPassword = !obscureConfirmPassword;
              });
            },
            icon: Icon(
              obscureConfirmPassword
                  ? Icons.visibility_off_outlined
                  : Icons.visibility_outlined,
              color: const Color(0xFF9A9A8A),
              size: 20,
            ),
          ),
        ),
        const SizedBox(height: 24),
        _mainButton('Create Account', _submitRegister),
        const SizedBox(height: 17),
        Center(
          child: GestureDetector(
            onTap: () {
              setState(() => isLogin = true);
            },
            child: const Text.rich(
              TextSpan(
                text: 'Sudah punya akun? ',
                style: TextStyle(color: Color(0xFF78866B)),
                children: [
                  TextSpan(
                    text: 'Log In',
                    style: TextStyle(
                      color: Color(0xFFE97835),
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _label(String text) {
    return Text(
      text,
      style: const TextStyle(
        fontSize: 13,
        fontWeight: FontWeight.w700,
        color: Color(0xFF344D38),
      ),
    );
  }

  Widget _field({
    required TextEditingController controller,
    required String hint,
    required IconData icon,
    bool obscure = false,
    Widget? suffix,
    TextInputType? keyboardType,
  }) {
    return TextField(
      controller: controller,
      obscureText: obscure,
      keyboardType: keyboardType,
      style: const TextStyle(
        color: Color(0xFF344D38),
        fontSize: 14,
      ),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: const TextStyle(
          color: Color(0xFFB4B5A9),
          fontSize: 13,
        ),
        prefixIcon: Icon(
          icon,
          color: const Color(0xFFE97835),
          size: 20,
        ),
        suffixIcon: suffix,
        filled: true,
        fillColor: const Color(0xFFFFFAF6),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 15,
          vertical: 16,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: Color(0xFFF2E6DC)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: Color(0xFFF2E6DC)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(
            color: Color(0xFFE97835),
            width: 1.5,
          ),
        ),
      ),
    );
  }

  Widget _mainButton(String text, VoidCallback onPressed) {
    return SizedBox(
      height: 52,
      child: ElevatedButton(
        onPressed: isLoading ? null : onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFFE97835),
          disabledBackgroundColor: const Color(0xFFE9A77E),
          foregroundColor: Colors.white,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(15),
          ),
        ),
        child: isLoading
            ? const SizedBox(
                width: 22,
                height: 22,
                child: CircularProgressIndicator(
                  strokeWidth: 2.5,
                  color: Colors.white,
                ),
              )
            : Text(
                text,
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w800,
                ),
              ),
      ),
    );
  }

  Widget _fruitHeader() {
    return SizedBox(
      height: 175,
      child: Stack(
        alignment: Alignment.center,
        clipBehavior: Clip.none,
        children: [
          Positioned(
            top: 18,
            left: 55,
            child: _bubble(75, const Color(0xFFFFD5B8)),
          ),
          Positioned(
            top: 7,
            right: 65,
            child: _bubble(55, const Color(0xFFE4EBCF)),
          ),
          Positioned(
            bottom: 5,
            right: 75,
            child: _bubble(65, const Color(0xFFFFDCC5)),
          ),
          Positioned(top: 22, left: 76, child: _fruit('🍊', 42)),
          Positioned(top: 10, right: 78, child: _fruit('🍓', 39)),
          Positioned(bottom: 12, left: 112, child: _fruit('🍇', 37)),
          Positioned(bottom: 7, right: 105, child: _fruit('🍍', 42)),
          Positioned(top: 60, child: _fruit('🍉', 58)),
          Positioned(top: 65, left: 22, child: _fruit('🫐', 27)),
          Positioned(bottom: 5, right: 22, child: _fruit('🍋', 29)),
          Positioned(top: 5, left: 15, child: _fruit('✨', 18)),
          Positioned(top: 28, right: 18, child: _fruit('✨', 16)),
        ],
      ),
    );
  }

  Widget _bubble(double size, Color color) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: color,
        shape: BoxShape.circle,
      ),
    );
  }

  Widget _fruit(String emoji, double size) {
    return Text(
      emoji,
      style: TextStyle(fontSize: size),
    );
  }
}
