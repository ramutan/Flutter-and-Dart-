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
        brightness: Brightness.dark,
        scaffoldBackgroundColor: Colors.black,
        useMaterial3: true,
      ),
      home: const CalculatorPage(),
    );
  }
}

class CalculatorPage extends StatefulWidget {
  const CalculatorPage({super.key});

  @override
  State<CalculatorPage> createState() => _CalculatorPageState();
}

class _CalculatorPageState extends State<CalculatorPage> {
  String _display = '0';
  String _history = '';
  double? _acc;
  String? _op;
  bool _fresh = true;

  // ---------- helpers ----------
  String _format(double v) {
    if (v.isNaN || v.isInfinite) return 'Error';
    if (v == v.truncateToDouble() && v.abs() < 1e15) {
      return v.toInt().toString();
    }
    String s = v.toStringAsFixed(8);
    s = s.replaceFirst(RegExp(r'0+$'), '');
    s = s.replaceFirst(RegExp(r'\.$'), '');
    return s;
  }

  double _current() => double.tryParse(_display) ?? 0;

  double _compute(double a, String op, double b) {
    switch (op) {
      case '+':
        return a + b;
      case '−':
        return a - b;
      case '×':
        return a * b;
      case '÷':
        return b == 0 ? double.nan : a / b;
    }
    return b;
  }

  void _clear() {
    _display = '0';
    _history = '';
    _acc = null;
    _op = null;
    _fresh = true;
  }

  // ---------- button handler ----------
  void _onPress(String key) {
    setState(() {
      if (_display == 'Error' && key != 'C') _clear();

      if (RegExp(r'^[0-9]$').hasMatch(key)) {
        if (_fresh) {
          _display = key;
          _fresh = false;
        } else {
          _display = _display == '0' ? key : _display + key;
        }
      } else if (key == '.') {
        if (_fresh) {
          _display = '0.';
          _fresh = false;
        } else if (!_display.contains('.')) {
          _display += '.';
        }
      } else if (key == 'C') {
        _clear();
      } else if (key == '⌫') {
        if (!_fresh && _display.length > 1) {
          _display = _display.substring(0, _display.length - 1);
          if (_display == '-') _display = '0';
        } else {
          _display = '0';
          _fresh = true;
        }
      } else if (key == '±') {
        if (_display != '0') {
          _display =
              _display.startsWith('-') ? _display.substring(1) : '-$_display';
        }
      } else if (key == '%') {
        _display = _format(_current() / 100);
        _fresh = true;
      } else if (key == '=') {
        if (_op != null && _acc != null) {
          final b = _current();
          final result = _compute(_acc!, _op!, b);
          _history = '${_format(_acc!)} $_op ${_format(b)} =';
          _display = _format(result);
          _acc = null;
          _op = null;
          _fresh = true;
        }
      } else {
        // operators: + − × ÷
        if (_op != null && _acc != null && !_fresh) {
          final result = _compute(_acc!, _op!, _current());
          _acc = result;
          _display = _format(result);
        } else {
          _acc = _current();
        }
        _op = key;
        _fresh = true;
        _history = '${_format(_acc ?? 0)} $_op';
      }
    });
  }

  // ---------- UI ----------
  Widget _button(String label) {
    final isOp = ['÷', '×', '−', '+'].contains(label);
    final isEquals = label == '=';
    final isTop = ['C', '⌫', '%'].contains(label);

    Color bg = Colors.black;
    Color fg = Colors.white;
    if (isEquals) {
      bg = Colors.white;
      fg = Colors.black;
    } else if (isOp) {
      bg = const Color(0xFF2A2A2A);
    } else if (isTop) {
      bg = const Color(0xFF1A1A1A);
    }

    return Expanded(
      child: Padding(
        padding: const EdgeInsets.all(5),
        child: AspectRatio(
          aspectRatio: 1,
          child: Material(
            color: bg,
            shape: const CircleBorder(
              side: BorderSide(color: Colors.white, width: 1.5),
            ),
            child: InkWell(
              customBorder: const CircleBorder(),
              onTap: () => _onPress(label),
              child: Center(
                child: Text(
                  label,
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.w500,
                    color: fg,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    const rows = [
      ['C', '⌫', '%', '÷'],
      ['7', '8', '9', '×'],
      ['4', '5', '6', '−'],
      ['1', '2', '3', '+'],
      ['±', '0', '.', '='],
    ];

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              const SizedBox(height: 8),
              const Text(
                'Prince Ram',
                style: TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 3,
                  color: Colors.white,
                ),
              ),
              const Text(
                'Calculator',
                style: TextStyle(fontSize: 14, color: Colors.white54),
              ),
              Expanded(
                child: Container(
                  alignment: Alignment.bottomRight,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.end,
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        _history,
                        style: const TextStyle(
                            fontSize: 20, color: Colors.white54),
                      ),
                      const SizedBox(height: 8),
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          _display,
                          style: const TextStyle(
                            fontSize: 72,
                            fontWeight: FontWeight.w300,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const Divider(color: Colors.white, thickness: 1.5),
              const SizedBox(height: 8),
              for (final row in rows) Row(children: row.map(_button).toList()),
            ],
          ),
        ),
      ),
    );
  }
}