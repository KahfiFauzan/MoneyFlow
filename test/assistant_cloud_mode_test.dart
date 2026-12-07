import 'dart:async';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:moneyflow/core/app_theme.dart';
import 'package:moneyflow/features/assistant/data/assistant_client.dart';
import 'package:moneyflow/features/assistant/domain/assistant_context.dart';
import 'package:moneyflow/features/assistant/domain/online_conversation.dart';
import 'package:moneyflow/features/assistant/presentation/assistant_page.dart';
import 'package:moneyflow/features/finance/domain/finance_summary.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

class _FakeWorker extends AssistantClient {
  int checks = 0, requests = 0;
  final histories = <List<Map<String,String>>>[];
  final questions = <String>[];
  bool failNext = false;
  @override
  Future<void> checkHealth() async { checks++; }
  @override
  Future<AssistantReply> ask(String question, Map<String, Object?> summary, {
    List<Map<String, String>> history = const [],
  }) async {
    expect(summary,isEmpty);
    histories.add(history.map((turn)=>Map<String,String>.from(turn)).toList());
    questions.add(question);
    requests++;
    if (failNext) {
      failNext=false;
      throw const AssistantFailure('AI provider tidak tersedia (503).');
    }
    return const AssistantReply('Jawaban dari Worker uji.', 'generative', 'test-model');
  }
}

Widget _app(_FakeWorker worker, {bool preview = false}) => ShadApp(
  theme: AppTheme.light, materialThemeBuilder: AppTheme.material,
  home: Scaffold(body: AssistantPage(summary: FinanceSummary([]), budget: null,
    client: worker, previewMode: preview)));

class _SlowWorker extends _FakeWorker {
  final pending=Completer<void>();
  @override Future<void> checkHealth()=>pending.future;
}

