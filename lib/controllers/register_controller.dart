import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class RegisterController {
  final fullNameController = TextEditingController();
  final usernameController = TextEditingController();
  final emailController = TextEditingController();
  final passwordController = TextEditingController();

  Future<void> register(BuildContext context) async {
    final fullName = fullNameController.text.trim();
    final username = usernameController.text.trim();
    final email = emailController.text.trim();
    final password = passwordController.text.trim();
    if (fullName.isEmpty ||
        username.isEmpty ||
        email.isEmpty ||
        password.isEmpty) {
      _showMessage(context, 'Semua field wajib diisi');
      return;
    }
    if (password.length < 6) {
      _showMessage(context, 'Password minimal 6 karakter');
      return;
    }
    try {
      final authRes = await Supabase.instance.client.auth.signUp(
        email: email,
        password: password,
      );
      final user = authRes.user;
      if (user != null) {
        // Insert data tambahan ke tabel users
        await Supabase.instance.client.from('users').upsert({
          'id': user.id,
          'email': email,
          'username': username,
          'full_name': fullName,
          'created_at': DateTime.now().toIso8601String(),
        });
        _showMessage(context, 'Registrasi berhasil! Silakan login.');
        Navigator.pop(context);
      } else {
        _showMessage(context, 'Registrasi gagal!');
      }
    } catch (e) {
      _showMessage(context, 'Error: ${e.toString()}');
    }
  }

  void _showMessage(BuildContext context, String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }
}
