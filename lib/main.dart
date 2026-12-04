import 'package:material_ui/material_ui.dart';

void main() {
  runApp(const PrinceRamCalculatorApp());
}

class PrinceRamCalculatorApp extends StatelessWidget {
  const PrinceRamCalculatorApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Prince Ram Calculator',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: const Color(0xFFF4F4F2),
        colorScheme: const ColorScheme.light(
          primary: Color(0xFF111111),
          onPrimary: Colors.white,
          surface: Colors.white,
          onSurface: Color(0xFF111111),
        ),
        fontFamily: 'Roboto',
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
  String _expression = '';
  double? _storedValue;
  String? _pendingOperator;
  bool _waitingForOperand = false;
  bool _hasError = false;

  void _input(String key) {
    setState(() {
      if (_hasError) {
        _clear();
      }

      if (_isDigit(key)) {
        _inputDigit(key);
      } else if (key == '.') {
        _inputDecimal();
      } else if (key == 'AC') {
        _clear();
      } else if (key == '⌫') {
        _backspace();
      } else if (key == '+/-') {
        _toggleSign();
      } else if (key == '%') {
        _applyPercent();
      } else if (key == '=') {
        _calculate();
      } else {
        _chooseOperator(key);
      }
    });
  }

  bool _isDigit(String key) =>
      key.length == 1 && key.codeUnitAt(0) >= 48 && key.codeUnitAt(0) <= 57;

  void _inputDigit(String digit) {
    if (_waitingForOperand) {
      _display = digit;
      _waitingForOperand = false;
      return;
    }

    if (_display == '0') {
      _display = digit;
    } else if (_display.length < 14) {
      _display += digit;
    }
  }

  void _inputDecimal() {
    if (_waitingForOperand) {
      _display = '0.';
      _waitingForOperand = false;
    } else if (!_display.contains('.')) {
      _display += '.';
    }
  }

  void _chooseOperator(String operator) {
    final value = double.tryParse(_display);
    if (value == null) return;

    if (_storedValue != null &&
        _pendingOperator != null &&
        !_waitingForOperand) {
      final result = _performOperation(_storedValue!, value, _pendingOperator!);
      if (result == null) {
        _showError();
        return;
      }
      _storedValue = result;
      _display = _format(result);
    } else {
      _storedValue = value;
    }

    _pendingOperator = operator;
    _waitingForOperand = true;
    _expression = '${_format(_storedValue!)} $operator';
  }

  void _calculate() {
    final left = _storedValue;
    final operator = _pendingOperator;
    final right = double.tryParse(_display);
    if (left == null ||
        operator == null ||
        right == null ||
        _waitingForOperand) {
      return;
    }

    final result = _performOperation(left, right, operator);
    if (result == null) {
      _showError();
      return;
    }

    _expression = '${_format(left)} $operator ${_format(right)} =';
    _display = _format(result);
    _storedValue = null;
    _pendingOperator = null;
    _waitingForOperand = true;
  }

  double? _performOperation(double left, double right, String operator) {
    switch (operator) {
      case '+':
        return left + right;
      case '−':
        return left - right;
      case '×':
        return left * right;
      case '÷':
        return right == 0 ? null : left / right;
      default:
        return null;
    }
  }

  void _applyPercent() {
    final value = double.tryParse(_display);
    if (value == null) return;
    _display = _format(value / 100);
    _waitingForOperand = false;
  }

  void _toggleSign() {
    final value = double.tryParse(_display);
    if (value == null || value == 0) return;
    _display = _format(-value);
  }

  void _backspace() {
    if (_waitingForOperand) return;
    if (_display.length == 1 ||
        (_display.length == 2 && _display.startsWith('-'))) {
      _display = '0';
    } else {
      _display = _display.substring(0, _display.length - 1);
    }
  }

  void _clear() {
    _display = '0';
    _expression = '';
    _storedValue = null;
    _pendingOperator = null;
    _waitingForOperand = false;
    _hasError = false;
  }

  void _showError() {
    _display = 'Error';
    _expression = 'Cannot divide by zero';
    _storedValue = null;
    _pendingOperator = null;
    _waitingForOperand = true;
    _hasError = true;
  }

