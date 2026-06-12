import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../core/theme/app_colors.dart';
import '../../services/auth_service.dart';
import '../../widgets/bs_button.dart';
import '../../widgets/bs_input.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  final _authService = AuthService();
  bool _isLoading = false;
  bool _isPasswordObscured = true;
  bool _isConfirmPasswordObscured = true;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  Future<void> _register() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isLoading = true);

    try {
      await _authService.register(
        _nameController.text.trim(),
        _emailController.text.trim(),
        _passwordController.text.trim(),
      );
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Row(
              children: [
                Icon(Icons.check_circle_rounded,
                    color: AppColors.success, size: 20),
                SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'Registrasi berhasil! Selamat datang.',
                    style: TextStyle(
                        color: AppColors.textPrimary,
                        fontWeight: FontWeight.w500),
                  ),
                ),
              ],
            ),
            backgroundColor: Colors.white,
            behavior: SnackBarBehavior.floating,
            elevation: 4,
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          ),
        );
        context.go('/user');
      }
    } catch (e) {
      if (mounted) {
        String errorMsg = e.toString();
        // Clean error messages from Supabase exceptions if they start with exception type
        if (errorMsg.contains('AuthException:')) {
          errorMsg = errorMsg.replaceAll('AuthException:', '').trim();
        } else if (errorMsg.contains('Exception:')) {
          errorMsg = errorMsg.replaceAll('Exception:', '').trim();
        }

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Row(
              children: [
                const Icon(Icons.error_rounded,
                    color: AppColors.error, size: 20),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'Registrasi gagal: $errorMsg',
                    style: const TextStyle(
                        color: AppColors.textPrimary,
                        fontWeight: FontWeight.w500),
                  ),
                ),
              ],
            ),
            backgroundColor: Colors.white,
            behavior: SnackBarBehavior.floating,
            elevation: 4,
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    return Scaffold(
      backgroundColor: AppColors.background,
      resizeToAvoidBottomInset: true,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.fromLTRB(size.width * 0.06, size.height * 0.01,
              size.width * 0.06, size.height * 0.05),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Header Custom (seperti di Cart Screen)
                Padding(
                  padding: EdgeInsets.only(
                      top: size.height * 0.02, bottom: size.height * 0.02),
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      Align(
                        alignment: Alignment.centerLeft,
                        child: GestureDetector(
                          onTap: () => context.pop(),
                          child: Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              shape: BoxShape.circle,
                              boxShadow: [
                                BoxShadow(
                                  // ignore: deprecated_member_use
                                  color: Colors.black.withOpacity(0.04),
                                  blurRadius: 10,
                                  offset: const Offset(0, 4),
                                ),
                              ],
                            ),
                            child: const Icon(Icons.arrow_back_rounded,
                                size: 22, color: AppColors.textPrimary),
                          ),
                        ),
                      ),
                      Text(
                        'Buat Akun Baru',
                        textAlign: TextAlign.center,
                        style:
                            Theme.of(context).textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 18,
                                  color: AppColors.textPrimary,
                                ),
                      ),
                    ],
                  ),
                ),
                const Text(
                  'Bergabunglah bersama komunitas Kicau Mania',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 13,
                    color: AppColors.textSecondary,
                  ),
                ),
                SizedBox(height: size.height * 0.02),

                // Form
                _buildLabel('Nama Lengkap'),
                BSInput(
                  label: '',
                  controller: _nameController,
                  hintText: 'John Doe',
                  prefixIcon:
                      const Icon(Icons.person_outline_rounded, size: 20),
                  validator: (v) => v!.isEmpty ? 'Wajib diisi' : null,
                ),
                SizedBox(height: size.height * 0.02),
                _buildLabel('Email'),
                BSInput(
                  label: '',
                  controller: _emailController,
                  keyboardType: TextInputType.emailAddress,
                  hintText: 'nama@email.com',
                  prefixIcon: const Icon(Icons.email_outlined, size: 20),
                  validator: (v) =>
                      v!.contains('@') ? null : 'Email tidak valid',
                ),
                SizedBox(height: size.height * 0.02),
                _buildLabel('Kata Sandi'),
                BSInput(
                  label: '',
                  controller: _passwordController,
                  obscureText: _isPasswordObscured,
                  hintText: '••••••••',
                  prefixIcon: const Icon(Icons.lock_outline_rounded, size: 20),
                  suffixIcon: IconButton(
                    icon: Icon(
                        _isPasswordObscured
                            ? Icons.visibility_off
                            : Icons.visibility,
                        size: 20),
                    onPressed: () => setState(
                        () => _isPasswordObscured = !_isPasswordObscured),
                  ),
                  validator: (v) =>
                      (v?.length ?? 0) >= 6 ? null : 'Minimal 6 karakter',
                ),
                SizedBox(height: size.height * 0.02),
                _buildLabel('Konfirmasi Kata Sandi'),
                BSInput(
                  label: '',
                  controller: _confirmPasswordController,
                  obscureText: _isConfirmPasswordObscured,
                  hintText: '••••••••',
                  prefixIcon: const Icon(Icons.lock_outline_rounded, size: 20),
                  suffixIcon: IconButton(
                    icon: Icon(
                        _isConfirmPasswordObscured
                            ? Icons.visibility_off
                            : Icons.visibility,
                        size: 20),
                    onPressed: () => setState(() => _isConfirmPasswordObscured =
                        !_isConfirmPasswordObscured),
                  ),
                  validator: (v) => v == _passwordController.text
                      ? null
                      : 'Password tidak cocok',
                ),
                SizedBox(height: size.height * 0.04),
                BSButton(
                  label: 'Daftar Sekarang',
                  onPressed: _register,
                  isLoading: _isLoading,
                ),
                SizedBox(height: size.height * 0.02),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Text('Sudah punya akun? ',
                        style: TextStyle(color: AppColors.textSecondary)),
                    GestureDetector(
                      onTap: () => context.pop(),
                      child: const Text('Masuk',
                          style: TextStyle(
                              color: AppColors.primary,
                              fontWeight: FontWeight.bold)),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildLabel(String label) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8.0, left: 4),
      child: Text(
        label,
        style: const TextStyle(
            fontWeight: FontWeight.w600, color: AppColors.textPrimary),
      ),
    );
  }
}
