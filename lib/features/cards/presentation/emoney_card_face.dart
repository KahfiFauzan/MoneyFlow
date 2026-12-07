import 'dart:ui' as ui;
import 'package:material_ui/material_ui.dart';
import '../../wallets/domain/card_catalog.dart';
import '../../../core/app_theme.dart';
import '../../../core/formatters.dart';
import '../../../shared/brand_logo.dart';
import '../../../shared/moneyflow_language.dart';
import '../../../shared/workspace_motion.dart';

/// Original MoneyFlow illustrations; not issuer-issued digital cards.
abstract final class EmoneyCardDesign {
  static const issuers = [
    'Mandiri e-money', 'BCA Flazz', 'BRI Brizzi', 'BNI TapCash', 'JakCard', 'Lainnya',
  ];

  static CardPreset preset(String issuer) => switch (issuer) {
    'Mandiri e-money' => CardCatalog.byId('mandiri-emoney')!,
    'BCA Flazz' => CardCatalog.byId('flazz')!,
    'BRI Brizzi' => CardCatalog.byId('brizzi')!,
    'BNI TapCash' => CardCatalog.byId('tapcash')!,
    'JakCard' => const CardPreset('jakcard','Bank DKI','JakCard','Red',walletType:'E-money'),
    _ => const CardPreset('emoney-other','E-money','Kartu lainnya','Teal',walletType:'E-money'),
  };

  static (Color,Color,Color) palette(String issuer)=>switch(issuer){
    'Mandiri e-money'=>(const Color(0xFF132C4D),const Color(0xFF294E79),const Color(0xFFDEB86D)),
    'BCA Flazz'=>(const Color(0xFF124377),const Color(0xFF216CA2),const Color(0xFF9BD6F3)),
    'BRI Brizzi'=>(const Color(0xFF10445B),const Color(0xFF207B93),const Color(0xFF9DDDE0)),
    'BNI TapCash'=>(const Color(0xFF78391F),const Color(0xFFB45C30),const Color(0xFFF4CA91)),
    'JakCard'=>(const Color(0xFF782637),const Color(0xFFA84953),const Color(0xFFF4C7B7)),
    _=>(const Color(0xFF2A4451),const Color(0xFF426875),const Color(0xFFC5E3E0)),
  };
}

/// Realistic contactless card material, original artwork, no invented card
/// number, contact chip, credentials, or balance. Paint only within the card.
class EmoneyCardFace extends StatelessWidget {
  const EmoneyCardFace({super.key,required this.issuer,this.name,this.balance,this.catalog=false,this.active=false});
  final String issuer;
  final String? name;
  final int? balance;
  final bool catalog,active;

