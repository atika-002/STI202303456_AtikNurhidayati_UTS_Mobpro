import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'screens/home_screen.dart';
import 'providers/event_provider.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SharedPreferences.getInstance();

  runApp(
    ChangeNotifierProvider(
      create: (_) => EventProvider(),
      child: const MyEventPlannerApp(),
    ),
  );
}

class MyEventPlannerApp extends StatelessWidget {
  const MyEventPlannerApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => EventProvider()),
      ],
      child: MaterialApp(
        title: 'My Event Planner',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          primarySwatch: Colors.deepPurple,
          primaryColor: const Color(0xFF8E24AA), // ungu lembut utama
          colorScheme: ColorScheme.fromSeed(
            seedColor: const Color(0xFF8E24AA), // base color ungu
            secondary: const Color(0xFFE1BEE7), // aksen ungu muda
          ),
          scaffoldBackgroundColor: const Color(0xFFF8F5FB), // background soft
          appBarTheme: const AppBarTheme(
            backgroundColor: Color(0xFF8E24AA), // ungu utama di AppBar
            elevation: 0,
            centerTitle: true,
            foregroundColor: Colors.white,
          ),
          floatingActionButtonTheme: const FloatingActionButtonThemeData(
            backgroundColor: Color(0xFFE1BEE7), // aksen ungu muda
            foregroundColor: Color(0xFF4A148C),
          ),
          inputDecorationTheme: InputDecorationTheme(
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: Color(0xFF8E24AA), width: 2),
            ),
          ),
        ),
        home: const HomeScreen(),
      ),
    );
  }
}
