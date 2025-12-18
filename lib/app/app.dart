import 'package:flutter/material.dart';
import 'package:cookie_bookie/theme/app_theme.dart';
import 'package:cookie_bookie/app/app_wrapper.dart';

class CookieBookieApp extends StatelessWidget {
  const CookieBookieApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Cookie Bookie',
      theme: AppTheme.lightTheme,
      home: const AppWrapper(),
      debugShowCheckedModeBanner: false,
    );
  }
}
