import 'package:material_ui/material_ui.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../shared/fintech_surface.dart';
import '../../../shared/moneyflow_language.dart';
import '../../financing/data/financing_notifications.dart';

enum RecordedNotice { income, expense, transfer, subscription, installment, edited, test }

/// Local confirmation only after a successful explicit write. No amount,
/// wallet name, or merchant name appears in the OS notification by default.
class TransactionNotifications {
  TransactionNotifications(this.uid);
  final String uid;
  String get _key=>'moneyflow_transaction_notices_$uid';
  String get _asked=>'${_key}_asked';
  static final _plugin=FinancingNotifications.plugin;
  static int _id=3100000;
  Future<bool> enabled()async=>(await SharedPreferences.getInstance()).getBool(_key)??true;
  Future<bool> _permission()async{
    await FinancingNotifications.initialize();
    return defaultTargetPlatform==TargetPlatform.android
      ? await _plugin.resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>()?.requestNotificationsPermission()??false
      : await _plugin.resolvePlatformSpecificImplementation<IOSFlutterLocalNotificationsPlugin>()?.requestPermissions(alert:true,badge:false,sound:true)??false;
  }
  Future<bool> setEnabled(bool value)async{
    if(!FinancingNotifications.supported)return false;
    try{
      final prefs=await SharedPreferences.getInstance();
      final allowed=!value||await _permission();
      await prefs.setBool(_asked,true);
      await prefs.setBool(_key,value&&allowed);
      return allowed;
    }catch(_){return false;}
  }
  Future<void> record(RecordedNotice kind,{required bool english})async{
    if(!FinancingNotifications.supported)return;
    try{
      await FinancingNotifications.serialize(()async{
        final prefs=await SharedPreferences.getInstance();
        if(!(prefs.getBool(_key)??true))return;
        await FinancingNotifications.initialize();
        if(!(prefs.getBool(_asked)??false)){
          final allowed=await _permission();
          await prefs.setBool(_asked,true);
          if(!allowed){await prefs.setBool(_key,false);return;}
        }
        await _show(kind,english);
      });
    }catch(e){debugPrint('MoneyFlow transaction notification: ${e.runtimeType}');}
  }
  Future<bool> test({required bool english})async{
    if(!FinancingNotifications.supported)return false;
    try{
      if(!await _permission())return false;
      await _show(RecordedNotice.test,english);
      return true;
    }catch(_){return false;}
  }
  Future<void> _show(RecordedNotice kind,bool english){
    final (title,body)=message(kind,english);
    // Unique IDs per process/time avoid replacing successive confirmations.
    final id=3100000+(DateTime.now().millisecondsSinceEpoch%100000000)*10+(_id++%10);
    return _plugin.show(id,title,body,const NotificationDetails(
      android:AndroidNotificationDetails('moneyflow_transaction_confirmations','Konfirmasi transaksi / Transaction confirmations',
        channelDescription:'Confirmation of saved MoneyFlow records',importance:Importance.high,
        priority:Priority.high,playSound:true,enableVibration:true,visibility:NotificationVisibility.private),
      iOS:DarwinNotificationDetails(presentAlert:true,presentSound:true,presentBanner:true,presentList:true)),
      payload:'moneyflow-recorded:${kind.name}');
  }
  static (String,String) message(RecordedNotice kind,bool en)=>switch(kind){
    RecordedNotice.income=>(en?'Income recorded':'Pemasukan tercatat',en?'Your income has been saved. Check your updated wallet.':'Pemasukan berhasil disimpan. Cek saldo dompet terbarumu.'),
    RecordedNotice.expense=>(en?'Expense recorded':'Pengeluaran tercatat',en?'Your expense has been saved. Check your updated wallet.':'Pengeluaran berhasil disimpan. Saldo catatanmu telah diperbarui.'),
    RecordedNotice.transfer=>(en?'Transfer recorded':'Transfer tercatat',en?'Both wallet records have been updated.':'Catatan dompet asal dan tujuan berhasil diperbarui.'),
    RecordedNotice.subscription=>(en?'Subscription payment recorded':'Pembayaran langganan tercatat',en?'Payment record saved. The next bill date is updated.':'Pembayaran berhasil dicatat. Jadwal tagihan berikutnya telah diperbarui.'),
    RecordedNotice.installment=>(en?'Installment status updated':'Cicilan ditandai dibayar',en?'Your installment schedule was updated.':'Status pembayaran dan jadwal cicilan berhasil diperbarui.'),
    RecordedNotice.edited=>(en?'Transaction updated':'Transaksi diperbarui',en?'Your changes have been saved.':'Perubahan catatan berhasil disimpan.'),
    RecordedNotice.test=>(en?'MoneyFlow sound test':'Tes suara MoneyFlow',en?'Notification sound test.':'Ini contoh notifikasi dengan suara perangkat.'),
  };
}

class TransactionNoticeSettings extends StatefulWidget{
  const TransactionNoticeSettings({super.key,required this.service});
  final TransactionNotifications service;
  @override State<TransactionNoticeSettings> createState()=>_TransactionNoticeSettingsState();
}
class _TransactionNoticeSettingsState extends State<TransactionNoticeSettings>{
  bool? enabled;
  bool busy=false;
  String? message;
  @override void initState(){super.initState();load();}
  Future<void> load()async{
    try{final value=await widget.service.enabled();if(mounted)setState(()=>enabled=value);}
    catch(_){if(mounted)setState(()=>enabled=false);}
  }
  Future<void> change(bool value)async{
    setState(()=>busy=true);
    final ok=await widget.service.setEnabled(value);
    if(!mounted)return;
    setState((){busy=false;if(ok){enabled=value;message=null;}else{enabled=false;message=tr(context,'Izin notifikasi belum diberikan. Periksa pengaturan ponsel.','Notification permission is unavailable. Check phone settings.');}});
  }
  Future<void> test()async{
    final english=MoneyFlowLanguage.maybeOf(context)?.english??false;
    setState(()=>busy=true);
    final ok=await widget.service.test(english:english);
    if(mounted)setState((){busy=false;message=ok?tr(context,'Notifikasi tes dikirim. Periksa volume, mode senyap, dan izin suara.','Test notification sent. Check volume, silent mode and sound permission.'):tr(context,'Notifikasi tes belum dapat dikirim. Periksa izin.','Test notification could not be sent. Check permission.');});
  }
  @override Widget build(BuildContext context)=>GlassPanel(child:Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
    SwitchListTile(contentPadding:EdgeInsets.zero,value:enabled??false,
      title:Text(tr(context,'Notifikasi setiap transaksi','Transaction notifications')),
      subtitle:Text(tr(context,'Konfirmasi dengan suara sistem setelah catatan tersimpan.','System sound confirmation after a record is saved.')),
      onChanged:busy||enabled==null||!FinancingNotifications.supported?null:change),
    OutlinedButton(onPressed:busy||!FinancingNotifications.supported?null:test,child:Text(tr(context,'Tes suara notifikasi','Test notification sound'))),
    if(message!=null)Text(message!,style:const TextStyle(fontSize:12)),
  ]));
}
