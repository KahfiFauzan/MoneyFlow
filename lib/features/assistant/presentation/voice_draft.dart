
import 'dart:async';
import 'package:material_ui/material_ui.dart';
import 'package:shadcn_ui/shadcn_ui.dart';
import 'package:speech_to_text/speech_to_text.dart';
import '../../../shared/fintech_surface.dart';
import '../../../shared/moneyflow_language.dart';

Future<String?> openVoiceDraft(BuildContext context,{bool preview=false}) =>
  showDialog<String>(context:context,barrierDismissible:false,
    builder:(_)=>_VoiceDraft(preview:preview));

class _VoiceDraft extends StatefulWidget {
  const _VoiceDraft({required this.preview});
  final bool preview;
  @override State<_VoiceDraft> createState()=>_VoiceDraftState();
}

/// The package initializes native recognition once per session. Callbacks are
/// dispatched only to the current visible dialog, never to an old account.
class _VoiceDraftState extends State<_VoiceDraft> with WidgetsBindingObserver {
  static final speech=SpeechToText();
  static _VoiceDraftState? owner;
  static bool initialized=false;
  static Future<void>? closing;
  final draft=TextEditingController();
  Timer? deadline;
  bool listening=false,working=false;
  String? error;
  int generation=0;

  @override void initState(){super.initState();WidgetsBinding.instance.addObserver(this);}
  @override void didChangeAppLifecycleState(AppLifecycleState state){
    if(state==AppLifecycleState.paused||state==AppLifecycleState.hidden||state==AppLifecycleState.detached){
      if(owner==this){unawaited(cancelListening());}
    }
  }
  void finished(){
    if(!mounted||owner!=this){return;}
    deadline?.cancel();
    setState((){listening=false;working=false;});
  }
  void failed(){
    if(!mounted||owner!=this){return;}
    deadline?.cancel();
    setState((){listening=false;working=false;
      error=tr(context,'Suara tidak dapat dikenali. Cek izin mikrofon atau coba lagi.',
        'Speech could not be recognized. Check microphone permissions or try again.');});
  }
  Future<void> start() async {
    if(widget.preview||working||listening){return;}
    final token=++generation;
    final english=MoneyFlowLanguage.maybeOf(context)?.english??false;
    setState((){working=true;error=null;});
    try{
      await closing;
      if(!mounted||generation!=token){return;}
      owner=this;
      if(!initialized){
        initialized=await speech.initialize(
          options:[SpeechToText.androidNoBluetooth],
          onStatus:(status){if(status==SpeechToText.doneStatus){owner?.finished();}},
          onError:(_)=>owner?.failed());
      }
      if(!mounted||generation!=token||owner!=this){return;}
      if(!initialized){failed();return;}
      final locales=await speech.locales();
      if(!mounted||generation!=token||owner!=this){return;}
      final prefix=english?'en':'id';
      final choices=locales.where((l)=>l.localeId.toLowerCase().startsWith(prefix)).toList();
      if(choices.isEmpty){
        setState((){working=false;error=tr(context,'Bahasa dikte belum tersedia di perangkat ini.',
          'The dictation language is unavailable on this device.');});
        return;
      }
      final locale=choices.first.localeId;
      await speech.listen(listenOptions:SpeechListenOptions(localeId:locale,
        listenFor:const Duration(seconds:25),pauseFor:const Duration(seconds:4),
        cancelOnError:true,partialResults:true,listenMode:ListenMode.dictation),
        onResult:(result){
          if(!mounted||owner!=this||generation!=token){return;}
          final words=result.recognizedWords;
          draft.value=TextEditingValue(text:words,selection:TextSelection.collapsed(offset:words.length));
          setState((){});
        });
      if(!mounted||generation!=token||owner!=this){return;}
      setState((){working=false;listening=speech.isListening;});
      if(listening){deadline=Timer(const Duration(seconds:30),(){if(mounted){unawaited(stop());}});}
    }catch(_){if(mounted&&generation==token){failed();}}
  }
  Future<void> stop() async {
    if(owner!=this){return;}
    deadline?.cancel();
    setState(()=>working=true);
    try{await speech.stop();}catch(_){failed();}
    if(mounted){setState((){listening=false;working=false;});}
  }
  Future<void> cancelListening() async {
    generation++;
    deadline?.cancel();
    if(owner==this){
      owner=null;
      closing=_cancelNative();
      await closing;
    }
    if(mounted){setState((){working=false;listening=false;});}
  }
  static Future<void> _cancelNative() async {if(initialized){try{await speech.cancel();}catch(_){}}}
  @override void dispose(){
    WidgetsBinding.instance.removeObserver(this);
    generation++;deadline?.cancel();
    if(owner==this){owner=null;closing=_cancelNative();}
    draft.dispose();super.dispose();
  }

