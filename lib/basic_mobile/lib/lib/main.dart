import 'package:flutter/material.dart';
import 'package:flutter_application_1/basic_mobile/lib/acleda_layout_screen.dart';

void main() {
  runApp(
    MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF1E3A63)),
        useMaterial3: true,
      ),
      home: const AcledaLayoutScreen(),
    ),
  );
}