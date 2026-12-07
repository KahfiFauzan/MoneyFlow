import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:timezone/data/latest.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;
import '../../../shared/moneyflow_language.dart';
import '../domain/financing_plan.dart';

/// OS-owned reminders: no background polling, no provider connection, no debit.
class FinancingNotifications {
  FinancingNotifications(this.uid);
  final String uid;
  static final plugin = FlutterLocalNotificationsPlugin();
  static Future<void>? _initialization;
  static Future<void> _queue = Future.value();
  static const _prefix = 'moneyflow-financing:';
  static const _baseId = 1200000;
  static bool get supported => !kIsWeb && (defaultTargetPlatform == TargetPlatform.android || defaultTargetPlatform == TargetPlatform.iOS);
  String get _key => 'financing_reminders_enabled_$uid';
  final enabled = ValueNotifier<bool>(false);
  final status = ValueNotifier<String>('off');
  bool _closed = false;

  static Future<void> initialize() async {
    if (!supported) return;
    await (_initialization ??= () async {
      tzdata.initializeTimeZones();
      await plugin.initialize(const InitializationSettings(
        android: AndroidInitializationSettings('ic_moneyflow_reminder'),
        iOS: DarwinInitializationSettings(requestAlertPermission: false,
          requestBadgePermission: false, requestSoundPermission: false,
          defaultPresentAlert:true,defaultPresentSound:true,defaultPresentBanner:true,defaultPresentList:true),
      ));
    }());
  }
  Future<void> load() async {
    if (!supported) { status.value = 'unsupported'; return; }
    final prefs = await SharedPreferences.getInstance();
    enabled.value = prefs.getBool(_key) ?? false;
    status.value = enabled.value ? 'pending' : 'off';
  }
  Future<bool> setEnabled(bool value) async {
    if (!supported || _closed) return false;
    await initialize();
    if (value) {
      final bool allowed;
      if (defaultTargetPlatform == TargetPlatform.android) {
        allowed = await plugin.resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>()
          ?.requestNotificationsPermission() ?? false;
      } else {
        allowed = await plugin.resolvePlatformSpecificImplementation<IOSFlutterLocalNotificationsPlugin>()
          ?.requestPermissions(alert: true, badge: false, sound: true) ?? false;
      }
      if (!allowed) { status.value = 'denied'; return false; }
    }
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_key, value);
    enabled.value = value;
    status.value = value ? 'pending' : 'off';
    if (!value) await cancel();
    return true;
  }
  static Future<void> serialize(Future<void> Function() task) {
    final next = _queue.then((_) => task());
    _queue = next.then<void>((_) {}, onError: (Object _, StackTrace _) {});
    return next;
  }
  Future<void> cancel() => serialize(() async {
    if (!supported) return;
    await initialize();
    for (final item in await plugin.pendingNotificationRequests()) {
      if (item.payload?.startsWith('$_prefix$uid:') == true) await plugin.cancel(item.id);
    }
  });
  Future<void> close() async { _closed = true; await cancel(); }

  Future<void> sync(List<FinancingPlan> plans, bool english) => serialize(() async {
    if (!supported || !enabled.value || _closed) return;
    try {
      await initialize();
      final zone = tz.getLocation((await FlutterTimezone.getLocalTimezone()).identifier);
      final now = tz.TZDateTime.now(zone);
      final pending = await plugin.pendingNotificationRequests();
      final own = {for (final item in pending) if (item.payload?.startsWith(_prefix) == true) item.id: item};
      final desired = <String, tz.TZDateTime>{};
      final rows = financingBetween(plans, DateTime(now.year,now.month,now.day), DateTime(2200));
      // Reserve room below the iOS cap. Refill on resume or data updates.
      // Reserve 18 slots for the separate spending-review scheduler.
      final available = (60 - (pending.length - own.length)).clamp(0,42).toInt();
      final prefs = await SharedPreferences.getInstance();
      final seenKey = 'moneyflow_financing_catchup_$uid';
      final seen = (prefs.getStringList(seenKey) ?? const <String>[]).toSet();
      final liveKeys = <String>{};
      final payloadKeys=<String,String>{};
      for (final row in rows) {
        final due = row.due;
        final day = row.reminderDay;
        final key = '${row.plan.id}:${row.installment.number}:${due.year}-${due.month}-${due.day}';
        liveKeys.add(key);
        if (desired.length >= available) continue;
        var when = tz.TZDateTime(zone,day.year,day.month,day.day,9);
        final payload='$_prefix$uid:$key:${english ? 'en' : 'id'}:${zone.name}:sound-v2';
        if (!when.isAfter(now)) {
          if (seen.contains(key) && !own.values.any((item) => item.payload == payload)) continue;
          when = now.add(const Duration(minutes: 1));
        }
        desired[payload] = when;payloadKeys[payload]=key;
      }
      final occupied = pending.where((x) => !own.containsKey(x.id)).map((x)=>x.id).toSet();
      for (final item in own.values) {
        if (!desired.containsKey(item.payload)) {
          await plugin.cancel(item.id);
        } else {
          final key=payloadKeys[item.payload];if(key!=null)seen.add(key);
          desired.remove(item.payload);
          occupied.add(item.id);
        }
      }
      var id = _baseId;
      for (final entry in desired.entries) {
        while (occupied.contains(id)) { id++; }
        await plugin.zonedSchedule(id, english?'MoneyFlow · Payment reminder':'MoneyFlow · Pengingat cicilan',
          english ? 'A payment is coming up. Check your schedule and prepare the recorded balance.' :
            'Ada cicilan yang perlu disiapkan. Yuk, cek jadwal pembayaran dan saldo catatanmu.',
          entry.value, const NotificationDetails(
            android: AndroidNotificationDetails('moneyflow_installments_sound_v2','Pengingat cicilan / Installment reminders',
              channelDescription: 'Upcoming installment due dates',importance: Importance.high,priority:Priority.high,playSound:true,visibility:NotificationVisibility.private),
            iOS: DarwinNotificationDetails(presentAlert:true,presentSound:true,presentBanner:true,presentList:true)),
          androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle, payload: entry.key);
        occupied.add(id++);
        final key=payloadKeys[entry.key];if(key!=null)seen.add(key);
      }
      await prefs.setStringList(seenKey, seen.intersection(liveKeys).toList());
      status.value = 'scheduled';
    } catch (e) {
      status.value = 'error';
      debugPrint('MoneyFlow reminder scheduling failed: ${e.runtimeType}');
    }
  });
}

