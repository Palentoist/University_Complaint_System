import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';

import 'screens/login_screen.dart';
import 'screens/home_screen.dart';
import 'services/auth_service.dart';
import 'providers/auth_provider.dart';
import 'providers/theme_provider.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Hive.initFlutter();
  await AuthService().ensureAdminSeeded();
  runApp(const ProviderScope(child: MyApp()));
}

class MyApp extends ConsumerWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return MaterialApp(
      title: 'UniManage',
      debugShowCheckedModeBanner: false,
      theme: _theme(Brightness.light),
      darkTheme: _theme(Brightness.dark),
      themeMode: ref.watch(themeProvider),
      home: ref.watch(authStateProvider).when(
            loading: () => const Scaffold(body: Center(child: CircularProgressIndicator())),
            error: (e, _) => Scaffold(body: Center(child: Text('Error: $e'))),
            data: (user) => user == null ? const LoginScreen() : const HomeScreen(),
          ),
    );
  }
}

ThemeData _theme(Brightness b) {
  final c = ColorScheme.fromSeed(
      seedColor: const Color(0xFF1F4E5F), brightness: b);
  final round = RoundedRectangleBorder(borderRadius: BorderRadius.circular(14));
  const size = Size(64, 48);
  return ThemeData(
    useMaterial3: true,
    colorScheme: c,
    appBarTheme: AppBarTheme(
        backgroundColor: c.primary, foregroundColor: c.onPrimary, centerTitle: false),
    cardTheme: CardThemeData(
        elevation: 0, color: c.surfaceContainerHigh, shape: round, clipBehavior: Clip.antiAlias),
    inputDecorationTheme: InputDecorationTheme(
        filled: true, border: OutlineInputBorder(borderRadius: BorderRadius.circular(14))),
    elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
            minimumSize: size, shape: round,
            backgroundColor: c.primary, foregroundColor: c.onPrimary)),
    outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(minimumSize: size, shape: round)),
    snackBarTheme: const SnackBarThemeData(behavior: SnackBarBehavior.floating),
  );
}
