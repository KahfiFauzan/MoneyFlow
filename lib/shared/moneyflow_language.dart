import 'package:material_ui/material_ui.dart';

class MoneyFlowLanguage extends InheritedWidget {
  const MoneyFlowLanguage({super.key, required this.english, required this.onChange, required super.child});
  final bool english;
  final ValueChanged<bool> onChange;
  static MoneyFlowLanguage? maybeOf(BuildContext context) => context.dependOnInheritedWidgetOfExactType<MoneyFlowLanguage>();
  @override
  bool updateShouldNotify(MoneyFlowLanguage oldWidget) => oldWidget.english != english;
}
String tr(BuildContext context, String id, String en) =>
  MoneyFlowLanguage.maybeOf(context)?.english == true ? en : id;

String greetingLabel(DateTime time, {bool english = false}) {
  final hour = time.toLocal().hour;
  if (hour >= 5 && hour < 11) return english ? 'Good morning' : 'Selamat pagi';
  if (hour >= 11 && hour < 15) return english ? 'Good afternoon' : 'Selamat siang';
  if (hour >= 15 && hour < 18) return english ? 'Good afternoon' : 'Selamat sore';
  return english ? 'Good evening' : 'Selamat malam';
}
String localTimestamp(DateTime value, {bool english = false}) {
  final d = value.toLocal();
  final days = english ? ['Mon','Tue','Wed','Thu','Fri','Sat','Sun'] : ['Sen','Sel','Rab','Kam','Jum','Sab','Min'];
  final months = english ? ['Jan','Feb','Mar','Apr','May','Jun','Jul','Aug','Sep','Oct','Nov','Dec'] :
    ['Jan','Feb','Mar','Apr','Mei','Jun','Jul','Agu','Sep','Okt','Nov','Des'];
  return '${days[d.weekday-1]}, ${d.day} ${months[d.month-1]} ${d.year} · ${d.hour.toString().padLeft(2,'0')}:${d.minute.toString().padLeft(2,'0')}';
}

// Vector flags remain visible on Windows even without an emoji flag font.
class CountryFlag extends StatelessWidget {
  const CountryFlag({super.key, required this.english});
  final bool english;
  @override
  Widget build(BuildContext context) => Semantics(
    label: english ? 'United Kingdom flag' : 'Bendera Indonesia',
    child: ClipRRect(borderRadius: BorderRadius.circular(3),
      child: CustomPaint(size: const Size(30,20),painter:_FlagPainter(english))));
}
class _FlagPainter extends CustomPainter {
  const _FlagPainter(this.english);
  final bool english;
  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();canvas.scale(size.width/60,size.height/40);
    canvas.clipRect(const Rect.fromLTWH(0,0,60,40));
    final p=Paint();
    void rect(double x,double y,double w,double h,Color c){p.color=c;canvas.drawRect(Rect.fromLTWH(x,y,w,h),p);}
    if(!english){rect(0,0,60,20,const Color(0xFFCE1126));rect(0,20,60,20,const Color(0xFFFFFFFF));}
    else {
      const blue=Color(0xFF012169),white=Color(0xFFFFFFFF),red=Color(0xFFC8102E);
      rect(0,0,60,40,blue);
      void line(Offset a,Offset b,double w,Color c){p.color=c;p.strokeWidth=w;canvas.drawLine(a,b,p);}
      line(const Offset(0,0),const Offset(60,40),9,white);
      line(const Offset(0,40),const Offset(60,0),9,white);
      line(const Offset(0,1.7),const Offset(30,21.7),3,red);
      line(const Offset(30,18.3),const Offset(60,38.3),3,red);
      line(const Offset(0,38.3),const Offset(30,18.3),3,red);
      line(const Offset(30,21.7),const Offset(60,1.7),3,red);
      rect(25,0,10,40,white);rect(0,15,60,10,white);
      rect(27,0,6,40,red);rect(0,17,60,6,red);
    }
    canvas.restore();
  }
  @override bool shouldRepaint(_FlagPainter oldDelegate)=>english!=oldDelegate.english;
}

Future<void> openLanguageMenu(BuildContext context) async {
  final settings=MoneyFlowLanguage.maybeOf(context);
  if(settings==null)return;
  final choice=await showDialog<bool>(context:context,builder:(ctx)=>SimpleDialog(
    title:Text(settings.english?'Language':'Bahasa aplikasi'),children:[
      for(final en in [false,true]) SimpleDialogOption(onPressed:()=>Navigator.pop(ctx,en),
        child:Row(children:[CountryFlag(english:en),const SizedBox(width:12),
          Expanded(child:Text(en?'English':'Bahasa Indonesia')),
          if(settings.english==en)const Icon(Icons.check,size:18)])),
    ]));
  if(choice!=null&&context.mounted)settings.onChange(choice);
}

/// Compact, accessible language switch on both narrow and wide screens.
class LanguageSwitch extends StatelessWidget {
  const LanguageSwitch({super.key});
  @override Widget build(BuildContext context){
    final en=MoneyFlowLanguage.maybeOf(context)?.english??false;
    return TextButton(key:const ValueKey('language-switch'),onPressed:()=>openLanguageMenu(context),
      style:TextButton.styleFrom(padding:const EdgeInsets.symmetric(horizontal:8),minimumSize:const Size(36,44)),
      child:Text(en?'EN':'ID',semanticsLabel:en?'Language: English':'Bahasa: Indonesia',
        style:const TextStyle(fontSize:12,fontWeight:FontWeight.w600)));
  }
}

/// Translate known built-in categories for display only. Stored names remain unchanged.
String categoryLabel(BuildContext context,String value){
  if(MoneyFlowLanguage.maybeOf(context)?.english!=true)return value;
  return const {'Makanan':'Food','Transportasi':'Transport','Belanja':'Shopping','Tagihan':'Bills',
    'Hiburan':'Entertainment','Kesehatan':'Health','Gaji':'Salary','Pendidikan':'Education',
    'Investasi':'Investment','Lainnya':'Other','Pemasukan':'Income','Pengeluaran':'Expense',
    'Langganan':'Subscriptions','Cicilan':'Installments','Tunai':'Cash','Bonus':'Bonus' }[value]??value;
}

String billingCycleLabel(BuildContext context,String value)=>MoneyFlowLanguage.maybeOf(context)?.english==true?
  (const {'Harian':'Daily','Mingguan':'Weekly','Bulanan':'Monthly','Tahunan':'Yearly'}[value]??value):value;