class FinancingNotificationSync extends StatefulWidget {
  const FinancingNotificationSync({super.key, required this.service, required this.plans, required this.child});
  final FinancingNotifications service;
  final List<FinancingPlan>? plans;
  final Widget child;
  @override
  State<FinancingNotificationSync> createState() => _FinancingNotificationSyncState();
}
class _FinancingNotificationSyncState extends State<FinancingNotificationSync> with WidgetsBindingObserver {
  bool english = false;
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    widget.service.enabled.addListener(refresh);
    unawaited(widget.service.load().then((_) { if (mounted) refresh(); }));
  }
  void refresh() {
    final plans = widget.plans;
    if (plans != null) unawaited(widget.service.sync(plans,english));
  }
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    english = MoneyFlowLanguage.maybeOf(context)?.english ?? false;
    refresh();
  }
  @override
  void didUpdateWidget(FinancingNotificationSync oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!identical(oldWidget.plans,widget.plans)) refresh();
  }
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) refresh();
  }
  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    widget.service.enabled.removeListener(refresh);
    super.dispose();
  }
  @override
  Widget build(BuildContext context) => widget.child;
}

class ReminderSettings extends StatefulWidget {
  const ReminderSettings({super.key,required this.service});
  final FinancingNotifications service;
  @override State<ReminderSettings> createState()=>_ReminderSettingsState();
}
class _ReminderSettingsState extends State<ReminderSettings> {
  bool busy=false;
  @override Widget build(BuildContext context) => ValueListenableBuilder<bool>(
    valueListenable:widget.service.enabled,builder:(context,enabled,_)=>
    ValueListenableBuilder<String>(valueListenable:widget.service.status,builder:(context,status,_){
      final message=switch(status){
        'unsupported'=>tr(context,'Pengingat dalam aplikasi tersedia. Notifikasi perangkat ini belum didukung.','In-app reminders are available. Device notifications are not supported yet.'),
        'denied'=>tr(context,'Izin notifikasi belum diberikan.','Notification permission not granted.'),
        'error'=>tr(context,'Penjadwalan gagal. Coba buka ulang aplikasi.','Scheduling failed. Try reopening the app.'),
        'scheduled'=>tr(context,'Jadwal disinkronkan. Notifikasi sekitar pukul 09.00.','Schedule synced. Notifications around 09:00.'),
        'pending'=>tr(context,'Menyiapkan jadwal…','Preparing schedule…'),
        _=>tr(context,'Aktifkan agar pengingat tersedia saat aplikasi ditutup.','Enable reminders while the app is closed.'),
      };
      return SwitchListTile(contentPadding:EdgeInsets.zero, value:enabled,
        title:Text(tr(context,'Pengingat H-7','7-day reminders')),subtitle:Text(message),
        onChanged:busy || !FinancingNotifications.supported ? null : (value) async {
          setState(()=>busy=true);
          try {await widget.service.setEnabled(value);}
          catch (_) {widget.service.status.value='error';}
          finally {if(mounted)setState(()=>busy=false);}
        });
    }));
}
