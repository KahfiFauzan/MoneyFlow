import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

/// Only call after persistence succeeds or definitively fails.
void showActionFeedback(BuildContext context,String message,{bool success=true}){
  if(!context.mounted)return;
  if(success){HapticFeedback.lightImpact();}else{HapticFeedback.mediumImpact();}
  final messenger=ScaffoldMessenger.maybeOf(context);
  if(messenger==null)return;
  final dark=Theme.of(context).brightness==Brightness.dark;
  final background=success?(dark?const Color(0xFF214A42):const Color(0xFF216348)):const Color(0xFF943B3B);
  messenger.hideCurrentSnackBar();
  messenger.showSnackBar(SnackBar(behavior:SnackBarBehavior.floating,backgroundColor:background,
    duration:const Duration(seconds:3),shape:RoundedRectangleBorder(borderRadius:BorderRadius.circular(12)),
    content:Row(children:[
      Icon(success?Icons.check_circle_outline:Icons.error_outline,color:Colors.white,size:22),
      const SizedBox(width:10),Expanded(child:Text(message,style:const TextStyle(color:Colors.white,fontWeight:FontWeight.w600))),
    ])));
}
