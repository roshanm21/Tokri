import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:intl/date_symbol_data_local.dart';

import 'data/hive_adapters.dart';
import 'data/list_repository.dart';
import 'data/models/list_item.dart';
import 'data/models/shopping_list.dart';
import 'screens/home_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting('en_IN');
  await Hive.initFlutter();
  if (!Hive.isAdapterRegistered(0)) {
    Hive.registerAdapter(ShoppingListAdapter());
  }
  if (!Hive.isAdapterRegistered(1)) {
    Hive.registerAdapter(ListItemAdapter());
  }

  final listsBox = await Hive.openBox<ShoppingList>('shopping_lists');
  final itemsBox = await Hive.openBox<ListItem>('list_items');
  final repository = ListRepository(
    listsBox: listsBox,
    itemsBox: itemsBox,
  );
  runApp(MyApp(repository: repository));
}

class MyApp extends StatefulWidget {
  const MyApp({
    super.key,
    required this.repository,
  });

  final ListRepository repository;

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  final ValueNotifier<bool> _isDarkMode = ValueNotifier(false);

  @override
  void dispose() {
    _isDarkMode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<bool>(
      valueListenable: _isDarkMode,
      builder: (context, isDarkMode, _) => MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          useMaterial3: true,
          colorScheme: ColorScheme.fromSeed(
            seedColor: const Color(0xFF2E7D32),
            brightness: Brightness.light,
          ),
        ),
        darkTheme: ThemeData(
          useMaterial3: true,
          colorScheme: ColorScheme.fromSeed(
            seedColor: const Color(0xFF2E7D32),
            brightness: Brightness.dark,
          ),
        ),
        themeMode: isDarkMode ? ThemeMode.dark : ThemeMode.light,
        home: HomeScreen(
          repository: widget.repository,
          darkModeNotifier: _isDarkMode,
        ),
      ),
    );
  }
}
