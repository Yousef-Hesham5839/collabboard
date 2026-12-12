import 'package:flutter/material.dart';
import 'core/theme/app_theme.dart';

void main() {
  runApp(const CollabBoardApp());
}

class CollabBoardApp extends StatelessWidget {
  const CollabBoardApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'CollabBoard',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.darkTheme,
      home: const Scaffold(
        body: Center(child: Text('CollabBoard 🎨')),
      ),
    );
  }
}