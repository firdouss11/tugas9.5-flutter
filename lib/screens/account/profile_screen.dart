import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:uts_kelompok1/services/auth_service.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({Key? key}) : super(key: key);

  static const String _profileImageUrl = 'https://i.pravatar.cc/150?img=1';

  List<MapEntry<String, String>> _getProfileDetails(BuildContext context) {
    final authService = context.read<AuthService>();
    final user = authService.currentUser;

    return [
      MapEntry('Full Name',
          user != null ? '${user.firstName} ${user.lastName}' : 'Loading...'),
      MapEntry('Email Address', user?.email ?? 'Loading...'),
      MapEntry('Phone', '(+91) 123 456 7890'),
      MapEntry('Shipping Address', 'Marmora Road City'),
      MapEntry('Total Order', '05'),
    ];
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<AuthService>(
      builder: (context, authService, child) {
        final user = authService.currentUser;
        final profileDetails = _getProfileDetails(context);

        return Scaffold(
          backgroundColor: Colors.white,
          appBar: AppBar(
            backgroundColor: Colors.white,
            elevation: 0,
            centerTitle: true,
            leadingWidth: 72,
            leading: Padding(
              padding: const EdgeInsets.only(left: 16, top: 8, bottom: 8),
              child: InkWell(
                borderRadius: BorderRadius.circular(20),
                onTap: () => Navigator.pop(context),
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    border:
                        Border.all(color: const Color(0xFFE6F4E7), width: 1.4),
                  ),
                  child: const Icon(Icons.arrow_back, color: Color(0xFF2C3E50)),
                ),
              ),
            ),
            title: const Text(
              'Profile',
              style: TextStyle(
                color: Color(0xFF2C3E50),
                fontSize: 20,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          body: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                _buildProfileAvatar(),
                const SizedBox(height: 18),
                Text(
                  user != null
                      ? '${user.firstName} ${user.lastName}'
                      : 'Loading...',
                  style: const TextStyle(
                    color: Color(0xFF2C3E50),
                    fontSize: 22,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 6),
                const Text(
                  'Grocery App User',
                  style: TextStyle(
                    color: Color(0xFF8C9AAE),
                    fontSize: 15,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 18),
                Text(
                  user != null
                      ? 'Email: ${user.email}\nMember since ${user.createdAt ?? "Recently"}'
                      : 'Loading profile...',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: Color(0xFF7F8C8D),
                    fontSize: 14,
                    height: 1.5,
                  ),
                ),
                const SizedBox(height: 32),
                _buildDetailsSection(profileDetails),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildProfileAvatar() {
    return SizedBox(
      width: 140,
      height: 140,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(28),
        child: Image.network(
          _profileImageUrl,
          fit: BoxFit.cover,
          loadingBuilder: (context, child, loadingProgress) {
            if (loadingProgress == null) {
              return child;
            }
            return Container(
              color: Colors.grey.shade200,
              child: const Center(
                child: SizedBox(
                  width: 28,
                  height: 28,
                  child: CircularProgressIndicator(strokeWidth: 2.4),
                ),
              ),
            );
          },
          errorBuilder: (context, error, stackTrace) {
            return Container(
              color: Colors.grey.shade200,
              child: const Icon(
                Icons.person,
                size: 48,
                color: Color(0xFFB0BEC5),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildDetailsSection(List<MapEntry<String, String>> profileDetails) {
    return Column(
      children: [
        for (var i = 0; i < profileDetails.length; i++)
          _buildInfoRow(
            profileDetails[i],
            showDivider: i != profileDetails.length - 1,
          ),
      ],
    );
  }

  Widget _buildInfoRow(
    MapEntry<String, String> field, {
    bool showDivider = true,
  }) {
    return Padding(
      padding: EdgeInsets.only(bottom: showDivider ? 16 : 0),
      child: Column(
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Text(
                  field.key,
                  style: const TextStyle(
                    color: Color(0xFF8C9AAE),
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
              const SizedBox(width: 20),
              Expanded(
                child: Text(
                  field.value,
                  textAlign: TextAlign.right,
                  style: const TextStyle(
                    color: Color(0xFF2C3E50),
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          if (showDivider) const SizedBox(height: 12),
          if (showDivider)
            const Divider(
              color: Color(0xFFE5E7EB),
              thickness: 1,
              height: 0,
            ),
          if (showDivider) const SizedBox(height: 12),
        ],
      ),
    );
  }
}
