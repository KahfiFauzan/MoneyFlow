import 'package:material_ui/material_ui.dart';
import 'package:shadcn_ui/shadcn_ui.dart';
import '../domain/card_catalog.dart';
import 'bank_card_preview.dart';
import '../../../shared/horizontal_drag_region.dart';

class WalletCardGallery extends StatefulWidget {
  const WalletCardGallery({super.key, required this.type, required this.selected,
    required this.lockedType, required this.enabled, required this.onType, required this.onSelect,this.lockedIssuer});
  final String type, selected;
  final bool lockedType, enabled;
  final String? lockedIssuer;
  final ValueChanged<String> onType;
  final ValueChanged<CardPreset> onSelect;
  @override
  State<WalletCardGallery> createState() => _WalletCardGalleryState();
}

class _WalletCardGalleryState extends State<WalletCardGallery> {
  final query = TextEditingController();
  String search = '';
  String? provider;

  @override
  void dispose() { query.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    final colors = ShadTheme.of(context).colorScheme;
    final all=CardCatalog.forType(widget.type);
    final issuers=all.map((p)=>p.issuer).toSet().toList();
    final effective=widget.lockedIssuer??provider;
    final visible = all.where((p) =>
      (effective==null||p.issuer==effective)&&'${p.issuer} ${p.label}'.toLowerCase().contains(search.trim().toLowerCase())).toList();
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      const Text('Pilih jenis dompet', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
      const SizedBox(height: 8),
      Wrap(spacing: 6, runSpacing: 6, children: [
        for (final type in CardCatalog.types)
          if (!widget.lockedType || type == widget.type)
            if (type == widget.type)
              ShadButton(height: 36, padding: const EdgeInsets.symmetric(horizontal: 11),
                enabled: widget.enabled, onPressed: () {
                  query.clear();
                  setState(() {search='';provider=null;});
                }, child: Text(type))
            else
              ShadButton.outline(height: 36, padding: const EdgeInsets.symmetric(horizontal: 11),
                enabled: widget.enabled, onPressed: () {
                  query.clear();
                  setState(() {search='';provider=null;});
                  widget.onType(type);
                }, child: Text(type)),
      ]),
      const SizedBox(height:16),
      if(widget.lockedIssuer!=null)
        Text('Desain khusus ${widget.lockedIssuer}',style:const TextStyle(fontSize:14,fontWeight:FontWeight.w600))
      else HorizontalDragRegion(child:SingleChildScrollView(scrollDirection:Axis.horizontal,child:Row(children:[
        for(final issuer in <String?>[null,...issuers])Padding(padding:const EdgeInsets.only(right:7),child:ChoiceChip(
          label:Text(issuer??'Semua bank'),selected:provider==issuer,
          onSelected:widget.enabled?(_)=>setState((){provider=issuer;search='';query.clear();}):null)),
      ]))),
      const SizedBox(height: 10),
      Row(children: [
        const Expanded(child: Text('Pilih desain kartu', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600))),
        Text('${visible.length} desain', style: TextStyle(color: colors.mutedForeground, fontSize: 12)),
      ]),
      const SizedBox(height: 8),
      ShadInput(controller: query, enabled: widget.enabled, placeholder: const Text('Cari bank atau provider'),
        onChanged: (value) => setState(() => search = value)),
      const SizedBox(height: 12),
      if (visible.isEmpty)
        Padding(padding: const EdgeInsets.symmetric(vertical: 20),
          child: Text('Tidak ada desain yang sesuai.', style: TextStyle(color: colors.mutedForeground)))
      else
        LayoutBuilder(builder: (context, bounds) {
          final columns = bounds.maxWidth >= 510 ? 3 : bounds.maxWidth >= 270 ? 2 : 1;
          final width = (bounds.maxWidth - (columns - 1) * 10) / columns;
          return Wrap(spacing: 10, runSpacing: 14, children: [
            for (final card in visible)
              SizedBox(width: width, child: Semantics(button: true, selected: card.id == widget.selected,
                label: 'Pilih ${card.issuer} ${card.label}', child: InkWell(
                  key: ValueKey('preset-${card.id}'),
                  borderRadius: BorderRadius.circular(12),
                  onTap: widget.enabled ? () => widget.onSelect(card) : null,
                  child: Container(padding: const EdgeInsets.all(6), decoration: BoxDecoration(
                    color: card.id == widget.selected ? colors.accent.withValues(alpha: .45) : colors.card,
                    border: Border.all(color: card.id == widget.selected ? colors.primary : colors.border,
                      width: card.id == widget.selected ? 2 : 1),
                    borderRadius: BorderRadius.circular(13)),
                    child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                      Stack(children: [
                        BankCardPreview(name: card.issuer, style: card.finish, type: card.walletType,
                          preset: card, compactFace: true),
                        if (card.id == widget.selected)
                          Positioned(top: 5, right: 5, child: Container(width: 23, height: 23,
                            decoration: BoxDecoration(color: colors.primary, shape: BoxShape.circle),
                            child: Icon(Icons.check, size: 15, color: colors.primaryForeground))),
                      ]),
                      const SizedBox(height: 6),
                      Padding(padding: const EdgeInsets.symmetric(horizontal: 3),
                        child: Text(card.issuer, maxLines: 1, overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600))),
                      Padding(padding: const EdgeInsets.fromLTRB(3, 2, 3, 3),
                        child: Text(card.label, maxLines: 1, overflow: TextOverflow.ellipsis,
                          style: TextStyle(fontSize: 11, color: colors.mutedForeground))),
                    ]),
                  ),
                ))),
          ]);
        }),
    ]);
  }
}
