import 'package:expense_tracker/tokri_material_page.dart';
import 'package:flutter/cupertino.dart';

void main() {
  runApp(const MyApp());
}

//Widget

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  bool _isDarkMode = false;

  @override
  Widget build(BuildContext context) {
    final textColor =
        _isDarkMode ? const Color(0xFFF2F2F7) : const Color(0xFF1C1C1E);
    return CupertinoApp(
      debugShowCheckedModeBanner: false,
      theme: CupertinoThemeData(
        brightness: _isDarkMode ? Brightness.dark : Brightness.light,
        primaryColor: const Color(0xFF6857E8),
        textTheme: CupertinoTextThemeData(
          textStyle: TextStyle(
            color: textColor,
            fontSize: 17,
          ),
          navTitleTextStyle: TextStyle(
            inherit: false,
            color: textColor,
            fontFamily: 'CupertinoSystemText',
            fontSize: 20,
            fontWeight: FontWeight.w700,
            letterSpacing: -0.41,
          ),
          tabLabelTextStyle: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      home: TokriHomepage(
        isDarkMode: _isDarkMode,
        onDarkModeChanged: (value) {
          setState(() {
            _isDarkMode = value;
          });
        },
      ),
    );
  }
}
