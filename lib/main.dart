import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'firebase_options.dart';

// MoneyFlow v2: zero starting balances, real per-user Firebase accounts,
// Firestore transactions and wallets, dark/light theme, and live charts.
// Run `flutterfire configure` in this project before running the app.
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  final prefs = await SharedPreferences.getInstance();
  runApp(MoneyFlowApp(initialDark: prefs.getBool('moneyflow_dark') ?? false));
}

const mfGreen = Color(0xFF07965D);
const mfMint = Color(0xFFE6F8EE);
const mfRed = Color(0xFFEF6C68);
const mfPurple = Color(0xFF8B74D6);
const mfOrange = Color(0xFFF0AF53);
const mfBlue = Color(0xFF559CDC);
const mfTeal = Color(0xFF38B6A7);
const mfRose = Color(0xFFE38BA9);
const mfInk = Color(0xFF17342B);

String idr(num value) {
  final digits = value.abs().round().toString();
  final parts = <String>[];
  for (int i = digits.length; i > 0; i -= 3) {
    parts.insert(0, digits.substring(math.max(0, i - 3), i));
  }
  return '${value < 0 ? '−' : ''}Rp ${parts.join('.')}';
}

String monthLabel(DateTime d) {
  const months = ['Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun', 'Jul', 'Agu', 'Sep', 'Okt', 'Nov', 'Des'];
  return months[d.month - 1];
}

class MoneyFlowApp extends StatefulWidget {
  const MoneyFlowApp({super.key, required this.initialDark});
  final bool initialDark;
  @override
  State<MoneyFlowApp> createState() => _MoneyFlowAppState();
}

class _MoneyFlowAppState extends State<MoneyFlowApp> {
  late bool dark = widget.initialDark;
  Future<void> changeTheme(bool value) async {
    setState(() => dark = value);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('moneyflow_dark', value);
  }

  ThemeData theme(Brightness brightness) {
    final isDark = brightness == Brightness.dark;
    final scheme = ColorScheme.fromSeed(seedColor: mfGreen, brightness: brightness);
    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: isDark ? const Color(0xFF0E1715) : const Color(0xFFF5FAF7),
      cardColor: isDark ? const Color(0xFF192622) : Colors.white,
      appBarTheme: AppBarTheme(backgroundColor: isDark ? const Color(0xFF0E1715) : const Color(0xFFF5FAF7), surfaceTintColor: Colors.transparent),
      inputDecorationTheme: InputDecorationTheme(
        filled: true, fillColor: isDark ? const Color(0xFF20332C) : const Color(0xFFF1F7F4),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
      ),
      filledButtonTheme: FilledButtonThemeData(style: FilledButton.styleFrom(
        backgroundColor: mfGreen, foregroundColor: Colors.white,
        minimumSize: const Size(0, 50), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      )),
    );
  }

  @override
  Widget build(BuildContext context) => MaterialApp(
    debugShowCheckedModeBanner: false,
    title: 'MoneyFlow', theme: theme(Brightness.light), darkTheme: theme(Brightness.dark),
    themeMode: dark ? ThemeMode.dark : ThemeMode.light,
    home: StreamBuilder<User?>(
      stream: FirebaseAuth.instance.userChanges(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(body: Center(child: CircularProgressIndicator()));
        }
        if (snapshot.data == null) return const SignInPage();
        return MoneyFlowHome(
          key: ValueKey(snapshot.data!.uid),
          user: snapshot.data!,
          dark: dark,
          onThemeChanged: changeTheme,
        );
      },
    ),
  );
}

class SignInPage extends StatefulWidget {
  const SignInPage({super.key});
  @override
  State<SignInPage> createState() => _SignInPageState();
}

class _SignInPageState extends State<SignInPage> {
  final email = TextEditingController();
  final pass = TextEditingController();
  final displayName = TextEditingController();
  bool register = false;
  bool busy = false;
  String? error;

  @override
  void dispose() { email.dispose(); pass.dispose(); displayName.dispose(); super.dispose(); }

  Future<void> submit() async {
    if (register && displayName.text.trim().length < 2) {
      setState(() => error = 'Nama minimal 2 karakter.');
      return;
    }
    if (email.text.trim().isEmpty || pass.text.length < 6) {
      setState(() => error = 'Isi email dan password minimal 6 karakter.');
      return;
    }
    setState(() { busy = true; error = null; });
    try {
      if (register) {
        final credential = await FirebaseAuth.instance.createUserWithEmailAndPassword(
          email: email.text.trim(), password: pass.text);
        final user = credential.user;
        if (user != null) {
          await user.updateDisplayName(displayName.text.trim());
          await FirebaseFirestore.instance.collection('users').doc(user.uid).set({
            'displayName': displayName.text.trim(),
            'email': user.email,
            'createdAt': FieldValue.serverTimestamp(),
          }, SetOptions(merge: true));
          await user.reload();
        }
      } else {
        await FirebaseAuth.instance.signInWithEmailAndPassword(
          email: email.text.trim(), password: pass.text);
      }
    } on FirebaseAuthException catch (e) {
      if (mounted) setState(() => error = e.message ?? e.code);
    } catch (e) {
      if (mounted) setState(() => error = 'Login gagal: $e');
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  Future<void> resetPassword() async {
    if (!email.text.contains('@')) {
      setState(() => error = 'Masukkan email terlebih dahulu.');
      return;
    }
    try {
      await FirebaseAuth.instance.sendPasswordResetEmail(email: email.text.trim());
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Jika email terdaftar, periksa kotak masuk email.')),
        );
      }
    } on FirebaseAuthException catch (e) {
      if (mounted) setState(() => error = e.message ?? e.code);
    }
  }

  @override
  Widget build(BuildContext context) {
    final secondary = Theme.of(context).colorScheme.onSurfaceVariant;
    return Scaffold(body: SafeArea(child: Center(child: SingleChildScrollView(
      padding: const EdgeInsets.all(26),
      child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 410),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Center(child: ClipRRect(borderRadius: BorderRadius.circular(22),
            child: Image.asset('assets/images/moneyflow_logo.png', width: 86, height: 86))),
          const SizedBox(height: 14),
          const Center(child: Text('MoneyFlow', style: TextStyle(fontSize: 32, fontWeight: FontWeight.w900))),
          Center(child: Text('Kelola keuangan, lebih terkontrol.', style: TextStyle(color: secondary))),
          const SizedBox(height: 38),
          Text(register ? 'Buat akun baru' : 'Selamat datang!',
            style: const TextStyle(fontSize: 25, fontWeight: FontWeight.bold)),
          const SizedBox(height: 9),
          Text('Catatan keuangan pribadimu dimulai dari Rp0.', style: TextStyle(color: secondary)),
          const SizedBox(height: 24),
          if (register) ...[
            TextField(controller: displayName, textCapitalization: TextCapitalization.words,
              decoration: const InputDecoration(labelText: 'Nama panggilan / nama lengkap', prefixIcon: Icon(Icons.person_outline))),
            const SizedBox(height: 12),
          ],
          TextField(controller: email, keyboardType: TextInputType.emailAddress,
            autocorrect: false, decoration: const InputDecoration(labelText: 'Email', prefixIcon: Icon(Icons.mail_outline))),
          const SizedBox(height: 12),
          TextField(controller: pass, obscureText: true,
            decoration: const InputDecoration(labelText: 'Password', prefixIcon: Icon(Icons.lock_outline))),
          if (error != null) Padding(padding: const EdgeInsets.only(top: 12),
            child: Text(error!, style: const TextStyle(color: mfRed))),
          const SizedBox(height: 20),
          FilledButton(onPressed: busy ? null : submit,
            child: Text(busy ? 'Memproses...' : register ? 'Daftar' : 'Masuk')),
          const SizedBox(height: 10),
          TextButton(onPressed: busy ? null : () => setState(() { register = !register; error = null; }),
            child: Text(register ? 'Sudah punya akun? Masuk' : 'Belum punya akun? Daftar')),
          if (!register) TextButton(onPressed: busy ? null : resetPassword,
            child: const Text('Lupa password?')),
        ])),
    ))));
  }
}

