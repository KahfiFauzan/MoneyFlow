import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:timezone/timezone.dart' as tz;
import '../../../shared/moneyflow_language.dart';
import '../../financing/data/financing_notifications.dart';
import '../domain/finance_entry.dart';
import '../domain/spending_review.dart';

/// Local OS schedules, not a background AI or polling service.
class SpendingNotifications {
  SpendingNotifications(this.uid);
  final String uid;
  static const prefix='moneyflow-spending:';
  static const baseId=2100000;
  static const maxSlots=18;
  static final plugin=FinancingNotifications.plugin;
  final enabled=ValueNotifier<bool>(false);
  final status=ValueNotifier<String>('off');
  bool _closed=false;
  String get _key=>'moneyflow_spending_reviews_$uid';
  String get _alertKey=>'moneyflow_spending_alert_bucket_$uid';
  String get _owner=>'$prefix$uid:';

  Future<void> load() async {
    if(!FinancingNotifications.supported){status.value='unsupported';return;}
    try {
      final prefs=await SharedPreferences.getInstance();
      if(_closed)return;
      // Only the currently signed-in account should retain these reminders.
      await FinancingNotifications.serialize(()async{
        await FinancingNotifications.initialize();
        for(final item in await plugin.pendingNotificationRequests()){
          if(item.payload?.startsWith(prefix)==true&&
             (item.payload?.startsWith(_owner)!=true||!(prefs.getBool(_key)??false))){
            await plugin.cancel(item.id);
          }
        }
      });
      if(_closed)return;
      enabled.value=prefs.getBool(_key)??false;
      status.value=enabled.value?'pending':'off';
    } catch(e){if(!_closed){status.value='error';}}
  }

  Future<void> setEnabled(bool value) async {
    if(!FinancingNotifications.supported||_closed){return;}
    try {
      await FinancingNotifications.initialize();
      if(value){
        final allowed=defaultTargetPlatform==TargetPlatform.android
          ? await plugin.resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>()
              ?.requestNotificationsPermission()??false
          : await plugin.resolvePlatformSpecificImplementation<IOSFlutterLocalNotificationsPlugin>()
              ?.requestPermissions(alert:true,badge:false,sound:true)??false;
        if(!allowed){status.value='denied';return;}
      }
      if(_closed)return;
      final prefs=await SharedPreferences.getInstance();
      if(!await prefs.setBool(_key,value)){throw StateError('Could not save preference');}
      if(_closed)return;
      status.value=value?'pending':'off';
      enabled.value=value;
      if(!value)await cancel();
    } catch(e){if(!_closed){status.value='error';}}
  }

  Future<void> cancel()=>FinancingNotifications.serialize(()async{
    if(!FinancingNotifications.supported)return;
    await FinancingNotifications.initialize();
    // Dedicated IDs include already delivered notifications on this device.
    for(var id=baseId;id<baseId+maxSlots;id++){await plugin.cancel(id);}
  });
  Future<void> close()async{_closed=true;await cancel();}

