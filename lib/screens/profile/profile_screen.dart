
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:image_picker/image_picker.dart';

import '../../core/theme/app_colors.dart';
import '../../providers/auth_provider.dart';
import '../../services/api_exception.dart';
import '../../widgets/app_snackbar.dart';
import '../../widgets/confirm_dialog.dart';
import '../welcome/welcome_screen.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final ImagePicker _picker = ImagePicker();

  // PILIH FOTO PROFIL
  Future<void> _pickPhoto() async {
    try {
      final XFile? image = await _picker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 80,
        maxWidth: 1000,
      );

      if (image == null || !mounted) return;

      await context.read<AuthProvider>().updateProfilePhoto(image);

      if (!mounted) return;

      showSnack(context, 'Foto profil berhasil diperbarui!');
    } on ApiException catch (e) {
      if (mounted) {
        showSnack(context, e.message, error: true);
      }
    } catch (e) {
      if (mounted) {
        showSnack(context, 'Gagal mengunggah foto profil.', error: true);
      }
    }
  }

  // AVATAR
  Widget _buildAvatar(String? photo, String name) {
    final initial = name.isNotEmpty ? name[0].toUpperCase() : '?';

    return Container(
      width: 116,
      height: 116,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: AppColors.primary,
        border: Border.all(color: Colors.white, width: 4),
      ),
      child: ClipOval(
        child: photo != null && photo.isNotEmpty
            ? Image.network(
                photo,
                fit: BoxFit.cover,
                width: 116,
                height: 116,
                errorBuilder: (_, __, ___) {
                  return _avatarInitial(initial);
                },
              )
            : _avatarInitial(initial),
      ),
    );
  }

  Widget _avatarInitial(String initial) {
    return Center(
      child: Text(
        initial,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 42,
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }

  // CARD SECTION
  Widget _sectionCard({
    required String title,
    required IconData icon,
    required List<Widget> children,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: AppColors.primary),
              const SizedBox(width: 10),
              Text(
                title,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          ...children,
        ],
      ),
    );
  }

  // DETAIL INFORMASI
  Widget _infoRow({
    required IconData icon,
    required String label,
    required String value,
  }) {
    final displayValue =
        value.trim().isEmpty ? 'Belum ditambahkan' : value;

    return Padding(
      padding: const EdgeInsets.only(bottom: 15),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: AppColors.muted, size: 20),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppColors.muted,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  displayValue,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final u = auth.user;
    final photo = u?.profilePicture;

    return Container(
      color: AppColors.bg,
      child: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(22),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              const SizedBox(height: 18),

              // FOTO PROFIL
              Stack(
                clipBehavior: Clip.none,
                children: [
                  _buildAvatar(photo, u?.name ?? ''),
                  Positioned(
                    right: -2,
                    bottom: 0,
                    child: GestureDetector(
                      onTap: auth.uploadingPhoto ? null : _pickPhoto,
                      child: Container(
                        width: 38,
                        height: 38,
                        decoration: BoxDecoration(
                          color: AppColors.primary,
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: AppColors.bg,
                            width: 3,
                          ),
                        ),
                        child: auth.uploadingPhoto
                            ? const Padding(
                                padding: EdgeInsets.all(9),
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: Colors.white,
                                ),
                              )
                            : const Icon(
                                Icons.camera_alt,
                                color: Colors.white,
                                size: 19,
                              ),
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 12),

              // BUTTON UBAH FOTO
              TextButton(
                onPressed: auth.uploadingPhoto ? null : _pickPhoto,
                child: Text(
                  auth.uploadingPhoto
                      ? 'Upload photo...'
                      : 'Edit Profile',
                  style: TextStyle(
                    color: AppColors.primary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),

              const SizedBox(height: 8),

              // NAMA
              Text(
                u?.name ?? '',
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 23,
                  fontWeight: FontWeight.w800,
                ),
              ),

              const SizedBox(height: 5),

              // EMAIL
              Text(
                u?.email ?? '',
                style: const TextStyle(color: AppColors.muted),
              ),

              const SizedBox(height: 26),

              // INFORMASI AKUN
              _sectionCard(
                title: 'Account Information',
                icon: Icons.person_outline,
                children: [
                  _infoRow(
                    icon: Icons.badge_outlined,
                    label: 'Nama lengkap',
                    value: u?.name ?? '',
                  ),
                  _infoRow(
                    icon: Icons.email_outlined,
                    label: 'Email',
                    value: u?.email ?? '',
                  ),
                ],
              ),

              const SizedBox(height: 24),

              // LOGOUT
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  icon: const Icon(Icons.logout),
                  label: const Text('Logout'),
                  onPressed: () async {
                    final ok = await confirmDialog(
                      context,
                      title: 'Logout?',
                      message: 'Kamu harus login lagi untuk masuk.',
                      yes: 'Logout',
                    );

                    if (ok != true || !context.mounted) return;

                    await context.read<AuthProvider>().logout();

                    if (!context.mounted) return;

                    Navigator.of(
                      context,
                      rootNavigator: true,
                    ).pushAndRemoveUntil(
                      MaterialPageRoute(
                        builder: (_) => const WelcomeScreen(),
                      ),
                      (route) => false,
                    );
                  },
                ),
              ),

              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }
}
