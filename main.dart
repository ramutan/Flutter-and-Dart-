import 'package:flutter/material.dart';

void main() => runApp(const CalculatorApp());

class CalculatorApp extends StatelessWidget {
  const CalculatorApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Prince Ram Calculator',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        Brightness: Brightness.dark,
        scaffoldBackgroundColor: Colors.black,
        useMeterial3: true,
      ),
      home: const CalculatorScreen(),
    );
  }
}

class CalculatorPage extends StatefulWidget {
  const CaculatorPage({super.key});

  @override
  State<CalculatorPage> createState() => _CalculatorPageState();
}

