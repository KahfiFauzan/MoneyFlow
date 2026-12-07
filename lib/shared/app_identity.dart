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

/// A small, original daily greeting. It stays stable for the local calendar
/// day, needs no AI call, and does not infer the user's financial condition.
String dailyGreeting(DateTime time,{bool english=false}){
  const phrases=[
    ('Apa kabar hari ini?','How are you today?'),
    ('Semoga harimu menyenangkan.','Hope your day goes well.'),
    ('Ada rencana hari ini?','Any plans for today?'),
    ('Satu catatan kecil bisa membantu.','One small record can help.'),
    ('Semoga semuanya berjalan lancar.','Hope everything goes smoothly.'),
    ('Hari baru, kesempatan baru.','A new day, a fresh opportunity.'),
    ('Luangkan waktu untuk hal yang penting.','Make time for what matters.'),
    ('Apa yang ingin kamu capai hari ini?','What would you like to achieve today?'),
    ('Pelan-pelan, yang penting konsisten.','Small, steady steps matter.'),
    ('Semoga hari ini lebih ringan.','Hope today feels a little lighter.'),
    ('Jangan lupa sisihkan waktu untuk diri sendiri.','Remember to make time for yourself.'),
    ('Catat yang penting, nikmati harimu.','Record what matters, enjoy your day.'),
    ('Bagaimana harimu sejauh ini?','How has your day been so far?'),
    ('Rencana sederhana juga berarti.','A simple plan matters, too.'),
    ('Semoga ada hal baik hari ini.','Hope something good comes your way today.'),
    ('Mulai dari yang bisa kamu lakukan.','Start with what you can do.'),
    ('Punya tujuan kecil hari ini?','Have a small goal for today?'),
    ('Tidak perlu terburu-buru.','There is no need to rush.'),
    ('Semoga waktumu terpakai dengan baik.','Hope you make good use of your time.'),
    ('Selamat menjalani hari ini.','Wishing you a good day.'),
  ];
  final local=time.toLocal();
  final day=DateTime.utc(local.year,local.month,local.day)
    .difference(DateTime.utc(2020)).inDays;
  final phrase=phrases[day%phrases.length];
  return english?phrase.$2:phrase.$1;
}

class CreatorCredit extends StatelessWidget {
  const CreatorCredit({super.key});
  @override
  Widget build(BuildContext context) => Text(creatorCredit, textAlign: TextAlign.center,
    style: TextStyle(color: ShadTheme.of(context).colorScheme.mutedForeground,
      fontSize: 12, fontWeight: FontWeight.w500, height: 1.4));
}

class AccountGreeting extends StatefulWidget {
  const AccountGreeting({super.key, this.displayName,this.photo,this.onProfile,this.showTimestamp=true,this.showDailyMessage=true});
  final bool showTimestamp,showDailyMessage;
  final String? displayName;
  final ProfilePhoto? photo;
  final VoidCallback? onProfile;
  @override
  State<AccountGreeting> createState()=>_AccountGreetingState();
}
class _AccountGreetingState extends State<AccountGreeting> with WidgetsBindingObserver {
  DateTime now=DateTime.now();
  Timer? timer;
  void tick() {
    if(!mounted)return;
    final next=DateTime.now();
    if(next.year!=now.year||next.month!=now.month||next.day!=now.day||next.hour!=now.hour||next.minute!=now.minute){setState(()=>now=next);}
  }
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
        if(widget.showDailyMessage)Text(dailyGreeting(now,english:english),maxLines:2,overflow:TextOverflow.ellipsis,
          style:TextStyle(fontSize:13,height:1.35,color:colors.foreground.withValues(alpha:.85))),
        if(widget.showTimestamp)...[
          const SizedBox(height:4),
          Text(localTimestamp(now,english:english), style: TextStyle(fontSize: 11, color: colors.mutedForeground)),
        ],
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
