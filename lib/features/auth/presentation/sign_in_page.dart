import 'package:material_ui/material_ui.dart';
import 'package:shadcn_ui/shadcn_ui.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../data/auth_repository.dart';
import '../domain/auth_messages.dart';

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
  bool obscure = true;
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
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Scaffold(
      backgroundColor: const Color(0xFF17243A),
      body: SafeArea(child: LayoutBuilder(builder: (context, constraints) {
        final wide = constraints.maxWidth >= 720;
        final panel = Material(color: scheme.surface,
          borderRadius: BorderRadius.circular(wide ? 28 : 30),
          child: Padding(padding: const EdgeInsets.fromLTRB(26, 28, 26, 28),
            child: AutofillGroup(child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              Text(registering ? 'Buat akun' : 'Masuk', style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w600, letterSpacing: -.8)),
              const SizedBox(height: 6),
              Text(registering ? 'Simpan catatan keuangan dalam satu akun.' : 'Buka catatan keuangan kamu.',
                style: TextStyle(color: scheme.onSurfaceVariant, fontSize: 13)),
              const SizedBox(height: 24),
              if (widget.auth.supportsGoogle) ...[
                OutlinedButton(onPressed: busy ? null : () => runAuth(widget.auth.signInWithGoogle),
                  style: OutlinedButton.styleFrom(minimumSize: const Size(0, 52),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14))),
                  child: const Text('Lanjutkan dengan Google')),
                const SizedBox(height: 18),
                Row(children: [
                  const Expanded(child: Divider()),
                  Padding(padding: const EdgeInsets.symmetric(horizontal: 12),
                    child: Text('atau email', style: TextStyle(color: scheme.onSurfaceVariant, fontSize: 12))),
                  const Expanded(child: Divider()),
                ]),
                const SizedBox(height: 18),
              ],
              if (registering) ...[
                TextField(controller: name, enabled: !busy, textInputAction: TextInputAction.next,
                  autofillHints: const [AutofillHints.name], decoration: const InputDecoration(labelText: 'Nama')),
                const SizedBox(height: 14),
              ],
              TextField(controller: email, enabled: !busy, keyboardType: TextInputType.emailAddress,
                textInputAction: TextInputAction.next, autofillHints: const [AutofillHints.email],
                decoration: const InputDecoration(labelText: 'Email')),
              const SizedBox(height: 14),
              TextField(controller: password, enabled: !busy, obscureText: obscure,
                autofillHints: [registering ? AutofillHints.newPassword : AutofillHints.password],
                onSubmitted: (_) => submit(), decoration: InputDecoration(labelText: 'Kata sandi',
                  suffixIcon: IconButton(tooltip: obscure ? 'Tampilkan kata sandi' : 'Sembunyikan kata sandi',
                    onPressed: () => setState(() => obscure = !obscure),
                    icon: Icon(obscure ? Icons.visibility_outlined : Icons.visibility_off_outlined, size: 20)))),
              if (!registering) Align(alignment: Alignment.centerRight,
                child: TextButton(onPressed: busy ? null : () => submit(reset: true), child: const Text('Lupa kata sandi?'))),
              if (error != null) Padding(padding: const EdgeInsets.only(top: 8),
                child: Semantics(liveRegion: true, child: Text(error!, style: TextStyle(color: scheme.error, height: 1.4)))),
              const SizedBox(height: 18),
              FilledButton(onPressed: busy ? null : () => submit(),
                style: FilledButton.styleFrom(minimumSize: const Size(0, 52),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14))),
                child: Text(busy ? 'Memproses...' : registering ? 'Daftar' : 'Masuk')),
              const SizedBox(height: 8),
              ShadButton.ghost(onPressed: busy ? null : () => setState(() {
                registering = !registering; error = null; obscure = true;
              }), child: Text(registering ? 'Sudah punya akun? Masuk' : 'Buat akun baru')),
            ])),
          ));
        return Center(child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 440),
          child: SingleChildScrollView(padding: const EdgeInsets.fromLTRB(16, 24, 16, 20),
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              const Padding(padding: EdgeInsets.fromLTRB(10, 10, 10, 28), child: Column(
                crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text('moneyflow.', semanticsLabel: 'MoneyFlow', style: TextStyle(
                    color: Color(0xFFF5F7FC), fontSize: 39, fontWeight: FontWeight.w700, letterSpacing: -2.2)),
                  SizedBox(height: 6),
                  Text('Dompet, transaksi, dan langganan.', style: TextStyle(color: Color(0xFFBAC9DE), fontSize: 14)),
                ])),
              panel,
            ]),
          ),
        ));
      })),
    );
  }
}
