import 'package:flutter/material.dart';
import 'package:flutter_esterjaku123/core/theme/app_colors.dart';
import 'package:flutter_esterjaku123/core/theme/app_gap.dart';
import 'package:flutter_esterjaku123/core/theme/app_size_extension.dart';
import 'package:flutter_esterjaku123/feature/auth/controller/auth_controller.dart';
import 'package:get/get.dart';

class OtpScreen extends StatefulWidget {
  final String email;

  const OtpScreen({super.key, required this.email});

  @override
  State<OtpScreen> createState() => _OtpScreenState();
}

class _OtpScreenState extends State<OtpScreen> {
  final GlobalKey<FormState> _formkey = GlobalKey<FormState>();
  final List<TextEditingController> _controllers =
  List.generate(6, (_) => TextEditingController());

  @override
  void dispose() {
    for (var c in _controllers) {
      c.dispose();
    }
    super.dispose();
  }

  String _maskInput(String input) {
    if (input.contains("@")) {
      final parts = input.split('@');
      if (parts.length != 2) return input;
      final name = parts[0];
      final domain = parts[1];
      final masked = name.length > 3
          ? name.substring(0, 3) + '*' * (name.length - 3)
          : name;
      return '$masked@$domain';
    } else {
      if (input.length > 4) {
        final start = input.substring(0, 3);
        final end = input.substring(input.length - 2);
        return "$start******$end";
      }
      return input;
    }
  }

  void _onOtpChanged(String value, int index) {
    if (value.isNotEmpty && index < _controllers.length - 1) {
      FocusScope.of(context).nextFocus();
    }
    if (value.isEmpty && index > 0) {
      FocusScope.of(context).previousFocus();
    }
  }

  void _verifyOtp(AuthController authController) {
    final otp = _controllers.map((c) => c.text).join();
    if (otp.length < 6) {
      Get.snackbar("Error", "Please enter the full 6-digit OTP",
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.red,
          colorText: Colors.white);
      return;
    }

    // ✅ Calls controller API
    authController.otpVerification(otp, widget.email);
  }


  @override
  Widget build(BuildContext context) {


    print("this is new email: ${widget.email}");
    final masked = _maskInput(widget.email);

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Text(
          'Security Code',
          style: AppText.xxlSemiBold_24_700.copyWith(color: AppColors.black),
        ),
      ),
      body: GetBuilder<AuthController>(builder: (authController) {
        return Form(
          key: _formkey,
          child: Stack(
            children: [
              Align(
                alignment: Alignment.topCenter,
                child: SingleChildScrollView(
                  padding:
                  const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Text(
                        'We have shared a code to your registered address $masked',
                        style: AppText.mdRegular_16_400.copyWith(
                          color: AppColors.secondaryText,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      Gap.h40,
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: List.generate(6, (index) {
                          return SizedBox(
                            width: 48,
                            height: 56,
                            child: TextField(
                              controller: _controllers[index],
                              onChanged: (v) => _onOtpChanged(v, index),
                              maxLength: 1,
                              textAlign: TextAlign.center,
                              keyboardType: TextInputType.number,
                              style: const TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                                color: Colors.black,
                              ),
                              decoration: InputDecoration(
                                counterText: '',
                                filled: true,
                                fillColor: Colors.transparent,
                                enabledBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(8),
                                  borderSide: BorderSide(
                                    color: AppColors.secondaryText,
                                  ),
                                ),
                                focusedBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(6),
                                  borderSide:
                                  const BorderSide(color: Colors.green),
                                ),
                              ),
                            ),
                          );
                        }),
                      ),
                      Gap.h32,
                      TextButton(
                        onPressed: () {
                          ScaffoldMessenger.of(
                            context,
                          ).showSnackBar(const SnackBar(
                              content: Text("Code resend functionality")));
                        },
                        child: const Text(
                          "Resend Code",
                          style: TextStyle(color: Colors.green),
                        ),
                      ),
                      Gap.h16,
                      ElevatedButton(
                        onPressed: () => _verifyOtp(authController),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primarybutton,
                          minimumSize: const Size(double.infinity, 50),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                        child: authController.isLoading
                            ? const CircularProgressIndicator(color: Colors.white)
                            : const Text(
                          'Verify',
                          style: TextStyle(color: Colors.white),
                        ),
                      ),

                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      }),
    );
  }
}
