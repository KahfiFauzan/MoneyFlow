import 'dart:ui' as ui;
import 'package:material_ui/material_ui.dart';
import '../../../shared/moneyflow_language.dart';
import '../../../core/formatters.dart';
import '../../../core/app_theme.dart';
import '../../../shared/fintech_surface.dart';
import '../../../shared/brand_logo.dart';
import '../domain/card_catalog.dart';
import 'card_artwork.dart';
import 'card_finish.dart';
import 'manual_wallet_mascot.dart';

class BankCardPreview extends StatelessWidget {
  const BankCardPreview({super.key, required this.name, required this.style,
    this.preset, this.balance, this.type = 'Bank', this.hideBalance = false,
    this.compactFace = false, this.artOffset = 0, this.accountName,this.animatedLight=false});
  final String name, style, type;
  final bool hideBalance, compactFace,animatedLight;
  final CardPreset? preset;
  final double? balance;
  final double artOffset;
  final String? accountName;
  static const colors = CardFinish.colors;

  @override
  Widget build(BuildContext context) {
    final radius=animatedLight?20.0:16.0;
    final card = preset ?? CardCatalog.resolve(type, name, null);
    final finish = CardFinish.resolve(card, style);
    final ink = finish.foreground;
    final physical = card.walletType == 'Bank' &&
      !const ['mandiri-livin','blu','jago','seabank','jenius','bank-neo','superbank','other'].contains(card.id);
    final kind = switch (card.walletType) {
      'Bank' => card.id == 'bri-tokopedia' ? 'KREDIT' : physical ? 'DEBIT' : 'BANK',
      'E-wallet' => 'DIGITAL', 'E-money' => 'E-MONEY', 'Tunai' => 'TUNAI', _ => 'MANUAL',
    };
    final showAmount = !compactFace && balance != null;
    final owner = accountName?.trim() ?? '';
    final caption = owner.isNotEmpty ? owner : name;
    final titleSize = card.issuer.length > 16 ? 19.0 : card.issuer.length > 12 ? 21.0 : 25.0;
    return Semantics(label: 'Ilustrasi ${card.issuer} ${card.label} · $name', child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 420),
      child: AspectRatio(aspectRatio: 320 / 202, child: DecoratedBox(
        decoration: BoxDecoration(borderRadius: BorderRadius.circular(radius),
          boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: .13),
            blurRadius: 7, offset: const Offset(0, 3))]),
        child: ClipRRect(borderRadius: BorderRadius.circular(radius),
          child: Stack(fit: StackFit.expand, children: [
            RepaintBoundary(child: CustomPaint(painter: CardSurface(finish))),
            CustomPaint(painter: CardArtwork(preset: card.id, issuer: card.issuer,
              base: finish.base, light: finish.light, offset: artOffset.clamp(-8.0,8.0).toDouble())),
            if(animatedLight)const Positioned.fill(child:IgnorePointer(child:CardLightSweep())),
            // The artboard is shared by small thumbnails and full-size cards.
            MediaQuery.withNoTextScaling(child: FittedBox(fit: BoxFit.contain,
              child: SizedBox(width: 320, height: 202,
              child: card.id=='custom'? _ManualWalletFace(name:name,owner:owner,ink:ink,base:finish.base,
                balance:balance,hideBalance:hideBalance,showAmount:showAmount,style:style,animate: animatedLight)
              : Padding(padding: const EdgeInsets.fromLTRB(18, 17, 18, 15),
                child: DefaultTextStyle(style: TextStyle(fontFamily:AppTheme.interfaceFont,color: ink, fontSize: 12),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Row(children: [
                      Expanded(child: Align(alignment:Alignment.centerLeft,child:
                        BrandLogo.wallet(preset:card,label:card.issuer,width:108,height:30,cardInk:ink,fallbackSize:titleSize))),
                      const SizedBox(width: 8),
                      Text(kind, style: TextStyle(fontSize: 10, fontWeight: FontWeight.w600,
                        letterSpacing: 1.1, color: ink)),
                    ]),
                    const SizedBox(height: 4),
                    Text(card.label, maxLines: 1, overflow: TextOverflow.ellipsis,
                      style: TextStyle(fontSize: 13, fontWeight: FontWeight.w500, color: ink)),
                    const Spacer(),
                    if (showAmount) ...[
                      Text(tr(context,'Saldo tercatat','Recorded balance'), style: TextStyle(fontSize: 11)),
                      const SizedBox(height: 4),
                      FittedBox(fit: BoxFit.scaleDown, alignment: Alignment.centerLeft,
                        child: Text(hideBalance ? '••••••••' : idr(balance!), style: const TextStyle(
                          fontSize: 29, fontWeight: FontWeight.w600, letterSpacing: -.7,
                          fontFeatures: [ui.FontFeature.tabularFigures()]))),
                    ] else if (physical)
                      const _MaterialInlay()
                    else
                      Text(card.walletType == 'Tunai' ? 'CATATAN TUNAI' :
                        card.walletType == 'E-wallet' ? 'DOMPET DIGITAL' : style.toUpperCase(),
                        style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w600, letterSpacing: 1.5)),
                    const SizedBox(height: 12),
                    Row(children: [
                      Expanded(child: Text(caption, maxLines: 1, overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w500))),
                      const SizedBox(width: 8),
                      const Text('moneyflow.', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600)),
                    ]),
                  ]),
                ),
              ),
            ))),
            IgnorePointer(child: DecoratedBox(decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(radius),
              border: Border.all(color: ink.withValues(alpha: card.id=='custom' ? .27 : .16))))),
          ]),
        ),
      )),
    ));
  }
}

