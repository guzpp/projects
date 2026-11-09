import 'package:flutter/material.dart';

import '../supabase_client.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  Future<Map<String, dynamic>> _loadProfile() {
    final userId = supabase.auth.currentUser!.id;
    return supabase
        .from('profiles')
        .select('username, role')
        .eq('id', userId)
        .single();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('StreetFind'),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            tooltip: 'Изход',
            onPressed: () => supabase.auth.signOut(),
          ),
        ],
      ),
      body: Center(
        child: FutureBuilder<Map<String, dynamic>>(
          future: _loadProfile(),
          builder: (context, snapshot) {
            if (snapshot.connectionState != ConnectionState.done) {
              return const CircularProgressIndicator();
            }
            if (snapshot.hasError) {
              return Text('Грешка: ${snapshot.error}');
            }
            final profile = snapshot.data!;
            return Text(
              'Здравей, ${profile['username']}!\nРоля: ${profile['role']}',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.titleLarge,
            );
          },
        ),
      ),
    );
  }
}