import 'package:flutter/material.dart';

import 'core/design/theme/app_theme.dart';
import 'features/chat/chat_screen.dart';

class BeekoApp extends StatelessWidget {
  const BeekoApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Beeko',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      // 深色之後再補：themeMode + AppTheme.dark
      home: const ChatScreen(),
    );
  }
}
