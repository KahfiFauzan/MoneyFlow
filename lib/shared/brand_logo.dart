import 'package:material_ui/material_ui.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../features/wallets/domain/card_catalog.dart';

/// SVG provider marks are loaded locally; no logo network requests.
class BrandLogo extends StatelessWidget {
  const BrandLogo({super.key,required this.asset,required this.label,this.width=42,this.height=36,
    this.cardInk,this.fallbackIcon,this.fallbackSize=16});
  factory BrandLogo.wallet({required CardPreset preset,required String label,double width=42,double height=36,
    Color? cardInk,IconData? fallbackIcon,double fallbackSize=16}){
    final id=preset.id;
    final base=id=='bri-tokopedia'?id:id.startsWith('bca-')?'bca':id.startsWith('mandiri-')?'mandiri':
      id.startsWith('bni-')?'bni':id.startsWith('bri-')?'bri':id;
    return BrandLogo(asset:_walletMarks[base],label:label,width:width,height:height,cardInk:cardInk,
      fallbackIcon:fallbackIcon,fallbackSize:fallbackSize);
  }
  factory BrandLogo.service({required String service,required String label,double width=42,double height=42,IconData? fallbackIcon}){
    return BrandLogo(asset:_serviceMarks[service],label:label,width:width,height:height,fallbackIcon:fallbackIcon);
  }
  final String? asset;
  final String label;
  final double width,height,fallbackSize;
  final Color? cardInk;
  final IconData? fallbackIcon;
  static const _walletMarks=<String,String>{
    'bca':'bca','mandiri':'mandiri','blu':'blu-bca','bni':'bni','bri':'bri','bsi':'bsi',
    'jago':'jago','seabank':'seabank','superbank':'superbank','maybank':'maybank',
    'shopeepay':'shopee-pay','gopay':'gopay','dana':'dana','ovo':'ovo',
    'flazz':'bca','brizzi':'bri','tapcash':'bni',
    'bri-tokopedia':'tokopedia','linkaja':'linkaja','cimb':'cimb-niaga','permata':'permata',
    'danamon':'danamon','ocbc':'ocbc-nisp','jenius':'jenius','bank-neo':'bnc',
  };
  static const _serviceMarks=<String,String>{
    'youtube':'youtube','netflix':'netflix','spotify':'spotify','pegadaian':'pegadaian','gopaylater':'gopaylater',
  };
  Widget fallback(BuildContext context)=>fallbackIcon!=null?Icon(fallbackIcon,size:20,color:Theme.of(context).colorScheme.onSurface):
    FittedBox(fit:BoxFit.scaleDown,alignment:Alignment.centerLeft,child:Text(label,maxLines:1,
      style:TextStyle(color:cardInk??Theme.of(context).colorScheme.onSurface,fontWeight:FontWeight.w700,fontSize:fallbackSize)));
  @override Widget build(BuildContext context){
    if(asset==null)return SizedBox(width:width,height:height,child:Center(child:fallback(context)));
    final superbank=asset=='superbank';
    final preserveColor=superbank||(asset=='mandiri'&&cardInk!=null&&cardInk!=Colors.white);
    final mark=SvgPicture.asset('assets/brands/$asset.svg',fit:BoxFit.contain,excludeFromSemantics:true,
      colorFilter:cardInk!=null&&!preserveColor?ColorFilter.mode(cardInk!,BlendMode.srcIn):asset=='youtube'?const ColorFilter.mode(Color(0xFFFF0000),BlendMode.srcIn):null,
      errorBuilder:(context,error,stack)=>fallback(context));
    return Semantics(label:'Logo $label',image:true,child:Container(
      key:ValueKey('brand-logo-$asset'),width:width,height:height,
      padding:EdgeInsets.symmetric(horizontal:width>90?7:5,vertical:4),
      decoration:BoxDecoration(color:cardInk==null?Colors.white:Colors.transparent,borderRadius:BorderRadius.circular(8)),
      child:superbank&&cardInk!=null?Row(children:[
        SizedBox(width:height*.78,height:height*.78,child:mark),
        const SizedBox(width:5),
        Expanded(child:FittedBox(fit:BoxFit.scaleDown,alignment:Alignment.centerLeft,
          child:Text('superbank',style:TextStyle(color:cardInk,fontSize:17,fontWeight:FontWeight.w700)))),
      ]):mark,
    ));
  }
}
