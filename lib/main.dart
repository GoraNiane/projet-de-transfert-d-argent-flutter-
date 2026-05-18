import 'package:flutter/material.dart';
import 'screens/home_screen.dart';

void main() {
  runApp(const XpressTransferApp());
}

class XpressTransferApp extends StatelessWidget {
  const XpressTransferApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'XpressTransfer',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primarySwatch: Colors.blue,
        scaffoldBackgroundColor: const Color(0xFFF8F9FA),
        fontFamily: 'Roboto',
      ),
      home: const HomeScreen(),
    );
  }
}