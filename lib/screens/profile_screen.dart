import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import '../providers/theme_provider.dart';
import '../providers/device_capabilities_provider.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Profile'),
        automaticallyImplyLeading: false,
      ),
      body: Consumer2<ThemeProvider, DeviceCapabilitiesProvider>(
        builder: (context, themeProvider, deviceProvider, child) {
          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                // Profile Header
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Theme.of(context).cardColor,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Column(
                    children: [
                      CircleAvatar(
                        radius: 50,
                        backgroundColor: Theme.of(context).primaryColor,
                        child: const Icon(
                          Icons.person,
                          size: 50,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'Guest User',
                        style: Theme.of(context).textTheme.headlineSmall,
                      ),
                      Text(
                        'Sign in to access your account',
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                      const SizedBox(height: 16),
                      OutlinedButton(
                        onPressed: () {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Authentication will be implemented with API integration'),
                            ),
                          );
                        },
                        child: const Text('Sign In / Register'),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 24),

                // Settings Section
                _buildSectionHeader(context, 'Settings'),
                _buildSettingTile(
                  context,
                  icon: themeProvider.isDarkMode ? Icons.light_mode : Icons.dark_mode,
                  title: 'Theme',
                  subtitle: themeProvider.isDarkMode ? 'Dark Mode' : 'Light Mode',
                  trailing: Switch(
                    value: themeProvider.isDarkMode,
                    onChanged: (value) => themeProvider.toggleTheme(),
                  ),
                ),
                _buildSettingTile(
                  context,
                  icon: Icons.notifications,
                  title: 'Notifications',
                  subtitle: 'Manage notification preferences',
                  onTap: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Notification settings coming soon')),
                    );
                  },
                ),
                _buildSettingTile(
                  context,
                  icon: Icons.location_on,
                  title: 'Location',
                  subtitle: deviceProvider.locationPermissionGranted
                      ? 'Location access granted'
                      : 'Location access needed',
                  onTap: () => deviceProvider.refreshLocation(),
                ),

                const SizedBox(height: 24),

                // Device Info Section
                _buildSectionHeader(context, 'Device Information'),
                _buildSettingTile(
                  context,
                  icon: Icons.info,
                  title: 'Device Capabilities',
                  subtitle: 'View device sensors and capabilities',
                  onTap: () => context.push('/device-info'),
                ),
                _buildSettingTile(
                  context,
                  icon: Icons.battery_std,
                  title: 'Battery Status',
                  subtitle: deviceProvider.batteryStatusText,
                  onTap: () => deviceProvider.refreshBattery(),
                ),
                _buildSettingTile(
                  context,
                  icon: Icons.wifi,
                  title: 'Network Status',
                  subtitle: deviceProvider.connectionStatusText,
                ),

                const SizedBox(height: 24),

                // App Info Section
                _buildSectionHeader(context, 'App Information'),
                _buildSettingTile(
                  context,
                  icon: Icons.help,
                  title: 'Help & Support',
                  subtitle: 'Get help and contact support',
                  onTap: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Help & Support coming soon')),
                    );
                  },
                ),
                _buildSettingTile(
                  context,
                  icon: Icons.star,
                  title: 'Rate App',
                  subtitle: 'Rate Cafe Sen on the app store',
                  onTap: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Thank you for your feedback!')),
                    );
                  },
                ),
                _buildSettingTile(
                  context,
                  icon: Icons.info_outline,
                  title: 'About',
                  subtitle: 'Version 1.0.0',
                  onTap: () {
                    showAboutDialog(
                      context: context,
                      applicationName: 'Cafe Sen',
                      applicationVersion: '1.0.0',
                      applicationIcon: Icon(
                        Icons.restaurant,
                        color: Theme.of(context).primaryColor,
                      ),
                      children: [
                        const Text('A delicious food ordering app built with Flutter.'),
                      ],
                    );
                  },
                ),

                const SizedBox(height: 32),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildSectionHeader(BuildContext context, String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Align(
        alignment: Alignment.centerLeft,
        child: Text(
          title,
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w600,
            color: Theme.of(context).primaryColor,
          ),
        ),
      ),
    );
  }

  Widget _buildSettingTile(
    BuildContext context, {
    required IconData icon,
    required String title,
    required String subtitle,
    VoidCallback? onTap,
    Widget? trailing,
  }) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: Icon(icon, color: Theme.of(context).primaryColor),
        title: Text(title),
        subtitle: Text(subtitle),
        trailing: trailing ?? (onTap != null ? const Icon(Icons.chevron_right) : null),
        onTap: onTap,
      ),
    );
  }
}