  @override
  Widget build(BuildContext context) {
    final design=EmoneyCardDesign.preset(issuer);
    final (base,tone,accent)=EmoneyCardDesign.palette(issuer);
    final contrast=MediaQuery.highContrastOf(context);
    final motion=active && !contrast && !MediaQuery.disableAnimationsOf(context);
    const radius=17.0;
    return Semantics(label:'Ilustrasi $issuer',child:ConstrainedBox(
      constraints:const BoxConstraints(maxWidth:420),
      child:AspectRatio(aspectRatio:320/202,child:DecoratedBox(
        decoration:BoxDecoration(borderRadius:BorderRadius.circular(radius),
          boxShadow:[BoxShadow(color:const Color(0xFF07131F).withValues(alpha:.26),offset:const Offset(0,5),blurRadius:9),
            BoxShadow(color:base.withValues(alpha:.20),offset:const Offset(0,2),blurRadius:3)]),
        child:ClipRRect(borderRadius:BorderRadius.circular(radius),child:Stack(fit:StackFit.expand,children:[
          RepaintBoundary(child:CustomPaint(painter:_CardMaterial(base,tone,accent,design.id,contrast))),
          if(motion)
            Positioned.fill(child:IgnorePointer(child:TweenAnimationBuilder<double>(
              key:ValueKey('nfc-card-sheen-$issuer'),
              tween:Tween(begin:0,end:1),duration:motionDuration(context,1250),curve:Curves.easeInOut,
              builder:(context,value,_)=>CustomPaint(painter:_CardSheen(value)),
            ))),
          MediaQuery.withNoTextScaling(child:FittedBox(fit:BoxFit.contain,child:SizedBox(
            width:320,height:202,child:Padding(padding:const EdgeInsets.fromLTRB(18,17,18,16),
              child:DefaultTextStyle(style:const TextStyle(fontFamily:AppTheme.interfaceFont,color:Colors.white,fontSize:12),
                child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
                  Row(children:[
                    BrandLogo.wallet(preset:design,label:design.issuer,width:104,height:29,cardInk:Colors.white),
                    const Spacer(),
                    const Icon(Icons.contactless_outlined,color:Colors.white,size:27),
                  ]),
                  const SizedBox(height:5),
                  Text(design.label,style:TextStyle(fontSize:23,fontWeight:FontWeight.w700,letterSpacing:-.4,
                    shadows:[Shadow(color:Colors.black.withValues(alpha:.48),offset:const Offset(0,1),blurRadius:2)])),
                  const Spacer(),
                  if(!catalog && balance!=null)...[
                    Text(tr(context,'Saldo tercatat','Recorded balance'),style:const TextStyle(fontSize:11,color:Color(0xFFE0EAF3))),
                    const SizedBox(height:3),
                    FittedBox(fit:BoxFit.scaleDown,alignment:Alignment.centerLeft,child:Text(idr(balance!),
                      style:const TextStyle(fontSize:27,fontWeight:FontWeight.w600,
                        fontFeatures:[ui.FontFeature.tabularFigures()]))),
                  ]else
                    Text(catalog?'CONTACTLESS':tr(context,'Saldo belum diketahui','Balance unknown'),
                      style:const TextStyle(fontSize:11,fontWeight:FontWeight.w600,letterSpacing:1)),
                  const SizedBox(height:9),
                  Row(children:[
                    Expanded(child:Text(name??tr(context,'Kartu uang elektronik','Stored-value card'),maxLines:1,
                      overflow:TextOverflow.ellipsis,style:const TextStyle(fontSize:11))),
                    const SizedBox(width:6),
                    const Text('moneyflow.',style:TextStyle(fontSize:11,fontWeight:FontWeight.w600)),
                  ]),
                ])))),
          ))),
        ])),
      )),
    ));
  }
}

