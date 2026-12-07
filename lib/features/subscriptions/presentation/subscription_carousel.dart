import 'package:material_ui/material_ui.dart';
import '../../../shared/moneyflow_language.dart';
import 'package:shadcn_ui/shadcn_ui.dart';
import '../../../core/formatters.dart';
import '../../../shared/horizontal_drag_region.dart';
import '../../../shared/workspace_motion.dart';
import '../domain/subscription.dart';
import 'service_mark.dart';

/// Compact, paged upcoming payments. One full card at a time: no clipped
/// labels. Touch/mouse swipes and previous/next are equivalent controls.
class SubscriptionCarousel extends StatefulWidget {
  const SubscriptionCarousel({super.key,required this.rows,required this.onSelect});
  final List<Subscription> rows;
  final ValueChanged<Subscription> onSelect;
  @override State<SubscriptionCarousel> createState()=>_SubscriptionCarouselState();
}
class _SubscriptionCarouselState extends State<SubscriptionCarousel>{
  final controller=PageController();
  int current=0;
  @override void dispose(){controller.dispose();super.dispose();}
  @override void didUpdateWidget(covariant SubscriptionCarousel oldWidget){
    super.didUpdateWidget(oldWidget);
    if(current>=widget.rows.length){
      current=0;
      WidgetsBinding.instance.addPostFrameCallback((_){
        if(mounted&&controller.hasClients&&widget.rows.isNotEmpty)controller.jumpToPage(0);
      });
    }
  }
  void move(int step){
    final next=current+step;
    if(!controller.hasClients||next<0||next>=widget.rows.length)return;
    final duration=motionDuration(context,260);
    if(duration==Duration.zero){controller.jumpToPage(next);}
    else{controller.animateToPage(next,duration:duration,curve:Curves.easeOutCubic);}
  }
  @override Widget build(BuildContext context){
    if(widget.rows.isEmpty)return const SizedBox.shrink();
    final c=ShadTheme.of(context).colorScheme;
    return Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
      Row(children:[
        Expanded(child:Text(tr(context,'Tagihan berikutnya','Upcoming bills'),style:TextStyle(fontSize:15,fontWeight:FontWeight.w600,color:c.foreground))),
        if(widget.rows.length>1)...[
        Text('${current+1}/${widget.rows.length}',style:TextStyle(fontSize:12,color:c.mutedForeground)),
        IconButton(tooltip:tr(context,'Langganan sebelumnya','Previous subscription'),onPressed:current==0?null:()=>move(-1),
          icon:const Icon(Icons.chevron_left_rounded,size:22)),
        IconButton(tooltip:tr(context,'Langganan berikutnya','Next subscription'),onPressed:current>=widget.rows.length-1?null:()=>move(1),
          icon:const Icon(Icons.chevron_right_rounded,size:22)),
        ],
      ]),
      SizedBox(height:122,child:HorizontalDragRegion(
        child:PageView.builder(
          key:const ValueKey('subscription-carousel'),
          controller:controller,itemCount:widget.rows.length,
          onPageChanged:(index)=>setState(()=>current=index),
          itemBuilder:(context,index){
            final row=widget.rows[index];
            return Padding(padding:const EdgeInsets.symmetric(horizontal:1),child:Material(
              color:c.card,borderRadius:BorderRadius.circular(15),
              child:InkWell(
                key:ValueKey('upcoming-subscription-${row.id}'),
                borderRadius:BorderRadius.circular(15),onTap:()=>widget.onSelect(row),
                child:Container(padding:const EdgeInsets.all(12),
                  decoration:BoxDecoration(border:Border.all(color:c.border),borderRadius:BorderRadius.circular(15)),
                  child:Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
                    Row(children:[
                      ServiceMark(service:row.service),const SizedBox(width:10),
                      Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
                        Text(row.name,maxLines:1,overflow:TextOverflow.ellipsis,style:TextStyle(fontSize:14,fontWeight:FontWeight.w600,color:c.foreground)),
                        const SizedBox(height:4),
                        Text('${row.wallet} · ${billingCycleLabel(context,row.cycle.label)}',maxLines:1,overflow:TextOverflow.ellipsis,
                          style:TextStyle(fontSize:12,color:c.mutedForeground)),
                      ])),
                      const SizedBox(width:5),Icon(Icons.chevron_right_rounded,color:c.mutedForeground,size:20),
                    ]),
                    const Spacer(),
                    Row(children:[
                      Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
                        Text(tr(context,'Jatuh tempo','Due date'),style:TextStyle(fontSize:11,color:c.mutedForeground)),
                        Text(dateLabel(row.due,english:MoneyFlowLanguage.maybeOf(context)?.english??false),maxLines:1,overflow:TextOverflow.ellipsis,
                          style:TextStyle(fontSize:12,fontWeight:FontWeight.w500,color:c.foreground)),
                      ])),
                      const SizedBox(width:10),
                      Flexible(child:FittedBox(fit:BoxFit.scaleDown,alignment:Alignment.centerRight,
                        child:Text(idr(row.amount),style:TextStyle(fontSize:19,fontWeight:FontWeight.w600,color:c.foreground)))),
                    ]),
                  ]),
                ),
              ),
            ));
          },
        ),
      )),
      if(widget.rows.length>1)Padding(padding:const EdgeInsets.only(top:8),child:Row(
        mainAxisAlignment:MainAxisAlignment.center,children:[
          for(var i=0;i<widget.rows.length&&i<10;i++)AnimatedContainer(
            duration:motionDuration(context,180),margin:const EdgeInsets.symmetric(horizontal:3),
            width:i==current?16:6,height:6,
            decoration:BoxDecoration(color:i==current?c.primary:c.border,borderRadius:BorderRadius.circular(4))),
        ],
      )),
    ]);
  }
}