class FinanceEntry {
  FinanceEntry({required this.id, required this.title, required this.amount,
    required this.category, required this.wallet, required this.date});
  final String id, title, category, wallet;
  final double amount; // Income positive, expense negative.
  final DateTime date;
  factory FinanceEntry.fromDoc(DocumentSnapshot<Map<String, dynamic>> d) {
    final m = d.data() ?? {};
    return FinanceEntry(id: d.id, title: (m['title'] ?? '').toString(),
      amount: (m['amount'] as num?)?.toDouble() ?? 0,
      category: (m['category'] ?? 'Other').toString(),
      wallet: (m['wallet'] ?? '').toString(),
      date: (m['date'] is Timestamp) ? (m['date'] as Timestamp).toDate() : DateTime.now());
  }
}

class MoneyFlowHome extends StatefulWidget {
  const MoneyFlowHome({super.key, required this.user, required this.dark, required this.onThemeChanged});
  final User user;
  final bool dark;
  final ValueChanged<bool> onThemeChanged;
  @override
  State<MoneyFlowHome> createState() => _MoneyFlowHomeState();
}

class _MoneyFlowHomeState extends State<MoneyFlowHome> {
  int tab = 0;
  int analyticsTab = 0;
  String coachQuestion = 'Kenapa saya boros bulan ini?';
  List<FinanceEntry> entries = [];
  List<String> wallets = [];
  bool loaded = false;
  String? loadError;

  CollectionReference<Map<String, dynamic>> get userTransactions => FirebaseFirestore.instance
    .collection('users').doc(widget.user.uid).collection('transactions');
  CollectionReference<Map<String, dynamic>> get userWallets => FirebaseFirestore.instance
    .collection('users').doc(widget.user.uid).collection('wallets');

  @override
  void initState() {
    super.initState();
    // Both streams are tied to the authenticated user's UID.
  }

  bool thisMonth(DateTime d, DateTime now) => d.year == now.year && d.month == now.month;
  double get totalIncome => entries.where((e) => e.amount > 0).fold(0, (double s, e) => s + e.amount);
  double get totalExpense => entries.where((e) => e.amount < 0).fold(0, (double s, e) => s - e.amount);
  double get balance => totalIncome - totalExpense;
  double get monthIncome { final now = DateTime.now(); return entries.where((e) => e.amount > 0 && thisMonth(e.date, now)).fold(0, (double s,e) => s + e.amount); }
  double get monthExpense { final now = DateTime.now(); return entries.where((e) => e.amount < 0 && thisMonth(e.date, now)).fold(0, (double s,e) => s - e.amount); }
  double walletBalance(String wallet) => entries.where((e) => e.wallet == wallet).fold(0, (double s, e) => s + e.amount);
  List<FinanceEntry> get sorted => [...entries]..sort((a,b) => b.date.compareTo(a.date));

  Color get surface => Theme.of(context).cardColor;
  Color get onSurface => Theme.of(context).colorScheme.onSurface;
  Color get secondary => Theme.of(context).colorScheme.onSurfaceVariant;

  // Material provides the paint surface for ListTile ink effects.
  // A colored DecoratedBox above the nearest Material causes a Flutter assertion.
  Widget panel(Widget child, {EdgeInsets padding = const EdgeInsets.all(18)}) => Material(
    color: surface,
    borderRadius: BorderRadius.circular(22),
    clipBehavior: Clip.antiAlias,
    elevation: widget.dark ? 0 : 1.5,
    shadowColor: Colors.black.withValues(alpha: .08),
    child: Padding(padding: padding, child: child),
  );

