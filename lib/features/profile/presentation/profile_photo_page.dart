
import 'package:material_ui/material_ui.dart';
import 'package:shadcn_ui/shadcn_ui.dart';
import '../../../shared/moneyflow_language.dart';
import '../data/profile_photo_store.dart';

class ProfileAvatar extends StatelessWidget {
  const ProfileAvatar({super.key, required this.name, this.photo, this.size=40,this.onTap});
  final String name;
  final ProfilePhoto? photo;
  final double size;
  final VoidCallback? onTap;
  @override
  Widget build(BuildContext context) {
    final c=ShadTheme.of(context).colorScheme;
    final label=name.trim();
    final fallback=Center(child:Text(label.isEmpty?'?':String.fromCharCode(label.runes.first).toUpperCase(),
      style:TextStyle(fontSize:size*.42,fontWeight:FontWeight.w600,color:c.primary)));
    final face=ClipOval(child:SizedBox.square(dimension:size,child:ColoredBox(color:c.accent,
      child:photo==null?fallback:Image.memory(photo!.bytes,fit:BoxFit.cover,
        errorBuilder:(_,_,_)=>fallback))));
    if(onTap==null) { return face; }
    return Semantics(button:true,child:Tooltip(message:tr(context,'Edit profil','Edit profile'),
      child:Material(type:MaterialType.transparency,child:InkWell(
        key:const ValueKey('edit-profile-avatar'),customBorder:const CircleBorder(),onTap:onTap,
        child:Padding(padding:const EdgeInsets.all(4),child:face)))));
  }
}

Future<void> openProfilePhoto(BuildContext context, {required String name, String? email,
  required ProfilePhoto? photo,required Future<void> Function(ProfilePhoto?) onSave,
  Future<ProfilePhoto?> Function()? onPick, Future<void> Function(String)? onSaveName,bool preview=false}) =>
  Navigator.of(context).push<void>(MaterialPageRoute(builder:(_)=>ProfilePhotoPage(
    name:name,email:email,photo:photo,onSave:onSave,onPick:onPick,onSaveName:onSaveName,preview:preview)));

class ProfilePhotoPage extends StatefulWidget {
  const ProfilePhotoPage({super.key,required this.name,this.email,required this.photo,
    required this.onSave,this.onPick,this.onSaveName,this.preview=false});
  final String name;
  final String? email;
  final ProfilePhoto? photo;
  final Future<void> Function(ProfilePhoto?) onSave;
  final Future<ProfilePhoto?> Function()? onPick;
  final Future<void> Function(String)? onSaveName;
  final bool preview;
  @override State<ProfilePhotoPage> createState()=>_ProfilePhotoPageState();
}
class _ProfilePhotoPageState extends State<ProfilePhotoPage> {
  late ProfilePhoto? draft=widget.photo;
  late ProfilePhoto? savedPhoto=widget.photo;
  late String savedName=widget.name.trim();
  late final nameController=TextEditingController(text:savedName);
  bool busy=false;
  String? error;
  bool get nameChanged=>widget.onSaveName!=null && nameController.text.trim()!=savedName;
  bool get changed=>nameChanged || !identical(draft,savedPhoto);
  @override void dispose(){nameController.dispose();super.dispose();}

