import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shadcn_ui/shadcn_ui.dart';
import 'package:moneyflow/core/app_theme.dart';
import 'package:moneyflow/shared/fintech_surface.dart';
import 'package:moneyflow/shared/workspace_motion.dart';

void main() {
  testWidgets('glass hero uses lightweight painting and respects high contrast', (tester) async {
    await tester.pumpWidget(ShadApp(theme: AppTheme.dark, materialThemeBuilder: AppTheme.material,
      home: Scaffold(body: Builder(builder: (context) => MediaQuery(
        data: MediaQuery.of(context).copyWith(highContrast: false),
        child: const SizedBox(width: 300, child: GlassHero(child: Text('Recorded amount'))),
      )))));
    await tester.pumpAndSettle();
    expect(find.byType(BackdropFilter), findsNothing);
    expect(find.text('Recorded amount'), findsOneWidget);
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(ShadApp(theme: AppTheme.dark, materialThemeBuilder: AppTheme.material,
      home: Scaffold(body: Builder(builder: (context) => MediaQuery(
        data: MediaQuery.of(context).copyWith(highContrast: true, disableAnimations: true),
        child: const SizedBox(width: 300, child: GlassHero(child: Text('Recorded amount'))),
      )))));
    await tester.pumpAndSettle();
    expect(find.byType(BackdropFilter), findsNothing);
    expect(find.text('Recorded amount'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('light hero and repeated glass surfaces have no live blur',(tester)async{
    await tester.pumpWidget(ShadApp(theme:AppTheme.light,materialThemeBuilder:AppTheme.material,
      home:Scaffold(body:GlassWorkspace(animateColors:false,child:Column(children:[
        const GlassHero(child:Text('Light balance')),
        for(var i=0;i<4;i++)const FrostedSurface(liquid:true,child:Text('Action')),
      ])))));
    await tester.pumpAndSettle();
    expect(find.byType(BackdropFilter),findsNothing);
    expect(find.byKey(const ValueKey('moneyflow-workspace-light')),findsOneWidget);
    expect(find.byKey(const ValueKey('moneyflow-ambient-colors')),findsOneWidget);
    expect(tester.hasRunningAnimations,isFalse);
    expect(tester.takeException(),isNull);
  });

  testWidgets('one explicitly opted-in native surface retains bounded blur',(tester)async{
    await tester.pumpWidget(ShadApp(theme:AppTheme.dark,materialThemeBuilder:AppTheme.material,
      home:Scaffold(body:Column(children:[
        const FrostedSurface(liveBlur:true,blurSigma:6,liquid:true,child:Text('Dock')),
        const FrostedSurface(liquid:true,child:Text('Action')),
        const GlassHero(child:Text('Hero')),
      ]))));
    await tester.pumpAndSettle();
    expect(find.byType(BackdropFilter),findsOneWidget);
    expect(tester.takeException(),isNull);
  });

  testWidgets('ambient color motion stops when paused or the page is hidden', (tester) async {
    var enabled = true;
    var visible = true;
    late StateSetter update;
    await tester.pumpWidget(ShadApp(theme: AppTheme.dark, materialThemeBuilder: AppTheme.material,
      home: Scaffold(body: StatefulBuilder(builder: (context, setState) {
        update = setState;
        return TickerMode(enabled:visible,child:GlassWorkspace(animateColors:enabled,
          child:const SizedBox(width:300,child:GlassHero(child:Text('Balance')))));
      }))));
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.byKey(const ValueKey('moneyflow-ambient-colors')), findsOneWidget);
    expect(find.byKey(const ValueKey('moneyflow-workspace-light')),findsOneWidget);
    expect(tester.hasRunningAnimations, isTrue);
    await tester.pump(const Duration(seconds: 2));
    update(() => visible = false);
    await tester.pumpAndSettle();
    expect(tester.hasRunningAnimations, isFalse);
    update(() => visible = true);
    await tester.pump(const Duration(milliseconds: 100));
    expect(tester.hasRunningAnimations, isTrue);
    update(() => enabled = false);
    await tester.pumpAndSettle();
    expect(tester.hasRunningAnimations, isFalse);
    expect(find.text('Balance'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('page motion preserves page state and settles without a repeating ticker', (tester) async {
    var index = 0;
    await tester.pumpWidget(ShadApp(theme: AppTheme.light, materialThemeBuilder: AppTheme.material,
      home: Scaffold(body: StatefulBuilder(builder: (context, update) => Column(children: [
        TextButton(onPressed: () => update(() => index = 1 - index), child: const Text('Switch')),
        Expanded(child: MotionPageStack(index: index, children: const [
          _Counter(), Center(child: Text('Second page')),
        ])),
      ])))));
    await tester.tap(find.text('Count 0'));
    await tester.pumpAndSettle();
    expect(find.text('Count 1'), findsOneWidget);
    await tester.tap(find.text('Switch'));
    await tester.pumpAndSettle();
    expect(find.text('Second page').hitTestable(), findsOneWidget);
    await tester.tap(find.text('Switch'));
    await tester.pumpAndSettle();
    expect(find.text('Count 1').hitTestable(), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}

class _Counter extends StatefulWidget {
  const _Counter();
  @override State<_Counter> createState() => _CounterState();
}
class _CounterState extends State<_Counter> {
  int count = 0;
  @override Widget build(BuildContext context) =>
    Center(child: TextButton(onPressed: () => setState(() => count++), child: Text('Count $count')));
}
