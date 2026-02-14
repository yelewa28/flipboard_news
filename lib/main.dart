import 'package:flutter/material.dart';
import 'screens/home_screen.dart';
import 'screens/search_screen.dart';
import 'screens/splash_screen.dart';

void main() => runApp(const MyApp());

class MyApp extends StatelessWidget {
  const MyApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Flipboard News',
      home: const MyFullWidget(),
      theme: ThemeData(primaryColor: const Color(0xFFf52828)),
      routes: {
        '/home': (context) => const HomeScreen(),
        '/search': (context) => const SearchScreen(),
      },
    );
  }
}

class MyFullWidget extends StatefulWidget {
  const MyFullWidget({super.key});

  @override
  State<StatefulWidget> createState() {
    return MyFullWidgetState();
  }
}

class MyFullWidgetState extends State<MyFullWidget> {
  @override
  Widget build(BuildContext context) {
    return const SplashScreen();
  }
}
