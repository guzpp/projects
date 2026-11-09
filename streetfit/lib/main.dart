import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'theme/app_theme.dart'; 


import 'screens/auth/auth_gate.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Supabase.initialize(
    url: 'https://lhdmtjjiwktbwiutdcxl.supabase.co',
    publishableKey: 'sb_publishable_NnFGWrA3n-gbqOOwuIj9GQ_an9xFv3Y',
  );

  runApp(const StreetFindApp());
}

class StreetFindApp extends StatelessWidget {
  const StreetFindApp({super.key});

  @override
  Widget build(BuildContext context) {
     return MaterialApp(
      title: 'StreetFind',
      theme: buildAppTheme(),
      home: const AuthGate(),
    );
  }
}