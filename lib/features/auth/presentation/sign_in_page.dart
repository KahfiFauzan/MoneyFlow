import 'package:material_ui/material_ui.dart';
import 'package:shadcn_ui/shadcn_ui.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../domain/auth_actions.dart';
import '../domain/auth_messages.dart';
import 'auth_fields.dart';
import '../../../shared/app_identity.dart';
import '../../../shared/brand_lockup.dart';

enum AuthMode { signIn, register, reset }

class SignInPage extends StatefulWidget {
  const SignInPage({super.key, required this.auth,this.initialMode=AuthMode.signIn});
  final AuthMode initialMode;
  final AuthActions auth;

  @override
  State<SignInPage> createState() => _SignInPageState();
}

class _SignInPageState extends State<SignInPage> {
  final email = TextEditingController();
  final password = TextEditingController();
  final name = TextEditingController();
  late AuthMode mode = widget.initialMode;
  bool busy = false;
  bool obscure = true;
  String? error;
  String? success;

  @override
  void dispose() {
    email.dispose();
    password.dispose();
    name.dispose();
    super.dispose();
  }

  void changeMode(AuthMode next) {
    if (busy) return;
    FocusScope.of(context).unfocus();
    setState(() {
      mode = next;
      error = null;
      success = null;
      obscure = true;
      password.clear();
    });
  }

  Future<void> runAuth(Future<void> Function() action, {bool reset = false}) async {
    if (busy) return;
    FocusScope.of(context).unfocus();
    setState(() { busy = true; error = null; success = null; });
    try {
      await action();
    } on FirebaseAuthException catch (e) {
      if (mounted) {
        setState(() => error = authMessage(e.code));
      }
      return;
    } catch (_) {
      if (mounted) setState(() => error = authMessage('unknown'));
      return;
    } finally {
      if (mounted) setState(() => busy = false);
    }
    // Success is rendered as ordinary UI state. No toast or navigation call
    // is inside the try/catch that handles the authentication request.
    if (mounted && reset) {
      setState(() => success = 'Permintaan reset berhasil. Jika email terdaftar, tautan reset dikirim ke kotak masuk. Periksa juga folder spam.');
    }
  }