  Future<void> choose() async {
    if(busy) { return; }
    setState((){busy=true;error=null;});
    try {
      final photo=await (widget.onPick??ProfilePhoto.pick)();
      if(mounted&&photo!=null) { setState(()=>draft=photo); }
    } catch (_) {
      if(mounted) { setState(()=>error=tr(context,'Foto tidak dapat dibuka. Pilih gambar lain dari galeri.','Could not open photo. Choose another image from your gallery.')); }
    } finally {
      if(mounted) { setState(()=>busy=false); }
    }
  }
  Future<void> save() async {
    if(busy||!changed) { return; }
    final nextName=nameController.text.trim();
    if(nameChanged&&(nextName.length<2||nextName.length>40)){
      setState(()=>error=tr(context,'Nama harus 2–40 karakter.','Name must be 2–40 characters.'));
      return;
    }
    FocusScope.of(context).unfocus();
    final nextPhoto=draft;
    final updateName=nameChanged;
    setState((){busy=true;error=null;});
    if(updateName){
      try{
        await widget.onSaveName!(nextName);
        savedName=nextName;
      }catch(_){
        if(mounted){setState((){busy=false;error=tr(context,'Nama gagal disimpan. Coba lagi.','Could not save name. Try again.');});}
        return;
      }
    }
    if(!mounted)return;
    try {
      if(!identical(nextPhoto,savedPhoto)){
        await widget.onSave(nextPhoto);
        savedPhoto=nextPhoto;
      }
      if(mounted) { Navigator.pop(context); }
    } catch (_) {
      if(mounted) { setState((){busy=false;error=updateName
        ? tr(context,'Nama sudah tersimpan, tetapi foto gagal. Coba simpan foto lagi.','Name saved, but the photo failed. Try saving the photo again.')
        : tr(context,'Foto gagal disimpan. Coba lagi.','Could not save photo. Try again.');}); }
    }
  }
  @override Widget build(BuildContext context) {
    final c=ShadTheme.of(context).colorScheme;
    return Scaffold(appBar:AppBar(title:Text(tr(context,'Profil','Profile'))),
      body:SafeArea(child:Center(child:ConstrainedBox(constraints:const BoxConstraints(maxWidth:480),
        child:ListView(padding:const EdgeInsets.fromLTRB(24,28,24,24),children:[
          Center(child:ProfileAvatar(name:nameController.text,photo:draft,size:92)),
          const SizedBox(height:14),
          Text(nameController.text.trim().isEmpty?tr(context,'Akun MoneyFlow','MoneyFlow account'):nameController.text.trim(),
            textAlign:TextAlign.center,style:const TextStyle(fontSize:22,fontWeight:FontWeight.w700)),
          if(widget.email!=null&&widget.email!.isNotEmpty) ...[
            const SizedBox(height:4),
            Text(widget.email!,textAlign:TextAlign.center,style:TextStyle(fontSize:13,color:c.mutedForeground)),
          ],
          const SizedBox(height:28),
          ShadButton(expands:true,height:48,onPressed:busy?null:choose,
            leading:const Icon(Icons.photo_library_outlined,size:20),
            child:Text(tr(context,'Pilih foto dari galeri','Choose gallery photo'))),
          if(draft!=null) TextButton(onPressed:busy?null:()=>setState((){draft=null;error=null;}),
            child:Text(tr(context,'Hapus foto profil','Remove profile photo'),style:TextStyle(color:c.destructive))),
          const SizedBox(height:20),const Divider(height:1),const SizedBox(height:16),
          if(widget.onSaveName!=null)...[
            Text(tr(context,'Nama lengkap','Full name'),style:const TextStyle(fontSize:14,fontWeight:FontWeight.w600)),
            const SizedBox(height:8),
            ShadInput(key:const ValueKey('profile-name'),controller:nameController,enabled:!busy,
              placeholder:Text(tr(context,'Masukkan nama lengkap','Enter full name')),
              onChanged:(_)=>setState(()=>error=null)),
            const SizedBox(height:7),
            Text(tr(context,'Nama ini digunakan pada sapaan dan kartu dompet.','This name appears in your greeting and wallet cards.'),
              style:TextStyle(fontSize:12,color:c.mutedForeground,height:1.4)),
            const SizedBox(height:20),const Divider(height:1),const SizedBox(height:16),
          ],
          Text(tr(context,'Penyimpanan foto','Photo storage'),style:const TextStyle(fontSize:15,fontWeight:FontWeight.w600)),
          const SizedBox(height:7),
          Text(widget.preview
            ? tr(context,'Ini demo. Nama dan foto hanya berlaku selama sesi preview.','This is a demo. Name and photo last for this preview session.')
            : tr(context,'Foto disimpan hanya di perangkat ini untuk akun yang sedang masuk. Foto tidak diunggah ke cloud.','Your photo is saved on this device for the signed-in account. It is not uploaded to the cloud.'),
            style:TextStyle(fontSize:13,height:1.5,color:c.mutedForeground)),
          if(error!=null) ...[const SizedBox(height:12),Text(error!,style:TextStyle(color:c.destructive,fontSize:13))],
          const SizedBox(height:24),
          ShadButton(expands:true,height:46,enabled:changed&&!busy,onPressed:save,
            child:Text(busy?tr(context,'Memproses…','Working…'):tr(context,'Simpan perubahan','Save changes'))),
          const SizedBox(height:8),
          TextButton(onPressed:busy?null:()=>Navigator.pop(context),child:Text(tr(context,'Batal','Cancel'))),
        ])))));
  }
}
