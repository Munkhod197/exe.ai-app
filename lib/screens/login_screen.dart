import 'package:flutter/material.dart';
import 'dart:ui';
import 'dart:async';
import 'package:provider/provider.dart';
import '../language_provider.dart';
import '../theme_provider.dart'; 
import '../services/auth_service.dart';
import 'chat_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passController = TextEditingController();
  
  bool _isLoginMode = true;
  bool _isLoading = false;
  String? _errorKey;

  void _submit(LanguageProvider lang) async {
    final name = _nameController.text.trim();
    final email = _emailController.text.trim();
    final pass = _passController.text.trim();

    if (email.isEmpty || pass.isEmpty || (!_isLoginMode && name.isEmpty)) {
      setState(() => _errorKey = "fill_all_fields");
      return;
    }

    setState(() {
      _isLoading = true;
      _errorKey = null;
    });

    try {
      final success = await (_isLoginMode
          ? authService.login(email, pass)
          : authService.register(name, email, pass)
      ).timeout(const Duration(seconds: 20));

      if (!mounted) return;
      setState(() => _isLoading = false);

      if (success) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => const ChatScreen()),
        );
      } else {
        setState(() {
          _errorKey = _isLoginMode ? "login_failed" : "email_taken";
        });
      }
    } on TimeoutException catch (_) {
      if (mounted) {
        setState(() {
          _isLoading = false;
          _errorKey = "connection_error";
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isLoading = false;
          _errorKey = "connection_error";
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final lang = Provider.of<LanguageProvider>(context);
    
    return Consumer<ThemeProvider>(
      builder: (context, theme, child) {
        return Scaffold(
          backgroundColor: const Color(0xFF030306),
          body: Stack(
            children: [
              Positioned(
                top: -100,
                left: -50,
                child: _buildBlurCircle(theme.accentColor.withOpacity(0.15), 300),
              ),
              Positioned(
                bottom: -50,
                right: -50,
                child: _buildBlurCircle(theme.accentColor.withOpacity(0.1), 350),
              ),

              Center(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(horizontal: 28),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      _buildLogo(theme),
                      const SizedBox(height: 40),

                      ClipRRect(
                        borderRadius: BorderRadius.circular(32),
                        child: BackdropFilter(
                          filter: ImageFilter.blur(sigmaX: 15, sigmaY: 15),
                          child: Container(
                            padding: const EdgeInsets.all(24),
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.03),
                              borderRadius: BorderRadius.circular(32),
                              border: Border.all(color: theme.accentColor.withOpacity(0.15)),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  _isLoginMode ? (lang.t("welcome_back") ?? "Welcome Back") : (lang.t("create_acc") ?? "Create Account"),
                                  style: const TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold, letterSpacing: 0.5),
                                ),
                                const SizedBox(height: 30),
                                
                                if (!_isLoginMode) ...[
                                  _buildTextField(
                                    theme: theme,
                                    controller: _nameController,
                                    label: lang.t("name") ?? "Full Name",
                                    icon: Icons.person_outline_rounded,
                                  ),
                                  const SizedBox(height: 16),
                                ],

                                _buildTextField(
                                  theme: theme,
                                  controller: _emailController,
                                  label: lang.t("email") ?? "Email Address",
                                  icon: Icons.alternate_email_rounded,
                                  keyboardType: TextInputType.emailAddress,
                                ),
                                const SizedBox(height: 16),
                                _buildTextField(
                                  theme: theme,
                                  controller: _passController,
                                  label: lang.t("password") ?? "Password",
                                  icon: Icons.lock_person_outlined,
                                  isObscure: true,
                                ),

                                if (_errorKey != null) _buildError(lang.t(_errorKey!) ?? "System Error"),
                                
                                const SizedBox(height: 30),
                                _buildSubmitButton(lang, theme),
                              ],
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 24),
                      _buildToggleButton(lang, theme),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      }
    );
  }


  Widget _buildLogo(ThemeProvider theme) {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [theme.accentColor, theme.accentColor.withOpacity(0.5)]
            ),
            boxShadow: [
              BoxShadow(
                color: theme.accentColor.withOpacity(0.4), 
                blurRadius: 25, 
                spreadRadius: 2
              )
            ],
          ),
          child: const Icon(Icons.bolt_rounded, color: Colors.white, size: 40),
        ),
        const SizedBox(height: 20),
        const Text(
          "EXE.AI", 
          style: TextStyle(
            color: Colors.white, 
            fontSize: 32, 
            fontWeight: FontWeight.w900, 
            letterSpacing: 6
          )
        ),
      ],
    );
  }

  Widget _buildTextField({
    required ThemeProvider theme,
    required TextEditingController controller, 
    required String label, 
    required IconData icon, 
    bool isObscure = false, 
    TextInputType? keyboardType
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.05), 
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withOpacity(0.08)),
      ),
      child: TextField(
        controller: controller,
        obscureText: isObscure,
        keyboardType: keyboardType,
        cursorColor: theme.accentColor,
        style: const TextStyle(color: Colors.white),
        decoration: InputDecoration(
          prefixIcon: Icon(icon, color: theme.accentColor.withOpacity(0.6), size: 20),
          labelText: label,
          labelStyle: const TextStyle(color: Colors.white38, fontSize: 14),
          border: InputBorder.none,
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: BorderSide(color: theme.accentColor.withOpacity(0.5), width: 1.5),
          ),
          contentPadding: const EdgeInsets.symmetric(vertical: 18, horizontal: 20),
        ),
      ),
    );
  }

  Widget _buildSubmitButton(LanguageProvider lang, ThemeProvider theme) {
    return GestureDetector(
      onTap: _isLoading ? null : () => _submit(lang),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        height: 55,
        width: double.infinity,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [theme.accentColor, theme.accentColor.withOpacity(0.75)]
          ),
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: theme.accentColor.withOpacity(0.3), 
              blurRadius: 12, 
              offset: const Offset(0, 6)
            )
          ],
        ),
        child: Center(
          child: _isLoading
              ? const SizedBox(
                  width: 24, 
                  height: 24, 
                  child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2)
                )
              : Text(
                  _isLoginMode 
                    ? (lang.t("login_btn") ?? "LOGIN") 
                    : (lang.t("register_btn") ?? "GET STARTED"), 
                  style: const TextStyle(
                    color: Colors.white, 
                    fontWeight: FontWeight.bold, 
                    letterSpacing: 1.2
                  )
                ),
        ),
      ),
    );
  }

  Widget _buildError(String message) {
    return Padding(
      padding: const EdgeInsets.only(top: 12, left: 4),
      child: Row(
        children: [
          const Icon(Icons.error_outline_rounded, color: Colors.redAccent, size: 16),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              message, 
              style: const TextStyle(color: Colors.redAccent, fontSize: 13, fontWeight: FontWeight.w500)
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildToggleButton(LanguageProvider lang, ThemeProvider theme) {
    return TextButton(
      onPressed: () => setState(() { _isLoginMode = !_isLoginMode; _errorKey = null; }),
      style: TextButton.styleFrom(foregroundColor: theme.accentColor),
      child: Text(
        _isLoginMode 
          ? (lang.t("no_acc") ?? "Don't have an account? Sign Up") 
          : (lang.t("have_acc") ?? "Already have an account? Login"), 
        style: TextStyle(color: theme.accentColor.withOpacity(0.8), fontWeight: FontWeight.w600)
      ),
    );
  }

  Widget _buildBlurCircle(Color color, double size) {
    return Container(
      width: size, 
      height: size, 
      decoration: BoxDecoration(shape: BoxShape.circle, color: color), 
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 80, sigmaY: 80), 
        child: Container()
      )
    );
  }
}