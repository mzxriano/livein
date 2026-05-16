import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../services/auth_services.dart';
import 'forgot_password_screen.dart';
import 'signup_screen.dart';
import 'choose_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();

  bool _obscurePassword = true;
  bool _isForgotHovered = false;
  bool _isSignUpHovered = false;

  // Loading states para sa interactivity
  bool _isLoadingGoogle = false;
  bool _isLoadingFacebook = false;
  bool _isLoggingIn = false;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  InputDecoration _inputDecoration(String hint) {
    return InputDecoration(
      hintText: hint,
      hintStyle: const TextStyle(
        color: Colors.grey,
        fontSize: 14,
      ),
      filled: true,
      fillColor: Colors.white,
      contentPadding: const EdgeInsets.symmetric(
        horizontal: 18,
        vertical: 14,
      ),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(6),
        borderSide: const BorderSide(
          color: Colors.black54,
          width: 1,
        ),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(6),
        borderSide: const BorderSide(
          color: Colors.black54,
          width: 1,
        ),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(6),
        borderSide: const BorderSide(
          color: Color(0xFF4A84B3),
          width: 1.2,
        ),
      ),
    );
  }

  // TOTOONG FIREBASE LOGIN LOGIC
  Future<void> _login() async {
    final email = _emailController.text.trim();
    final password = _passwordController.text.trim();

    if (email.isEmpty || password.isEmpty) {
      _showError('Mangyaring ilagay ang iyong email at password');
      return;
    }

    setState(() => _isLoggingIn = true);

    try {
      await AuthService.signInWithEmail(email, password);

      if (!mounted) return;
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => const ChooseScreen()),
      );
    } on FirebaseAuthException catch (e) {
      String message = 'Nagkaroon ng error sa pag-login.';
      if (e.code == 'user-not-found') {
        message = 'Walang account na nakarehistro sa email na ito.';
      } else if (e.code == 'wrong-password') {
        message = 'Maling password ang iyong nilagay.';
      } else if (e.code == 'invalid-email') {
        message = 'Hindi wasto ang format ng iyong email.';
      }
      _showError(message);
    } catch (e) {
      _showError('Error: ${e.toString()}');
    } finally {
      if (mounted) setState(() => _isLoggingIn = false);
    }
  }

  // GOOGLE LOGIN (Firebase Ready Structure)
  Future<void> _googleLogin() async {
    setState(() => _isLoadingGoogle = true);

    try {
      final credential = await AuthService.signInWithGoogle();
      if (credential == null) {
        return;
      }

      if (!mounted) return;
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => const ChooseScreen()),
      );
    } catch (e) {
      final message = e is FirebaseAuthException
          ? 'Google login failed: ${e.code}'
          : 'Google login failed: $e';
      _showError(message);
    } finally {
      if (mounted) setState(() => _isLoadingGoogle = false);
    }
  }

  // FACEBOOK LOGIN (Firebase Ready Structure)
  Future<void> _facebookLogin() async {
    setState(() => _isLoadingFacebook = true);

    try {
      final credential = await AuthService.signInWithFacebook();
      if (credential == null) {
        return;
      }

      if (!mounted) return;
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => const ChooseScreen()),
      );
    } catch (e) {
      final message = e is FirebaseAuthException
          ? 'Facebook login failed: ${e.code}'
          : 'Facebook login failed: $e';
      _showError(message);
    } finally {
      if (mounted) setState(() => _isLoadingFacebook = false);
    }
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.redAccent,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F4F4),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 22),
            child: Column(
              children: [
                const SizedBox(height: 28),
                Image.asset(
                  'assets/images/LIVEIN_LOGO.png',
                  height: 110,
                  fit: BoxFit.contain,
                  errorBuilder: (context, error, stackTrace) {
                    return const Icon(
                      Icons.home_work_rounded,
                      size: 90,
                      color: Colors.cyan,
                    );
                  },
                ),
                const SizedBox(height: 12),
                const Text(
                  'Maligayang Pagdating sa LiveIn',
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                    color: Colors.black,
                  ),
                ),
                const SizedBox(height: 6),
                const Text(
                  'Hanapin ang iyong susunod na tahanan',
                  style: TextStyle(
                    fontSize: 15,
                    color: Colors.grey,
                    fontWeight: FontWeight.w400,
                  ),
                ),
                const SizedBox(height: 52),
                TextField(
                  controller: _emailController,
                  decoration: _inputDecoration('Email o Telepono'),
                ),
                const SizedBox(height: 14),
                TextField(
                  controller: _passwordController,
                  obscureText: _obscurePassword,
                  decoration: _inputDecoration('Password').copyWith(
                    suffixIcon: IconButton(
                      icon: Icon(
                        _obscurePassword
                            ? Icons.visibility_off
                            : Icons.visibility,
                        size: 20,
                        color: Colors.grey[700],
                      ),
                      onPressed: () {
                        setState(() {
                          _obscurePassword = !_obscurePassword;
                        });
                      },
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                Align(
                  alignment: Alignment.centerRight,
                  child: MouseRegion(
                    cursor: SystemMouseCursors.click,
                    onEnter: (_) => setState(() => _isForgotHovered = true),
                    onExit: (_) => setState(() => _isForgotHovered = false),
                    child: InkWell(
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const ForgotPasswordScreen(),
                          ),
                        );
                      },
                      child: AnimatedDefaultTextStyle(
                        duration: const Duration(milliseconds: 180),
                        style: TextStyle(
                          fontSize: 13,
                          color: _isForgotHovered ? Colors.red : Colors.black87,
                          decoration: TextDecoration.underline,
                        ),
                        child: const Text('nakalimutan ang password?'),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                SizedBox(
                  width: 175,
                  height: 42,
                  child: ElevatedButton(
                    onPressed:
                        (_isLoggingIn || _isLoadingGoogle || _isLoadingFacebook)
                            ? null
                            : _login,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF4A84B3),
                      elevation: 4,
                      shadowColor: Colors.black26,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                    child: _isLoggingIn
                        ? const SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(
                                strokeWidth: 2, color: Colors.white))
                        : const Text(
                            'LOG IN',
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.white,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                  ),
                ),
                const SizedBox(height: 26),
                Row(
                  children: [
                    const Expanded(child: Divider()),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 10),
                      child: Text(
                        'o kaya',
                        style: TextStyle(
                          color: Colors.grey[800],
                          fontSize: 13,
                        ),
                      ),
                    ),
                    const Expanded(child: Divider()),
                  ],
                ),
                const SizedBox(height: 18),

                // --- GOOGLE LOGIN BUTTON ---
                SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: ElevatedButton(
                    onPressed:
                        (_isLoggingIn || _isLoadingGoogle || _isLoadingFacebook)
                            ? null
                            : _googleLogin,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.white,
                      foregroundColor: Colors.black,
                      elevation: 1,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                        side: BorderSide(color: Colors.grey.shade300),
                      ),
                    ),
                    child: _isLoadingGoogle
                        ? const SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(
                                strokeWidth: 2, color: Colors.blue))
                        : Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Image.asset(
                                'assets/images/google_icon.png',
                                height: 20,
                                width: 20,
                                errorBuilder: (context, error, stackTrace) {
                                  return const Icon(Icons.g_mobiledata,
                                      size: 28, color: Colors.blue);
                                },
                              ),
                              const SizedBox(width: 12),
                              const Text(
                                'Magpatuloy gamit ang Google',
                                style: TextStyle(
                                    fontSize: 15, fontWeight: FontWeight.w500),
                              ),
                            ],
                          ),
                  ),
                ),
                const SizedBox(height: 12),

                // --- FACEBOOK LOGIN BUTTON ---
                SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: ElevatedButton(
                    onPressed:
                        (_isLoggingIn || _isLoadingGoogle || _isLoadingFacebook)
                            ? null
                            : _facebookLogin,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF1877F2),
                      foregroundColor: Colors.white,
                      elevation: 1,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    child: _isLoadingFacebook
                        ? const SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(
                                strokeWidth: 2, color: Colors.white))
                        : Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Icon(Icons.facebook,
                                  size: 24, color: Colors.white),
                              const SizedBox(width: 12),
                              const Text(
                                'Magpatuloy gamit ang Facebook',
                                style: TextStyle(
                                    fontSize: 15, fontWeight: FontWeight.w500),
                              ),
                            ],
                          ),
                  ),
                ),
                const SizedBox(height: 20),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Text(
                      "Wala pang account? ",
                      style: TextStyle(fontSize: 14),
                    ),
                    MouseRegion(
                      cursor: SystemMouseCursors.click,
                      onEnter: (_) => setState(() => _isSignUpHovered = true),
                      onExit: (_) => setState(() => _isSignUpHovered = false),
                      child: InkWell(
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                                builder: (context) => const SignupScreen()),
                          );
                        },
                        child: AnimatedDefaultTextStyle(
                          duration: const Duration(milliseconds: 180),
                          style: TextStyle(
                            fontSize: 14,
                            color: _isSignUpHovered ? Colors.red : Colors.blue,
                            fontWeight: FontWeight.w600,
                          ),
                          child: const Text('Mag-Sign Up'),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