/// Manual accounts have their own illustrated layout. The artwork never
/// shares the amount's text bounds, including with very long ledger values.
class _ManualWalletFace extends StatelessWidget{
  const _ManualWalletFace({required this.name,required this.owner,required this.ink,required this.base,
    required this.balance,required this.hideBalance,required this.showAmount,required this.style,required this.animate});
  final String name,owner,style;
  final Color ink,base;
  final double? balance;
  final bool hideBalance,showAmount,animate;
  @override Widget build(BuildContext context){
    return DefaultTextStyle(style:TextStyle(fontFamily:AppTheme.interfaceFont,color:ink,fontSize:12),
      child:Stack(children:[
        Positioned(left:18,right:78,top:17,child:Text(
          name.trim().isEmpty?tr(context,'Dompet','Wallet'):name,
          maxLines:1,overflow:TextOverflow.ellipsis,
          style:TextStyle(fontSize:22,fontWeight:FontWeight.w600,color:ink,letterSpacing:-.5))),
        Positioned(right:17,top:23,child:Text('MANUAL',
          style:TextStyle(fontSize:9,fontWeight:FontWeight.w600,letterSpacing:1.3,color:ink))),
        Positioned(left:18,right:20,top:47,child:Text(tr(context,'Dompet pribadi','Personal wallet'),
          style:TextStyle(fontSize:12,fontWeight:FontWeight.w500,color:ink.withValues(alpha:.88)))),
        Positioned(left:18,top:86,right:119,bottom:43,child:Column(
          mainAxisAlignment:MainAxisAlignment.end,crossAxisAlignment:CrossAxisAlignment.start,children:[
            if(showAmount)...[
              Text(tr(context,'Saldo tercatat','Recorded balance'),style:TextStyle(fontSize:11,color:ink)),
              const SizedBox(height:6),
              FittedBox(fit:BoxFit.scaleDown,alignment:Alignment.centerLeft,
                child:Text(hideBalance?'••••••••':idr(balance!),key:const ValueKey('manual-wallet-amount'),
                  style:const TextStyle(fontSize:29,fontWeight:FontWeight.w600,letterSpacing:-.8,
                    fontFeatures:[ui.FontFeature.tabularFigures()]))),
            ]else Text(style.toUpperCase(),style:const TextStyle(fontSize:11,fontWeight:FontWeight.w600,letterSpacing:1.3)),
          ])),
        Positioned(left:204,top:54,width:105,height:108,child:ManualWalletMascot(base:base,animate:animate)),
        Positioned(left:18,right:18,bottom:15,child:Row(children:[
          Expanded(child:Text(owner.isEmpty?'MoneyFlow':owner,maxLines:1,overflow:TextOverflow.ellipsis,
            style:const TextStyle(fontSize:11,fontWeight:FontWeight.w500))),
          const Text('moneyflow.',style:TextStyle(fontSize:11,fontWeight:FontWeight.w600)),
        ])),
      ]));
  }
}

/// A decorative metal inlay, deliberately not an authentic chip pattern.
class _MaterialInlay extends StatelessWidget {
  const _MaterialInlay();
  @override
  Widget build(BuildContext context) => SizedBox(width: 38, height: 27,
    child: DecoratedBox(decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(5),
      gradient: const LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight,
        colors: [Color(0xFFF0E1B3), Color(0xFFBA985B), Color(0xFFDCC798)]),
      border: Border.all(color: const Color(0xFF92774C), width: .7)),
      child: const Center(child: Icon(Icons.layers_outlined, size: 16, color: Color(0xFF745B35)))));
}