  Widget heading(String s, {VoidCallback? action}) => Row(children: [
    Expanded(child: Text(s, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800))),
    if (action != null) TextButton(onPressed: action, child: const Text('Lihat semua')),
  ]);

  void message(String s) { if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(s))); }

  Future<void> addWallet() async {
    final input = TextEditingController();
    try {
      final name = await showDialog<String>(context: context, builder: (c) => AlertDialog(
        title: const Text('Tambah dompet'),
        content: TextField(controller: input, maxLength: 32,
          decoration: const InputDecoration(labelText: 'Nama dompet (contoh: Bank BCA)')),
        actions: [TextButton(onPressed: () => Navigator.pop(c), child: const Text('Batal')),
          FilledButton(onPressed: () => Navigator.pop(c, input.text.trim()), child: const Text('Simpan'))]));
      if (name == null || name.isEmpty) return;
      if (wallets.any((w) => w.toLowerCase() == name.toLowerCase())) { message('Nama dompet sudah ada'); return; }
      await userWallets.add({'name': name, 'createdAt': FieldValue.serverTimestamp()});
    } catch (e) { message('Gagal menambah dompet: $e'); }
    finally { Future<void>.delayed(const Duration(milliseconds: 350), input.dispose); }
  }

  Future<void> newTransaction() async {
    if (wallets.isEmpty) {
      message('Buat dompet dahulu. Saldo awal dompet otomatis Rp0.');
      await addWallet();
      if (!mounted) return;
      return;
    }
    final title = TextEditingController();
    final amount = TextEditingController();
    bool income = false;
    String wallet = wallets.first;
    String category = 'Makanan';
    DateTime date = DateTime.now();
    bool saving = false;
    try {
      await showModalBottomSheet<void>(context: context, isScrollControlled: true,
        useSafeArea: true, showDragHandle: true, builder: (sheet) => StatefulBuilder(
          builder: (sheet, update) => Padding(
            padding: EdgeInsets.fromLTRB(22, 12, 22, MediaQuery.viewInsetsOf(sheet).bottom + 24),
            child: SingleChildScrollView(child: Column(
              mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
                const Text('Tambah transaksi', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
                const SizedBox(height: 14),
                SegmentedButton<bool>(segments: const [
                  ButtonSegment(value: false, label: Text('Pengeluaran'), icon: Icon(Icons.arrow_upward)),
                  ButtonSegment(value: true, label: Text('Pemasukan'), icon: Icon(Icons.arrow_downward)),
                ], selected: {income}, onSelectionChanged: saving ? null : (v) => update(() {
                  income = v.first; category = income ? 'Gaji' : 'Makanan';
                })),
                const SizedBox(height: 15),
                TextField(controller: title, textCapitalization: TextCapitalization.sentences,
                  decoration: const InputDecoration(labelText: 'Nama transaksi')),
                const SizedBox(height: 12),
                TextField(controller: amount, keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: 'Nominal (Rp)', prefixIcon: Icon(Icons.payments_outlined))),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(key: ValueKey(income), initialValue: category,
                  decoration: const InputDecoration(labelText: 'Kategori'),
                  items: (income ? ['Gaji','Freelance','Hadiah','Lainnya'] :
                    ['Makanan','Transportasi','Belanja','Tagihan','Hiburan','Kesehatan','Lainnya'])
                    .map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
                  onChanged: (v) => update(() => category = v ?? category)),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(initialValue: wallet,
                  decoration: const InputDecoration(labelText: 'Dompet'),
                  items: wallets.map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
                  onChanged: (v) => update(() => wallet = v ?? wallet)),
                const SizedBox(height: 8),
                ListTile(contentPadding: EdgeInsets.zero, leading: const Icon(Icons.calendar_today_outlined),
                  title: Text('Tanggal: ${date.day}/${date.month}/${date.year}'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () async {
                    final picked = await showDatePicker(context: sheet, initialDate: date,
                      firstDate: DateTime(2020), lastDate: DateTime(2100));
                    if (picked != null) update(() => date = picked);
                  }),
                SizedBox(width: double.infinity, child: FilledButton(
                  onPressed: saving ? null : () async {
                    final n = double.tryParse(amount.text.replaceAll('.', '').replaceAll(',', ''));
                    if (n == null || !n.isFinite || n <= 0 || title.text.trim().isEmpty) {
                      message('Isi judul dan nominal yang valid.'); return;
                    }
                    update(() => saving = true);
                    try {
                      await userTransactions.add({
                        'title': title.text.trim(), 'amount': income ? n : -n,
                        'category': category, 'wallet': wallet,
                        'date': Timestamp.fromDate(date),
                        'createdAt': FieldValue.serverTimestamp(),
                      });
                      if (sheet.mounted) Navigator.pop(sheet);
                    } catch (e) {
                      message('Gagal menyimpan: $e');
                      if (sheet.mounted) update(() => saving = false);
                    }
                  }, child: Text(saving ? 'Menyimpan...' : 'Simpan transaksi'))),
              ],
            )),
          ),
        ));
    } finally { Future<void>.delayed(const Duration(milliseconds: 350), () { title.dispose(); amount.dispose(); }); }
  }

  Future<void> deleteTransaction(FinanceEntry entry) async {
    final ok = await showDialog<bool>(context: context, builder: (c) => AlertDialog(
      title: const Text('Hapus transaksi?'), content: Text(entry.title),
      actions: [TextButton(onPressed: () => Navigator.pop(c, false), child: const Text('Batal')),
        TextButton(onPressed: () => Navigator.pop(c, true), child: const Text('Hapus'))]));
    if (ok != true) return;
    try { await userTransactions.doc(entry.id).delete(); } catch (e) { message('Gagal menghapus: $e'); }
  }

  Widget moneyLine(FinanceEntry e) => panel(ListTile(
    contentPadding: EdgeInsets.zero,
    leading: CircleAvatar(backgroundColor: e.amount > 0 ? mfMint : const Color(0xFFFFE6E4),
      child: Icon(e.amount > 0 ? Icons.south_west : Icons.north_east,
        color: e.amount > 0 ? mfGreen : mfRed)),
    title: Text(e.title, maxLines: 1, overflow: TextOverflow.ellipsis,
      style: const TextStyle(fontWeight: FontWeight.w700)),
    subtitle: Text('${e.category} · ${e.wallet} · ${e.date.day}/${e.date.month}'),
    trailing: FittedBox(fit: BoxFit.scaleDown, child: Text(
      '${e.amount > 0 ? '+' : '−'}${idr(e.amount.abs())}',
      style: TextStyle(fontWeight: FontWeight.bold, color: e.amount > 0 ? mfGreen : mfRed))),
    onLongPress: () => deleteTransaction(e),
  ));

  Widget balanceCard() => Container(
    padding: const EdgeInsets.all(22),
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(25),
      gradient: const LinearGradient(colors: [Color(0xFF19B87A), Color(0xFF086846)],
        begin: Alignment.topLeft, end: Alignment.bottomRight),
    ),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      const Row(children: [
        Expanded(child: Text('TOTAL BALANCE', style: TextStyle(color: Colors.white70, letterSpacing: 1.4, fontSize: 11, fontWeight: FontWeight.w700))),
        Icon(Icons.account_balance_wallet_outlined, color: Colors.white),
      ]),
      const SizedBox(height: 11),
      FittedBox(fit: BoxFit.scaleDown, alignment: Alignment.centerLeft,
        child: Text(idr(balance), style: const TextStyle(fontSize: 31, fontWeight: FontWeight.w900, color: Colors.white))),
      const SizedBox(height: 18),
      Row(children: [
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Text('Pemasukan', style: TextStyle(color: Colors.white70, fontSize: 11)),
          Text(idr(totalIncome), style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700)),
        ])),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Text('Pengeluaran', style: TextStyle(color: Colors.white70, fontSize: 11)),
          Text(idr(totalExpense), style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700)),
        ])),
      ]),
    ]));

  Widget overviewRow() => Row(children: [
    Expanded(child: panel(Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      const Text('Pemasukan bulan ini', style: TextStyle(fontSize: 11)),
      const SizedBox(height: 8),
      Text(idr(monthIncome), style: const TextStyle(fontWeight: FontWeight.w800, color: mfGreen)),
    ]))),
    const SizedBox(width: 12),
    Expanded(child: panel(Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      const Text('Pengeluaran bulan ini', style: TextStyle(fontSize: 11)),
      const SizedBox(height: 8),
      Text(idr(monthExpense), style: const TextStyle(fontWeight: FontWeight.w800, color: mfRed)),
    ]))),
  ]);

  Widget chartTitle(String title, String subtitle) => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
    Text(title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
    const SizedBox(height: 4), Text(subtitle, style: TextStyle(fontSize: 12, color: secondary)),
  ]);

  Widget chartLegend() => const Wrap(spacing: 17, runSpacing: 6, children: [
    Row(mainAxisSize: MainAxisSize.min, children: [Icon(Icons.circle, size: 11, color: mfGreen), SizedBox(width: 5), Text('Pemasukan', style: TextStyle(fontSize: 11))]),
    Row(mainAxisSize: MainAxisSize.min, children: [Icon(Icons.circle, size: 11, color: mfRed), SizedBox(width: 5), Text('Pengeluaran', style: TextStyle(fontSize: 11))]),
  ]);

  Widget monthlyChart() {
    final now = DateTime.now();
    final months = List.generate(6, (i) => DateTime(now.year, now.month - 5 + i));
    final incomeData = months.map((m) => entries.where((e) => e.amount > 0 && thisMonth(e.date, m))
      .fold(0.0, (double s, e) => s + e.amount)).toList();
    final expenseData = months.map((m) => entries.where((e) => e.amount < 0 && thisMonth(e.date, m))
      .fold(0.0, (double s, e) => s - e.amount)).toList();
    final maxValue = math.max(1.0, [...incomeData, ...expenseData].fold(0.0, math.max));
    return panel(Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      chartTitle('Cash flow', 'Pemasukan vs pengeluaran · 6 bulan terakhir'),
      const SizedBox(height: 14), chartLegend(), const SizedBox(height: 22),
      SizedBox(height: 160, child: Row(crossAxisAlignment: CrossAxisAlignment.end,
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: List.generate(months.length, (i) => Expanded(child: Column(children: [
          Expanded(child: Row(crossAxisAlignment: CrossAxisAlignment.end,
            mainAxisAlignment: MainAxisAlignment.center, children: [
              _bar(incomeData[i] / maxValue, mfGreen),
              const SizedBox(width: 5),
              _bar(expenseData[i] / maxValue, mfRed),
            ])),
          const SizedBox(height: 10),
          Text(monthLabel(months[i]), style: TextStyle(fontSize: 11, color: secondary)),
        ]))),
      )),
    ]));
  }

  Widget _bar(double fraction, Color color) => Container(
    width: 12, height: math.max(3.0, 128 * fraction),
    decoration: BoxDecoration(color: fraction > 0 ? color : color.withValues(alpha: .13),
      borderRadius: const BorderRadius.vertical(top: Radius.circular(6))));

  // Category colors stay stable even when the spending ranking changes.
  Color colorForCategory(String category) {
    const fixed = <String, Color>{
      'Makanan': mfOrange,
      'Transportasi': mfBlue,
      'Belanja': mfPurple,
      'Tagihan': mfRed,
      'Hiburan': mfTeal,
      'Kesehatan': mfGreen,
      'Lainnya': mfRose,
    };
    return fixed[category] ?? mfGreen;
  }


  Map<String, double> get categorySpending {
    final result = <String, double>{};
    final now = DateTime.now();
    for (final e in entries) {
      if (e.amount < 0 && thisMonth(e.date, now)) {
        result[e.category] = (result[e.category] ?? 0) - e.amount;
      }
    }
    return result;
  }

  Widget categoryChart() {
    final data = categorySpending.entries.toList()..sort((a, b) => b.value.compareTo(a.value));
    final sum = data.fold(0.0, (double s, e) => s + e.value);
    final donutColors = data.map((e) => colorForCategory(e.key)).toList();
    return panel(Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      chartTitle('Kategori pengeluaran', 'Distribusi bulan ${monthLabel(DateTime.now())}'),
      const SizedBox(height: 20),
      if (data.isEmpty) Center(child: Padding(padding: const EdgeInsets.symmetric(vertical: 27),
        child: Text('Belum ada pengeluaran.\nDiagram akan terisi otomatis.',
          textAlign: TextAlign.center, style: TextStyle(color: secondary))))
      else ...[
        Center(child: SizedBox(width: 172, height: 172, child: CustomPaint(
          painter: DonutPainter(values: data.map((e) => e.value).toList(), colors: donutColors),
          child: Center(child: Column(mainAxisSize: MainAxisSize.min, children: [
            Text('Total', style: TextStyle(color: secondary, fontSize: 12)),
            Text(idr(sum), style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15)),
          ])),
        ))),
        const SizedBox(height: 22),
        ...List.generate(data.length, (i) => Padding(padding: const EdgeInsets.only(bottom: 11),
          child: Row(children: [
            CircleAvatar(radius: 5, backgroundColor: donutColors[i]),
            const SizedBox(width: 9), Expanded(child: Text(data[i].key)),
            Text('${(100 * data[i].value / sum).round()}%', style: const TextStyle(fontWeight: FontWeight.w700)),
            const SizedBox(width: 12),
            Text(idr(data[i].value), style: TextStyle(color: secondary, fontSize: 11)),
          ]))),
      ],
    ]));
  }

  Widget incomeExpenseDonut() {
    final incoming = monthIncome;
    final outgoing = monthExpense;
    final volume = incoming + outgoing;
    final values = [incoming, outgoing];
    return panel(Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      chartTitle('Komposisi arus kas', 'Porsi uang masuk dan keluar bulan ini'),
      const SizedBox(height: 18),
      if (volume == 0)
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 24),
          child: Center(child: Column(children: [
            Icon(Icons.donut_large_outlined, size: 44, color: secondary),
            const SizedBox(height: 10),
            Text('Belum ada data bulan ini', style: TextStyle(color: secondary)),
            const SizedBox(height: 4),
            Text('Tambahkan transaksi untuk melihat diagram.',
              textAlign: TextAlign.center, style: TextStyle(color: secondary, fontSize: 12)),
          ])),
        )
      else ...[
        Center(child: SizedBox(width: 170, height: 170,
          child: CustomPaint(
            painter: DonutPainter(values: values, colors: const [mfGreen, mfRed]),
            child: Center(child: Column(mainAxisSize: MainAxisSize.min, children: [
              Text('Total arus kas', style: TextStyle(color: secondary, fontSize: 11)),
              Text(idr(volume), style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800)),
            ])),
          ),
        )),
        const SizedBox(height: 18),
        Row(children: [
          Expanded(child: _flowLegend('Pemasukan', incoming / volume, mfGreen)),
          const SizedBox(width: 12),
          Expanded(child: _flowLegend('Pengeluaran', outgoing / volume, mfRed)),
        ]),
        const SizedBox(height: 10),
        Text('Persentase berdasarkan volume transaksi, bukan persentase saldo.',
          style: TextStyle(color: secondary, fontSize: 11)),
      ],
    ]));
  }

  Widget _flowLegend(String label, double fraction, Color color) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Row(children: [
        Icon(Icons.circle, color: color, size: 12),
        const SizedBox(width: 6),
        Flexible(child: Text(label, style: const TextStyle(fontSize: 12))),
      ]),
      const SizedBox(height: 5),
      Text('${(fraction * 100).round()}%',
        style: TextStyle(fontSize: 21, fontWeight: FontWeight.w800, color: color)),
    ],
  );

  Widget home() {
    final hour = DateTime.now().hour;
    final greeting = hour < 11 && hour >= 5 ? 'Selamat pagi' : hour < 15 && hour >= 11
      ? 'Selamat siang' : hour < 19 && hour >= 15 ? 'Selamat sore' : 'Selamat malam';
    final profileName = FirebaseAuth.instance.currentUser?.displayName?.trim() ?? '';
    final name = profileName.isEmpty ? 'Pengguna' : profileName;
    return ListView(padding: const EdgeInsets.fromLTRB(20, 14, 20, 108), children: [
      Text('$greeting, $name', style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w800)),
      const SizedBox(height: 4), Text('Setiap rupiah punya cerita.', style: TextStyle(color: secondary)),
      const SizedBox(height: 23), balanceCard(), const SizedBox(height: 14), overviewRow(),
      const SizedBox(height: 24), heading('Statistik bulan ini', action: () => setState(() => tab = 3)),
      const SizedBox(height: 12), monthlySummaryCard(),
      const SizedBox(height: 24), heading('Transaksi terbaru', action: () => setState(() => tab = 1)),
      const SizedBox(height: 12),
      if (entries.isEmpty) panel(Text('Belum ada transaksi. Tambahkan pemasukan pertama kamu untuk memulai.', style: TextStyle(color: secondary)))
      else ...sorted.take(3).map((e) => Padding(padding: const EdgeInsets.only(bottom: 10), child: moneyLine(e))),
    ]);
  }

  Widget transactionPage() => ListView(padding: const EdgeInsets.fromLTRB(20, 14, 20, 108), children: [
    heading('Transaksi'), const SizedBox(height: 6), Text('Riwayat uang masuk dan keluar', style: TextStyle(color: secondary)),
    const SizedBox(height: 20), overviewRow(), const SizedBox(height: 22),
    if (entries.isEmpty) panel(const Text('Belum ada transaksi. Tekan + untuk mulai mencatat.'))
    else ...sorted.map((e) => Padding(padding: const EdgeInsets.only(bottom: 10), child: moneyLine(e))),
    const SizedBox(height: 10),
    if (entries.isNotEmpty) Text('Tekan lama transaksi untuk menghapus.',
      style: TextStyle(color: secondary, fontSize: 11)),
  ]);

  Widget walletPage() => ListView(padding: const EdgeInsets.fromLTRB(20, 14, 20, 108), children: [
    heading('Dompet'), const SizedBox(height: 6),
    Text('Saldo setiap dompet dihitung dari transaksi.', style: TextStyle(color: secondary)),
    const SizedBox(height: 20), balanceCard(), const SizedBox(height: 23),
    heading('Dompet saya', action: addWallet), const SizedBox(height: 12),
    if (wallets.isEmpty) panel(Column(children: [
      const Icon(Icons.account_balance_wallet_outlined, size: 40, color: mfGreen),
      const SizedBox(height: 11), const Text('Belum ada dompet'),
      const SizedBox(height: 12), FilledButton.icon(onPressed: addWallet,
        icon: const Icon(Icons.add), label: const Text('Tambah dompet')),
    ]))
    else ...wallets.map((w) => Padding(padding: const EdgeInsets.only(bottom: 12), child: panel(
      ListTile(contentPadding: EdgeInsets.zero,
        leading: const CircleAvatar(backgroundColor: mfMint,
          child: Icon(Icons.account_balance_wallet_outlined, color: mfGreen)),
        title: Text(w, style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: const Text('Saldo awal Rp0'),
        trailing: Text(idr(walletBalance(w)), style: const TextStyle(fontWeight: FontWeight.bold)),
      )))),
  ]);

  /// Small dashboard overview. The in-depth charts belong to Analytics, not Home.
  Widget monthlySummaryCard() {
    final net = monthIncome - monthExpense;
    final rate = monthIncome <= 0 ? 0.0 : ((monthIncome - monthExpense) / monthIncome * 100);
    return panel(Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      chartTitle('Ringkasan bulan berjalan', 'Berdasarkan transaksi yang kamu input'),
      const SizedBox(height: 16),
      Row(children: [
        Expanded(child: _metricTile('Uang masuk', idr(monthIncome), mfGreen, Icons.call_received_rounded)),
        const SizedBox(width: 10),
        Expanded(child: _metricTile('Uang keluar', idr(monthExpense), mfRed, Icons.call_made_rounded)),
      ]),
      const Divider(height: 26),
      Row(children: [
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('Arus kas bersih', style: TextStyle(fontSize: 12, color: secondary)),
          const SizedBox(height: 4),
          Text(idr(net), style: TextStyle(color: net >= 0 ? mfGreen : mfRed,
              fontSize: 17, fontWeight: FontWeight.w800)),
        ])),
        Text(monthIncome <= 0 ? 'Belum ada pemasukan' : '${rate.toStringAsFixed(0)}% tersisa dari pemasukan',
          style: TextStyle(color: secondary, fontSize: 10)),
      ]),
    ]));
  }

  Widget _metricTile(String label, String value, Color color, IconData icon) =>
    Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Row(children: [Icon(icon, size: 16, color: color), const SizedBox(width: 4),
        Flexible(child: Text(label, style: TextStyle(fontSize: 11, color: secondary)))]),
      const SizedBox(height: 8),
      FittedBox(fit: BoxFit.scaleDown, alignment: Alignment.centerLeft,
        child: Text(value, style: TextStyle(color: color, fontSize: 16, fontWeight: FontWeight.w800))),
    ]);

  Widget _analyticsSelector() {
    const titles = ['Statistik', 'Grafik batang', 'Tren saldo', 'Kategori'];
    const icons = [Icons.analytics_outlined, Icons.bar_chart_rounded,
      Icons.show_chart_rounded, Icons.donut_large_rounded];
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(children: List.generate(titles.length, (index) {
        final selected = analyticsTab == index;
        return Padding(
          padding: const EdgeInsets.only(right: 8),
          child: ChoiceChip(
            showCheckmark: false,
            selected: selected,
            avatar: Icon(icons[index], size: 16, color: selected ? Colors.white : mfGreen),
            label: Text(titles[index], style: TextStyle(color: selected ? Colors.white : onSurface,
              fontWeight: selected ? FontWeight.w700 : FontWeight.w500)),
            selectedColor: mfGreen,
            onSelected: (_) => setState(() => analyticsTab = index),
          ),
        );
      })),
    );
  }

  /// A month-by-month net cash flow chart, built directly from the user entries.
  /// Savings can go negative. The zero baseline remains visible.
  Widget netFlowChart() {
    final now = DateTime.now();
    final months = List.generate(6, (i) => DateTime(now.year, now.month - 5 + i));
    final nets = months.map((m) => entries.where((e) => thisMonth(e.date, m))
      .fold(0.0, (double sum, e) => sum + e.amount)).toList();
    final maximum = math.max(1.0, nets.map((n) => n.abs()).fold(0.0, math.max));
    final noData = nets.every((n) => n == 0);
    return panel(Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      chartTitle('Arus kas bersih', 'Pemasukan dikurangi pengeluaran setiap bulan'),
      const SizedBox(height: 16),
      if (noData) _emptyAnalytics('Belum ada data arus kas', Icons.bar_chart_rounded)
      else SizedBox(height: 184, child: Column(children: [
        Expanded(child: Row(children: List.generate(6, (index) {
          final value = nets[index];
          return Expanded(child: Column(children: [
            Expanded(child: Align(alignment: Alignment.bottomCenter,
              child: Container(width: 19,
                height: math.max(3, 65 * math.max(0, value) / maximum),
                decoration: BoxDecoration(color: mfGreen, borderRadius: BorderRadius.circular(5))))),
            Container(height: 1, color: secondary.withValues(alpha: .4)),
            Expanded(child: Align(alignment: Alignment.topCenter,
              child: Container(width: 19,
                height: math.max(3, 65 * math.max(0, -value) / maximum),
                decoration: BoxDecoration(color: mfRed, borderRadius: BorderRadius.circular(5))))),
            const SizedBox(height: 8),
            Text(monthLabel(months[index]), style: TextStyle(fontSize: 10, color: secondary)),
          ]));
        }))),
      ])),
      const SizedBox(height: 12), chartLegend(),
    ]));
  }

  /// Running balance starting at zero, including transactions before the 6-month window.
  /// The graph plots end-of-month balance to represent the money actually remaining.
  Widget balanceTrendChart() {
    final now = DateTime.now();
    final months = List.generate(6, (i) => DateTime(now.year, now.month - 5 + i));
    final balances = months.map((m) {
      final cutoff = DateTime(m.year, m.month + 1);
      return entries.where((e) => e.date.isBefore(cutoff))
        .fold(0.0, (double sum, e) => sum + e.amount);
    }).toList();
    return panel(Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      chartTitle('Tren saldo', 'Saldo kumulatif pada akhir setiap bulan'),
      const SizedBox(height: 9),
      Text(idr(balances.last), style: TextStyle(fontSize: 25, fontWeight: FontWeight.w900,
        color: balances.last >= 0 ? mfGreen : mfRed)),
      const SizedBox(height: 18),
      if (entries.isEmpty) _emptyAnalytics('Tambah transaksi agar tren saldo terlihat', Icons.show_chart)
      else SizedBox(height: 165, child: CustomPaint(
        painter: BalanceLinePainter(balances: balances, positive: mfGreen, negative: mfRed,
          guideline: secondary.withValues(alpha: .2)),
        child: const SizedBox.expand(),
      )),
      const SizedBox(height: 10),
      Row(mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: months.map((m) => Text(monthLabel(m), style: TextStyle(fontSize: 11, color: secondary))).toList()),
    ]));
  }

  Widget _emptyAnalytics(String message, IconData icon) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 28),
    child: Center(child: Column(children: [
      Icon(icon, color: secondary, size: 40),
      const SizedBox(height: 9),
      Text(message, textAlign: TextAlign.center, style: TextStyle(color: secondary, fontSize: 12)),
    ])),
  );

  Widget statisticsPage() {
    final transactionCount = entries.where((e) => thisMonth(e.date, DateTime.now())).length;
    final expenseEntries = entries.where((e) => e.amount < 0 && thisMonth(e.date, DateTime.now())).toList();
    final meanExpense = expenseEntries.isEmpty ? 0.0 : monthExpense / expenseEntries.length;
    final largestExpense = expenseEntries.isEmpty ? 0.0 : expenseEntries.map((e) => -e.amount).reduce(math.max);
    return Column(children: [
      monthlySummaryCard(), const SizedBox(height: 14),
      panel(Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        chartTitle('Aktivitas keuangan', 'Indikator dari transaksi bulan ini'),
        const SizedBox(height: 18),
        Row(children: [
          Expanded(child: _metricTile('Total transaksi', '$transactionCount transaksi', mfBlue, Icons.receipt_long_outlined)),
          Expanded(child: _metricTile('Rata-rata belanja', idr(meanExpense), mfOrange, Icons.calculate_outlined)),
        ]),
        const SizedBox(height: 18),
        _metricTile('Pengeluaran terbesar', idr(largestExpense), mfPurple, Icons.arrow_upward_rounded),
      ])),
      const SizedBox(height: 14), incomeExpenseDonut(),
    ]);
  }

  Widget insightPage() => ListView(
    padding: const EdgeInsets.fromLTRB(20, 14, 20, 108),
    children: [
      heading('Analitik'),
      const SizedBox(height: 6),
      Text('Berbagai cara memahami uang masuk dan keluar.',
        style: TextStyle(color: secondary)),
      const SizedBox(height: 20),
      _analyticsSelector(),
      const SizedBox(height: 20),
      if (analyticsTab == 0) statisticsPage(),
      if (analyticsTab == 1) ...[
        monthlyChart(), const SizedBox(height: 14), netFlowChart(),
      ],
      if (analyticsTab == 2) ...[
        balanceTrendChart(), const SizedBox(height: 14),
        panel(const Text('Tren saldo mengukur perubahan jumlah uang yang tersisa, bukan sekadar total transaksi.')),
      ],
      if (analyticsTab == 3) ...[
        categoryChart(), const SizedBox(height: 14),
        panel(const Text('Warna kategori dibuat berbeda dan konsisten untuk memudahkan perbandingan.')),
      ],
    ],
  );

  // Semua insight dihitung dari transaksi milik user yang sedang login.
  // Ini bukan pemanggilan LLM: tidak mengirim data finansial ke layanan AI.
  List<FinanceEntry> expensesInMonth(DateTime m) => entries.where((e) =>
      e.amount < 0 && e.date.year == m.year && e.date.month == m.month).toList();

  String percentChange(double current, double previous) {
    if (previous <= 0) return 'Belum tersedia pembanding yang cukup.';
    final p = (current - previous) / previous * 100;
    return '${p >= 0 ? 'naik' : 'turun'} ${p.abs().toStringAsFixed(1)}%';
  }

  String coachAnswer(String question) {
    final now = DateTime.now();
    final previous = DateTime(now.year, now.month - 1, 1);
    final currentExpenses = expensesInMonth(now);
    final lastExpenses = expensesInMonth(previous);
    final spent = currentExpenses.fold<double>(0, (total, e) => total - e.amount);
    final previousSpent = lastExpenses.fold<double>(0, (total, e) => total - e.amount);
    if (currentExpenses.isEmpty) {
      return 'Belum ada catatan pengeluaran bulan ini. Saldo dan insight dimulai dari Rp0. '
          'Tambahkan transaksi di tombol +, lalu saya akan menghitung kategori paling besar, '
          'perubahan bulanan, dan pola belanja kamu. Saya tidak akan membuat angka contoh.';
    }
    final perCategory = <String, double>{};
    final frequency = <String, int>{};
    for (final e in currentExpenses) {
      perCategory[e.category] = (perCategory[e.category] ?? 0) - e.amount;
      final name = e.title.trim().toLowerCase();
      if (name.isNotEmpty) frequency[name] = (frequency[name] ?? 0) + 1;
    }
    final categories = perCategory.entries.toList()..sort((a,b) => b.value.compareTo(a.value));
    final top = categories.first;
    final share = spent == 0 ? 0.0 : top.value / spent * 100;
    final biggest = [...currentExpenses]..sort((a,b) => a.amount.compareTo(b.amount));
    final recurring = frequency.entries.where((e) => e.value >= 2).toList()
      ..sort((a,b) => b.value.compareTo(a.value));
    final ratio = monthIncome > 0 ? spent / monthIncome * 100 : null;
    final comparison = lastExpenses.isEmpty
        ? 'Belum cukup catatan bulan lalu untuk membandingkan tren.'
        : 'Dibanding bulan lalu (${idr(previousSpent)}), pengeluaran ${percentChange(spent, previousSpent)}.';

    if (question == 'Kenapa saya boros bulan ini?') {
      return 'Dari ${currentExpenses.length} transaksi bulan ini, kamu mengeluarkan ${idr(spent)}. '
          'Kategori paling besar adalah ${top.key}: ${idr(top.value)} (${share.toStringAsFixed(0)}% dari pengeluaran). '
          '$comparison\n\n'
          '${ratio == null ? 'Belum ada pemasukan tercatat bulan ini, jadi saya belum bisa menghitung porsi belanja terhadap pemasukan.' : 'Pengeluaran setara ${ratio.toStringAsFixed(0)}% dari pemasukan bulan ini.'}\n\n'
          'Saran: tinjau transaksi ${top.key} satu per satu dan tentukan batas pengeluaran kategori ini untuk bulan depan. '
          'Ini indikasi dari catatan transaksi, bukan penilaian bahwa semua pengeluaran tersebut tidak perlu.';
    }
    if (question == 'Saya paling boros di mana?') {
      return 'Rincian kategori terbesar bulan ini:\n${categories.take(5).map((e) =>
          '• ${e.key}: ${idr(e.value)} (${(e.value / spent * 100).toStringAsFixed(0)}%)').join('\n')}\n\n'
          'Mulailah evaluasi dari ${top.key} karena porsinya paling tinggi. Pengeluaran penting seperti tagihan atau kesehatan tidak otomatis bisa dikurangi.';
    }
    if (question == 'Apa yang berubah dari bulan lalu?') {
      if (lastExpenses.isEmpty) return 'Belum ada data pengeluaran bulan lalu. Catat transaksi rutin agar tren bulanan bisa dibandingkan secara adil.';
      return 'Bulan lalu: ${idr(previousSpent)} dari ${lastExpenses.length} transaksi. '
          'Bulan ini: ${idr(spent)} dari ${currentExpenses.length} transaksi. '
          'Pengeluaran ${percentChange(spent, previousSpent)} (${idr((spent-previousSpent).abs())} selisih absolut).\n\n'
          'Perbandingan bulan berjalan bisa tidak seimbang jika bulan ini belum selesai.';
    }
    if (question == 'Transaksi mana yang perlu saya cek?') {
      final topThree = biggest.take(3).map((e) =>
          '• ${e.title}: ${idr(-e.amount)} (${e.category})').join('\n');
      final repeated = recurring.isEmpty ? 'Tidak ada judul transaksi berulang yang terdeteksi.' :
          'Judul transaksi berulang: ${recurring.take(3).map((e) => '${e.key} (${e.value}x)').join(', ')}.';
      return 'Tiga pengeluaran terbesar:\n$topThree\n\n$repeated\n\n'
          'Periksa apakah pembelian yang berulang memang diperlukan. Transaksi berbeda dengan judul sama bisa saja tidak terkait langganan.';
    }
    if (question == 'Bagaimana cara lebih hemat?') {
      final savingTarget = top.value * .10;
      return 'Mulailah dari kategori ${top.key}, yang totalnya ${idr(top.value)} bulan ini. '
          'Sebagai simulasi, pengurangan 10% di kategori tersebut berarti menghemat sekitar ${idr(savingTarget)} per bulan.\n\n'
          'Langkah praktis: tetapkan batas mingguan, catat transaksi segera, dan lihat grafik kategori sebelum belanja lagi. '
          'Angka penghematan ini simulasi, bukan prediksi pasti.';
    }
    return 'Pilih pertanyaan yang tersedia agar analisis dapat dihitung langsung dari data transaksi.';
  }

  Widget coachPage() {
    const questions = [
      'Kenapa saya boros bulan ini?',
      'Saya paling boros di mana?',
      'Apa yang berubah dari bulan lalu?',
      'Transaksi mana yang perlu saya cek?',
      'Bagaimana cara lebih hemat?',
    ];
    final now = DateTime.now();
    final expenses = expensesInMonth(now);
    final spending = expenses.fold<double>(0, (s,e) => s-e.amount);
    final categoryTotals = <String,double>{};
    for (final e in expenses) { categoryTotals[e.category] = (categoryTotals[e.category] ?? 0) - e.amount; }
    final leading = categoryTotals.entries.toList()..sort((a,b) => b.value.compareTo(a.value));
    return ListView(padding: const EdgeInsets.fromLTRB(20, 14, 20, 112), children: [
      Row(children: [
        Container(padding: const EdgeInsets.all(11), decoration: BoxDecoration(
          color: widget.dark ? const Color(0xFF1A3B2D) : mfMint,
          borderRadius: BorderRadius.circular(14)),
          child: const Icon(Icons.auto_awesome_rounded, color: mfGreen, size: 26)),
        const SizedBox(width: 12),
        const Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('MoneyFlow Coach', style: TextStyle(fontSize: 21, fontWeight: FontWeight.w800)),
          Text('Cari tahu ke mana uangmu pergi', style: TextStyle(fontSize: 12)),
        ])),
      ]),
      const SizedBox(height: 15),
      panel(Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('Pengeluaran ${monthLabel(now)}', style: TextStyle(color: secondary)),
        const SizedBox(height: 5),
        Text(idr(spending), style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w900)),
        const SizedBox(height: 9),
        Text(leading.isEmpty ? 'Belum ada transaksi untuk dianalisis.' :
          'Kategori terbesar: ${leading.first.key} • ${idr(leading.first.value)}',
          style: TextStyle(color: secondary)),
      ])),
      const SizedBox(height: 20),
      heading('Apa yang ingin kamu ketahui?'),
      const SizedBox(height: 10),
      Wrap(spacing: 8, runSpacing: 8, children: questions.map((question) =>
        ChoiceChip(label: Text(question), selected: coachQuestion == question,
          selectedColor: widget.dark ? const Color(0xFF1A3B2D) : mfMint,
          onSelected: (_) => setState(() => coachQuestion = question))).toList()),
      const SizedBox(height: 17),
      panel(Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Row(children: [Icon(Icons.insights_rounded, color: mfGreen, size: 22),
          SizedBox(width: 8), Text('Analisis transaksi', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16))]),
        const SizedBox(height: 12),
        Text(coachQuestion, style: const TextStyle(fontWeight: FontWeight.w700)),
        const SizedBox(height: 10),
        SelectableText(coachAnswer(coachQuestion), style: const TextStyle(height: 1.55)),
      ])),
      const SizedBox(height: 12),
      Text('Insight dihitung lokal dari transaksi akun kamu. Belum memakai AI generatif atau mengirim data ke API eksternal. '
          'Hasil hanya berdasarkan transaksi yang sudah dicatat, bukan seluruh aktivitas rekening.',
        style: TextStyle(fontSize: 11, color: secondary)),
    ]);
  }

  Future<void> editDisplayName() async {
    final controller = TextEditingController(
      text: FirebaseAuth.instance.currentUser?.displayName ?? '',
    );
    final newName = await showDialog<String>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Ubah nama pengguna'),
        content: TextField(
          controller: controller,
          textCapitalization: TextCapitalization.words,
          autofocus: true,
          maxLength: 40,
          decoration: const InputDecoration(labelText: 'Nama panggilan / nama lengkap'),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(dialogContext), child: const Text('Batal')),
          FilledButton(onPressed: () => Navigator.pop(dialogContext, controller.text.trim()), child: const Text('Simpan')),
        ],
      ),
    );
    controller.dispose();
    if (newName == null || !mounted) return;
    if (newName.length < 2) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Nama minimal 2 karakter.')));
      return;
    }
    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user == null) return;
      await user.updateDisplayName(newName);
      await FirebaseFirestore.instance.collection('users').doc(user.uid)
          .set({'displayName': newName}, SetOptions(merge: true));
      await user.reload();
      if (mounted) setState(() {});
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Gagal menyimpan nama: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        titleSpacing: 20, title: Row(children: [
          ClipRRect(borderRadius: BorderRadius.circular(10),
            child: Image.asset('assets/images/moneyflow_logo.png', width: 34, height: 34)),
          const SizedBox(width: 9), const Text('MoneyFlow', style: TextStyle(fontWeight: FontWeight.w900)),
        ]),
        actions: [
          IconButton(tooltip: widget.dark ? 'Light mode' : 'Dark mode',
            onPressed: () => widget.onThemeChanged(!widget.dark),
            icon: Icon(widget.dark ? Icons.light_mode_outlined : Icons.dark_mode_outlined)),
          PopupMenuButton<String>(tooltip: 'Akun', icon: const Icon(Icons.account_circle_outlined),
            onSelected: (s) async {
              if (s == 'name') await editDisplayName();
              if (s == 'theme') widget.onThemeChanged(!widget.dark);
              if (s == 'logout') await FirebaseAuth.instance.signOut();
            }, itemBuilder: (_) => [
              const PopupMenuItem(value: 'name', child: Text('Ubah nama pengguna')),
              PopupMenuItem(value: 'theme', child: Text(widget.dark ? 'Light mode' : 'Dark mode')),
              PopupMenuItem(value: 'logout', child: const Text('Keluar akun')),
            ]),
        ],
      ),
      body: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        stream: userWallets.snapshots(),
        builder: (context, wSnap) {
          if (wSnap.hasError) return Center(child: Text('Gagal memuat dompet: ${wSnap.error}'));
          if (!wSnap.hasData) return const Center(child: CircularProgressIndicator());
          wallets = wSnap.data!.docs.map((e) => (e.data()['name'] ?? '').toString())
            .where((e) => e.isNotEmpty).toList()..sort();
          return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
            stream: userTransactions.snapshots(),
            builder: (context, tSnap) {
              if (tSnap.hasError) return Center(child: Text('Gagal memuat transaksi: ${tSnap.error}'));
              if (!tSnap.hasData) return const Center(child: CircularProgressIndicator());
              entries = tSnap.data!.docs.map(FinanceEntry.fromDoc).toList();
              return IndexedStack(index: tab, children: [home(), transactionPage(), walletPage(), insightPage(), coachPage()]);
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: newTransaction, backgroundColor: mfGreen, foregroundColor: Colors.white,
        child: const Icon(Icons.add)),
      bottomNavigationBar: NavigationBar(
        selectedIndex: tab, onDestinationSelected: (i) => setState(() => tab = i),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.dashboard_outlined), selectedIcon: Icon(Icons.dashboard), label: 'Home'),
          NavigationDestination(icon: Icon(Icons.receipt_long_outlined), selectedIcon: Icon(Icons.receipt_long), label: 'Transaksi'),
          NavigationDestination(icon: Icon(Icons.account_balance_wallet_outlined), selectedIcon: Icon(Icons.account_balance_wallet), label: 'Dompet'),
          NavigationDestination(icon: Icon(Icons.bar_chart_outlined), selectedIcon: Icon(Icons.bar_chart), label: 'Analitik'),
          NavigationDestination(icon: Icon(Icons.auto_awesome_outlined), selectedIcon: Icon(Icons.auto_awesome), label: 'Coach'),
        ],
      ),
    );
  }
}