  String _format(double value) {
    if (value == 0) return '0';
    if (value.abs() >= 1e12 || value.abs() < 1e-8) {
      return value.toStringAsPrecision(8).replaceFirst(RegExp(r'\.?0+e'), 'e');
    }
    return value.toStringAsFixed(8).replaceFirst(RegExp(r'\.?0+$'), '');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 430),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const _BrandHeader(),
                  const SizedBox(height: 28),
                  _DisplayPanel(display: _display, expression: _expression),
                  const SizedBox(height: 18),
                  _buildKeypad(),
                  const SizedBox(height: 18),
                  Text(
                    'SIMPLE. CLEAN. YOURS.',
                    style: Theme.of(context).textTheme.labelSmall?.copyWith(
                      color: const Color(0xFF777777),
                      letterSpacing: 2.2,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildKeypad() {
    const rows = <List<String>>[
      ['AC', '⌫', '%', '÷'],
      ['7', '8', '9', '×'],
      ['4', '5', '6', '−'],
      ['1', '2', '3', '+'],
    ];

    return Column(
      children: [
        for (final row in rows) ...[
          Row(
            children: [
              for (final key in row)
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.all(5),
                    child: _CalculatorButton(
                      label: key,
                      style: _buttonStyle(key),
                      onPressed: () => _input(key),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 2),
        ],
        Row(
          children: [
            Expanded(
              flex: 2,
              child: Padding(
                padding: const EdgeInsets.all(5),
                child: _CalculatorButton(
                  label: '0',
                  style: _ButtonStyle.number,
                  onPressed: () => _input('0'),
                ),
              ),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(5),
                child: _CalculatorButton(
                  label: '+/-',
                  style: _ButtonStyle.utility,
                  onPressed: () => _input('+/-'),
                ),
              ),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(5),
                child: _CalculatorButton(
                  label: '.',
                  style: _ButtonStyle.number,
                  onPressed: () => _input('.'),
                ),
              ),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(5),
                child: _CalculatorButton(
                  label: '=',
                  style: _ButtonStyle.operator,
                  onPressed: () => _input('='),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  _ButtonStyle _buttonStyle(String key) {
    if (key == 'AC' || key == '⌫' || key == '%') {
      return _ButtonStyle.utility;
    }
    if (key == '+' || key == '−' || key == '×' || key == '÷') {
      return _ButtonStyle.operator;
    }
    return _ButtonStyle.number;
  }
}

class _BrandHeader extends StatelessWidget {
  const _BrandHeader();

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 48,
          height: 48,
          alignment: Alignment.center,
          decoration: const BoxDecoration(
            color: Color(0xFF111111),
            shape: BoxShape.circle,
          ),
          child: const Text(
            'PR',
            style: TextStyle(
              color: Colors.white,
              fontSize: 15,
              fontWeight: FontWeight.w700,
              letterSpacing: 1,
            ),
          ),
        ),
        const SizedBox(width: 14),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Prince Ram',
              style: Theme.of(context).textTheme.titleLarge
                  ?.copyWith(fontWeight: FontWeight.w700, letterSpacing: -0.5),
            ),
            const SizedBox(height: 2),
            Text(
              'CALCULATOR',
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                color: const Color(0xFF777777),
                letterSpacing: 2,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
        const Spacer(),
        const Icon(
          Icons.calculate_outlined,
          size: 23,
          color: Color(0xFF111111),
        ),
      ],
    );
  }
}

class _DisplayPanel extends StatelessWidget {
  const _DisplayPanel({required this.display, required this.expression});

  final String display;
  final String expression;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      height: 166,
      padding: const EdgeInsets.fromLTRB(22, 18, 22, 20),
      decoration: BoxDecoration(
        color: const Color(0xFF111111),
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Text(
            expression.isEmpty ? ' ' : expression,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: Color(0xFFAAAAAA),
              fontSize: 15,
              letterSpacing: 0.5,
            ),
          ),
          const Spacer(),
          FittedBox(
            key: const Key('calculator-display'),
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerRight,
            child: Text(
              display,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 54,
                fontWeight: FontWeight.w300,
                letterSpacing: -1.5,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

enum _ButtonStyle { number, utility, operator }

class _CalculatorButton extends StatelessWidget {
  const _CalculatorButton({
    required this.label,
    required this.style,
    required this.onPressed,
  });

  final String label;
  final _ButtonStyle style;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final isOperator = style == _ButtonStyle.operator;
    final isUtility = style == _ButtonStyle.utility;
    final background = isOperator
        ? const Color(0xFF111111)
        : isUtility
        ? const Color(0xFFE7E7E4)
        : Colors.white;
    final foreground = isOperator ? Colors.white : const Color(0xFF111111);

    return SizedBox(
      height: 66,
      child: Material(
        color: background,
        borderRadius: BorderRadius.circular(20),
        child: InkWell(
          onTap: onPressed,
          borderRadius: BorderRadius.circular(20),
          child: Center(
            child: Text(
              label,
              style: TextStyle(
                color: foreground,
                fontSize: label.length > 1 ? 18 : 24,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ),
      ),
    );
  }
}