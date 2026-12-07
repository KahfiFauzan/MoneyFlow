import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoIcons;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:moneyflow/shared/flow_glyph.dart';

void main(){
  testWidgets('primary actions and dock use Apple-style Cupertino icons',(tester)async{
    const symbols={
      FlowGlyphKind.record:CupertinoIcons.square_pencil,
      FlowGlyphKind.transfer:CupertinoIcons.arrow_right_arrow_left,
      FlowGlyphKind.bills:CupertinoIcons.doc_text,
      FlowGlyphKind.nfc:CupertinoIcons.dot_radiowaves_right,
      FlowGlyphKind.home:CupertinoIcons.house,
      FlowGlyphKind.wallet:CupertinoIcons.rectangle_stack,
      FlowGlyphKind.assistant:CupertinoIcons.sparkles,
    };
    await tester.pumpWidget(MaterialApp(home:Scaffold(body:Column(children:[
      for(final kind in symbols.keys)FlowGlyph(kind,key:ValueKey(kind),color:Colors.blue),
      const FlowGlyph(FlowGlyphKind.home,key:ValueKey('active-home'),color:Colors.blue,selected:true),
      const FlowGlyph(FlowGlyphKind.wallet,key:ValueKey('active-wallet'),color:Colors.blue,selected:true),
    ]))));
    for(final entry in symbols.entries){
      final icon=tester.widget<Icon>(find.descendant(of:find.byKey(ValueKey(entry.key)),matching:find.byType(Icon)));
      expect(icon.icon,entry.value);
    }
    expect(tester.widget<Icon>(find.descendant(of:find.byKey(const ValueKey('active-home')),matching:find.byType(Icon))).icon,CupertinoIcons.house_fill);
    expect(tester.widget<Icon>(find.descendant(of:find.byKey(const ValueKey('active-wallet')),matching:find.byType(Icon))).icon,CupertinoIcons.rectangle_stack_fill);
    expect(tester.takeException(),isNull);
  });
}