class DonutPainter extends CustomPainter {
  DonutPainter({required this.values, required this.colors});
  final List<double> values;
  final List<Color> colors;
  @override
  void paint(Canvas canvas, Size size) {
    final total = values.fold(0.0, (a, b) => a + b);
    if (total <= 0) return;
    final rect = Rect.fromLTWH(7, 7, size.width - 14, size.height - 14);
    final pen = Paint()..isAntiAlias = true..style = PaintingStyle.stroke
      ..strokeWidth = 20..strokeCap = StrokeCap.butt;
    double start = -math.pi / 2;
    for (var i = 0; i < values.length; i++) {
      final sweep = values[i] / total * math.pi * 2;
      pen.color = colors[i % colors.length];
      canvas.drawArc(rect, start, sweep, false, pen);
      start += sweep;
    }
  }
  @override
  bool shouldRepaint(DonutPainter old) =>
      old.values.toString() != values.toString() ||
      old.colors.toString() != colors.toString();
}

/// Draw a six-month running balance as a line chart, with zero reference grid.
class BalanceLinePainter extends CustomPainter {
  BalanceLinePainter({required this.balances, required this.positive,
    required this.negative, required this.guideline});
  final List<double> balances;
  final Color positive;
  final Color negative;
  final Color guideline;

  @override
  void paint(Canvas canvas, Size size) {
    if (balances.isEmpty) return;
    final minimum = math.min(0.0, balances.reduce(math.min));
    final maximum = math.max(0.0, balances.reduce(math.max));
    final range = math.max(1.0, maximum - minimum);
    const inset = 12.0;
    final usableHeight = math.max(1.0, size.height - inset * 2);
    final usableWidth = math.max(1.0, size.width - inset * 2);
    double y(double value) => inset + ((maximum - value) / range) * usableHeight;
    final grid = Paint()..color = guideline..strokeWidth = 1;
    canvas.drawLine(Offset(inset, y(0)), Offset(size.width - inset, y(0)), grid);
    final points = List.generate(balances.length, (i) => Offset(
      inset + usableWidth * i / math.max(1, balances.length - 1), y(balances[i])));
    final path = Path()..moveTo(points.first.dx, points.first.dy);
    for (var i = 1; i < points.length; i++) {
      path.lineTo(points[i].dx, points[i].dy);
    }
    final color = balances.last >= 0 ? positive : negative;
    canvas.drawPath(path, Paint()..color = color..strokeWidth = 3
      ..style = PaintingStyle.stroke..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round);
    for (final point in points) {
      canvas.drawCircle(point, 4.0, Paint()..color = color);
      canvas.drawCircle(point, 1.8, Paint()..color = const Color(0xFFFFFFFF));
    }
  }

  @override
  bool shouldRepaint(BalanceLinePainter oldDelegate) =>
    oldDelegate.balances.toString() != balances.toString() ||
    oldDelegate.positive != positive || oldDelegate.negative != negative;
}
