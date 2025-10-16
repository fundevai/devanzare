import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  bool _isPasswordVisible = false;
  bool _isLoading = false;

  // Culori principale inspirate din app
  final Color _primary = const Color(0xFF4F46E5);
  final Color _background = const Color(0xFFF9FAFB);
  final Color _textPrimary = const Color(0xFF1F2937);
  final Color _textSecondary = const Color(0xFF6B7280);

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _onLogin() async {
    final isValid = _formKey.currentState?.validate() ?? false;
    if (!isValid) return;
    setState(() => _isLoading = true);
    await Future.delayed(const Duration(milliseconds: 900));
    if (mounted) setState(() => _isLoading = false);
    // Aici se va conecta logica reală de autentificare (API / Firebase etc.)
    if (!mounted) return;
    Provider.of<AuthProvider>(context, listen: false).login();
    Navigator.of(context).maybePop();
  }

  Widget _buildLogo() {
    return RichText(
      text: TextSpan(
        style: TextStyle(
          fontSize: 28,
          fontWeight: FontWeight.w800,
          letterSpacing: 0.2,
        ),
        children: [
          TextSpan(text: 'de-', style: TextStyle(color: _primary)),
          TextSpan(text: 'Vanzare', style: TextStyle(color: _primary)),
          TextSpan(text: '.ro', style: TextStyle(color: _primary.withOpacity(0.7), fontWeight: FontWeight.w700)),
        ],
      ),
    );
  }

  InputDecoration _inputDecoration(String label, {Widget? suffixIcon}) {
    return InputDecoration(
      labelText: label,
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: _primary, width: 2),
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      suffixIcon: suffixIcon,
    );
  }

  Widget _buildSocialButton({
    required String label,
    required IconData icon,
    required VoidCallback onPressed,
    Color? color,
    Color? foregroundColor,
  }) {
    return SizedBox(
      width: double.infinity,
      child: OutlinedButton.icon(
        onPressed: onPressed,
        icon: Icon(icon, color: foregroundColor ?? _textPrimary),
        label: Text(label),
        style: OutlinedButton.styleFrom(
          padding: const EdgeInsets.symmetric(vertical: 14),
          foregroundColor: foregroundColor ?? _textPrimary,
          side: BorderSide(color: (color ?? _textSecondary).withOpacity(0.3)),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _background,
      appBar: AppBar(
        backgroundColor: _background,
        elevation: 0,
      ),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                const SizedBox(height: 8),
                _buildLogo(),
                const SizedBox(height: 8),
                Text(
                  'Intră în cont pentru a continua',
                  style: TextStyle(color: _textSecondary),
                ),
                const SizedBox(height: 20),
                Card(
                  elevation: 0,
                  color: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Form(
                      key: _formKey,
                      child: Column(
                        children: [
                          TextFormField(
                            controller: _emailController,
                            keyboardType: TextInputType.emailAddress,
                            decoration: _inputDecoration('Email'),
                            validator: (value) {
                              final text = value?.trim() ?? '';
                              if (text.isEmpty) return 'Introdu emailul';
                              final emailRegex = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');
                              if (!emailRegex.hasMatch(text)) return 'Email invalid';
                              return null;
                            },
                          ),
                          const SizedBox(height: 12),
                          TextFormField(
                            controller: _passwordController,
                            obscureText: !_isPasswordVisible,
                            decoration: _inputDecoration(
                              'Parola',
                              suffixIcon: IconButton(
                                onPressed: () => setState(() => _isPasswordVisible = !_isPasswordVisible),
                                icon: Icon(_isPasswordVisible ? Icons.visibility_off : Icons.visibility),
                              ),
                            ),
                            validator: (value) {
                              final text = value ?? '';
                              if (text.isEmpty) return 'Introdu parola';
                              if (text.length < 6) return 'Minim 6 caractere';
                              return null;
                            },
                          ),
                          const SizedBox(height: 8),
                          Align(
                            alignment: Alignment.centerRight,
                            child: TextButton(
                              onPressed: () {},
                              child: const Text('Am uitat parola'),
                            ),
                          ),
                          const SizedBox(height: 4),
                          SizedBox(
                            width: double.infinity,
                            child: ElevatedButton(
                              onPressed: _isLoading ? null : _onLogin,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: _primary,
                                foregroundColor: Colors.white,
                                padding: const EdgeInsets.symmetric(vertical: 14),
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                              ),
                              child: _isLoading
                                  ? const SizedBox(
                                      height: 20,
                                      width: 20,
                                      child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                                    )
                                  : const Text('Autentificare'),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(child: Container(height: 1, color: Colors.black.withOpacity(0.08))),
                    const Padding(
                      padding: EdgeInsets.symmetric(horizontal: 12),
                      child: Text('sau', style: TextStyle(fontWeight: FontWeight.w600)),
                    ),
                    Expanded(child: Container(height: 1, color: Colors.black.withOpacity(0.08))),
                  ],
                ),
                const SizedBox(height: 16),
                _buildSocialButton(
                  label: 'Continuă cu Google',
                  icon: Icons.g_mobiledata,
                  onPressed: () {},
                  foregroundColor: _textPrimary,
                ),
                const SizedBox(height: 10),
                _buildSocialButton(
                  label: 'Continuă cu Facebook',
                  icon: Icons.facebook,
                  onPressed: () {},
                  foregroundColor: const Color(0xFF1877F2),
                  color: const Color(0xFF1877F2),
                ),
                const SizedBox(height: 10),
                _buildSocialButton(
                  label: 'Continuă cu Apple',
                  icon: Icons.apple,
                  onPressed: () {},
                  foregroundColor: Colors.black,
                  color: Colors.black,
                ),
                const SizedBox(height: 16),
                Wrap(
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Text('Nu ai cont? ', style: TextStyle(color: _textSecondary)),
                    GestureDetector(
                      onTap: () {},
                      child: Text(
                        'Înregistrează-te',
                        style: TextStyle(color: _primary, fontWeight: FontWeight.w700),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),
              ],
            ),
          ),
        ),
      ),
    );
  }
}


