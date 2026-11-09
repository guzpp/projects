import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../supabase_client.dart';
import 'auth_errors.dart';

class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  final _emailCtrl = TextEditingController();
  final _codeCtrl = TextEditingController();
  final _passCtrl = TextEditingController();

  bool _codeSent = false; // false = стъпка 1, true = стъпка 2
  bool _loading = false;

  @override
  void dispose() {
    _emailCtrl.dispose();
    _codeCtrl.dispose();
    _passCtrl.dispose();
    super.dispose();
  }

  void _showMsg(String text) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }

  Future<void> _sendCode() async {
    final email = _emailCtrl.text.trim();
    if (!email.contains('@')) {
      _showMsg('Въведи валиден имейл');
      return;
    }

    setState(() => _loading = true);
    try {
      await supabase.auth.resetPasswordForEmail(email);
      if (mounted) setState(() => _codeSent = true);
      _showMsg('Ако има такъв акаунт, изпратихме код на имейла.');
    } on AuthException catch (e) {
      _showMsg(authErrorToBg(e));
    } catch (_) {
      _showMsg('Нещо се обърка. Опитай пак.');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _resetPassword() async {
    final code = _codeCtrl.text.trim();
    final newPassword = _passCtrl.text;

    if (code.isEmpty) {
      _showMsg('Въведи кода от имейла');
      return;
    }
    if (newPassword.length < 6) {
      _showMsg('Паролата трябва да е поне 6 символа');
      return;
    }

    // взимаме ги ПРЕДИ await, защото после екранът може да е затворен
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);

    setState(() => _loading = true);
    try {
      // 1. проверява кода (и те логва временно)
      await supabase.auth.verifyOTP(
        type: OtpType.recovery,
        email: _emailCtrl.text.trim(),
        token: code,
      );
      // 2. сменя паролата
      await supabase.auth.updateUser(UserAttributes(password: newPassword));

      navigator.popUntil((route) => route.isFirst);
      messenger.showSnackBar(
        const SnackBar(content: Text('Паролата е сменена успешно.')),
      );
    } on AuthException catch (e) {
      _showMsg(authErrorToBg(e));
    } catch (_) {
      _showMsg('Нещо се обърка. Опитай пак.');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Забравена парола')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextField(
                controller: _emailCtrl,
                enabled: !_codeSent,
                keyboardType: TextInputType.emailAddress,
                decoration: const InputDecoration(
                  labelText: 'Имейл',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 16),

              if (!_codeSent)
                FilledButton(
                  onPressed: _loading ? null : _sendCode,
                  child: const Text('Изпрати код'),
                )
              else ...[
                TextField(
                  controller: _codeCtrl,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'Код от имейла',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: _passCtrl,
                  obscureText: true,
                  decoration: const InputDecoration(
                    labelText: 'Нова парола',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 16),
                FilledButton(
                  onPressed: _loading ? null : _resetPassword,
                  child: const Text('Смени паролата'),
                ),
                TextButton(
                  onPressed: _loading
                      ? null
                      : () => setState(() => _codeSent = false),
                  child: const Text('Друг имейл / изпрати нов код'),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}