import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:wristern_app/core/constants/app_colors.dart';
import 'package:wristern_app/features/shared/profile/viewmodels/profile_viewmodel.dart';
import 'package:wristern_app/features/shared/profile/widgets/profile_avatar.dart';
import 'package:wristern_app/features/shared/profile/widgets/profile_info_tile.dart';
import 'package:wristern_app/features/shared/profile/widgets/profile_menu_tile.dart';
import 'package:wristern_app/features/shared/profile/widgets/profile_section.dart';
import 'package:wristern_app/features/shared/profile/widgets/profile_logout_tile.dart';

class AdminProfileScreen extends ConsumerWidget {
  const AdminProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profileState = ref.watch(profileViewModelProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Admin Profile'),
        backgroundColor: AppColors.surface,
        elevation: 0,
      ),
      body: profileState.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stackTrace) => Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Text('Unable to load profile.'),
              const SizedBox(height: 12),
              ElevatedButton(
                onPressed: () {
                  ref.invalidate(profileViewModelProvider);
                },
                child: const Text('Try Again'),
              ),
            ],
          ),
        ),
        data: (profile) {
          if (profile == null) {
            return const Center(child: Text('Profile not found.'));
          }

          return SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                const SizedBox(height: 15),

                ProfileAvatar(avatarUrl: profile.avatarUrl),

                const SizedBox(height: 18),

                Text(
                  profile.fullName ?? 'Admin',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 23,
                    fontWeight: FontWeight.bold,
                    color: AppColors.primary,
                  ),
                ),

                const SizedBox(height: 7),

                Text(
                  profile.email ?? 'No email available',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 14,
                    color: AppColors.textSecondary,
                  ),
                ),

                const SizedBox(height: 30),

                ProfileSection(
                  title: 'Personal Information',
                  children: [
                    ProfileInfoTile(
                      icon: Icons.person_outline,
                      title: 'Full Name',
                      value: profile.fullName ?? 'Not provided',
                    ),
                    ProfileInfoTile(
                      icon: Icons.email_outlined,
                      title: 'Email Address',
                      value: profile.email ?? 'Not provided',
                    ),
                    ProfileInfoTile(
                      icon: Icons.phone_outlined,
                      title: 'Phone Number',
                      value: profile.phone ?? 'Not provided',
                    ),
                    ProfileInfoTile(
                      icon: Icons.verified_user_outlined,
                      title: 'Account Role',
                      value: profile.role,
                    ),
                  ],
                ),

                const SizedBox(height: 24),

                ProfileSection(
                  title: 'Account Settings',
                  children: [
                    ProfileMenuTile(
                      icon: Icons.edit_outlined,
                      title: 'Edit Profile',
                      onTap: () {
                        context.push('/admin/profile/edit', extra: profile);
                      },
                    ),
                  ],
                ),

                const SizedBox(height: 25),

                const ProfileLogoutTile(),
              ],
            ),
          );
        },
      ),
    );
  }
}
