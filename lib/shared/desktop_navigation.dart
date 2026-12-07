import 'package:material_ui/material_ui.dart';
import 'package:shadcn_ui/shadcn_ui.dart';
import 'app_identity.dart';
import 'brand_lockup.dart';
import 'workspace_motion.dart';
import 'flow_glyph.dart';

class DesktopNavigation extends StatelessWidget{
  const DesktopNavigation({super.key,required this.labels,required this.icons,
    required this.selected,required this.onSelect,this.compact=false});
  final List<String> labels;
  final List<IconData> icons;
  final int selected;
  final bool compact;
  final ValueChanged<int> onSelect;
  @override Widget build(BuildContext context){
    final c=ShadTheme.of(context).colorScheme;
    return SizedBox(width:compact?72:238,child:Material(color:c.background,child:Column(children:[
      Padding(padding:EdgeInsets.fromLTRB(compact?12:18,20,compact?12:18,22),
        child:compact?const MoneyFlowMark(size:30):const BrandLockup()),
      Expanded(child:ListView(padding:EdgeInsets.symmetric(horizontal:compact?8:12),children:[
        for(var i=0;i<labels.length;i++)Padding(padding:const EdgeInsets.only(bottom:3),
          child:Tooltip(message:labels[i],child:Semantics(button:true,selected:selected==i,
            child:AnimatedContainer(duration:motionDuration(context,160),
              decoration:BoxDecoration(color:selected==i?c.accent:Colors.transparent,borderRadius:BorderRadius.circular(7)),
              child:InkWell(onTap:()=>onSelect(i),borderRadius:BorderRadius.circular(7),
                child:Padding(padding:EdgeInsets.symmetric(horizontal:compact?8:11,vertical:12),child:Row(children:[
                  if(compact)const Spacer(),
                  FlowGlyph.fromMaterial(icons[i],size:19,color:selected==i?c.primary:c.mutedForeground,selected:selected==i),
                  if(compact)const Spacer() else ...[
                    const SizedBox(width:11),
                    Expanded(child:Text(labels[i],maxLines:2,overflow:TextOverflow.ellipsis,style:TextStyle(
                      fontSize:13,fontWeight:selected==i?FontWeight.w600:FontWeight.w400,
                      color:selected==i?c.primary:c.foreground))),
                  ],
                ])),
              ),
            ),
          ))),
      ])),
      if(!compact)const Padding(padding:EdgeInsets.fromLTRB(15,10,15,16),child:CreatorCredit()),
    ])));
  }
}