void main() {
  testWidgets('visible cloud choice activates and routes a real request via client', (tester) async {
    tester.view.physicalSize = const Size(320, 720);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final worker = _FakeWorker();
    await tester.pumpWidget(_app(worker));
    await tester.pumpAndSettle();
    expect(worker.checks, 0);
    expect(find.text('Lokal'), findsOneWidget);
    expect(find.text('AI Online'), findsOneWidget);
    await tester.tap(find.text('AI Online'));
    await tester.pumpAndSettle();
    expect(worker.checks, 1);
    expect(find.text('Cloud terpilih'), findsOneWidget);
    expect(find.text('Gunakan AI online?'), findsNothing);
    expect(find.text('Tanya AI online'), findsOneWidget);
    await tester.enterText(find.byKey(const ValueKey('assistant-message-input')), 'Bagaimana membangun dana darurat?');
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Kirim pesan'));
    await tester.pumpAndSettle();
    expect(worker.requests, 1);
    expect(find.text('Jawaban dari Worker uji.'), findsOneWidget);
    await tester.tap(find.text('Lokal'));
    await tester.pumpAndSettle();
    expect(find.text('Di perangkat'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  test('general guidance is distinguished from direct record lookups', () {
    expect(AssistantContext.isGuidanceQuestion('Bagaimana cara mengelola PayLater?'), isTrue);
    expect(AssistantContext.isGuidanceQuestion('Apa itu NFC?'), isTrue);
    expect(AssistantContext.isGuidanceQuestion('Tagihan apa yang jatuh tempo?'), isFalse);
    expect(AssistantContext.isGuidanceQuestion('Ringkasan cicilan saya'), isFalse);
    expect(AssistantContext.publicTopic('Bagaimana cara mengelola PayLater?'), 'paylater');
    expect(AssistantContext.publicTopic('Bagaimana arus kas saya?'), isNull);
    expect(AssistantContext.publicTopic('Bagaimana mengatur utang 500000?'), isNull);
    expect(AssistantContext.publicTopic('Apa itu NFC?'), 'nfc');
  });

  test('safe greetings and connection tests use fixed public topic IDs', () {
    for (final message in ['tes', 'coba', 'test', 'tes ai', 'ping', 'apakah AI aktif?']) {
      expect(AssistantContext.publicTopic(message), 'connection_test');
    }
    expect(AssistantContext.publicTopic('Halo!'), 'greeting');
    expect(AssistantContext.publicTopic('bisa bantu apa'), 'app');
    expect(AssistantContext.publicTopic('dana darurat'), 'emergency');
    expect(AssistantContext.publicTopic('tes saldo saya 123456'), isNull);
    expect(AssistantContext.publicTopic('Buat kode Python'), isNull);
  });

  testWidgets('online tests and greetings call the model instead of local expense analysis', (tester) async {
    final worker = _FakeWorker();
    await tester.pumpWidget(_app(worker));
    await tester.pumpAndSettle();
    await tester.tap(find.text('AI Online'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const ValueKey('assistant-message-input')), 'tes');
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Kirim pesan'));
    await tester.pumpAndSettle();
    expect(worker.requests,1);
    expect(find.text('AI online aktif'),findsOneWidget);
    expect(find.textContaining('Belum ada pengeluaran tercatat'),findsNothing);
    await tester.enterText(find.byKey(const ValueKey('assistant-message-input')), 'coba');
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Kirim pesan'));
    await tester.pumpAndSettle();
    expect(worker.requests,2);
    expect(find.textContaining('Belum ada pengeluaran tercatat'),findsNothing);
    expect(tester.takeException(),isNull);
  });

  test('online privacy routing does not impose a finance keyword allowlist', () {
    for (final q in ['emang iya?', 'coba kamu tanya', 'Apa bedanya leasing dengan pembiayaan syariah?', 'Bisa kasih contoh fiktif Rp 100.000?', 'Berapa saldo dana darurat yang ideal?', 'Berapa pengeluaran bulanan yang wajar?', 'transfer antar dompet di MoneyFlow itu kirim uang ke rekening juga?']) {
      expect(OnlineConversation.canSend(q),isTrue,reason:q);
    }
    for (final q in ['Berapa saldo saya?', 'Ringkasan cicilan saya', 'Gaji saya 5 juta', 'Gaji 5 juta', 'saldo di MoneyFlow', 'berapa saldo di MoneyFlow?', 'OTP: 123456', 'email saya a@example.com']) {
      expect(OnlineConversation.canSend(q),isFalse,reason:q);
    }
    expect(OnlineConversation.safeHistory([
      {'question':'Berapa saldo saya?','answer':'Saldo Rp 1234567'}
    ]),isEmpty);
  });

  testWidgets('financial followup uses actual online history and local answer never enters it',(tester)async{
    final worker=_FakeWorker();
    await tester.pumpWidget(_app(worker));
    await tester.pumpAndSettle();
    await tester.tap(find.text('AI Online'));
    await tester.pumpAndSettle();
    Future<void> send(String q) async {
      await tester.enterText(find.byKey(const ValueKey('assistant-message-input')),q);
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Kirim pesan'));
      await tester.pumpAndSettle();
    }
    await send('Bagaimana cara lebih hemat?');
    await send('emang iya?');
    expect(worker.questions,['Bagaimana cara lebih hemat?','emang iya?']);
    expect(worker.histories.last,[{'question':'Bagaimana cara lebih hemat?','answer':'Jawaban dari Worker uji.'}]);
    await send('Berapa saldo saya?');
    expect(worker.requests,2);
    await send('yakin?');
    expect(worker.requests,2);
    expect(find.textContaining('Saya periksa ulang berdasarkan catatan terkini'),findsOneWidget);
    await send('coba kamu tanya');
    expect(worker.requests,3);
    expect(worker.histories.last,isEmpty);
    expect(tester.takeException(),isNull);
  });

  testWidgets('transient online error keeps selection and previous successful context',(tester)async{
    final worker=_FakeWorker();
    await tester.pumpWidget(_app(worker));
    await tester.pumpAndSettle();
    await tester.tap(find.text('AI Online'));
    await tester.pumpAndSettle();
    Future<void> send(String q) async {
      await tester.enterText(find.byKey(const ValueKey('assistant-message-input')),q);
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Kirim pesan'));
      await tester.pumpAndSettle();
    }
    await send('Bagaimana cara lebih hemat?');
    worker.failNext=true;
    await send('emang iya?');
    expect(find.text('Cloud terganggu'),findsOneWidget);
    expect(find.textContaining('Mode AI Online tetap aktif'),findsOneWidget);
    await send('coba jelaskan lagi');
    expect(worker.requests,3);
    expect(worker.histories.last,[{'question':'Bagaimana cara lebih hemat?','answer':'Jawaban dari Worker uji.'}]);
    expect(find.text('AI online aktif'),findsOneWidget);
    expect(tester.takeException(),isNull);
  });

  testWidgets('cloud advice about installments reaches model while exact records stay local', (tester) async {
    final worker = _FakeWorker();
    await tester.pumpWidget(_app(worker));
    await tester.pumpAndSettle();
    await tester.tap(find.text('AI Online'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const ValueKey('assistant-message-input')), 'Bagaimana cara mengelola PayLater?');
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Kirim pesan'));
    await tester.pumpAndSettle();
    expect(worker.requests, 1);
    expect(find.text('AI online aktif'), findsOneWidget);
    await tester.enterText(find.byKey(const ValueKey('assistant-message-input')), 'Ringkasan cicilan saya');
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Kirim pesan'));
    await tester.pumpAndSettle();
    expect(worker.requests, 1);
    expect(find.textContaining('Catatan cicilan belum dapat dimuat'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('preview shows both choices but never contacts Worker', (tester) async {
    tester.view.physicalSize = const Size(320, 720);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final worker = _FakeWorker();
    await tester.pumpWidget(_app(worker, preview: true));
    await tester.pumpAndSettle();
    expect(find.text('Demo lokal'), findsOneWidget);
    await tester.tap(find.text('AI Online'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Preview tidak memakai Firebase'), findsOneWidget);
    expect(worker.checks, 0);
    expect(worker.requests, 0);
    expect(tester.takeException(), isNull);
  });

  testWidgets('connection timeout returns to local mode rather than spinning',(tester)async{
    final worker=_SlowWorker();
    await tester.pumpWidget(_app(worker));
    await tester.pumpAndSettle();
    await tester.tap(find.text('AI Online'));
    await tester.pump();
    expect(find.text('Memeriksa Worker…'),findsOneWidget);
    await tester.pump(const Duration(seconds:11));
    await tester.pumpAndSettle();
    expect(find.text('Memeriksa Worker…'),findsNothing);
    expect(find.text('Di perangkat'),findsOneWidget);
    expect(find.textContaining('10 detik'),findsOneWidget);
    worker.pending.complete();
    await tester.pumpAndSettle();
  });

  testWidgets('cancelling slow online connection preserves local mode even after late response',(tester)async{
    final worker=_SlowWorker();
    await tester.pumpWidget(_app(worker));
    await tester.pumpAndSettle();
    await tester.tap(find.text('AI Online'));
    await tester.pump();
    expect(find.text('Memeriksa Worker…'),findsOneWidget);
    await tester.tap(find.text('Batal'));await tester.pumpAndSettle();
    expect(find.text('Di perangkat'),findsOneWidget);
    worker.pending.complete();
    await tester.pumpAndSettle();
    expect(find.text('Di perangkat'),findsOneWidget);
    expect(find.text('Cloud terpilih'),findsNothing);
    expect(tester.takeException(),isNull);
  });
}
