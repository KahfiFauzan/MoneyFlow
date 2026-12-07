import 'dart:async';
import 'package:material_ui/material_ui.dart';
import 'moneyflow_language.dart';
import 'package:shadcn_ui/shadcn_ui.dart';
import 'brand_lockup.dart';
import '../features/profile/data/profile_photo_store.dart';
import '../features/profile/presentation/profile_photo_page.dart';

const creatorCredit = 'Created by Kahfi Fauzan Habibi';
const demoAccountName = 'Kahfi';

String accountFirstName(String? displayName) {
  final value = displayName?.trim() ?? '';
  return value.isEmpty ? '' : value.split(RegExp(r'\s+')).first;
}

class CreatorCredit extends StatelessWidget {
  const CreatorCredit({super.key});
  @override
  Widget build(BuildContext context) => Text(creatorCredit, textAlign: TextAlign.center,
    style: TextStyle(color: ShadTheme.of(context).colorScheme.mutedForeground,
      fontSize: 12, fontWeight: FontWeight.w500, height: 1.4));
}

class AccountGreeting extends StatefulWidget {
  const AccountGreeting({super.key, this.displayName,this.photo,this.onProfile});
  final String? displayName;
  final ProfilePhoto? photo;
  final VoidCallback? onProfile;
  @override
  State<AccountGreeting> createState()=>_AccountGreetingState();
}
class _AccountGreetingState extends State<AccountGreeting> with WidgetsBindingObserver {
  DateTime now=DateTime.now();
  Timer? timer;
  void tick() { if(mounted) setState(()=>now=DateTime.now()); }
  @override
  void initState(){super.initState();WidgetsBinding.instance.addObserver(this);timer=Timer.periodic(const Duration(seconds:30),(_)=>tick());}
  @override
  void didChangeAppLifecycleState(AppLifecycleState state){if(state==AppLifecycleState.resumed)tick();}
  @override
  void dispose(){timer?.cancel();WidgetsBinding.instance.removeObserver(this);super.dispose();}
  @override
  Widget build(BuildContext context) {
    final name = accountFirstName(widget.displayName);
    final english=MoneyFlowLanguage.maybeOf(context)?.english ?? false;
    final colors = ShadTheme.of(context).colorScheme;
    return Row(children: [
      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(name.isEmpty ? greetingLabel(now,english:english) : '${greetingLabel(now,english:english)}, $name',
          maxLines: 2, overflow: TextOverflow.ellipsis,
          style: TextStyle(fontSize: MediaQuery.sizeOf(context).width < 600 ? 21 : 26, fontWeight: FontWeight.w600, letterSpacing: -.5,
            color: colors.foreground)),
        const SizedBox(height: 4),
        Text(localTimestamp(now,english:english), style: TextStyle(fontSize: 13, color: colors.mutedForeground)),
      ])),
      if (name.isNotEmpty || widget.onProfile!=null) ...[
        const SizedBox(width: 8),
        ProfileAvatar(name:widget.displayName??'',photo:widget.photo,size:34,onTap:widget.onProfile),
      ],
    ]);
  }
}

Future<void> openAboutMoneyFlow(BuildContext context) => Navigator.of(context).push<void>(
  MaterialPageRoute(builder: (context) => Scaffold(
    appBar: AppBar(title: Text(tr(context,'Tentang MoneyFlow','About MoneyFlow'))),
    body: SafeArea(child: Center(child: SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 420),
        child: Column(children: [
          const BrandLockup(large: true),
          const SizedBox(height: 18),
          const Text('Pencatatan keuangan pribadi', textAlign: TextAlign.center,
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500)),
          const SizedBox(height: 28),
          const Divider(),
          const SizedBox(height: 22),
          const CreatorCredit(),
          const SizedBox(height: 5),
          Text(tr(context,'Desain dan pengembangan oleh Kahfi Fauzan Habibi.','Designed and developed by Kahfi Fauzan Habibi.'), textAlign: TextAlign.center,
            style: TextStyle(fontSize: 13, color: ShadTheme.of(context).colorScheme.mutedForeground)),
          const SizedBox(height: 28),
          const Text('MoneyFlow mencatat transaksi dan saldo yang kamu masukkan. Aplikasi ini bukan bank atau layanan pembayaran.',
            textAlign: TextAlign.center, style: TextStyle(fontSize: 13, height: 1.5)),
        ])),
    ))),
  )),
);
