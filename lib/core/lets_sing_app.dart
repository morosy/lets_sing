import 'package:flutter/material.dart';

import '../features/settings/presentation/screens/settings_page.dart';
import '../features/sung_list/presentation/screens/sung_list_page.dart';
import '../features/wish_list/presentation/screens/wish_list_page.dart';
import 'theme/app_theme.dart';
import 'widgets/home_shell.dart';

class LetsSingApp extends StatelessWidget {
  const LetsSingApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: "Let's Sing!!",
      debugShowCheckedModeBanner: false,
      theme: AppTheme.build(),
      home: const HomeShell(
        pages: <Widget>[WishListPage(), SungListPage(), SettingsPage()],
      ),
    );
  }
}
