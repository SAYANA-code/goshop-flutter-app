import 'package:flutter/material.dart';
import 'package:flutter_application/common/widgets/custom_textfields.dart';
import 'package:flutter_application/constants/global_variable.dart';
import 'package:flutter_application/features/auth/services/auth_service.dart';

enum Auth { signin, signup }

class AuthScreen extends StatefulWidget {
  static const String routeName = "/auth_screen";
  const AuthScreen({super.key});

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen>
    with SingleTickerProviderStateMixin {
  Auth _auth = Auth.signup;
  final _signUpFormKey = GlobalKey<FormState>();
  final _signInFormKey = GlobalKey<FormState>();
  final AuthService authService = AuthService();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _nameController = TextEditingController();
  bool _isLoading = false;
  bool _obscurePassword = true;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void signupUser() async {
    if (!mounted) return;
    setState(() => _isLoading = true);
    await authService.signUpUser(
      context: context,
      email: _emailController.text,
      password: _passwordController.text,
      name: _nameController.text,
    );
    if (mounted) setState(() => _isLoading = false);
  }

  void signinUser() async {
    if (!mounted) return;
    setState(() => _isLoading = true);
    await authService.signInUser(
      context: context,
      email: _emailController.text,
      password: _passwordController.text,
    );
    if (mounted) setState(() => _isLoading = false);
  }

  Widget _loadingButton(
      {required String text, required VoidCallback onTap}) {
    return SizedBox(
      width: double.infinity,
      height: 50,
      child: ElevatedButton(
        onPressed: _isLoading ? null : onTap,
        style: ElevatedButton.styleFrom(
          backgroundColor: GlobalVariable.secondaryColor,
          disabledBackgroundColor:
              GlobalVariable.secondaryColor.withValues(alpha: 0.6),
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12)),
          elevation: 0,
        ),
        child: _isLoading
            ? const SizedBox(
                height: 22,
                width: 22,
                child: CircularProgressIndicator(
                    color: Colors.white, strokeWidth: 2.5),
              )
            : Text(
                text,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.3,
                ),
              ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFEBECEE),
      body: SafeArea(
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          child: Column(
            children: [
              // Header with teal gradient
              Container(
                width: double.infinity,
                decoration: const BoxDecoration(
                  gradient: GlobalVariable.appBarGradient,
                  borderRadius: BorderRadius.only(
                    bottomLeft: Radius.circular(28),
                    bottomRight: Radius.circular(28),
                  ),
                ),
                padding: const EdgeInsets.fromLTRB(20, 30, 20, 30),
                child: Column(
                  children: [
                    Image.asset(
                      'assets/images/logo_shopping_app.png',
                      width: 68,
                      height: 68,
                      color: Colors.black87,
                    ),
                    const SizedBox(height: 10),
                    const Text(
                      'GoShop',
                      style: TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                        color: Colors.black87,
                        letterSpacing: 1,
                      ),
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      'Your smart shopping companion',
                      style: TextStyle(
                          fontSize: 13,
                          color: Colors.black54,
                          letterSpacing: 0.3),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 20),

              // Form tabs
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Sign Up section
                    _AuthCard(
                      isSelected: _auth == Auth.signup,
                      title: 'Create Account',
                      subtitle: 'New to GoShop? Join us!',
                      onSelect: _isLoading
                          ? null
                          : () => setState(() => _auth = Auth.signup),
                      child: _auth == Auth.signup
                          ? Form(
                              key: _signUpFormKey,
                              child: Column(
                                children: [
                                  CustomTextfield(
                                    controller: _nameController,
                                    hintText: 'Full Name',
                                    prefixIcon: Icons.person_outline,
                                  ),
                                  const SizedBox(height: 12),
                                  CustomTextfield(
                                    controller: _emailController,
                                    hintText: 'Email Address',
                                    prefixIcon: Icons.email_outlined,
                                  ),
                                  const SizedBox(height: 12),
                                  _PasswordField(
                                    controller: _passwordController,
                                    obscure: _obscurePassword,
                                    onToggle: () => setState(
                                        () => _obscurePassword =
                                            !_obscurePassword),
                                  ),
                                  const SizedBox(height: 16),
                                  _loadingButton(
                                    text: 'Create Account',
                                    onTap: () {
                                      if (_signUpFormKey.currentState!
                                          .validate()) {
                                        signupUser();
                                      }
                                    },
                                  ),
                                ],
                              ),
                            )
                          : null,
                    ),

                    const SizedBox(height: 12),

                    // Sign In section
                    _AuthCard(
                      isSelected: _auth == Auth.signin,
                      title: 'Sign In',
                      subtitle: 'Already have an account?',
                      onSelect: _isLoading
                          ? null
                          : () => setState(() => _auth = Auth.signin),
                      child: _auth == Auth.signin
                          ? Form(
                              key: _signInFormKey,
                              child: Column(
                                children: [
                                  CustomTextfield(
                                    controller: _emailController,
                                    hintText: 'Email Address',
                                    prefixIcon: Icons.email_outlined,
                                  ),
                                  const SizedBox(height: 12),
                                  _PasswordField(
                                    controller: _passwordController,
                                    obscure: _obscurePassword,
                                    onToggle: () => setState(
                                        () => _obscurePassword =
                                            !_obscurePassword),
                                  ),
                                  const SizedBox(height: 16),
                                  _loadingButton(
                                    text: 'Sign In',
                                    onTap: () {
                                      if (_signInFormKey.currentState!
                                          .validate()) {
                                        signinUser();
                                      }
                                    },
                                  ),
                                ],
                              ),
                            )
                          : null,
                    ),

                    const SizedBox(height: 30),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AuthCard extends StatelessWidget {
  final bool isSelected;
  final String title;
  final String subtitle;
  final VoidCallback? onSelect;
  final Widget? child;

  const _AuthCard({
    required this.isSelected,
    required this.title,
    required this.subtitle,
    required this.onSelect,
    this.child,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 250),
      curve: Curves.easeInOut,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: isSelected
                ? const Color(0xFF1DC9C0).withValues(alpha: 0.15)
                : Colors.black.withValues(alpha: 0.04),
            blurRadius: isSelected ? 12 : 6,
            offset: const Offset(0, 3),
          ),
        ],
        border: Border.all(
          color: isSelected
              ? const Color(0xFF1DC9C0).withValues(alpha: 0.5)
              : Colors.transparent,
          width: 1.5,
        ),
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          onTap: isSelected ? null : onSelect,
          borderRadius: BorderRadius.circular(16),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                Row(
                  children: [
                    Container(
                      width: 20,
                      height: 20,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: isSelected
                              ? const Color(0xFF1DC9C0)
                              : Colors.black26,
                          width: 2,
                        ),
                      ),
                      child: isSelected
                          ? Center(
                              child: Container(
                                width: 10,
                                height: 10,
                                decoration: const BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: Color(0xFF1DC9C0),
                                ),
                              ),
                            )
                          : null,
                    ),
                    const SizedBox(width: 12),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title,
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 15,
                            color: isSelected
                                ? const Color(0xFF1DC9C0)
                                : Colors.black87,
                          ),
                        ),
                        Text(
                          subtitle,
                          style: const TextStyle(
                              fontSize: 11, color: Colors.black45),
                        ),
                      ],
                    ),
                  ],
                ),
                if (child != null) ...[
                  const SizedBox(height: 16),
                  child!,
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _PasswordField extends StatelessWidget {
  final TextEditingController controller;
  final bool obscure;
  final VoidCallback onToggle;

  const _PasswordField({
    required this.controller,
    required this.obscure,
    required this.onToggle,
  });

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      obscureText: obscure,
      decoration: InputDecoration(
        hintText: 'Password',
        hintStyle: const TextStyle(color: Colors.black38, fontSize: 14),
        prefixIcon: const Icon(Icons.lock_outline, color: Colors.black38, size: 20),
        suffixIcon: IconButton(
          icon: Icon(
            obscure ? Icons.visibility_outlined : Icons.visibility_off_outlined,
            color: Colors.black38,
            size: 20,
          ),
          onPressed: onToggle,
        ),
        filled: true,
        fillColor: Colors.white,
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: Colors.black12),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: Colors.black12),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide:
              const BorderSide(color: Color(0xFF1DC9C0), width: 1.5),
        ),
      ),
      validator: (val) {
        if (val == null || val.isEmpty) return 'Enter your password';
        if (val.length < 6) return 'Password must be at least 6 characters';
        return null;
      },
    );
  }
}
