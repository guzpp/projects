import 'package:flutter/material.dart';

import '../supabase_client.dart';
import '../theme/app_theme.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  Future<Map<String, dynamic>> _loadProfile() {
    final userId = supabase.auth.currentUser!.id;
    return supabase
        .from('profiles')
        .select('username, role')
        .eq('id', userId)
        .single();
  }

  String _roleLabel(String role) {
    switch (role) {
      case 'admin':
        return 'Администратор';
      case 'mentor':
        return 'Ментор';
      default:
        return 'Потребител';
    }
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: FutureBuilder<Map<String, dynamic>>(
        future: _loadProfile(),
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(child: Text('Грешка: ${snapshot.error}'));
          }

          final username = snapshot.data!['username'] as String;
          final role = snapshot.data!['role'] as String;
          final initials = username.characters.take(2).toString().toUpperCase();

          return ListView(
            padding: const EdgeInsets.all(24),
            children: [
              const SizedBox(height: 24),
              Center(
                child: CircleAvatar(
                  radius: 56,
                  backgroundColor: AppColors.mint,
                  child: Text(
                    initials,
                    style: const TextStyle(
                      fontSize: 36,
                      fontWeight: FontWeight.w800,
                      color: AppColors.primaryDark,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Center(
                child: Text(
                  username,
                  style: Theme.of(context)
                      .textTheme
                      .headlineSmall
                      ?.copyWith(fontWeight: FontWeight.w800),
                ),
              ),
              Center(
                child: Text(
                  _roleLabel(role),
                  style: const TextStyle(color: AppColors.textMuted),
                ),
              ),
              const SizedBox(height: 32),
              Card(
                child: ListTile(
                  contentPadding:
                      const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
                  title: const Text('Изход'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => supabase.auth.signOut(),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}