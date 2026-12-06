import 'package:flutter/material.dart';
import 'package:shadcn_ui/shadcn_ui.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../data/auth_repository.dart';

class SignInPage extends StatefulWidget {
  const SignInPage({super.key, required this.auth});
  final AuthRepository auth;
  @override
  State<SignInPage> createState() => _SignInPageState();
}
class _SignInPageState extends State<SignInPage> {
  final email = TextEditingController(), password = TextEditingController(), name = TextEditingController();
  bool registering = false, busy = false;
  String? error;
  @override
  void dispose() { email.dispose(); password.dispose(); name.dispose(); super.dispose(); }
  Future<void> submit({bool reset = false}) async {
    if (busy) return;
    if (!email.text.contains('@') || (!reset && password.text.length < 6) ||
        (!reset && registering && name.text.trim().length < 2)) {
      setState(() => error = 'Periksa email, nama, dan kata sandi (minimal 6 karakter).'); return;
    }
    setState(() { busy = true; error = null; });
    try {
      if (reset) {
        await widget.auth.reset(email.text.trim());
        if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Periksa email untuk tautan reset.')));
      } else if (registering) {
        await widget.auth.register(name.text.trim(), email.text.trim(), password.text);
      } else {
        await widget.auth.signIn(email.text.trim(), password.text);
      }
    } on FirebaseAuthException catch (e) {
      if (mounted) setState(() => error = e.message ?? e.code);
    } catch (_) {
      if (mounted) setState(() => error = 'Gagal memproses permintaan. Coba lagi.');
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }
  @override
  Widget build(BuildContext context) => Scaffold(body: SafeArea(child: Center(child: SingleChildScrollView(
    padding: const EdgeInsets.all(24), child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 380),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Row(children: [Image.asset('assets/images/moneyflow_logo.png', width: 40, height: 40),
          const SizedBox(width: 12), const Text('MoneyFlow', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w700))]),
        const SizedBox(height: 40),
        Text(registering ? 'Buat akun' : 'Masuk ke akun', style: Theme.of(context).textTheme.headlineSmall),
        const SizedBox(height: 24),
        if (registering) ...[const Text('Nama'), const SizedBox(height: 6), ShadInput(controller: name), const SizedBox(height: 16)],
        const Text('Email'), const SizedBox(height: 6),
        ShadInput(controller: email, keyboardType: TextInputType.emailAddress),
        const SizedBox(height: 16), const Text('Kata sandi'), const SizedBox(height: 6),
        ShadInput(controller: password, obscureText: true),
        if (error != null) Padding(padding: const EdgeInsets.only(top: 12), child: Text(error!, style: TextStyle(color: Theme.of(context).colorScheme.error))),
        const SizedBox(height: 24),
        ShadButton(onPressed: busy ? null : () => submit(), child: Text(busy ? 'Memproses...' : registering ? 'Daftar' : 'Masuk')),
        ShadButton.ghost(onPressed: busy ? null : () => setState(() { registering = !registering; error = null; }),
          child: Text(registering ? 'Sudah punya akun? Masuk' : 'Buat akun baru')),
        if (!registering) ShadButton.ghost(onPressed: busy ? null : () => submit(reset: true), child: const Text('Lupa kata sandi')),
      ]),
    ),
  ))));
}
