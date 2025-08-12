import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../providers/task_provider.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey.shade50,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text('Profile'),
        // actions: [
        //   IconButton(
        //     icon: const Icon(Icons.edit),
        //     onPressed: null, // Disabled
        //   ),
        // ],
      ),
      body: Consumer2<AuthProvider, TaskProvider>(
        builder: (context, authProvider, taskProvider, child) {
          final user = authProvider.user;

          return LayoutBuilder(
            builder: (context, constraints) {
              return SingleChildScrollView(
                padding: EdgeInsets.symmetric(
                  horizontal: constraints.maxWidth > 600 ? 100 : 16,
                  vertical: 16,
                ),
                child: Column(
                  children: [
                    // Profile Header
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(24),
                        child: Column(
                          children: [
                            // Profile Picture
                            Stack(
                              children: [
                                CircleAvatar(
                                  radius: 50,
                                  backgroundColor: Colors.blue.shade100,
                                  child: Icon(
                                    Icons.person,
                                    size: 60,
                                    color: Colors.blue.shade600,
                                  ),
                                ),
                                // Camera icon disabled
                                // Positioned(
                                //   bottom: 0,
                                //   right: 0,
                                //   child: Container(
                                //     padding: const EdgeInsets.all(4),
                                //     decoration: BoxDecoration(
                                //       color: Colors.blue.shade600,
                                //       shape: BoxShape.circle,
                                //       border:
                                //           Border.all(color: Colors.white, width: 2),
                                //     ),
                                //     child: const Icon(
                                //       Icons.camera_alt,
                                //       color: Colors.white,
                                //       size: 16,
                                //     ),
                                //   ),
                                // ),
                              ],
                            ),
                            const SizedBox(height: 16),

                            // Name and Email
                            Text(
                              user?.name ?? 'User',
                              style: const TextStyle(
                                fontSize: 24,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              user?.email ?? 'user@example.com',
                              style: TextStyle(
                                fontSize: 16,
                                color: Colors.grey.shade600,
                              ),
                            ),
                            const SizedBox(height: 16),

                            // Stats Row
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                              children: [
                                _buildStatItem(
                                  'Tasks Created',
                                  taskProvider.totalTasks.toString(),
                                ),
                                Container(
                                  height: 40,
                                  width: 1,
                                  color: Colors.grey.shade300,
                                ),
                                _buildStatItem(
                                  'Completed',
                                  taskProvider.completedTasksCount.toString(),
                                ),
                                Container(
                                  height: 40,
                                  width: 1,
                                  color: Colors.grey.shade300,
                                ),
                                _buildStatItem(
                                  'Success Rate',
                                  taskProvider.totalTasks > 0
                                      ? '${((taskProvider.completedTasksCount / taskProvider.totalTasks) * 100).round()}%'
                                      : '0%',
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),

                    const SizedBox(height: 24),

                    // Settings Section
                    _buildSectionCard('Preferences', [
                      _buildDisabledTile(
                        'Push Notifications',
                        'Feature coming soon',
                        Icons.notifications,
                      ),
                      _buildDisabledTile(
                        'Dark Mode',
                        'Feature coming soon',
                        Icons.dark_mode,
                      ),
                      _buildDisabledTile(
                        'Language',
                        'Feature coming soon',
                        Icons.language,
                      ),
                    ]),

                    const SizedBox(height: 16),

                    // Account Section
                    _buildSectionCard('Account', [
                      _buildDisabledTile(
                        'Personal Information',
                        'Feature coming soon',
                        Icons.person_outline,
                      ),
                      _buildDisabledTile(
                        'Security',
                        'Feature coming soon',
                        Icons.security,
                      ),
                      _buildDisabledTile(
                        'Export Data',
                        'Feature coming soon',
                        Icons.download,
                      ),
                    ]),

                    const SizedBox(height: 16),

                    // Support Section
                    _buildSectionCard('Support', [
                      _buildDisabledTile(
                        'Help Center',
                        'Feature coming soon',
                        Icons.help_outline,
                      ),
                      _buildDisabledTile(
                        'Contact Support',
                        'Feature coming soon',
                        Icons.contact_support,
                      ),
                      _buildMenuTile(
                        'About',
                        'App version and information',
                        Icons.info_outline,
                        () => _showAboutDialog(),
                      ),
                    ]),
                    const SizedBox(height: 32),

                    // Logout Button
                    SizedBox(
                      width: double.infinity,
                      height: 50,
                      child: ElevatedButton(
                        onPressed: _showLogoutDialog,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.red,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: const Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.logout),
                            SizedBox(width: 8),
                            Text(
                              'Logout',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),

                    const SizedBox(height: 24),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }

  Widget _buildStatItem(String label, String value) {
    return Column(
      children: [
        Text(
          value,
          style: const TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: Colors.black87,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
        ),
      ],
    );
  }

  Widget _buildSectionCard(String title, List<Widget> children) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            ...children,
          ],
        ),
      ),
    );
  }

  Widget _buildMenuTile(
    String title,
    String subtitle,
    IconData icon,
    VoidCallback onTap,
  ) {
    return ListTile(
      leading: Icon(icon, color: Colors.grey.shade600),
      title: Text(title),
      subtitle: Text(subtitle),
      trailing: const Icon(Icons.arrow_forward_ios, size: 16),
      onTap: onTap,
      contentPadding: EdgeInsets.zero,
    );
  }

  Widget _buildDisabledTile(String title, String subtitle, IconData icon) {
    return ListTile(
      leading: Icon(icon, color: Colors.grey.shade400),
      title: Text(title, style: TextStyle(color: Colors.grey.shade500)),
      subtitle: Text(subtitle, style: TextStyle(color: Colors.grey.shade400)),
      trailing: Icon(Icons.lock, size: 16, color: Colors.grey.shade400),
      onTap: null, // Disabled
      contentPadding: EdgeInsets.zero,
    );
  }

  void _showLogoutDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Logout'),
        content: const Text('Are you sure you want to logout?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(context); // Close dialog

              // Show loading
              showDialog(
                context: context,
                barrierDismissible: false,
                builder: (context) =>
                    const Center(child: CircularProgressIndicator()),
              );

              // Perform logout
              try {
                await context.read<AuthProvider>().logout();

                if (mounted) {
                  // ignore: use_build_context_synchronously
                  Navigator.pop(context); // Close loading dialog
                  Navigator.pushNamedAndRemoveUntil(
                    // ignore: use_build_context_synchronously
                    context,
                    '/login',
                    (route) => false,
                  );
                }
              } catch (e) {
                if (mounted) {
                  // ignore: use_build_context_synchronously
                  Navigator.pop(context); // Close loading dialog
                  // ignore: use_build_context_synchronously
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('Failed to logout: $e'),
                      backgroundColor: Colors.red,
                    ),
                  );
                }
              }
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Logout'),
          ),
        ],
      ),
    );
  }

  void _showAboutDialog() {
    showAboutDialog(
      context: context,
      applicationName: 'TaskFlow',
      applicationVersion: '1.0.0',
      applicationIcon: Icon(
        Icons.task_alt,
        size: 48,
        color: Colors.blue.shade600,
      ),
      children: [
        const Text('A modern task management application built with Flutter.'),
        const SizedBox(height: 16),
        const Text('Features:'),
        const Text('• Create and manage tasks'),
        const Text('• Set priorities and due dates'),
        const Text('• Track progress'),
        const Text('• Responsive design'),
      ],
    );
  }
}
