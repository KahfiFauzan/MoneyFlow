
import 'dart:ui' as ui;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shadcn_ui/shadcn_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:moneyflow/core/app_theme.dart';
import 'package:moneyflow/features/profile/data/profile_photo_store.dart';
import 'package:moneyflow/features/profile/presentation/profile_photo_page.dart';

Future<ProfilePhoto> samplePhoto() async {
  final recorder=ui.PictureRecorder();
  ui.Canvas(recorder).drawColor(const ui.Color(0xFF315EAD),ui.BlendMode.src);
  final picture=recorder.endRecording();
  final image=await picture.toImage(20,30);
  final data=await image.toByteData(format:ui.ImageByteFormat.png);
  image.dispose();picture.dispose();
  return ProfilePhoto.fromImage(data!.buffer.asUint8List());
}
void main(){
  TestWidgetsFlutterBinding.ensureInitialized();
  testWidgets('profile photo stays scoped to the account and can be removed',(tester)async{
    SharedPreferences.setMockInitialValues({});
    final photo=await tester.runAsync(samplePhoto);
    expect(photo,isNotNull);
    const a=ProfilePhotoStore('account-a'), b=ProfilePhotoStore('account-b');
    await a.save(photo);
    expect((await a.load())?.bytes,photo!.bytes);
    expect(await b.load(),isNull);
    await a.save(null);
    expect(await a.load(),isNull);
    expect(ProfilePhoto.decode('not an image'),isNull);
  });
  testWidgets('profile name is editable and only saved on explicit confirmation',(tester)async{
    tester.view.physicalSize=const Size(390,844);tester.view.devicePixelRatio=1;
    addTearDown(tester.view.resetPhysicalSize);addTearDown(tester.view.resetDevicePixelRatio);
    String? savedName;
    var photoWrites=0;
    await tester.pumpWidget(ShadApp(theme:AppTheme.dark,materialThemeBuilder:AppTheme.material,
      home:Scaffold(body:Builder(builder:(context)=>TextButton(
        onPressed:()=>openProfilePhoto(context,name:'Kahfi',photo:null,preview:true,
          onSaveName:(name)async{savedName=name;},onSave:(_)async{photoWrites++;}),
        child:const Text('Open profile'))))));
    await tester.tap(find.text('Open profile'));await tester.pumpAndSettle();
    await tester.enterText(find.byType(EditableText),'  Kahfi Fauzan Habibi  ');
    expect(savedName,isNull);
    FocusManager.instance.primaryFocus?.unfocus();await tester.pumpAndSettle();
    final submit=find.text('Simpan perubahan');
    await tester.scrollUntilVisible(submit,100,scrollable:find.byType(Scrollable).first);
    await tester.tap(submit);await tester.pumpAndSettle();
    expect(savedName,'Kahfi Fauzan Habibi');expect(photoWrites,0);
    expect(tester.takeException(),isNull);
  });
  testWidgets('profile gallery selection requires an explicit save',(tester)async{
    final photo=await tester.runAsync(samplePhoto);
    expect(photo,isNotNull);
    var writes=0;
    ProfilePhoto? saved;
    await tester.pumpWidget(ShadApp(theme:AppTheme.light,materialThemeBuilder:AppTheme.material,
      home:Scaffold(body:Builder(builder:(context)=>TextButton(
        onPressed:()=>openProfilePhoto(context,name:'Kahfi',photo:null,preview:true,
          onPick:()async=>photo,onSave:(p)async{writes++;saved=p;}),
        child:const Text('Open profile'))))));
    await tester.tap(find.text('Open profile'));await tester.pumpAndSettle();
    await tester.tap(find.text('Pilih foto dari galeri'));await tester.pumpAndSettle();
    expect(writes,0);
    expect(find.byType(Image),findsOneWidget);
    await tester.ensureVisible(find.text('Simpan perubahan'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Simpan perubahan'));await tester.pumpAndSettle();
    expect(writes,1);expect(saved,photo);
    expect(tester.takeException(),isNull);
  });
}
