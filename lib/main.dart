import 'package:material_ui/material_ui.dart';

void main() => runApp(const CalculatorApp());

class CalculatorApp extends StatelessWidget {
  const CalculatorApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Calculator',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFFFF9F0A),
          brightness: Brightness.dark,
        ),
        scaffoldBackgroundColor: const Color(0xFF111114),
      ),
      home: const PhoneViewport(child: CalculatorScreen()),
    );
  }
}

class PhoneViewport extends StatelessWidget {
  const PhoneViewport({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth <= 600) return child;
        return ColoredBox(
          color: const Color(0xFF050507),
          child: Center(
            child: FittedBox(
              fit: BoxFit.contain,
              child: SizedBox(width: 390, height: 844, child: child),
            ),
          ),
        );
      },
    );
  }
}

class CalculatorScreen extends StatefulWidget {
  const CalculatorScreen({super.key});

  @override
  State<CalculatorScreen> createState() => _CalculatorScreenState();
}

class _CalculatorScreenState extends State<CalculatorScreen> {
  static const _operators = {'+', '−', '×', '÷'};

  String _display = '0';
  String? _operator;
  double? _storedValue;
  bool _waitingForOperand = false;
  bool _hasError = false;

  void _press(String key) {
    setState(() {
      if (key == 'AC') {
        _clear();
      } else if (_hasError) {
        _clear();
        if (_isDigit(key)) _display = key;
      } else if (_isDigit(key)) {
        _inputDigit(key);
      } else if (key == '.') {
        _inputDecimal();
      } else if (key == '±') {
        _toggleSign();
      } else if (key == '%') {
        _applyPercent();
      } else if (_operators.contains(key)) {
        _chooseOperator(key);
      } else if (key == '=') {
        _calculate();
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

    final digitCount = RegExp(r'\d').allMatches(_display).length;
    if (digitCount >= 15) return;
    _display = _display == '0' ? digit : '$_display$digit';
  }

  void _inputDecimal() {
    if (_waitingForOperand) {
      _display = '0.';
      _waitingForOperand = false;
    } else if (!_display.contains('.')) {
      _display = '$_display.';
    }
  }

  void _toggleSign() {
    if (_display == '0') return;
    _display = _display.startsWith('-') ? _display.substring(1) : '-$_display';
  }

  void _applyPercent() {
    final value = double.tryParse(_display);
    if (value == null) return;
    _display = _format(value / 100);
    _waitingForOperand = true;
  }

  void _chooseOperator(String nextOperator) {
    final currentValue = double.tryParse(_display);
    if (currentValue == null) return;

    if (_operator != null && !_waitingForOperand) {
      _evaluate(currentValue);
      if (_hasError) return;
    } else if (_operator == null) {
      _storedValue = currentValue;
    }

    _operator = nextOperator;
    _waitingForOperand = true;
  }

  void _calculate() {
    if (_operator == null || _storedValue == null) return;
    final currentValue = double.tryParse(_display);
    if (currentValue == null) return;
    _evaluate(currentValue);
    _operator = null;
    _storedValue = null;
    _waitingForOperand = true;
  }

  void _evaluate(double rightValue) {
    final leftValue = _storedValue;
    if (leftValue == null || _operator == null) return;

    final result = switch (_operator) {
      '+' => leftValue + rightValue,
      '−' => leftValue - rightValue,
      '×' => leftValue * rightValue,
      '÷' => rightValue == 0 ? double.nan : leftValue / rightValue,
      _ => double.nan,
    };

    if (!result.isFinite) {
      _display = 'Error';
      _hasError = true;
      _operator = null;
      _storedValue = null;
      return;
    }

    _display = _format(result);
    _storedValue = result;
  }

  String _format(double value) {
    if (value == 0) return '0';
    var formatted = value.toStringAsPrecision(12);
    if (!formatted.contains('e')) {
      formatted = formatted.replaceFirst(RegExp(r'0+$'), '');
      formatted = formatted.replaceFirst(RegExp(r'\.$'), '');
    }
    return formatted;
  }

  void _clear() {
    _display = '0';
    _operator = null;
    _storedValue = null;
    _waitingForOperand = false;
    _hasError = false;
  }

  @override
  Widget build(BuildContext context) {
    const rows = [
      ['AC', '±', '%', '÷'],
      ['7', '8', '9', '×'],
      ['4', '5', '6', '−'],
      ['1', '2', '3', '+'],
      ['0', '.', '='],
    ];

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(18, 18, 18, 22),
          child: Column(
            children: [
              const Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  'CALCULATOR',
                  style: TextStyle(
                    color: Color(0xFF92929A),
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 2,
                  ),
                ),
              ),
              Expanded(
                flex: 3,
                child: Align(
                  alignment: Alignment.bottomRight,
                  child: Padding(
                    padding: const EdgeInsets.only(bottom: 24),
                    child: Semantics(
                      label: 'Calculator display',
                      liveRegion: true,
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerRight,
                        child: Text(
                          _display,
                          key: const ValueKey('calculator-display'),
                          style: const TextStyle(
                            fontSize: 76,
                            fontWeight: FontWeight.w300,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              Expanded(
                flex: 5,
                child: Column(
                  children: [
                    for (
                      var rowIndex = 0;
                      rowIndex < rows.length;
                      rowIndex++
                    ) ...[
                      if (rowIndex > 0) const SizedBox(height: 10),
                      Expanded(
                        child: Row(
                          children: [
                            for (final key in rows[rowIndex])
                              Expanded(
                                flex: key == '0' ? 2 : 1,
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 5,
                                  ),
                                  child: _buildButton(key),
                                ),
                              ),
                          ],
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildButton(String label) {
    final isOperator = _operators.contains(label) || label == '=';
    final isUtility = {'AC', '±', '%'}.contains(label);
    final background = isOperator
        ? const Color(0xFFFF9F0A)
        : isUtility
        ? const Color(0xFFA5A5AA)
        : const Color(0xFF29292E);
    final foreground = isUtility ? const Color(0xFF111114) : Colors.white;

    return _CalculatorButton(
      label: label,
      background: background,
      foreground: foreground,
      onPressed: () => _press(label),
    );
  }
}

class _CalculatorButton extends StatelessWidget {
  const _CalculatorButton({
    required this.label,
    required this.background,
    required this.foreground,
    required this.onPressed,
  });

  final String label;
  final Color background;
  final Color foreground;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return FilledButton(
      key: ValueKey('key-$label'),
      onPressed: onPressed,
      style: FilledButton.styleFrom(
        backgroundColor: background,
        foregroundColor: foreground,
        minimumSize: Size.zero,
        padding: EdgeInsets.zero,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(26)),
      ),
      child: Text(
        label,
        style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w500),
      ),
    );
  }
}