  @override Widget build(BuildContext context){
    final colors=ShadTheme.of(context).colorScheme;
    return Dialog(backgroundColor:Colors.transparent,elevation:0,insetPadding:const EdgeInsets.all(18),
      child:ConstrainedBox(constraints:const BoxConstraints(maxWidth:460),
        child:FrostedSurface(radius:28,tintOpacity:.88,blurSigma:22,padding:const EdgeInsets.all(20),
          child:Material(type:MaterialType.transparency,child:SingleChildScrollView(
            child:Column(mainAxisSize:MainAxisSize.min,crossAxisAlignment:CrossAxisAlignment.stretch,children:[
              Center(child:AnimatedContainer(duration:MediaQuery.disableAnimationsOf(context)?Duration.zero:const Duration(milliseconds:220),
                width:70,height:70,decoration:BoxDecoration(shape:BoxShape.circle,
                  color:listening?colors.primary:colors.accent,
                  border:Border.all(color:colors.primary.withValues(alpha:.45),width:2)),
                child:Icon(listening?Icons.mic_rounded:Icons.mic_none_rounded,size:30,
                  color:listening?colors.primaryForeground:colors.primary))),
              const SizedBox(height:16),
              Text(tr(context,'Dikte suara','Voice dictation'),textAlign:TextAlign.center,
                style:const TextStyle(fontSize:23,fontWeight:FontWeight.w600)),
              const SizedBox(height:8),
              Text(widget.preview?tr(context,'Preview tidak mengakses mikrofon. Gunakan aplikasi asli untuk berbicara.',
                'Preview does not access the microphone. Use the full app to speak.'):
                tr(context,'Ucapkan pertanyaan pendek. Layanan pengenal suara perangkat dapat menggunakan internet. MoneyFlow tidak menyimpan rekaman audio.',
                  'Speak a short question. Your device speech service may use the internet. MoneyFlow does not store audio recordings.'),
                style:TextStyle(color:colors.mutedForeground,fontSize:13,height:1.45)),
              const SizedBox(height:14),
              if(working||listening) Padding(padding:const EdgeInsets.only(bottom:10),child:Row(children:[
                const SizedBox(width:14,height:14,child:CircularProgressIndicator(strokeWidth:2)),
                const SizedBox(width:9),
                Expanded(child:Text(listening?tr(context,'Mendengarkan…','Listening…'):tr(context,'Menyiapkan mikrofon…','Preparing microphone…'),
                  style:TextStyle(color:colors.mutedForeground,fontSize:12))),
              ])),
              TextField(controller:draft,maxLines:3,enabled:!working&&!listening&&!widget.preview,
                onChanged:(_)=>setState((){}),decoration:InputDecoration(hintText:tr(context,'Hasil transkripsi muncul di sini','Your transcript appears here'))),
              if(error!=null)Padding(padding:const EdgeInsets.only(top:10),child:Text(error!,style:TextStyle(color:colors.destructive,fontSize:12))),
              const SizedBox(height:14),
              ShadButton.outline(expands:true,height:44,enabled:!widget.preview&&!working,
                onPressed:listening?stop:start,child:Text(listening?tr(context,'Berhenti','Stop'):tr(context,'Mulai bicara','Start speaking'))),
              const SizedBox(height:8),
              ShadButton(expands:true,height:44,enabled:!working&&!listening&&draft.text.trim().isNotEmpty,
                onPressed:()=>Navigator.pop(context,draft.text.trim()),child:Text(tr(context,'Gunakan teks','Use transcript'))),
              TextButton(onPressed:()async{await cancelListening();if(context.mounted){Navigator.pop(context);}},
                child:Text(tr(context,'Batal','Cancel'))),
              Text(tr(context,'Periksa angka sebelum mengirim. Tidak ada pesan yang dikirim otomatis.',
                'Review amounts before sending. No message is sent automatically.'),
                textAlign:TextAlign.center,style:TextStyle(color:colors.mutedForeground,fontSize:11)),
            ]),
          )),
        )));
  }
}
