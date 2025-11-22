import 'package:flutter/material.dart';
import 'package:flutter_esterjaku123/core/theme/app_gap.dart';
import 'package:flutter_esterjaku123/core/theme/app_size_extension.dart';
import 'package:flutter_esterjaku123/feature/auth/presentation/screen/create_user_account_screen.dart'
    hide AppText;
import 'package:flutter_esterjaku123/feature/auth/presentation/screen/forget_password_screen.dart';
import 'package:flutter_esterjaku123/feature/auth/presentation/widget/app_logo.dart';
import 'package:flutter_esterjaku123/feature/auth/presentation/widget/textfield.dart';
import 'package:flutter_esterjaku123/feature/nabber_screen.dart';
import 'package:get/get.dart';

import '../../../../core/theme/app_colors.dart';
import '../../controller/auth_controller.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  final GlobalKey<FormState> _formkey = GlobalKey<FormState>();
  bool _isLoading = false;

  @override
  void dispose() {
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  Future<void> _handleLogin(AuthController authController) async {
    if (_formkey.currentState!.validate()) {
      setState(() {
        _isLoading = true;
      });

      final email = emailController.text.trim();
      final password = passwordController.text.trim();

      await authController.login(email, password);

      // Optionally, you can set loading to false after login completes
      // Or handle it in the AuthController based on login result
      // setState(() {
      //   _isLoading = false;
      // });
    }
  }

  @override
  Widget build(BuildContext context) {
    return GetBuilder<AuthController>(
      builder: (authController) {
        // Sync loading state with authController if it has its own loading state
        // _isLoading = authController.isLoading;

        return Scaffold(
          body: Stack(
            children: [
              Positioned.fill(
                child: Image.asset('assets/image/login.png', fit: BoxFit.cover),
              ),
              Align(
                alignment: Alignment.topCenter,
                child: SingleChildScrollView(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    child: Form(
                      key: _formkey,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Gap.h60,
                          AppLogo(height: 260, width: 235),
                          Gap.h24,
                          Text(
                            'Sign in to continue your beauty journey',
                            textAlign: TextAlign.center,
                            style: AppText.mdRegular_16_400.copyWith(
                              color: Colors.grey[400],
                            ),
                          ),
                          Gap.h24,

                          LabeledTextField(
                            prefixIcon: Icons.email_outlined,
                            prefixIconColor: AppColors.iconcolor,
                            hintText: "Enter your email",
                            controller: emailController,
                            keyboardType: TextInputType.emailAddress,
                          ),
                          Gap.h8,

                          LabeledTextField(
                            prefixIcon: Icons.lock_outlined,
                            prefixIconColor: AppColors.iconcolor,
                            hintText: "Enter your password",
                            controller: passwordController,
                            isPassword: true,
                          ),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.end,
                            children: [
                              TextButton(
                                onPressed: _isLoading
                                    ? null
                                    : () {
                                        Navigator.push(
                                          context,
                                          MaterialPageRoute(
                                            builder: (context) =>
                                                const ForgotPassword(),
                                          ),
                                        );
                                      },
                                child: Text(
                                  'Forgot password?',
                                  style: AppText.mdMedium_16_500.copyWith(
                                    color: _isLoading
                                        ? Colors.grey
                                        : AppColors.textLink,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          Gap.h12,

                          // Login button with loading state
                          ElevatedButton(
                            onPressed: _isLoading
                                ? null
                                : () => _handleLogin(authController),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.primarybutton,
                              minimumSize: const Size(double.infinity, 50),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8),
                              ),
                            ),
                            child: _isLoading
                                ? SizedBox(
                                    height: 20,
                                    width: 20,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      valueColor: AlwaysStoppedAnimation<Color>(
                                        AppColors.white,
                                      ),
                                    ),
                                  )
                                : Text(
                                    'Log in',
                                    style: AppText.lgMedium_18_500.copyWith(
                                      color: AppColors.white,
                                    ),
                                  ),
                          ),

                          Gap.h24,

                          // Sign up link
                          TextButton(
                            onPressed: _isLoading
                                ? null
                                : () {
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (context) =>
                                            CreateUserAccount(),
                                      ),
                                    );
                                  },
                            child: Text(
                              "Don't have an account? Sign Up",
                              style: AppText.mdMedium_16_500.copyWith(
                                color: _isLoading
                                    ? Colors.grey
                                    : AppColors.textLink,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
