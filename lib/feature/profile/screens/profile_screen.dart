import 'package:flutter/material.dart';
import 'package:flutter_esterjaku123/feature/auth/controller/auth_controller.dart';
import 'package:flutter_esterjaku123/feature/profile/controller/profile_controller.dart';
import 'package:flutter_esterjaku123/feature/profile/screens/about_app_screen.dart';
import 'package:flutter_esterjaku123/feature/profile/screens/change_password_screen.dart';
import 'package:flutter_esterjaku123/feature/profile/screens/edit_profile_screen.dart';
import 'package:flutter_esterjaku123/feature/profile/screens/privacy_policy.dart';
import 'package:flutter_esterjaku123/feature/profile/screens/terms_conditions_screen.dart';
import 'package:get/get.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_gap.dart';
import '../../../core/theme/app_size_extension.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final authController = Get.find<AuthController>();
    Get.put(ProfileController());

    return Scaffold(
      body: GetBuilder<ProfileController>(
        builder: (profileController) {
          if (profileController.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          final user = profileController.profileModel?.data;

          return SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 80),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.transparent,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    children: [
                      CircleAvatar(
                        radius: 31,
                        backgroundImage: (user?.avatar?.url?.isNotEmpty == true)
                            ? NetworkImage(user!.avatar!.url!)
                            : const AssetImage("assets/image/profile.png")
                        as ImageProvider,
                      ),
                      Gap.w16,
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              user?.name ?? "User Name",
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w700,
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                            if ((user?.email ?? '').isNotEmpty) ...[
                              Gap.h4,
                              Text(
                                user?.email ?? '',
                                style: AppText.smMedium_14_500.copyWith(
                                  color: AppColors.secondaryText,
                                ),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ],
                          ],
                        ),
                      ),
                      const Spacer(),
                      IconButton(
                        onPressed: () {
                          Get.to(() => EditProfileScreen());
                        },
                        icon: Image.asset(
                          "assets/icon/edit.png",
                          height: 28,
                          width: 28,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                _buildMenuCard([
                  _buildMenuItem(Icons.person_outline, "About App", () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => AboutAppScreen()),
                    );
                  }),
                  _buildMenuItem(Icons.privacy_tip_outlined, "Privacy policy", () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => const Privacypolicy()),
                    );
                  }),
                  _buildMenuItem(Icons.privacy_tip_outlined, "Terms & Conditions", () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => const TermsConditionsScreen()),
                    );
                  }),
                  _buildMenuItem(Icons.lock_outlined, "Change Password", () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => ChangePasswordScreen()),
                    );
                  }),
                  _buildMenuItem(Icons.logout, "Log Out", () {
                    authController.logOut();
                  }),
                ]),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildMenuCard(List<Widget> items) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(children: items),
    );
  }

  Widget _buildMenuItem(IconData icon, String title, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 16),
        decoration: const BoxDecoration(
          border: Border(bottom: BorderSide(color: Colors.grey, width: 0.2)),
        ),
        child: Row(
          children: [
            Icon(icon, color: Colors.black, size: 22),
            const SizedBox(width: 16),
            Expanded(
              child: Text(
                title,
                style: const TextStyle(fontSize: 16, color: Colors.black),
              ),
            ),
            const Icon(Icons.arrow_forward_ios, size: 16, color: Colors.grey),
          ],
        ),
      ),
    );
  }
}
