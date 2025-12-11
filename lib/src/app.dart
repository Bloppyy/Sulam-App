// lib/src/app.dart
import 'package:flutter/material.dart';
import 'screens/listings_screen.dart';
import 'services/auth_service.dart';

class PineappleApp extends StatelessWidget {
  const PineappleApp({super.key});

  @override
  Widget build(BuildContext context) {
    // sign in anonymously for dev/testing
    AuthService.ensureSignedIn();

    return MaterialApp(
      title: 'Pineapple Market',
      theme: ThemeData(
        primarySwatch: Colors.green,
        useMaterial3: true,
      ),
      home: const ListingsScreen(),
    );
  }
}
