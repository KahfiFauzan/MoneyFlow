import 'package:material_ui/material_ui.dart';
import 'package:shadcn_ui/shadcn_ui.dart';
import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoIcons;
import 'app_identity.dart';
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
    isScrollControlled:true,useSafeArea:true,constraints:const BoxConstraints(maxWidth:430),
    builder:(sheet){
      closed=ModalRoute.of<ExploreAction>(sheet)?.completed;
      final colors=ShadTheme.of(sheet).colorScheme;
      return FrostedSurface(radius:24,tintOpacity:1,liquid:true,
        child:SafeArea(top:false,child:SingleChildScrollView(
          key:const ValueKey('explore-scroll'),
          padding:const EdgeInsets.fromLTRB(18,12,18,18),
          child:Column(crossAxisAlignment:CrossAxisAlignment.stretch,mainAxisSize:MainAxisSize.min,children:[
            Center(child:Container(width:34,height:4,decoration:BoxDecoration(
              color:colors.mutedForeground.withValues(alpha:.45),borderRadius:BorderRadius.circular(4)))),
            const SizedBox(height:12),
            Row(children:[
              Expanded(child:Text(tr(sheet,'Jelajah','Explore'),style:const TextStyle(
                fontSize:24,fontWeight:FontWeight.w600,letterSpacing:-.6))),
              IconButton(tooltip:tr(sheet,'Tutup','Close'),onPressed:()=>Navigator.pop(sheet),
                icon:Icon(CupertinoIcons.xmark,size:18,color:colors.mutedForeground)),
            ]),
            const SizedBox(height:8),
            for(final group in ExploreGroup.values)
              if(actions.any((a)=>a.group==group))...[
                Padding(padding:const EdgeInsets.only(top:6,bottom:10),child:Text(
                  group==ExploreGroup.finance?tr(sheet,'Keuangan','Finance'):tr(sheet,'Akun & pengaturan','Account & settings'),
                  style:TextStyle(fontSize:13,fontWeight:FontWeight.w600,color:colors.mutedForeground))),
                _ExploreSection(actions:actions.where((a)=>a.group==group).toList(),
                  onSelect:(action)=>Navigator.pop(sheet,action)),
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


/// A quiet, grouped action directory. All production actions specify a
/// Cupertino symbol directly, rather than guessing it from a Material icon.
class _ExploreSection extends StatelessWidget{
  const _ExploreSection({required this.actions,required this.onSelect});
  final List<ExploreAction> actions;
  final ValueChanged<ExploreAction> onSelect;
  @override Widget build(BuildContext context){
    final colors=ShadTheme.of(context).colorScheme;
    final dark=Theme.of(context).brightness==Brightness.dark;
    final contrast=MediaQuery.highContrastOf(context);
    return DecoratedBox(decoration:BoxDecoration(
      color:contrast?colors.card:Color.alphaBlend(colors.background.withValues(alpha:dark ? .28 : .58),colors.card),
      borderRadius:BorderRadius.circular(17),
      border:Border.all(color:contrast?colors.border:colors.border.withValues(alpha:dark ? .72 : .88))),
      child:Material(type:MaterialType.transparency,borderRadius:BorderRadius.circular(17),
        child:Padding(padding:const EdgeInsets.all(5),child:LayoutBuilder(builder:(context,bounds){
          final largeText=MediaQuery.textScalerOf(context).scale(13)>17;
          final columns=bounds.maxWidth<248||largeText?1:2;
          final width=(bounds.maxWidth-4*(columns-1))/columns;
          return Wrap(spacing:4,runSpacing:2,children:[
            for(final action in actions)
              SizedBox(width:width,child:PressMotion(depth:.025,child:InkWell(
                key:ValueKey('explore-action-${action.icon.codePoint}'),
                onTap:()=>onSelect(action),borderRadius:BorderRadius.circular(11),
                child:ConstrainedBox(constraints:const BoxConstraints(minHeight:55),
                  child:Padding(padding:const EdgeInsets.symmetric(horizontal:7,vertical:8),child:Row(children:[
                    Container(width:32,height:32,decoration:BoxDecoration(
                      color:contrast?colors.muted:colors.primary.withValues(alpha:dark ? .115 : .085),
                      borderRadius:BorderRadius.circular(10),
                      border:Border.all(color:contrast?colors.border:colors.primary.withValues(alpha:dark ? .14 : .11))),
                      child:Icon(action.icon,size:21,color:colors.primary)),
                    const SizedBox(width:9),
                    Expanded(child:Text(action.label,softWrap:true,
                      style:TextStyle(fontSize:13,height:1.24,fontWeight:FontWeight.w500,color:colors.foreground))),
                  ])))))),
          ]);
        }))));
  }
}
