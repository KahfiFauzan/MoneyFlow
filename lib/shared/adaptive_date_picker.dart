import 'package:flutter/foundation.dart';
import 'package:cupertino_ui/cupertino_ui.dart' as cupertino;
import 'package:material_ui/material_ui.dart';

Future<DateTime?> pickBillingDate(BuildContext context, DateTime initial) async {
  final first = DateTime(2000);
  final last = DateTime(2100, 12, 31);
  if (kIsWeb || defaultTargetPlatform != TargetPlatform.iOS) {
    return showDatePicker(context: context, initialDate: initial,
      firstDate: first, lastDate: last);
  }
  DateTime selected = initial;
  return cupertino.showCupertinoModalPopup<DateTime>(
    context: context,
    builder: (sheetContext) => Material(
      color: Theme.of(context).colorScheme.surface,
      child: SafeArea(top: false, child: SizedBox(height: 300, child: Column(children: [
        Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          TextButton(onPressed: () => Navigator.pop(sheetContext), child: const Text('Batal')),
          TextButton(onPressed: () => Navigator.pop(sheetContext, selected), child: const Text('Selesai')),
        ]),
        Expanded(child: cupertino.CupertinoDatePicker(
          mode: cupertino.CupertinoDatePickerMode.date,
          initialDateTime: initial, minimumDate: first, maximumDate: last,
          onDateTimeChanged: (value) => selected = value,
        )),
      ]))),
    ),
  );
}
