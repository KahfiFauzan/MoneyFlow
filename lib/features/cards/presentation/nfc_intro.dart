import 'package:material_ui/material_ui.dart';
import 'package:shadcn_ui/shadcn_ui.dart';
import '../../../shared/fintech_surface.dart';
import '../../../shared/horizontal_drag_region.dart';
import '../../../shared/moneyflow_language.dart';
import '../../../shared/workspace_motion.dart';
import '../data/nfc_service.dart';
import 'emoney_card_face.dart';
import 'nfc_motion.dart';

/// Shared by the real NFC page and the isolated preview. Catalog cards never
/// show invented balances or invoke a native scan in preview mode.
class NfcIntro extends StatefulWidget {
  const NfcIntro({super.key,required this.onScan,required this.onAdd,this.preview=false});
  final ValueChanged<String>? onScan,onAdd;
  final bool preview;

  @override
  State<NfcIntro> createState()=>_NfcIntroState();
}

class _NfcIntroState extends State<NfcIntro> {
  static const issuers=EmoneyCardDesign.issuers;
  final controller=PageController(viewportFraction:.88);
  int selected=0;

  @override
  void dispose() { controller.dispose(); super.dispose(); }

  void select(int index) {
    if(index<0 || index>=issuers.length || !controller.hasClients) return;
    final duration=motionDuration(context,260);
    if(duration==Duration.zero) {
      controller.jumpToPage(index);
    } else {
      controller.animateToPage(index,duration:duration,curve:Curves.easeOutCubic);
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors=ShadTheme.of(context).colorScheme;
    final issuer=issuers[selected];
    final supported=const NfcService().supportsBalance(issuer);
    final canScan=widget.onScan!=null && supported && !widget.preview;
    final supportedOnDevice=const NfcService().supportedPlatform;
    return Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
      NfcAmbientStage(accent:EmoneyCardDesign.palette(issuer).$3,
        child:Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
          Row(children:[
            Container(width:42,height:42,decoration:BoxDecoration(
              color:colors.primary.withValues(alpha:.10),borderRadius:BorderRadius.circular(13)),
              child:Icon(Icons.contactless_outlined,color:colors.primary,size:25)),
            const SizedBox(width:12),
            Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
              Text(tr(context,'Pindai kartu','Scan a card'),style:const TextStyle(fontSize:20,fontWeight:FontWeight.w700,letterSpacing:-.5)),
              const SizedBox(height:3),
              Text(tr(context,'Pilih jenis kartu e-money','Choose a stored-value card'),style:TextStyle(fontSize:12,color:colors.mutedForeground)),
            ])),
          ]),
          const SizedBox(height:16),
          Center(child:ConstrainedBox(constraints:const BoxConstraints(maxWidth:480),
            child:LayoutBuilder(builder:(context,bounds){
              final height=(bounds.maxWidth*.88-14)*202/320+24;
              return SizedBox(height:height,child:HorizontalDragRegion(child:PageView.builder(
                key:const ValueKey('nfc-card-carousel'),
                controller:controller,
                itemCount:issuers.length,
                onPageChanged:(index)=>setState(()=>selected=index),
                itemBuilder:(context,index){
                  final active=index==selected;
                  final name=issuers[index];
                  return Padding(padding:const EdgeInsets.symmetric(horizontal:7,vertical:12),
                    child:AnimatedScale(scale:active?1:.91,duration:motionDuration(context,220),
                      curve:Curves.easeOutCubic,child:Semantics(button:true,selected:active,
                        label:tr(context,'Pilih $name','Select $name'),
                        child:GestureDetector(key:ValueKey('nfc-issuer-$index'),onTap:(){
                          if(active && canScan) {widget.onScan!(name);} else {select(index);}
                        },child:TweenAnimationBuilder<double>(
                          tween:Tween(end:active ? 0.0 : (index < selected ? .035 : -.035)),
                          duration:motionDuration(context,220),curve:Curves.easeOutCubic,
                          builder:(context,value,child)=>Transform.rotate(angle:value,child:child),
                          child:EmoneyCardFace(issuer:name,catalog:true,active:active),
                        )))));
                },
              )));
            }))),
          Row(mainAxisAlignment:MainAxisAlignment.center,children:[
            IconButton(tooltip:tr(context,'Kartu sebelumnya','Previous card'),onPressed:selected>0?()=>select(selected-1):null,
              icon:const Icon(Icons.chevron_left)),
            for(var index=0;index<issuers.length;index++)
              GestureDetector(onTap:()=>select(index),child:Padding(padding:const EdgeInsets.symmetric(horizontal:3,vertical:12),
                child:AnimatedContainer(duration:motionDuration(context,180),width:index==selected?19:6,height:6,
                  decoration:BoxDecoration(color:index==selected?colors.primary:colors.mutedForeground.withValues(alpha:.28),
                    borderRadius:BorderRadius.circular(6))))),
            IconButton(tooltip:tr(context,'Kartu berikutnya','Next card'),onPressed:selected<issuers.length-1?()=>select(selected+1):null,
              icon:const Icon(Icons.chevron_right)),
          ]),
          Row(children:[
            Expanded(child:Text(issuer,style:const TextStyle(fontWeight:FontWeight.w700,fontSize:16))),
            Flexible(child:Text(widget.preview || !supportedOnDevice
              ? tr(context,'Perangkat fisik','Physical device')
              : supported ? tr(context,'NFC · eksperimental','NFC · experimental') : tr(context,'Manual','Manual'),
              textAlign:TextAlign.end,style:TextStyle(color:colors.mutedForeground,fontSize:11))),
          ]),
          const SizedBox(height:7),
          Text(tr(context,'Geser kartu untuk memilih. Ketuk kartu atau tombol scan, lalu dekatkan satu kartu fisik ke NFC.','Swipe to choose. Tap the card or scan button, then bring one physical card near NFC.'),
            style:TextStyle(color:colors.mutedForeground,fontSize:12,height:1.45)),
          const SizedBox(height:14),
          ShadButton(expands:true,height:46,onPressed:canScan?()=>widget.onScan!(issuer):null,
            leading:const Icon(Icons.contactless_outlined,size:20),child:Text(tr(context,'Cek saldo NFC','Check NFC balance'))),
          if(!canScan) Padding(padding:const EdgeInsets.only(top:9),
            child:Text(widget.preview
              ? tr(context,'Preview Chrome · membutuhkan HP fisik','Chrome preview · scanning requires a physical phone.')
              : !supportedOnDevice
                ? tr(context,'NFC tidak tersedia di platform ini.','NFC is unavailable on this platform.')
                : tr(context,'Penerbit ini belum mendukung pembacaan saldo di perangkat ini. Catat manual.','Balance reading for this issuer is unavailable on this device. Record manually.'),
              style:TextStyle(color:colors.mutedForeground,fontSize:12,height:1.4))),
          if(widget.onAdd!=null)...[
            const SizedBox(height:8),
            ShadButton.outline(expands:true,onPressed:()=>widget.onAdd!(issuer),
              child:Text(tr(context,'Tambah kartu manual','Add card manually'))),
          ],
        ])),
      const SizedBox(height:12),
      FrostedSurface(radius:14,tintOpacity:.96,blurSigma:8,padding:const EdgeInsets.all(13),child:Row(
        crossAxisAlignment:CrossAxisAlignment.start,children:[
          Icon(Icons.info_outline,color:colors.mutedForeground,size:19),
          const SizedBox(width:10),
          Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
            Text(tr(context,'Sentuh, baca, selesai','Tap, read, done'),style:const TextStyle(fontSize:13,fontWeight:FontWeight.w600)),
            const SizedBox(height:4),
            Text(tr(context,'Baca saldo segera saat kartu terdeteksi. Angkat setelah saldo muncul atau ponsel bergetar. Beberapa kartu perlu tetap berada dekat sensor sedikit lebih lama.','Reading starts when the card is detected. Remove it when the balance appears or the phone vibrates. Some cards need a little longer near the reader.'),
              style:TextStyle(fontSize:12,height:1.45,color:colors.mutedForeground)),
            const SizedBox(height:5),
            Text(tr(context,'Pembacaan saldo eksperimental. Hanya baca saldo, bukan top-up. Android: empat penerbit kompatibel; iOS: Mandiri dengan izin NFC.','Read-only, no top-up. Android: four compatible issuers; iOS: Mandiri with NFC permission.'),
              style:TextStyle(fontSize:11,height:1.4,color:colors.mutedForeground)),
          ])),
        ])),
      const SizedBox(height:18),
    ]);
  }
}