  Future<void> sync(List<FinanceEntry> entries,int? budget,bool english)=>
    FinancingNotifications.serialize(()async{
      if(!FinancingNotifications.supported||!enabled.value||_closed)return;
      try{
        await FinancingNotifications.initialize();
        final zone=tz.getLocation((await FlutterTimezone.getLocalTimezone()).identifier);
        final now=tz.TZDateTime.now(zone);
        final pending=await plugin.pendingNotificationRequests();
        final own={for(final item in pending)if(item.payload?.startsWith(prefix)==true)item.id:item};
        final available=(60-(pending.length-own.length)).clamp(0,maxSlots).toInt();
        final prefs=await SharedPreferences.getInstance();
        final desired=<String,({tz.TZDateTime when,String body})>{};
        final locale=english?'en':'id';
        final suffix=':$locale:${zone.name}:sound-v2';
        final reviews=spendingReviews(entries,now,monthlyBudget:budget);
        final bucket=reviewBucket(now);
        final alertPayload='${_owner}alert:$bucket$suffix';
        final canAlert=reviews.any((r)=>r.needsAttention);
        // At most one alert per three-day calendar bucket across all periods.
        // If the data changes before delivery, an invalid alert is cancelled.
        if(canAlert&&available>0&&
          (prefs.getInt(_alertKey)!=bucket||own.values.any((i)=>i.payload==alertPayload))){
          desired[alertPayload]=(when:now.add(const Duration(minutes:1)),
            body:english?'Your last recorded spending is higher than usual or exceeds budget. Review your records.'
              :'Pengeluaranmu perlu perhatian. Yuk, tinjau catatan dan anggaran sebelum berbelanja lagi.');
        }
        for(final entry in spendingReviewSchedule(now).entries){
          if(desired.length>=available)break;
          final day=entry.key;
          final when=tz.TZDateTime(zone,day.year,day.month,day.day,19);
          if(!when.isAfter(now))continue;
          final periods=entry.value;
          final names=periods.map((p)=>switch(p){
            SpendingPeriod.threeDays=>english?'3-day':'3 harian',
            SpendingPeriod.week=>english?'weekly':'mingguan',
            SpendingPeriod.month=>english?'monthly':'bulanan',
          }).join(english?' / ':' / ');
          final date='${day.year}-${day.month}-${day.day}';
          final key='${_owner}review:$date:${periods.map((p)=>p.name).join(',')}$suffix';
          desired[key]=(when:when,body:english?'Time for your $names spending review. Open MoneyFlow to see recorded activity.'
            :'Waktunya cek keuangan $names! Lihat pengeluaran dan rencanakan langkah berikutnya di MoneyFlow.');
        }
        final occupied=pending.where((i)=>!own.containsKey(i.id)).map((i)=>i.id).toSet();
        for(final item in own.values){
          if(desired.containsKey(item.payload)){
            desired.remove(item.payload);
            occupied.add(item.id);
          }else{await plugin.cancel(item.id);}
        }
        var id=baseId;
        for(final entry in desired.entries){
          if(_closed||!enabled.value)return;
          while(occupied.contains(id)){id++;}
          if(id>=baseId+maxSlots)break;
          await plugin.zonedSchedule(id,english?'MoneyFlow · Spending review':'MoneyFlow · Evaluasi keuangan',entry.value.body,entry.value.when,
            const NotificationDetails(
              android:AndroidNotificationDetails('moneyflow_spending_review_sound_v2','Evaluasi keuangan / Spending reviews',
                channelDescription:'Periodic spending and budget reviews',importance:Importance.high,priority:Priority.high,playSound:true,
                visibility:NotificationVisibility.private),
              iOS:DarwinNotificationDetails(presentAlert:true,presentSound:true,presentBanner:true,presentList:true)),
            androidScheduleMode:AndroidScheduleMode.inexactAllowWhileIdle,payload:entry.key);
          occupied.add(id++);
          if(entry.key==alertPayload)await prefs.setInt(_alertKey,bucket);
        }
        if(!_closed){status.value='scheduled';}
      }catch(e){if(!_closed){status.value='error';debugPrint('MoneyFlow spending review scheduling: ${e.runtimeType}');}}
    });
}

class SpendingNotificationSync extends StatefulWidget {
  const SpendingNotificationSync({super.key,required this.service,required this.entries,
    required this.budget,required this.child});
  final SpendingNotifications service;
  final List<FinanceEntry> entries;
  final int? budget;
  final Widget child;
  @override State<SpendingNotificationSync> createState()=>_SpendingNotificationSyncState();
}
class _SpendingNotificationSyncState extends State<SpendingNotificationSync> with WidgetsBindingObserver {
  bool english=false;
  @override void initState(){
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    widget.service.enabled.addListener(refresh);
    unawaited(widget.service.load().then((_){if(mounted)refresh();}));
  }
  void refresh(){unawaited(widget.service.sync(widget.entries,widget.budget,english));}
  @override void didChangeDependencies(){
    super.didChangeDependencies();
    english=MoneyFlowLanguage.maybeOf(context)?.english??false;
    refresh();
  }
  @override void didUpdateWidget(SpendingNotificationSync oldWidget){
    super.didUpdateWidget(oldWidget);
    if(!identical(oldWidget.entries,widget.entries)||oldWidget.budget!=widget.budget)refresh();
  }
  @override void didChangeAppLifecycleState(AppLifecycleState state){
    if(state==AppLifecycleState.resumed)refresh();
  }
  @override void dispose(){
    WidgetsBinding.instance.removeObserver(this);
    widget.service.enabled.removeListener(refresh);
    super.dispose();
  }
  @override Widget build(BuildContext context)=>widget.child;
}
