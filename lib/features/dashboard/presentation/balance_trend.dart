import 'dart:math' as math;
import 'package:material_ui/material_ui.dart';
import 'package:shadcn_ui/shadcn_ui.dart';
import '../../../core/formatters.dart';
import '../../../shared/layout.dart';
import '../../../shared/workspace_motion.dart';
import '../../finance/domain/finance_summary.dart';
import '../domain/balance_series.dart';

class BalanceTrend extends StatefulWidget {
  const BalanceTrend({super.key, required this.summary, required this.onAnalytics});
  final FinanceSummary summary;
  final VoidCallback onAnalytics;
  @override
  State<BalanceTrend> createState() => _BalanceTrendState();
}
class _BalanceTrendState extends State<BalanceTrend> {
  int days = 30;
  int? cursor;
  @override
  Widget build(BuildContext context) {
    final scheme = ShadTheme.of(context).colorScheme;
    final points = recordedBalanceSeries(widget.summary.entries, widget.summary.now, days);
    final current = points[(cursor ?? points.length-1).clamp(0,points.length-1).toInt()];
    final hasData = widget.summary.entries.any((e)=>e.date.isBefore(widget.summary.todayEnd));
    return Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
      SectionTitle('Pergerakan saldo',action:ShadButton.ghost(onPressed:widget.onAnalytics,child:const Text('Analitik'))),
      Row(children:[
        Expanded(child:Text(dateLabel(current.day),style:TextStyle(fontSize:12,color:scheme.mutedForeground))),
        for(final d in [7,30,90]) TextButton(
          style:TextButton.styleFrom(padding:const EdgeInsets.symmetric(horizontal:10),
            minimumSize:const Size(34,36),foregroundColor:d==days?scheme.primary:scheme.mutedForeground,
            backgroundColor:d==days?scheme.accent:Colors.transparent),
          onPressed:()=>setState((){days=d;cursor=null;}),child:Text('${d}H')),
      ]),
      if(!hasData) const EmptyState('Grafik akan muncul setelah ada catatan transaksi.')
      else ...[
        FittedBox(fit:BoxFit.scaleDown,alignment:Alignment.centerLeft,
          child:Text(idr(current.value),style:const TextStyle(fontSize:22,fontWeight:FontWeight.w600))),
        const SizedBox(height:12),
        LayoutBuilder(builder:(context,c){
          void select(double x) {
            if (c.maxWidth <= 12) return;
            setState(()=>cursor=((x-6)/(c.maxWidth-12)*(points.length-1)).round().clamp(0,points.length-1).toInt());
          }
          return Semantics(label:'Grafik saldo tercatat hingga hari ini, periode $days hari',
            child:GestureDetector(onTapDown:(d)=>select(d.localPosition.dx),
              onHorizontalDragUpdate:(d)=>select(d.localPosition.dx),
              child:SizedBox(height:132,width:double.infinity,
                child:TweenAnimationBuilder<double>(key:ValueKey(days),
                  tween:Tween(begin:0.0,end:1.0),duration:motionDuration(context,550),curve:Curves.easeOutCubic,
                  builder:(context,progress,_)=>CustomPaint(painter:_TrendPainter(points:points,
                    color:scheme.primary,border:scheme.border,
                    cursor:cursor??points.length-1,progress:cursor==null?progress:1.0))))));
        }),
        const SizedBox(height:6),
        Row(mainAxisAlignment:MainAxisAlignment.spaceBetween,children:[
          Text('${points.first.day.day} ${monthLabel(points.first.day)}',style:TextStyle(fontSize:11,color:scheme.mutedForeground)),
          Text('Hari ini',style:TextStyle(fontSize:11,color:scheme.mutedForeground)),
        ]),
      ],
    ]);
  }
}
class _TrendPainter extends CustomPainter {
  const _TrendPainter({required this.points,required this.color,required this.border,required this.cursor,required this.progress});
  final List<BalancePoint> points;
  final Color color,border;
  final int cursor;
  final double progress;
  @override
  void paint(Canvas canvas,Size size) {
    final values=points.map((p)=>p.value);
    final min=values.reduce(math.min),max=values.reduce(math.max);
    final span=math.max(max-min,1.0);
    const inset=6.0;
    Offset point(int i)=>Offset(inset+(size.width-2*inset)*i/(points.length-1),
      max==min?size.height/2:inset+(size.height-2*inset)*(max-points[i].value)/span);
    final line=Paint()..color=border..strokeWidth=1;
    for(final y in [inset,size.height/2,size.height-inset]){
      canvas.drawLine(Offset(0,y),Offset(size.width,y),line);
    }
    final path=Path()..moveTo(point(0).dx,point(0).dy);
    for(var i=1;i<points.length;i++){final p=point(i);path.lineTo(p.dx,p.dy);}
    // Reveal the actual recorded points, never interpolate fake balance values.
    canvas.save();
    canvas.clipRect(Rect.fromLTWH(0,0,size.width*progress,size.height));
    final area=Path.from(path)..lineTo(point(points.length-1).dx,size.height)
      ..lineTo(point(0).dx,size.height)..close();
    final rect=Offset.zero & size;
    canvas.drawPath(area,Paint()..shader=LinearGradient(
      begin:Alignment.topCenter,end:Alignment.bottomCenter,
      colors:[color.withValues(alpha:.28),color.withValues(alpha:0)],
    ).createShader(rect));
    canvas.drawPath(path,Paint()..shader=LinearGradient(
      colors:[Color.lerp(color,const Color(0xFF9B8CE0),.35)!,color],
    ).createShader(rect)..style=PaintingStyle.stroke..strokeWidth=2.5
      ..strokeJoin=StrokeJoin.round..strokeCap=StrokeCap.round);
    final p=point(cursor);
    if(progress>=.99 || p.dx<=size.width*progress){
      canvas.drawLine(Offset(p.dx,0),Offset(p.dx,size.height),line);
      canvas.drawCircle(p,7,Paint()..color=color.withValues(alpha:.18));
      canvas.drawCircle(p,3.5,Paint()..color=color);
    }
    canvas.restore();
  }
  @override
  bool shouldRepaint(covariant _TrendPainter old)=>old.points!=points||old.cursor!=cursor||old.color!=color||old.border!=border||old.progress!=progress;
}
