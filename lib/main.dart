import 'package:flutter/material.dart';
import 'reports_page.dart';

void main() {
  runApp(SmartPOSApp());
}

class SmartPOSApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: "Smart POS",
      theme: ThemeData(
        primarySwatch: Colors.blue,
      ),
      home: ReportsPage(),
      debugShowCheckedModeBanner: false,
    );
  }
}
