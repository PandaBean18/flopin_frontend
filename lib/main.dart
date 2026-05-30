import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'providers/failure_provider.dart';
import 'providers/user_provider.dart';
import 'screens/main_navigation.dart';
import 'theme.dart';

void main() {
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (context) => FailureProvider()..fetchFeed()),
        ChangeNotifierProvider(create: (context) => UserProvider()),
      ],
      child: const FlopInApp(),
    ),
  );
}

class FlopInApp extends StatelessWidget {
  const FlopInApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'FLOPIN ENGINE',
      theme: BrutalistTheme.data,
      home: const MainLayoutNavigation(), // Direct mount target
    );
  }
}