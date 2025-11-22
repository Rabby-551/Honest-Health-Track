import 'package:flutter/material.dart';
import 'package:flutter_esterjaku123/core/theme/app_colors.dart';
import 'package:flutter_esterjaku123/core/theme/app_gap.dart';
import 'package:flutter_esterjaku123/core/theme/app_size_extension.dart';
import 'package:flutter_esterjaku123/feature/auth/controller/auth_controller.dart';
import 'package:flutter_esterjaku123/feature/auth/presentation/screen/login_screen.dart';
import 'package:flutter_esterjaku123/feature/auth/presentation/widget/app_logo.dart';
import 'package:flutter_esterjaku123/feature/auth/presentation/widget/textfield.dart';
import 'package:get/get.dart';

class CreateUserAccount extends StatefulWidget {
  const CreateUserAccount({super.key});

  @override
  State<CreateUserAccount> createState() => _CreateUserAccountState();
}

class _CreateUserAccountState extends State<CreateUserAccount> {
  final GlobalKey<FormState> _formkey = GlobalKey<FormState>();

  // Initialize controllers directly
  final TextEditingController fullNameController = TextEditingController();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController phoneController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  final TextEditingController confirmPasswordController = TextEditingController();
  String? genderValue;
  bool termsAccepted = false; // Track terms acceptance
  bool _isLoading = false; // Track loading state

  // Get the auth controller instance
  final AuthController authController = Get.find<AuthController>();

  @override
  void dispose() {
    fullNameController.dispose();
    emailController.dispose();
    phoneController.dispose();
    passwordController.dispose();
    confirmPasswordController.dispose();
    super.dispose();
  }

  // Check if all fields are filled and terms are accepted
  bool get isFormComplete {
    return fullNameController.text.isNotEmpty &&
        emailController.text.isNotEmpty &&
        passwordController.text.isNotEmpty &&
        confirmPasswordController.text.isNotEmpty &&
        termsAccepted;
  }

  // Handle registration process
  Future<void> _handleRegistration() async {
    if (_formkey.currentState?.validate() ?? false) {
      setState(() {
        _isLoading = true;
      });

      try {
        // Call registration - assuming it's a void method
        await authController.register(
          fullNameController.text,
          emailController.text,
          passwordController.text,
          confirmPasswordController.text,
        );

        // If we reach here, registration was successful
        Get.snackbar(
          'Success',
          'Registration successful!',
          backgroundColor: Colors.green,
          colorText: Colors.white,
          snackPosition: SnackPosition.BOTTOM,
        );

        // Navigate to login screen after a brief delay
        Future.delayed(const Duration(seconds: 2), () {
          Get.offAll(() => const LoginScreen());
        });
      } catch (e) {
        // Show error message if registration failed
        Get.snackbar(
          'Error',
          'Registration failed. Please try again.',
          backgroundColor: Colors.red,
          colorText: Colors.white,
          snackPosition: SnackPosition.BOTTOM,
        );
      } finally {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          Positioned.fill(
            child: Image.asset(
              'assets/image/login.png',
              fit: BoxFit.cover,
            ),
          ),
          if (_isLoading)
            const Center(
              child: CircularProgressIndicator(),
            ),
          IgnorePointer(
            ignoring: _isLoading,
            child: Opacity(
              opacity: _isLoading ? 0.5 : 1.0,
              child: Align(
                alignment: Alignment.topCenter,
                child: SingleChildScrollView(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 24,
                      vertical: 60,
                    ),
                    child: Form(
                      key: _formkey,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Center(
                            child: AppLogo(height: 260, width: 235),
                          ),
                          Gap.h12,
                          Center(
                            child: Text(
                              'Create Your Account',
                              style: AppText.xxlSemiBold_24_700.copyWith(
                                color: AppColors.black,
                              ),
                            ),
                          ),
                          Gap.h24,

                          // Full Name
                          LabeledTextField(
                            prefixIcon: Icons.person,
                            prefixIconColor: AppColors.iconcolor,
                            hintText: "Enter your full name",
                            controller: fullNameController,
                            onChanged: (_) => setState(() {}), // Update button state
                          ),
                          Gap.h8,

                          // Email
                          LabeledTextField(
                            prefixIcon: Icons.email_outlined,
                            prefixIconColor: AppColors.iconcolor,
                            hintText: "Enter your email",
                            controller: emailController,
                            keyboardType: TextInputType.emailAddress,
                            onChanged: (_) => setState(() {}), // Update button state
                          ),
                          Gap.h8,

                          // Password
                          LabeledTextField(
                            prefixIcon: Icons.lock_outlined,
                            prefixIconColor: AppColors.iconcolor,
                            hintText: "Enter your password",
                            controller: passwordController,
                            isPassword: true,
                            onChanged: (_) => setState(() {}), // Update button state
                          ),
                          Gap.h8,

                          // Confirm Password
                          LabeledTextField(
                            prefixIcon: Icons.lock_outlined,
                            prefixIconColor: AppColors.iconcolor,
                            hintText: "Re-enter your password",
                            controller: confirmPasswordController,
                            isPassword: true,
                            onChanged: (_) => setState(() {}), // Update button state
                          ),

                          Gap.h8,
                          Row(
                            children: [
                              Row(
                                children: [
                                  Checkbox(
                                    value: termsAccepted,
                                    onChanged: (value) {
                                      setState(() {
                                        termsAccepted = value ?? false;
                                      });
                                    },
                                    activeColor: AppColors.otpborder,
                                  ),
                                  Text(
                                    'I agree to the',
                                    style: AppText.mdRegular_16_400.copyWith(
                                      color: AppColors.secondaryText,
                                    ),
                                  ),
                                ],
                              ),
                              TextButton(
                                onPressed: () {
                                  // Show terms and conditions
                                  showDialog(
                                    context: context,
                                    builder: (context) => AlertDialog(
                                      title: const Text('Terms & Conditions'),
                                      content: const Text('Your terms and conditions content here...'),
                                      actions: [
                                        TextButton(
                                          onPressed: () => Navigator.pop(context),
                                          child: const Text('Close'),
                                        ),
                                      ],
                                    ),
                                  );
                                },
                                child: Text(
                                  'Terms & Conditions',
                                  style: AppText.mdRegular_16_400.copyWith(
                                    color: AppColors.textLink,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          Gap.h8,
                          // Register button
                          ElevatedButton(
                            onPressed: isFormComplete && !_isLoading
                                ? _handleRegistration
                                : null, // Disable button if form is not complete or loading
                            style: ElevatedButton.styleFrom(
                              backgroundColor: isFormComplete
                                  ? AppColors.primarybutton
                                  : AppColors.primarybutton.withOpacity(0.5),
                              minimumSize: const Size(double.infinity, 50),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8),
                              ),
                            ),
                            child: _isLoading
                                ? const SizedBox(
                              height: 20,
                              width: 20,
                              child: CircularProgressIndicator(
                                color: Colors.white,
                                strokeWidth: 2,
                              ),
                            )
                                : Text(
                              'Register',
                              style: AppText.lgMedium_18_500.copyWith(
                                color: AppColors.white,
                              ),
                            ),
                          ),
                          Gap.h24,

                          // Sign up link
                          Center(
                            child: TextButton(
                              onPressed: _isLoading
                                  ? null
                                  : () {
                                Get.to(() => const LoginScreen());
                              },
                              child: Text(
                                "Already have an account? Sign In",
                                style: AppText.mdMedium_16_500.copyWith(
                                  color: AppColors.textLink,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}