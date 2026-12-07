import 'dart:ui' as ui;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoIcons;
import 'package:moneyflow/core/app_theme.dart';
import 'package:moneyflow/shared/explore_sheet.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

void main() {
  testWidgets('explore actions lay out on a narrow screen and respond to a mouse', (tester) async {
    tester.view.physicalSize = const Size(320, 720);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    bool opened = false;
    await tester.pumpWidget(ShadApp(
      theme: AppTheme.light, materialThemeBuilder: AppTheme.material,
      home: Scaffold(body: Builder(builder: (context) => Center(
        child: ShadButton(onPressed: () => openExploreSheet(context, [
          ExploreAction('Dompet dan kartu e-money', CupertinoIcons.rectangle_stack,
            () => opened = true),
          ExploreAction('Panduan pengguna', CupertinoIcons.book, () => opened = true,group:ExploreGroup.settings),
        ]), child: const Text('Buka menu')),
      ))),
    ));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Buka menu'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.text('Keuangan'),findsOneWidget);
    expect(find.text('Akun & pengaturan'),findsOneWidget);
    final target = find.text('Panduan pengguna');
    expect(target, findsOneWidget);
    final mouse = await tester.createGesture(kind: ui.PointerDeviceKind.mouse);
    await mouse.addPointer(location: const Offset(10, 10));
    await mouse.moveTo(tester.getCenter(target));
    await tester.pump();
    expect(tester.takeException(), isNull);
    await mouse.removePointer();
    await tester.tap(target);
    await tester.pumpAndSettle();
    expect(opened, isTrue);
    expect(tester.takeException(), isNull);
  });

  for(final dark in [false,true]){
    testWidgets('explore uses distinct Cupertino symbols, readable wrapping and working routes in ${dark?'dark':'light'} mode',(tester)async{
      tester.view.physicalSize=const Size(320,720);
      tester.view.devicePixelRatio=1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      const labels=['Tagihan','Cicilan','Transaksi','Simulasi cicilan','Laporan','Evaluasi pengeluaran','Langganan','NFC & kartu e-money','Kalender'];
      const symbols=[CupertinoIcons.doc_text,CupertinoIcons.creditcard,CupertinoIcons.list_bullet_below_rectangle,
        CupertinoIcons.plus_slash_minus,CupertinoIcons.chart_pie,CupertinoIcons.waveform_path_ecg,
        CupertinoIcons.repeat,CupertinoIcons.dot_radiowaves_right,CupertinoIcons.calendar];
      String? selected;
      await tester.pumpWidget(ShadApp(theme:dark?AppTheme.dark:AppTheme.light,materialThemeBuilder:AppTheme.material,
        home:Scaffold(body:Builder(builder:(context)=>TextButton(
          onPressed:()=>openExploreSheet(context,[
            for(var i=0;i<labels.length;i++)ExploreAction(labels[i],symbols[i],()=>selected=labels[i]),
            ExploreAction('Bahasa',CupertinoIcons.globe,(){},group:ExploreGroup.settings),
          ]),child:const Text('Buka menu'))))));
      await tester.tap(find.text('Buka menu'));await tester.pumpAndSettle();
      expect(symbols.toSet().length,symbols.length);
      for(var i=0;i<labels.length;i++){
        final action=find.byKey(ValueKey('explore-action-${symbols[i].codePoint}'));
        expect(action,findsOneWidget);
        final icon=tester.widget<Icon>(find.descendant(of:action,matching:find.byType(Icon)));
        expect(icon.icon,symbols[i]);
        expect(icon.size,21);
        final label=tester.widget<Text>(find.text(labels[i]));
        expect(label.overflow,isNull);
      }
      await tester.ensureVisible(find.text('Transaksi'));
      await tester.tap(find.text('Transaksi'));await tester.pumpAndSettle();
      expect(selected,'Transaksi');
      expect(tester.takeException(),isNull);
    });
  }
}
