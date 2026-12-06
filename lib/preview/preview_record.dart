import 'package:material_ui/material_ui.dart';
import '../core/formatters.dart';

class PreviewRecord {
  const PreviewRecord(this.title,this.amount,this.wallet,this.target,this.date);
  final String title,wallet;
  final double amount;
  final String? target;
  final DateTime date;
}

Future<PreviewRecord?> openPreviewRecord(BuildContext context,List<String> wallets,
    {String? initialWallet,DateTime? date,bool transfer=false}) =>
  showModalBottomSheet<PreviewRecord>(context:context,isScrollControlled:true,useSafeArea:true,showDragHandle:true,
    builder:(_)=>_Editor(wallets:wallets,initialWallet:initialWallet,date:date??DateTime.now(),transfer:transfer));

class _Editor extends StatefulWidget {
  const _Editor({required this.wallets,required this.initialWallet,required this.date,required this.transfer});
  final List<String> wallets;
  final String? initialWallet;
  final DateTime date;
  final bool transfer;
  @override
  State<_Editor> createState()=>_EditorState();
}
class _EditorState extends State<_Editor> {
  final title=TextEditingController(),amount=TextEditingController();
  late String wallet=widget.initialWallet??widget.wallets.first;
  String? target;
  bool income=false;
  String? error;
  @override
  void dispose(){title.dispose();amount.dispose();super.dispose();}
  void save(){
    final n=parseRupiah(amount.text);
    if(n==null||n<=0||(!widget.transfer&&title.text.trim().isEmpty)||
      (widget.transfer&&(target==null||target==wallet))){
      setState(()=>error='Lengkapi nominal dan data transaksi.');return;
    }
    Navigator.pop(context,PreviewRecord(widget.transfer?'Transfer ke $target':title.text.trim(),
      widget.transfer||!income?-n.toDouble():n.toDouble(),wallet,target,widget.date));
  }
  @override
  Widget build(BuildContext context)=>Padding(
    padding:EdgeInsets.only(bottom:MediaQuery.viewInsetsOf(context).bottom),
    child:SafeArea(top:false,child:SingleChildScrollView(padding:const EdgeInsets.fromLTRB(24,0,24,24),
      child:Column(crossAxisAlignment:CrossAxisAlignment.stretch,mainAxisSize:MainAxisSize.min,children:[
        Text(widget.transfer?'Transfer contoh':'Catat transaksi contoh',style:Theme.of(context).textTheme.titleLarge),
        const SizedBox(height:16),
        if(!widget.transfer)...[
          SegmentedButton<bool>(segments:const [ButtonSegment(value:false,label:Text('Keluar')),ButtonSegment(value:true,label:Text('Masuk'))],
            selected:{income},onSelectionChanged:(v)=>setState(()=>income=v.first)),
          const SizedBox(height:12),
          TextField(controller:title,decoration:const InputDecoration(labelText:'Judul')),
          const SizedBox(height:12),
        ],
        TextField(controller:amount,keyboardType:TextInputType.number,
          style:const TextStyle(fontSize:26,fontWeight:FontWeight.w600),
          decoration:const InputDecoration(prefixText:'Rp ',labelText:'Nominal')),
        const SizedBox(height:12),
        DropdownButtonFormField<String>(initialValue:wallet,decoration:const InputDecoration(labelText:'Dompet'),
          items:widget.wallets.map((w)=>DropdownMenuItem(value:w,child:Text(w))).toList(),
          onChanged:(v)=>setState((){wallet=v??wallet;if(target==wallet)target=null;})),
        if(widget.transfer)...[
          const SizedBox(height:12),
          DropdownButtonFormField<String>(key:ValueKey(wallet),initialValue:target,decoration:const InputDecoration(labelText:'Tujuan'),
            items:widget.wallets.where((w)=>w!=wallet).map((w)=>DropdownMenuItem(value:w,child:Text(w))).toList(),
            onChanged:(v)=>setState(()=>target=v)),
        ],
        const SizedBox(height:12),Text(dateLabel(widget.date)),
        if(error!=null)Text(error!,style:TextStyle(color:Theme.of(context).colorScheme.error)),
        const SizedBox(height:16),
        FilledButton(onPressed:save,child:const Text('Simpan simulasi')),
      ]),
    )));
}
