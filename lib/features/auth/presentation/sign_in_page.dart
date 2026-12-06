import 'package:flutter/material.dart';
import 'package:shadcn_ui/shadcn_ui.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../data/auth_repository.dart';
import '../domain/auth_messages.dart';
import '../../../shared/brand_lockup.dart';

class SignInPage extends StatefulWidget {
  const SignInPage({super.key, required this.auth});
  final AuthRepository auth;
  @override
  State<SignInPage> createState() => _SignInPageState();
}

class _SignInPageState extends State<SignInPage> {
  final email = TextEditingController();
  final password = TextEditingController();
  final name = TextEditingController();
  bool registering = false;
  bool busy = false;
  String? error;

  @override
  void dispose() {
    email.dispose();
    password.dispose();
    name.dispose();
    super.dispose();
  }

  Future<void> runAuth(Future<void> Function() action) async {
    if (busy) return;
    setState(() { busy = true; error = null; });
    try {
      await action();
    } on FirebaseAuthException catch (e) {
      if (mounted && e.code != 'google-canceled' && e.code != 'popup-closed-by-user') {
        setState(() => error = authMessage(e.code));
      }
    } catch (_) {
      if (mounted) setState(() => error = authMessage('unknown'));
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  Future<void> submit({bool reset = false}) async {
    if (busy) return;
    if (!email.text.trim().contains('@')) {
      setState(() => error = 'Masukkan email yang valid.');
      return;
    }
    if (!reset && (password.text.length < 6 ||
        (registering && name.text.trim().length < 2))) {
      setState(() => error = 'Periksa nama dan kata sandi (minimal 6 karakter).');
      return;
    }
    await runAuth(() async {
      if (reset) {
        await widget.auth.reset(email.text.trim());
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
            content: Text('Jika email terdaftar, periksa kotak masuk untuk tautan reset.')));
        }
      } else if (registering) {
        await widget.auth.register(name.text.trim(), email.text.trim(), password.text);
      } else {
        await widget.auth.signIn(email.text.trim(), password.text);
      }
    });
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(child: Center(child: SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 380),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          const Align(alignment: Alignment.centerLeft, child: BrandLockup(large: true)),
          const SizedBox(height: 32),
          Text(registering ? 'Buat akun' : 'Masuk ke akun',
            style: Theme.of(context).textTheme.headlineSmall),
          const SizedBox(height: 24),
          if (widget.auth.supportsGoogle) ...[
            ShadButton.outline(onPressed: busy ? null : () => runAuth(widget.auth.signInWithGoogle),
              child: const Text('Lanjutkan dengan Google')),
            const SizedBox(height: 20),
            Row(children: [
              const Expanded(child: Divider()),
              Padding(padding: const EdgeInsets.symmetric(horizontal: 12),
                child: Text('atau dengan email', style: Theme.of(context).textTheme.bodySmall)),
              const Expanded(child: Divider()),
            ]),
            const SizedBox(height: 20),
          ],
          if (registering) ...[
            const Text('Nama'), const SizedBox(height: 6),
            ShadInput(controller: name, enabled: !busy),
            const SizedBox(height: 16),
          ],
          const Text('Email'), const SizedBox(height: 6),
          ShadInput(controller: email, enabled: !busy, keyboardType: TextInputType.emailAddress),
          const SizedBox(height: 16),
          const Text('Kata sandi'), const SizedBox(height: 6),
          ShadInput(controller: password, enabled: !busy, obscureText: true,
            onSubmitted: (_) => submit()),
          if (error != null) Padding(
            padding: const EdgeInsets.only(top: 12),
            child: Text(error!, style: TextStyle(color: Theme.of(context).colorScheme.error))),
          const SizedBox(height: 20),
          ShadButton(onPressed: busy ? null : () => submit(),
            child: Text(busy ? 'Memproses...' : registering ? 'Daftar' : 'Masuk')),
          if (!registering) ShadButton.ghost(onPressed: busy ? null : () => submit(reset: true),
            child: const Text('Lupa kata sandi')),
          ShadButton.ghost(onPressed: busy ? null : () => setState(() {
            registering = !registering; error = null;
          }), child: Text(registering ? 'Sudah punya akun? Masuk' : 'Buat akun baru')),
        ]),
      ),
    ))),
  );
}
