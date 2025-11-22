import 'package:flutter/material.dart';
import 'package:flutter_esterjaku123/core/theme/app_gap.dart';
import 'package:flutter_esterjaku123/core/theme/app_size_extension.dart';
import 'package:flutter_esterjaku123/feature/auth/controller/auth_controller.dart';
import 'package:flutter_esterjaku123/feature/auth/presentation/widget/textfield.dart';
import 'package:get/get.dart';
import '../../../../core/theme/app_colors.dart';


class ResetPasswordScreen extends StatefulWidget {
  final String otp;
  final String email;
  const ResetPasswordScreen({super.key, required this.otp, required this.email});

  @override
  State<ResetPasswordScreen> createState() => _ResetPasswordScreenState();
}

class _ResetPasswordScreenState extends State<ResetPasswordScreen> {
  final TextEditingController passwordController = TextEditingController();
  final TextEditingController confirmPasswordController = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  @override
  void dispose() {
    passwordController.dispose();
    confirmPasswordController.dispose();
    super.dispose();
  }

  String? _validatePassword(String? value) {
    if (value == null || value.isEmpty) return "Password is required";
    if (value.length < 6) return "Password must be at least 6 characters";
    return null;
  }

  String? _validateConfirmPassword(String? value) {
    if (value == null || value.isEmpty) return "Confirm password is required";
    if (value != passwordController.text) return "Passwords do not match";
    return null;
  }

  // void _onResetPassword(AuthController authController) {
  //   if (_formKey.currentState!.validate()) {
  //     // Call your API here using authController
  //     authController.resetPassword(
  //       widget.email,
  //       widget.otp,
  //      passwordController.text,
  //     );
  //     ScaffoldMessenger.of(context).showSnackBar(
  //       const SnackBar(content: Text("Password reset successfully")),
  //     );
  //   }
  // }

  @override
  Widget build(BuildContext context) {
    print('otp: ${widget.otp}');
    print("email: ${widget.email}");

    return GetBuilder<AuthController>(
      builder: (authController) => Scaffold(
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          title: Text(
            'Change New Password',
            style: AppText.xxlSemiBold_24_700.copyWith(color: AppColors.black),
          ),
        ),
        body: Stack(
          children: [
            Align(
              alignment: Alignment.topCenter,
              child: SingleChildScrollView(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 30),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Password
                        LabeledTextField(
                          prefixIcon: Icons.lock_outlined,
                          prefixIconColor: AppColors.iconcolor,
                          hintText: "Enter your password",
                          controller: passwordController,
                          isPassword: true,
                          validator: _validatePassword,
                        ),

                        Gap.h16,

                        // Confirm Password
                        LabeledTextField(
                          prefixIcon: Icons.lock_outlined,
                          prefixIconColor: AppColors.iconcolor,
                          hintText: "Re-enter your password",
                          controller: confirmPasswordController,
                          isPassword: true,
                          validator: _validateConfirmPassword,
                        ),

                        Gap.h24,

                        // Reset Password button
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton(
                            onPressed: authController.isLoading
                                ? null
                                : () async {
                                    if (_formKey.currentState!.validate()) {
                                      await authController.resetPassword(
                                        widget.otp,
                                        widget.email,
                                        passwordController.text,
                                      );
                                    }
                                  },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.primarybutton,
                              minimumSize: const Size(double.infinity, 50),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8),
                              ),
                            ),
                            child: authController.isLoading
                                ? const SizedBox(
                                    height: 20,
                                    width: 20,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      valueColor: AlwaysStoppedAnimation(Colors.white),
                                    ),
                                  )
                                : Text(
                                    'Continue',
                                    style: AppText.lgMedium_18_500
                                        .copyWith(color: AppColors.white),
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
      ),
    );
  }
}


// class ResetPasswordScreen extends StatefulWidget {
//   final String otp;
//   final String email;
//   const ResetPasswordScreen({super.key, required this.otp, required this.email});

//   @override
//   State<ResetPasswordScreen> createState() => _ResetPasswordScreenState();
// }

// class _ResetPasswordScreenState extends State<ResetPasswordScreen> {
//   final TextEditingController passwordController = TextEditingController();
//   final TextEditingController confirmPasswordController =
//       TextEditingController();

//   @override
//   void dispose() {
//     passwordController.dispose();
//     confirmPasswordController.dispose();
//     super.dispose();
//   }

//   @override
//   Widget build(BuildContext context) {
// print('otp: ${widget.otp}');
// print("email: ${widget.email}");

//     return 
    
//     GetBuilder<AuthController>(
//       builder: (authController) => 
//     Scaffold(
//         //backgroundColor: Colors.black,
//         appBar: AppBar(
//           backgroundColor: Colors.transparent,
//           elevation: 0,
//           title: Text(
//             'Change New Password',
//             style: AppText.xxlSemiBold_24_700.copyWith(color: AppColors.black),  
//           ),
//         ),
//         body: Stack(
//           children: [
//             Align(
//               alignment: Alignment.topCenter,
//               child: SingleChildScrollView(
//                 child: Padding(
//                   padding: const EdgeInsets.symmetric(
//                     horizontal: 24,
//                     vertical: 30,
//                   ),
//                   child: Column(
//                     crossAxisAlignment: CrossAxisAlignment.start,
//                     children: [
                      
//                       // Password
//                       LabeledTextField(
//                         prefixIcon: Icons.lock_outlined,
//                         prefixIconColor: AppColors.iconcolor,
//                         hintText: "Enter your password",
//                         controller: passwordController,
//                         isPassword: true,
//                       ),
      
//                       Gap.h16,
      
//                       // Confirm Password
//                       LabeledTextField(
//                         prefixIcon: Icons.lock_outlined,
//                         prefixIconColor: AppColors.iconcolor,
//                         hintText: "Re-enter your password",
//                         controller: confirmPasswordController,
//                         isPassword: true,
//                       ),
      
//                       Gap.h24,
      
//                       // Reset Password button
//                       ElevatedButton(
//                         onPressed: () {

//                           print("onPressed");
//                           print("password: ${authController.passwordController.text}");
//                           print("conframpassword ${authController.confirmPassword}");

                         
//                         },
//                         style: ElevatedButton.styleFrom(
//                           backgroundColor: AppColors.primarybutton,
//                           minimumSize: const Size(double.infinity, 50),
//                           shape: RoundedRectangleBorder(
//                             borderRadius: BorderRadius.circular(8),
//                           ),
//                         ),
//                         child: Text(
//                           'Continue',
//                           style: AppText.lgMedium_18_500.copyWith(
//                             color: AppColors.white,
//                           ),
//                         ),
//                       ),
//                     ],
//                   ),
//                 ),
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }
