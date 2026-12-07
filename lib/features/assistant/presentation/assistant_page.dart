import 'dart:async';
import 'package:material_ui/material_ui.dart';
import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoIcons;
import 'package:shadcn_ui/shadcn_ui.dart';
import '../../../shared/fintech_surface.dart';
import '../../../shared/moneyflow_language.dart';
import '../../../shared/workspace_motion.dart';
import 'voice_draft.dart';
import '../../finance/domain/finance_summary.dart';
import '../../financing/domain/financing_plan.dart';
import '../../financing/domain/financing_insights.dart';
import '../../subscriptions/domain/subscription.dart';
import '../../wallets/domain/wallet.dart';
import '../domain/finance_assistant.dart';
import '../domain/assistant_context.dart';
import '../domain/online_conversation.dart';
import '../domain/savings_scenario.dart';
import '../data/assistant_client.dart';
import 'chat_message.dart';
import 'chat_welcome.dart';

class AssistantPage extends StatefulWidget {
  const AssistantPage({super.key, required this.summary, required this.budget,
    this.wallets = const [], this.subscriptions, this.previewMode = false, this.client, this.accountName, this.financing,this.voiceInput});
  final FinanceSummary summary;
  final int? budget;
  final List<Wallet> wallets;
  final List<Subscription>? subscriptions;
  final bool previewMode;
  final AssistantClient? client;
  final String? accountName;
  final Future<String?> Function(BuildContext)? voiceInput;
  final List<FinancingPlan>? financing;

  @override
  State<AssistantPage> createState() => _AssistantPageState();
}

class _AssistantPageState extends State<AssistantPage> {
  final input = TextEditingController();
  final scroll = ScrollController();
  final assistant = const FinanceAssistant();
  late final client = widget.client ?? AssistantClient();
  final messages = <ChatTurn>[];
  bool online = false, busy = false, cloudAnswered = false;
  String? pending, inputError, connectionError;
  bool checking = false;
  int connectionAttempt=0;
  bool voiceOpen=false;
  Future<void> dictate() async {
    if(busy||checking||voiceOpen) { return; }
    setState(()=>voiceOpen=true);
    try {
      final words=await (widget.voiceInput?.call(context) ?? openVoiceDraft(context,preview:widget.previewMode));
      if(!mounted||words==null||words.trim().isEmpty) { return; }
      final draft=[input.text.trim(),words.trim()].where((s)=>s.isNotEmpty).join(' ');
      if(draft.length>1000){setState(()=>inputError='Pertanyaan maksimal 1.000 karakter.');return;}
      input.value=TextEditingValue(text:draft,selection:TextSelection.collapsed(offset:draft.length));
      setState(()=>inputError=null);
    } catch (_) {
      if(mounted){setState(()=>inputError=tr(context,'Dikte suara tidak tersedia. Ketik pesan sebagai gantinya.','Voice dictation is unavailable. Type your message instead.'));}
    } finally {
      if(mounted){setState(()=>voiceOpen=false);}
    }
  }

  @override
  void dispose() {
    input.dispose();
    scroll.dispose();
    super.dispose();
  }

  void scrollToLatest() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !scroll.hasClients) return;
      final end = scroll.position.maxScrollExtent;
      if (MediaQuery.disableAnimationsOf(context)) {
        scroll.jumpTo(end);
      } else {
        scroll.animateTo(end, duration: const Duration(milliseconds: 240), curve: Curves.easeOut);
      }
    });
  }

  void chooseLocal() {
    if (busy) return;
    connectionAttempt++;
    setState(() { online = false; checking=false; cloudAnswered = false; connectionError = null; });
  }

  Future<void> chooseCloud() async {
    if (busy || checking || (online && connectionError == null)) return;
    if (widget.previewMode) {
      setState(() => connectionError = 'Preview tidak memakai Firebase. Buka aplikasi asli, masuk, lalu pilih AI Online.');
      return;
    }
    if (!client.configured) {
      setState(() => connectionError = 'URL Cloudflare Worker belum dikonfigurasi.');
      return;
    }
    // The inline disclosure is visible before this explicit opt-in.
    // Nothing is transmitted until the user activates the online mode.
    final attempt=++connectionAttempt;
    setState(() { checking = true; online = false; cloudAnswered = false; connectionError = null; });
    try {
      await client.checkHealth().timeout(const Duration(seconds:10));
      if (mounted&&attempt==connectionAttempt) setState(() => online = true);
    } catch (e) {
      if (mounted&&attempt==connectionAttempt) setState(() => connectionError = e is AssistantFailure ? e.message : e is TimeoutException ? tr(context,'Gateway tidak merespons dalam 10 detik. Mode lokal tetap tersedia.','Gateway did not respond within 10 seconds. Local mode remains available.') : tr(context,'AI online belum dapat tersambung. Mode lokal tetap bisa digunakan.','Online AI could not connect. Local mode is still available.'));
    } finally {
      if (mounted&&attempt==connectionAttempt) setState(() => checking = false);
    }
  }

  void clear() {
    if (busy) return;
    setState(() {
      messages.clear();
      pending = null;
      inputError = null;
      input.clear();
    });
  }

  Future<void> send([String? prompt]) async {
    final question = (prompt ?? input.text).trim();
    if (busy || checking || voiceOpen || question.isEmpty) return;
    if (question.length > 1000) {
      setState(() => inputError = 'Pertanyaan maksimal 1.000 karakter.');
      return;
    }
    final credential = RegExp(r'\b(?:PIN|OTP|CVV|CVC|password|kata sandi)\b\s*[:=]\s*\S+|(?:\d[ -]?){12,19}', caseSensitive: false);
    if (credential.hasMatch(question)) {
      setState(() => inputError = 'Jangan masukkan nomor kartu lengkap, PIN, OTP, atau kata sandi.');
      return;
    }
    final summary = widget.summary;
    final budget = widget.budget;
    final local = AssistantContext(summary: summary, wallets: widget.wallets, subscriptions: widget.subscriptions);
    final previous = messages.lastOrNull;
    var localQuestion = question;
    var verifyLocal = false;
    if (previous != null && previous.source == 'Data lokal' &&
        OnlineConversation.isVerificationFollowup(question) &&
        (OnlineConversation.requiresLocalRecord(previous.question) ||
          SavingsScenario.answer(previous.question, summary) != null)) {
      localQuestion = previous.question;
      verifyLocal = true;
    }
    final scenarioAnswer = SavingsScenario.answer(localQuestion, summary);
    final privateInput = OnlineConversation.hasPrivateText(question);
    final localRecord = OnlineConversation.requiresLocalRecord(localQuestion);
    final wantsOnline = online && !widget.previewMode && client.configured;
    final recordAnswer = (!wantsOnline || localRecord || verifyLocal)
        ? financingAnswer(localQuestion, widget.financing, summary.now) ?? local.answer(localQuestion)
        : null;
    final cloudTopic = wantsOnline && !verifyLocal && scenarioAnswer == null &&
        !privateInput && !localRecord && OnlineConversation.canSend(question);
    final localAnswer = scenarioAnswer ?? (!cloudTopic && (!wantsOnline || !privateInput) ? recordAnswer : null);
    // Only consecutive actual online exchanges. Never include local data.
    final priorOnline = messages.reversed.skipWhile((turn) => turn.source == 'Koneksi AI')
        .takeWhile((turn) => turn.source == 'AI online')
        .take(4).toList().reversed;
    final publicHistory = OnlineConversation.safeHistory(priorOnline.map((turn) =>
        {'question':turn.question,'answer':turn.answer}).toList());
    input.clear();
    setState(() { busy = true; pending = question; inputError = null; });
    scrollToLatest();
    String answer, source;
    String? model;
    if (localAnswer != null) {
      answer = verifyLocal ? 'Saya periksa ulang berdasarkan catatan terkini:\n\n$localAnswer' : localAnswer;
      source = 'Data lokal';
    } else if (wantsOnline && privateInput) {
      answer = 'Pesan ini mungkin memuat informasi pribadi atau nominal keuangan asli, jadi tidak dikirim ke AI gratis. Gunakan catatan lokal untuk data akun, atau gunakan contoh fiktif tanpa identitas untuk diskusi umum.';
      source = 'Privasi lokal';
    } else if (cloudTopic) {
      try {
        final reply = await client.ask(question, const {}, history: publicHistory).timeout(const Duration(seconds:70));
        answer = reply.answer;
        source = reply.source == 'scope' ? 'Batas topik' : reply.source == 'privacy' ? 'Privasi lokal' : 'AI online';
        if (mounted) {
          setState(() {
            connectionError = null;
            if (source == 'AI online') { cloudAnswered = true; }
          });
        }
        if (source == 'AI online') {
          model = reply.model;
        }
      } catch (e) {
        final reason = e is AssistantFailure ? e.message : e is TimeoutException ? 'AI online tidak merespons dalam 70 detik.' : 'Permintaan AI gagal. Periksa koneksi dan sesi akun.';
        if (mounted) setState(() { connectionError = reason; cloudAnswered = false; });
        answer = '$reason\n\nBelum ada jawaban dari model. Mode AI Online tetap aktif. Gunakan tombol coba lagi pada pesan ini atau kirim pesan berikutnya.';
        source = 'Koneksi AI';
      }
    } else {
      final result = assistant.answer(localQuestion, summary, budget: budget);
      answer = verifyLocal ? 'Saya periksa ulang berdasarkan catatan terkini:\n\n$result' : result;
      source = 'Data lokal';
    }
    if (!mounted) return;
    setState(() {
      messages.add(ChatTurn(question: question, answer: answer, source: source,
        time: DateTime.now(), model: model));
      busy = false;
      pending = null;
    });
    scrollToLatest();
  }

  @override
  Widget build(BuildContext context) {
    final colors = ShadTheme.of(context).colorScheme;
    return LayoutBuilder(builder: (context, bounds) {
      final wide = bounds.maxWidth >= 880;
      final conversation = Column(children: [
      Padding(padding:const EdgeInsets.fromLTRB(14,8,14,6),child:FrostedSurface(
        radius:19,liquid:true,tintOpacity:.80,padding:const EdgeInsets.fromLTRB(12,7,12,11),
        child:Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
          Row(children:[
            Icon(online?CupertinoIcons.cloud:CupertinoIcons.lock_shield,size:16,color:colors.primary),
            const SizedBox(width:7),
            Expanded(child:Text(widget.previewMode?tr(context,'Demo lokal','Local demo'):checking
              ?tr(context,'Memeriksa Worker…','Checking Worker…'):online
                ?cloudAnswered?tr(context,'AI online aktif','Online AI active')
                  :connectionError!=null?tr(context,'Cloud terganggu','Cloud unavailable')
                  :tr(context,'Cloud terpilih','Cloud selected')
                :tr(context,'Di perangkat','On device'),
              maxLines:1,overflow:TextOverflow.ellipsis,style:TextStyle(color:colors.foreground,fontSize:12,fontWeight:FontWeight.w600))),
            Tooltip(message:tr(context,'Chat baru','New chat'),child:ShadButton.ghost(width:36,height:36,padding:EdgeInsets.zero,
              enabled:!busy&&messages.isNotEmpty,onPressed:clear,child:Icon(CupertinoIcons.square_pencil,size:21,color:colors.primary))),
          ]),
          Container(padding:const EdgeInsets.all(3),decoration:BoxDecoration(
            color:colors.muted.withValues(alpha:.8),borderRadius:BorderRadius.circular(12)),
            child:Row(children:[
              Expanded(child:_ModeChoice(label:tr(context,'Lokal','Local'),selected:!online,enabled:!busy,onTap:chooseLocal)),
              const SizedBox(width:4),
              Expanded(child:_ModeChoice(label:checking?tr(context,'Memeriksa…','Checking…'):'AI Online',selected:online,enabled:!busy&&!checking,onTap:chooseCloud)),
            ])),
          if(checking)...[
            const SizedBox(height:8),
            Row(children:[const SizedBox(width:14,height:14,child:CircularProgressIndicator(strokeWidth:2)),const SizedBox(width:8),
              Expanded(child:Text(tr(context,'Menghubungi AI online…','Connecting to online AI…'),style:const TextStyle(fontSize:11))),
              TextButton(onPressed:chooseLocal,child:Text(tr(context,'Batal','Cancel')))]),
          ],
          const SizedBox(height:8),
          Text(widget.previewMode
            ?tr(context,'AI Online memerlukan login di aplikasi asli. Preview memakai data contoh.','Online AI requires sign-in in the full app. Preview uses demo data.')
            :online
              ?cloudAnswered
                ?tr(context,'AI mengingat hingga 4 percakapan online terakhir. Teks umum dikirim ke Gemini/OpenRouter; jangan masukkan informasi pribadi. Catatan akun tetap lokal.','AI remembers up to 4 recent online exchanges. General chat is sent to Gemini/OpenRouter; do not enter personal information. Account records stay local.')
                :tr(context,'Gateway tersambung. Percakapan umum dan hingga 4 percakapan online dikirim ke Gemini/OpenRouter. Jangan masukkan informasi pribadi.','Gateway connected. General chat and up to 4 online exchanges are sent to Gemini/OpenRouter. Do not enter personal information.')
              :tr(context,'AI Online: Gemini → OpenRouter. Memilih mode ini mengirim teks umum dan hingga 4 percakapan online terakhir. Jangan masukkan informasi pribadi atau rahasia; catatan akun tetap lokal.',
                'Online AI: Gemini → OpenRouter. Selecting this mode sends general chat and up to 4 recent online exchanges. Do not enter personal or confidential information; account records stay local.'),
            style:TextStyle(fontSize:11,color:colors.mutedForeground,height:1.35)),
        ]))),
      if (connectionError != null)
        Padding(padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
          child: Row(children:[
            Expanded(child:Text(connectionError!, style: TextStyle(color: colors.destructive, fontSize: 12))),
            if (!widget.previewMode && !busy && !checking)
              TextButton(onPressed:chooseCloud,child:Text(tr(context,'Sambungkan ulang','Reconnect'))),
          ])),
      Expanded(child: ListView(key: const ValueKey('assistant-transcript'), controller: scroll,
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        padding: EdgeInsets.fromLTRB(wide?30:17,14,wide?30:17,22),
        children: [Center(child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 760),
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            if (messages.isEmpty && pending == null)
              ChatWelcome(summary: widget.summary, budget: widget.budget,
                previewMode: widget.previewMode, accountName: widget.accountName, online: online,
                showInsights: !wide, onPrompt: send),
            for (int i = 0; i < messages.length; i++) ...[
              ChatQuestion(text: messages[i].question),
              const SizedBox(height: 14),
              ChatAnswer(key: ObjectKey(messages[i]), turn: messages[i],
                onRetry: busy || i != messages.length - 1 ? null : () => send(messages[i].question)),
              const SizedBox(height: 20),
            ],
            if (pending != null) ...[
              ChatQuestion(text: pending!),
              const SizedBox(height: 18),
              Align(alignment:Alignment.centerLeft,child:FrostedSurface(radius:17,liquid:true,tintOpacity:.8,
                padding:const EdgeInsets.symmetric(horizontal:15,vertical:12),child:Row(mainAxisSize:MainAxisSize.min,children:[
                  SizedBox(width:16,height:16,child:CircularProgressIndicator(strokeWidth:2,color:colors.primary)),
                  const SizedBox(width:10),
                  Flexible(child:Text(tr(context,'Menyiapkan jawaban…','Preparing an answer…'),
                    style:TextStyle(fontSize:13,color:colors.mutedForeground))),
                ]))),
            ],
            if (messages.isNotEmpty && !busy)
              Wrap(spacing: 7, runSpacing: 7, children: [
                ShadButton.outline(height: 34, onPressed: () => send('Bagaimana cara lebih hemat?'),
                  child: Text(tr(context,'Saran hemat','Saving tips'))),
                ShadButton.outline(height: 34, onPressed: () => send('Tagihan apa yang jatuh tempo?'),
                  child: Text(tr(context,'Cek tagihan','Check bills'))),
                ShadButton.outline(height: 34, onPressed: () => send('Ringkasan cicilan saya'),
                  child: Text(tr(context,'Cek cicilan','Check installments'))),
              ]),
          ]),
        ))],
      )),
      Padding(padding: const EdgeInsets.fromLTRB(14, 5, 14, 10),
        child: Center(child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 680),
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            if (inputError != null) Padding(padding: const EdgeInsets.only(bottom: 8),
              child: Semantics(liveRegion: true,
                child: Text(inputError!, style: TextStyle(color: colors.destructive, fontSize: 12)))),
            FrostedSurface(radius:24,tintOpacity:.87,liquid:true,padding:const EdgeInsets.fromLTRB(12,7,7,7),
              child:Row(crossAxisAlignment:CrossAxisAlignment.end,children:[
                Expanded(child:TextField(key:const ValueKey('assistant-message-input'),controller:input,
                  enabled:!busy&&!checking&&!voiceOpen,minLines:1,maxLines:4,
                  textInputAction:TextInputAction.send,style:TextStyle(fontSize:14,color:colors.foreground,height:1.4),
                  decoration:InputDecoration(hintText:online?tr(context,'Tanya AI online…','Ask online AI…'):
                    tr(context,'Tanya catatan keuanganmu','Ask about your finances'),
                    hintStyle:TextStyle(fontSize:13,color:colors.mutedForeground),isDense:true,
                    filled:false,border:InputBorder.none,enabledBorder:InputBorder.none,focusedBorder:InputBorder.none,
                    disabledBorder:InputBorder.none,contentPadding:const EdgeInsets.symmetric(vertical:13)),
                  onChanged:(_){if(inputError!=null)setState(()=>inputError=null);},onSubmitted:(_)=>send())),
                Tooltip(message:tr(context,'Dikte suara','Voice dictation'),child:ShadButton.ghost(
                  width:39,height:44,padding:EdgeInsets.zero,enabled:!busy&&!checking&&!voiceOpen,
                  onPressed:dictate,child:Icon(CupertinoIcons.mic,size:22,color:colors.primary))),
                const SizedBox(width:4),
                ValueListenableBuilder<TextEditingValue>(valueListenable:input,builder:(context,value,_){
                  final enabled=!busy&&!checking&&!voiceOpen&&value.text.trim().isNotEmpty;
                  return Tooltip(message:tr(context,'Kirim pesan','Send message'),child:PressMotion(enabled:enabled,
                    child:Material(color:enabled?colors.primary:colors.muted,shape:const CircleBorder(),
                      child:InkWell(customBorder:const CircleBorder(),onTap:enabled?()=>send():null,
                        child:SizedBox(width:44,height:44,child:Icon(CupertinoIcons.arrow_up,
                          size:23,color:enabled?colors.primaryForeground:colors.mutedForeground))))));
                }),
              ])),
            const SizedBox(height:7),
            Text(widget.previewMode?tr(context,'Demo tanpa login · data contoh','Demo · sample data'):
              online?tr(context,'AI dapat keliru. Periksa angka penting.','AI can make mistakes. Check important amounts.'):
                tr(context,'Dari catatan MoneyFlow, bukan saldo bank.','Based on MoneyFlow records, not bank balances.'),
              textAlign:TextAlign.center,style:TextStyle(fontSize:10,color:colors.mutedForeground)),
          ]),
        ))),
      ]);
      if (!wide) return conversation;
      return Padding(padding: const EdgeInsets.fromLTRB(20, 18, 20, 18),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Expanded(child: GlassPanel(radius: 24, padding: EdgeInsets.zero,
            child: ClipRRect(borderRadius: BorderRadius.circular(24), child: conversation))),
          const SizedBox(width: 18),
          SizedBox(width: 290, child: ListView(padding: const EdgeInsets.fromLTRB(0, 6, 0, 8),
            children: [
              Text(tr(context,'Konteks keuangan','Financial context'), style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w600)),
              const SizedBox(height: 5),
              Text(tr(context,'Berdasarkan catatan MoneyFlow','Based on MoneyFlow records'), style: TextStyle(color: colors.mutedForeground, fontSize: 12)),
              const SizedBox(height: 14),
              AssistantInsights(summary: widget.summary, budget: widget.budget, onPrompt: send),
            ])),
        ]));
    });
  }
}

/// Both modes remain discoverable; the selected style describes routing,
/// not a guarantee that the provider's inference service is healthy.
class _ModeChoice extends StatelessWidget {
  const _ModeChoice({required this.label, required this.selected, required this.enabled,
    required this.onTap});
  final String label;
  final bool selected, enabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = ShadTheme.of(context).colorScheme;
    return Semantics(selected: selected, button: true,
      child: ShadButton.ghost(height: 34, expands: true,
        padding: const EdgeInsets.symmetric(horizontal: 6),
        backgroundColor:selected?colors.card:Colors.transparent,
        foregroundColor:selected?colors.primary:colors.mutedForeground,
        enabled: enabled, onPressed: onTap,
        child: FittedBox(fit: BoxFit.scaleDown,
          child: Text(label, maxLines: 1, style: const TextStyle(fontSize: 13,
            fontWeight: FontWeight.w600)))));
  }
}