class _CardMaterial extends CustomPainter {
  const _CardMaterial(this.base,this.tone,this.accent,this.id,this.contrast);
  final Color base,tone,accent;
  final String id;
  final bool contrast;
  @override
  void paint(Canvas canvas,Size size){
    canvas.save();
    canvas.scale(size.width/320,size.height/202);
    const rect=Rect.fromLTWH(0,0,320,202);
    const radius=Radius.circular(17);
    final shape=RRect.fromRectAndRadius(rect,radius);
    canvas.clipRRect(shape);
    canvas.drawRect(rect,Paint()..shader=LinearGradient(begin:Alignment.topLeft,end:Alignment.bottomRight,
      colors:[tone,base,Color.lerp(base,Colors.black,.18)!],stops:const [0,.45,1]).createShader(rect));
    if(!contrast){
      // Fine deterministic satin texture. No random or heavy blur per frame.
      final grain=Paint();
      for(var i=0;i<420;i++){
        grain.color=(i.isEven?Colors.white:Colors.black).withValues(alpha:.045);
        canvas.drawCircle(Offset(((i*73+11)%320).toDouble(),((i*47+19)%202).toDouble()),.43,grain);
      }
      // Keep foil line work to the right of the readable label and balance.
      canvas.save();
      canvas.clipRect(const Rect.fromLTWH(174,0,146,202));
      final band=Path();
      switch(id){
        case 'mandiri-emoney':
          band.moveTo(320,-16);band.cubicTo(229,25,338,86,190,205);
          for(var i=0;i<16;i++){
            final d=i*5.0;
            final line=Path()..moveTo(318+d,-10)..cubicTo(230+d,55,332+d,93,184+d,208);
            canvas.drawPath(line,Paint()..style=PaintingStyle.stroke..strokeWidth=.7..color=accent.withValues(alpha:.19));
          }
        case 'flazz':
          band.moveTo(321,28);band.cubicTo(260,34,244,125,176,139);
          for(var i=0;i<10;i++){
            final d=i*9.0;
            canvas.drawPath(Path()..moveTo(329,15+d)..quadraticBezierTo(260,26+d,183,122+d),
              Paint()..style=PaintingStyle.stroke..strokeWidth=.8..color=accent.withValues(alpha:.18));
          }
        case 'brizzi':
          band.moveTo(320,0);band.lineTo(197,202);
          for(var i=0;i<14;i++){
            final d=i*7.0;
            canvas.drawLine(Offset(321+d,0),Offset(195+d,202),
              Paint()..strokeWidth=.8..color=accent.withValues(alpha:.18));
          }
        default:
          band.moveTo(320,38);band.cubicTo(226,57,309,143,190,202);
          for(var i=0;i<12;i++){
            final d=i*7.0;
            canvas.drawPath(Path()..moveTo(320+d,18)..cubicTo(233+d,60,300+d,134,180+d,209),
              Paint()..style=PaintingStyle.stroke..strokeWidth=.75..color=accent.withValues(alpha:.20));
          }
      }
      canvas.drawPath(band,Paint()..style=PaintingStyle.stroke..strokeWidth=3..strokeCap=StrokeCap.round
        ..shader=LinearGradient(begin:Alignment.topLeft,end:Alignment.bottomRight,
          colors:[accent.withValues(alpha:.06),accent.withValues(alpha:.68),accent.withValues(alpha:.10)]).createShader(rect));
      canvas.restore();
      canvas.drawRect(rect,Paint()..shader=LinearGradient(begin:Alignment.topLeft,end:Alignment.bottomRight,
        colors:[Colors.white.withValues(alpha:.09),Colors.transparent,Colors.black.withValues(alpha:.10)],
        stops:const [0,.34,1]).createShader(rect));
    }
    // Layered perimeter represents the laminate edge and slight card thickness.
    canvas.drawRRect(shape.deflate(.8),Paint()..style=PaintingStyle.stroke..strokeWidth=1.6
      ..shader=LinearGradient(begin:Alignment.topLeft,end:Alignment.bottomRight,
        colors:[Colors.white.withValues(alpha:.76),accent.withValues(alpha:.26),Colors.black.withValues(alpha:.52)]).createShader(rect));
    canvas.drawRRect(shape.deflate(3.0),Paint()..style=PaintingStyle.stroke..strokeWidth=.55
      ..color=Colors.white.withValues(alpha:.14));
    canvas.restore();
  }
  @override
  bool shouldRepaint(covariant _CardMaterial old)=>old.id!=id||old.base!=base||old.contrast!=contrast;
}

class _CardSheen extends CustomPainter {
  const _CardSheen(this.phase);
  final double phase;
  @override
  void paint(Canvas canvas,Size size){
    final x=size.width*(-.65+phase*2.3);
    final rect=Rect.fromLTWH(x-size.width*.24,0,size.width*.48,size.height);
    canvas.save();
    canvas.skew(-.34,0);
    canvas.drawRect(rect,Paint()..shader=LinearGradient(colors:[
      Colors.transparent,Colors.white.withValues(alpha:.10),Colors.transparent,
    ]).createShader(rect));
    canvas.restore();
  }
  @override
  bool shouldRepaint(covariant _CardSheen old)=>phase!=old.phase;
}