  Future<void> submit() async {
    if (busy) return;
    final address = email.text.trim();
    if (!RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+
      setState(() { error = 'Masukkan email yang valid.'; success = null; });
      return;
    }
    final reset = mode == AuthMode.reset;
    final registering = mode == AuthMode.register;
    if (!reset && (password.text.isEmpty || (registering && (password.text.length < 6 || name.text.trim().length < 2)))) {
      setState(() { error = 'Periksa nama dan kata sandi (minimal 6 karakter).'; success = null; });
      return;
    }
    if (reset) {
      await runAuth(() => widget.auth.reset(address), reset: true);
    } else if (registering) {
      await runAuth(() => widget.auth.register(name.text.trim(), address, password.text));
    } else {
      await runAuth(() => widget.auth.signIn(address, password.text));
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = ShadTheme.of(context).colorScheme;
    final reset = mode == AuthMode.reset;
    final registering = mode == AuthMode.register;
    final title = reset ? 'Atur ulang kata sandi' : registering ? 'Buat akun' : 'Masuk';
    return Scaffold(
      backgroundColor: colors.background,
      body: SafeArea(child: LayoutBuilder(builder: (context, bounds) {
        return SingleChildScrollView(
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          padding: const EdgeInsets.fromLTRB(26, 24, 26, 32),
          child: Center(child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: 380, minHeight: (bounds.maxHeight - 56).clamp(0.0, double.infinity).toDouble()),
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              Row(children: [
                const Expanded(child: BrandLockup()),
                if (mode != AuthMode.signIn)
                  ShadButton.ghost(enabled: !busy, onPressed: () => changeMode(AuthMode.signIn),
                    child: const Text('Kembali')),
              ]),
              const SizedBox(height: 48),
              Text(title, style: TextStyle(fontSize: 32, fontWeight: FontWeight.w600,
                letterSpacing: -1.2, height: 1.12, color: colors.foreground)),
              const SizedBox(height: 9),
              Text(reset ? 'Masukkan email akun MoneyFlow.' : registering
                ? 'Mulai dengan email atau akun Google.' : 'Masuk untuk melihat dompet dan catatanmu.',
                style: TextStyle(color: colors.mutedForeground, fontSize: 14, height: 1.5)),
              const SizedBox(height: 28),
              if (!reset && widget.auth.supportsGoogle) ...[
                ShadButton.outline(width: double.infinity, height: 48, expands: true, enabled: !busy,
                  onPressed: () => runAuth(widget.auth.signInWithGoogle),
                  leading: const GoogleMark(), child: const FittedBox(fit: BoxFit.scaleDown,
                    child: Text('Lanjutkan dengan Google', maxLines: 1))),
                const SizedBox(height: 23),
                Row(children: [
                  const Expanded(child: Divider()),
                  Padding(padding: const EdgeInsets.symmetric(horizontal: 12),
                    child: Text('atau email', style: TextStyle(color: colors.mutedForeground, fontSize: 12))),
                  const Expanded(child: Divider()),
                ]),
                const SizedBox(height: 23),
              ],
              AutofillGroup(child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                if (registering) ...[
                  AuthField(label: 'Nama', controller: name, placeholder: 'Nama lengkap',
                    enabled: !busy, autofillHints: const [AutofillHints.name]),
                  const SizedBox(height: 16),
                ],
                AuthField(label: 'Email', controller: email, placeholder: 'nama@email.com',
                  enabled: !busy, keyboardType: TextInputType.emailAddress,
                  autofillHints: const [AutofillHints.email], onSubmitted: reset ? (_) => submit() : null),
                if (!reset) ...[
                  const SizedBox(height: 16),
                  AuthField(label: 'Kata sandi', controller: password, placeholder: registering ? 'Minimal 6 karakter' : 'Kata sandi akun',
                    enabled: !busy, obscure: obscure, onSubmitted: (_) => submit(),
                    autofillHints: [registering ? AutofillHints.newPassword : AutofillHints.password],
                    trailing: ShadButton.ghost(width: 34, height: 34, padding: EdgeInsets.zero,
                      enabled: !busy, onPressed: () => setState(() => obscure = !obscure),
                      child: Tooltip(message: obscure ? 'Tampilkan kata sandi' : 'Sembunyikan kata sandi',
                        child: Icon(obscure ? Icons.visibility_outlined : Icons.visibility_off_outlined, size: 18)))),
                ],
              ])),
              if (!reset && !registering) Align(alignment: Alignment.centerRight,
                child: ShadButton.ghost(enabled: !busy, onPressed: () => changeMode(AuthMode.reset),
                  child: const Text('Lupa kata sandi?'))),
              if (error != null) ...[const SizedBox(height: 12), AuthNotice(message: error!)],
              if (success != null) ...[const SizedBox(height: 12), AuthNotice(message: success!, success: true)],
              const SizedBox(height: 20),
              ShadButton(width: double.infinity, height: 48, expands: true, enabled: !busy && !(reset && success != null),
                onPressed: submit, child: FittedBox(fit: BoxFit.scaleDown,
                  child: Text(busy ? 'Memproses...' : reset ? 'Kirim tautan reset' : title, maxLines: 1))),
              const SizedBox(height: 12),
              if (!reset)
                ShadButton.ghost(width: double.infinity, expands: true, enabled: !busy,
                  onPressed: () => changeMode(registering ? AuthMode.signIn : AuthMode.register),
                  child: FittedBox(fit: BoxFit.scaleDown,
                    child: Text(registering ? 'Sudah punya akun? Masuk' : 'Belum punya akun? Daftar', maxLines: 1)))
              else
                ShadButton.ghost(width: double.infinity, expands: true, enabled: !busy,
                  onPressed: () => changeMode(AuthMode.signIn),
                  child: const FittedBox(fit: BoxFit.scaleDown,
                    child: Text('Kembali ke halaman masuk', maxLines: 1))),
              const SizedBox(height: 24),
              const CreatorCredit(),
            ]),
          )),
        );
      })),
    );
  }
}
).hasMatch(address)) {
      setState(() { error = 'Masukkan email yang valid.'; success = null; });
      return;
    }
    final reset = mode == AuthMode.reset;
    final registering = mode == AuthMode.register;
    if (!reset && (password.text.length < 6 ||
        (registering && name.text.trim().length < 2))) {
      setState(() { error = 'Periksa nama dan kata sandi (minimal 6 karakter).'; success = null; });
      return;
    }
    if (reset) {
      await runAuth(() => widget.auth.reset(address), reset: true);
    } else if (registering) {
      await runAuth(() => widget.auth.register(name.text.trim(), address, password.text));
    } else {
      await runAuth(() => widget.auth.signIn(address, password.text));
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = ShadTheme.of(context).colorScheme;
    final reset = mode == AuthMode.reset;
    final registering = mode == AuthMode.register;
    final title = reset ? 'Atur ulang kata sandi' : registering ? 'Buat akun' : 'Masuk';
    return Scaffold(
      backgroundColor: colors.background,
      body: SafeArea(child: LayoutBuilder(builder: (context, bounds) {
        return SingleChildScrollView(
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          padding: const EdgeInsets.fromLTRB(26, 24, 26, 32),
          child: Center(child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: 380, minHeight: (bounds.maxHeight - 56).clamp(0.0, double.infinity).toDouble()),
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              Row(children: [
                const Expanded(child: BrandLockup()),
                if (mode != AuthMode.signIn)
                  ShadButton.ghost(enabled: !busy, onPressed: () => changeMode(AuthMode.signIn),
                    child: const Text('Kembali')),
              ]),
              const SizedBox(height: 48),
              Text(title, style: TextStyle(fontSize: 32, fontWeight: FontWeight.w600,
                letterSpacing: -1.2, height: 1.12, color: colors.foreground)),
              const SizedBox(height: 9),
              Text(reset ? 'Masukkan email akun MoneyFlow.' : registering
                ? 'Mulai dengan email atau akun Google.' : 'Masuk untuk melihat dompet dan catatanmu.',
                style: TextStyle(color: colors.mutedForeground, fontSize: 14, height: 1.5)),
              const SizedBox(height: 28),
              if (!reset && widget.auth.supportsGoogle) ...[
                ShadButton.outline(width: double.infinity, height: 48, expands: true, enabled: !busy,
                  onPressed: () => runAuth(widget.auth.signInWithGoogle),
                  leading: const GoogleMark(), child: const FittedBox(fit: BoxFit.scaleDown,
                    child: Text('Lanjutkan dengan Google', maxLines: 1))),
                const SizedBox(height: 23),
                Row(children: [
                  const Expanded(child: Divider()),
                  Padding(padding: const EdgeInsets.symmetric(horizontal: 12),
                    child: Text('atau email', style: TextStyle(color: colors.mutedForeground, fontSize: 12))),
                  const Expanded(child: Divider()),
                ]),
                const SizedBox(height: 23),
              ],
              AutofillGroup(child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                if (registering) ...[
                  AuthField(label: 'Nama', controller: name, placeholder: 'Nama lengkap',
                    enabled: !busy, autofillHints: const [AutofillHints.name]),
                  const SizedBox(height: 16),
                ],
                AuthField(label: 'Email', controller: email, placeholder: 'nama@email.com',
                  enabled: !busy, keyboardType: TextInputType.emailAddress,
                  autofillHints: const [AutofillHints.email], onSubmitted: reset ? (_) => submit() : null),
                if (!reset) ...[
                  const SizedBox(height: 16),
                  AuthField(label: 'Kata sandi', controller: password, placeholder: 'Minimal 6 karakter',
                    enabled: !busy, obscure: obscure, onSubmitted: (_) => submit(),
                    autofillHints: [registering ? AutofillHints.newPassword : AutofillHints.password],
                    trailing: ShadButton.ghost(width: 34, height: 34, padding: EdgeInsets.zero,
                      enabled: !busy, onPressed: () => setState(() => obscure = !obscure),
                      child: Tooltip(message: obscure ? 'Tampilkan kata sandi' : 'Sembunyikan kata sandi',
                        child: Icon(obscure ? Icons.visibility_outlined : Icons.visibility_off_outlined, size: 18)))),
                ],
              ])),
              if (!reset && !registering) Align(alignment: Alignment.centerRight,
                child: ShadButton.ghost(enabled: !busy, onPressed: () => changeMode(AuthMode.reset),
                  child: const Text('Lupa kata sandi?'))),
              if (error != null) ...[const SizedBox(height: 12), AuthNotice(message: error!)],
              if (success != null) ...[const SizedBox(height: 12), AuthNotice(message: success!, success: true)],
              const SizedBox(height: 20),
              ShadButton(width: double.infinity, height: 48, expands: true, enabled: !busy && !(reset && success != null),
                onPressed: submit, child: FittedBox(fit: BoxFit.scaleDown,
                  child: Text(busy ? 'Memproses...' : reset ? 'Kirim tautan reset' : title, maxLines: 1))),
              const SizedBox(height: 12),
              if (!reset)
                ShadButton.ghost(width: double.infinity, expands: true, enabled: !busy,
                  onPressed: () => changeMode(registering ? AuthMode.signIn : AuthMode.register),
                  child: FittedBox(fit: BoxFit.scaleDown,
                    child: Text(registering ? 'Sudah punya akun? Masuk' : 'Belum punya akun? Daftar', maxLines: 1)))
              else
                ShadButton.ghost(width: double.infinity, expands: true, enabled: !busy,
                  onPressed: () => changeMode(AuthMode.signIn),
                  child: const FittedBox(fit: BoxFit.scaleDown,
                    child: Text('Kembali ke halaman masuk', maxLines: 1))),
              const SizedBox(height: 24),
              const CreatorCredit(),
            ]),
          )),
        );
      })),
    );
  }
}
