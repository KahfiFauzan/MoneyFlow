import 'package:material_ui/material_ui.dart';
import 'package:shadcn_ui/shadcn_ui.dart';
import '../../../shared/fintech_surface.dart';
import '../../../shared/moneyflow_language.dart';
import '../../../shared/workspace_motion.dart';

class ObligationsWorkspace extends StatelessWidget {
  const ObligationsWorkspace({super.key,required this.selected,required this.onChanged,
    required this.subscriptions,required this.installments});
  final int selected;
  final ValueChanged<int> onChanged;
  final Widget subscriptions,installments;
  @override Widget build(BuildContext context){
    final c=ShadTheme.of(context).colorScheme;
    final labels=[tr(context,'Langganan','Subscriptions'),tr(context,'Cicilan','Installments')];
    return Column(children:[
      Padding(
        padding:const EdgeInsets.fromLTRB(16,12,16,4),
        child:Center(
          child:ConstrainedBox(
            constraints:const BoxConstraints(maxWidth:560),
            child:FrostedSurface(
              radius:16,tintOpacity:.95,blurSigma:14,liquid:true,
              padding:const EdgeInsets.all(4),
              child:SizedBox(
                height:44,
                child:LayoutBuilder(builder:(context,b){
                  final width=b.maxWidth/2;
                  return Stack(children:[
                    AnimatedPositioned(key:const ValueKey('obligations-tab-indicator'),
                      duration:motionDuration(context,250),curve:Curves.easeOutCubic,
                      left:width*selected,width:width,top:0,bottom:0,
                      child:DecoratedBox(decoration:BoxDecoration(color:c.primary,borderRadius:BorderRadius.circular(12)))),
                    Positioned.fill(child:Material(type:MaterialType.transparency,child:Row(children:[
                      for(var i=0;i<labels.length;i++)Expanded(child:Semantics(button:true,selected:i==selected,
                        child:InkWell(key:ValueKey('obligations-tab-$i'),onTap:()=>onChanged(i),borderRadius:BorderRadius.circular(12),
                          child:Center(child:Text(labels[i],style:TextStyle(fontSize:13,fontWeight:FontWeight.w600,
                            color:i==selected?c.primaryForeground:c.foreground)))))),
                    ]))),
                  ]);
                }),
              ),
            ),
          ),
        ),
      ),
      Expanded(child:MotionPageStack(index:selected,children:[subscriptions,installments])),
    ]);
  }
}
