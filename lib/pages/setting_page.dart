import 'package:flutter/material.dart';

class SettingsPage extends StatelessWidget {
  final VoidCallback onProfileUpdated; // callback dari Home

  const SettingsPage({
    Key? key,
    required this.onProfileUpdated,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFF2D2536),
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Settings',
            style: TextStyle(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 16),

          // Profile
          _SettingsItem(
            icon: Icons.person,
            label: 'Profile',
            onTap: () async {
              Navigator.pop(context); // tutup dialog Settings
              final updated =
                  await Navigator.pushNamed(context, '/profile');
              if (updated == true) {
                onProfileUpdated();    // suruh Home refresh nama
              }
            },
          ),

          // Notifications
          _SettingsItem(
            icon: Icons.notifications,
            label: 'Notifications',
            onTap: () {
              Navigator.pop(context);
              Navigator.pushNamed(context, '/notifications');
            },
          ),

          // Logout
          _SettingsItem(
            icon: Icons.logout,
            label: 'Logout',
            onTap: () async {
              Navigator.pop(context);
              // TODO: logout Supabase di sini
              Navigator.pushReplacementNamed(context, '/login');
            },
          ),
        ],
      ),
    );
  }
}

class _SettingsItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _SettingsItem({
    Key? key,
    required this.icon,
    required this.label,
    required this.onTap,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 10),
        child: Row(
          children: [
            Icon(icon, color: const Color(0xFFE74C3C)),
            const SizedBox(width: 12),
            Text(
              label,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 14,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
