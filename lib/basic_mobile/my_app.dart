import 'package:flutter/material.dart';
import 'package:flutter_application_1/basic_mobile/lib/acleda_layout_screen.dart';
import 'package:flutter_application_1/basic_mobile/lib/app_info.dart';

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: '${AppInfo.name} ${AppInfo.version}',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF1E3A63)),
        useMaterial3: true,
      ),
      home: const AcledaLayoutScreen(),
    );
  }
}