import 'package:material_ui/material_ui.dart';
import 'package:shadcn_ui/shadcn_ui.dart';
import 'app_identity.dart';
import 'flow_glyph.dart';
import 'fintech_surface.dart';
import 'moneyflow_language.dart';
import 'workspace_motion.dart';

enum ExploreGroup { finance, settings }

class ExploreAction {
  const ExploreAction(this.label, this.icon, this.onTap,{this.group=ExploreGroup.finance});
  final ExploreGroup group;
  final String label;
  final IconData icon;
  final VoidCallback onTap;
}

Future<void> openExploreSheet(BuildContext context, List<ExploreAction> actions) async {
  Future<ExploreAction?>? closed;
  final chosen=await showModalBottomSheet<ExploreAction>(context:context,
    backgroundColor:Colors.transparent,showDragHandle:false,
    sheetAnimationStyle:sheetMotion(context),barrierColor:Colors.black.withValues(alpha:.42),
    isScrollControlled:true,useSafeArea:true,constraints:const BoxConstraints(maxWidth:520),
    builder:(sheet){
      closed=ModalRoute.of<ExploreAction>(sheet)?.completed;
      final colors=ShadTheme.of(sheet).colorScheme;
      return FrostedSurface(radius:26,tintOpacity:.78,blurSigma:26,liquid:true,
        child:SafeArea(top:false,child:SingleChildScrollView(
          padding:const EdgeInsets.fromLTRB(18,12,18,18),
          child:Column(crossAxisAlignment:CrossAxisAlignment.stretch,mainAxisSize:MainAxisSize.min,children:[
            Center(child:Container(width:34,height:4,decoration:BoxDecoration(
              color:colors.mutedForeground.withValues(alpha:.45),borderRadius:BorderRadius.circular(4)))),
            const SizedBox(height:12),
            Row(children:[
              Expanded(child:Text(tr(sheet,'Jelajah','Explore'),style:const TextStyle(
                fontSize:24,fontWeight:FontWeight.w600,letterSpacing:-.6))),
              IconButton(tooltip:tr(sheet,'Tutup','Close'),onPressed:()=>Navigator.pop(sheet),
                icon:const Icon(Icons.close_rounded,size:21)),
            ]),
            const SizedBox(height:8),
            for(final group in ExploreGroup.values)
              if(actions.any((a)=>a.group==group))...[
                Padding(padding:const EdgeInsets.only(top:6,bottom:10),child:Text(
                  group==ExploreGroup.finance?tr(sheet,'Keuangan','Finance'):tr(sheet,'Akun & pengaturan','Account & settings'),
                  style:TextStyle(fontSize:13,fontWeight:FontWeight.w600,color:colors.mutedForeground))),
                Material(type:MaterialType.transparency,child:LayoutBuilder(builder:(context,bounds){
                  final columns=bounds.maxWidth>=430?3:2;
                  final width=(bounds.maxWidth-6*(columns-1))/columns;
                  return Wrap(spacing:6,runSpacing:6,children:[
                    for(final action in actions.where((a)=>a.group==group))
                      SizedBox(width:width,child:PressMotion(child:InkWell(
                        borderRadius:BorderRadius.circular(12),onTap:()=>Navigator.pop(sheet,action),
                        child:Container(padding:const EdgeInsets.symmetric(horizontal:10,vertical:12),
                          decoration:BoxDecoration(color:group==ExploreGroup.finance?colors.accent:colors.muted,
                            borderRadius:BorderRadius.circular(12)),
                          child:Row(children:[
                            FlowGlyph.fromMaterial(action.icon,size:22,color:group==ExploreGroup.finance?colors.accentForeground:colors.foreground),
                            const SizedBox(width:9),
                            Expanded(child:Text(action.label,maxLines:2,overflow:TextOverflow.ellipsis,
                              style:const TextStyle(fontSize:12.5,fontWeight:FontWeight.w500))),
                          ]))))),
                  ]);
                })),
                const SizedBox(height:16),
              ],
            const CreatorCredit(),
          ])),
        ));
    });
  // Route result arrives before the reverse transition completes.
  // Wait until its overlay is removed before opening another feature.
  if(chosen!=null){
    await closed;
    if(context.mounted)chosen.onTap();
  }
}
