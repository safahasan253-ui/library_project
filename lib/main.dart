import 'package:flutter/material.dart';

import 'theme/app_theme.dart';
//import 'screens/splash_screen.dart';
import 'models/user.dart';
import 'screens/profile_screen.dart';
void main() {
  runApp(const LibraryApp());
}

class LibraryApp extends StatelessWidget {
  const LibraryApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'BookNest',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
     home: ProfileScreen(
  user: User(
    id: '1',
    name: 'BookNest User',
    phoneNumber: '0999999999',
    email: 'user@example.com',
    role: 'borrower',
  ),
),
    );
  }
}
