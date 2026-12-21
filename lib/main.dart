import 'package:expense_tracker/tokri_material_page.dart';
import 'package:flutter/cupertino.dart';

void main() {
  runApp(const MyApp());
}

//Widget

class MyApp extends StatelessWidget {
  const MyApp({super.key});
  @override
  Widget build(BuildContext context) {
    return const CupertinoApp(
      debugShowCheckedModeBanner: false,
      home: TokriHomepage(),
    );
  }
}
