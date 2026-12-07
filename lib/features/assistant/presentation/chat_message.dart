import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoIcons;
import '../../../shared/fintech_surface.dart';
import 'package:shadcn_ui/shadcn_ui.dart';
import '../../../shared/brand_lockup.dart';
import '../../../shared/moneyflow_language.dart';
import '../../../shared/workspace_motion.dart';

class ChatTurn {
  const ChatTurn({required this.question, required this.answer, required this.source,
    required this.time, this.facts, this.model});
  final String question, answer, source;
  final DateTime time;
  final String? facts, model;
}

class ChatQuestion extends StatelessWidget {
  const ChatQuestion({super.key, required this.text});
  final String text;

  @override
  Widget build(BuildContext context) {
    final colors = ShadTheme.of(context).colorScheme;
    final dark=Theme.of(context).brightness==Brightness.dark;
    return Align(alignment: Alignment.centerRight,
      child: ConstrainedBox(constraints: BoxConstraints(maxWidth: (MediaQuery.sizeOf(context).width * .74).clamp(160.0, 520.0).toDouble()),
        child: DecoratedBox(decoration: BoxDecoration(
          color: colors.accent,
          gradient:MediaQuery.highContrastOf(context)?null:LinearGradient(begin:Alignment.topLeft,end:Alignment.bottomRight,
            colors:[Color.lerp(colors.accent,dark?Colors.white:colors.primary,dark ? .06 : .05)!,colors.accent]),
          border:Border.all(color:colors.border),
          borderRadius: const BorderRadius.only(
            topLeft: Radius.circular(18), topRight: Radius.circular(18),
            bottomLeft: Radius.circular(18), bottomRight: Radius.circular(5))),
          child: Padding(padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
            child: Text(text, style: TextStyle(color: colors.foreground, fontSize: 15, height: 1.45))),
        ),
      ));
  }
}

class ChatAnswer extends StatefulWidget {
  const ChatAnswer({super.key, required this.turn, required this.onRetry});
  final ChatTurn turn;
  final VoidCallback? onRetry;

  @override
  State<ChatAnswer> createState() => _ChatAnswerState();
}

class _ChatAnswerState extends State<ChatAnswer> {
  bool copied = false;
  bool expanded = false;

  Future<void> copy() async {
    try {
      await Clipboard.setData(ClipboardData(text: widget.turn.answer));
      if (mounted) setState(() => copied = true);
    } catch (_) {
      if (mounted) setState(() => copied = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = ShadTheme.of(context).colorScheme;
    final turn = widget.turn;
    final time = localTimestamp(turn.time,english:MoneyFlowLanguage.maybeOf(context)?.english??false);
    final source=turn.source=='Data lokal'?tr(context,'Data lokal','Local data'):
      turn.source=='AI online'?tr(context,'AI online','Online AI'):
      turn.source=='Batas topik'?tr(context,'Batas topik','Topic limit'):turn.source;
    return EntranceMotion(child:FrostedSurface(radius:21,liquid:true,tintOpacity:.90,
      padding:const EdgeInsets.fromLTRB(14,13,14,9),child:Material(type:MaterialType.transparency,
        child:Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
          Row(crossAxisAlignment:CrossAxisAlignment.center,children:[
            const MoneyFlowMark(size:31),const SizedBox(width:9),
            Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
              const Text('MoneyFlow AI',style:TextStyle(fontSize:14,fontWeight:FontWeight.w600)),
              const SizedBox(height:3),
              Text(time,maxLines:1,overflow:TextOverflow.ellipsis,style:TextStyle(fontSize:10,color:colors.mutedForeground)),
            ])),
            Container(padding:const EdgeInsets.symmetric(horizontal:8,vertical:6),
              decoration:BoxDecoration(color:colors.muted,borderRadius:BorderRadius.circular(9)),
              child:Row(mainAxisSize:MainAxisSize.min,children:[
                Icon(turn.source=='AI online'?CupertinoIcons.cloud:CupertinoIcons.lock_shield,size:12,color:colors.primary),
                const SizedBox(width:4),
                Text(source,style:TextStyle(fontSize:10,fontWeight:FontWeight.w600,color:colors.primary)),
              ])),
          ]),
          const SizedBox(height:14),
          SelectableText(turn.answer,style:TextStyle(color:colors.foreground,fontSize:15,height:1.62)),
          if(turn.facts!=null)...[
            const SizedBox(height:9),
            TextButton(onPressed:()=>setState(()=>expanded=!expanded),style:TextButton.styleFrom(
              padding:EdgeInsets.zero,alignment:Alignment.centerLeft),
              child:Row(mainAxisSize:MainAxisSize.min,children:[
                Icon(expanded?CupertinoIcons.chevron_up:CupertinoIcons.chevron_down,size:15),
                const SizedBox(width:5),Flexible(child:Text(tr(context,'Dasar perhitungan','Calculation basis'))),
              ])),
            AnimatedSize(duration:motionDuration(context,180),alignment:Alignment.topLeft,
              child:expanded?Container(width:double.infinity,padding:const EdgeInsets.all(11),
                decoration:BoxDecoration(color:colors.muted,borderRadius:BorderRadius.circular(10)),
                child:Text(turn.facts!,style:TextStyle(color:colors.mutedForeground,fontSize:12,height:1.45))):const SizedBox.shrink()),
          ],
          const SizedBox(height:10),
          Divider(height:1,color:colors.border),
          Row(children:[
            Tooltip(message:copied?tr(context,'Disalin','Copied'):tr(context,'Salin jawaban','Copy answer'),
              child:ShadButton.ghost(width:36,height:38,padding:EdgeInsets.zero,onPressed:copy,
                child:Icon(copied?CupertinoIcons.checkmark:CupertinoIcons.doc_on_doc,size:17,color:colors.mutedForeground))),
            Tooltip(message:tr(context,'Tanya ulang','Ask again'),
              child:ShadButton.ghost(width:36,height:38,padding:EdgeInsets.zero,enabled:widget.onRetry!=null,onPressed:widget.onRetry,
                child:Icon(CupertinoIcons.arrow_clockwise,size:18,color:colors.mutedForeground))),
            if(turn.model!=null&&turn.model!.isNotEmpty)
              Expanded(child:Text(turn.model!,maxLines:1,overflow:TextOverflow.ellipsis,textAlign:TextAlign.end,
                style:TextStyle(fontSize:10,color:colors.mutedForeground))),
          ]),
        ]))));
  }
}
