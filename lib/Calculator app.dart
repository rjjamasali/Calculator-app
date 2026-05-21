import 'package:flutter/material.dart';

void main() {
  runApp(const CalculatorApp());
}

class CalculatorApp extends StatelessWidget {
  const CalculatorApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Calculator',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.deepPurple,
          brightness: Brightness.dark,
        ),
        useMaterial3: true,
      ),
      home: const Calculator(),
      debugShowCheckedModeBanner: false,
    );
  }
}

class Calculator extends StatefulWidget {
  const Calculator({super.key});

  @override
  State<Calculator> createState() => _CalculatorState();
}

class _CalculatorState extends State<Calculator> {
  String _display = '0';
  double? _previousValue;
  String? _operator;
  bool _shouldResetInput = false;
  String? _error;

  void _onDigitPressed(String digit) {
    if (_error != null) {
      _clearAll();
    }
    if (_shouldResetInput) {
      setState(() {
        _display = digit;
        _shouldResetInput = false;
      });
    } else {
      setState(() {
        if (_display == '0' && digit != '.') {
          _display = digit;
        } else {
          _display += digit;
        }
      });
    }
  }

  void _onOperatorPressed(String op) {
    if (_error != null) return;

    final value = double.tryParse(_display);
    if (value == null) return;

    if (_operator != null && !_shouldResetInput) {
      _calculate();
      setState(() {
        _operator = op;
        _previousValue = double.tryParse(_display);
        _shouldResetInput = true;
      });
    } else {
      setState(() {
        _previousValue = value;
        _operator = op;
        _shouldResetInput = true;
      });
    }
  }

  void _calculate() {
    final value = double.tryParse(_display);
    if (value == null || _previousValue == null || _operator == null) return;

    double result;
    switch (_operator) {
      case '+':
        result = _previousValue! + value;
        break;
      case '-':
        result = _previousValue! - value;
        break;
      case '*':
        result = _previousValue! * value;
        break;
      case '/':
        if (value == 0) {
          setState(() {
            _error = 'Cannot divide by zero';
          });
          return;
        }
        result = _previousValue! / value;
        break;
      default:
        return;
    }

    final displayValue = result == result.truncateToDouble()
        ? result.toInt().toString()
        : result.toString();

    setState(() {
      _display = displayValue;
      _operator = null;
      _previousValue = null;
      _shouldResetInput = true;
    });
  }

  void _onEqualsPressed() {
    if (_error != null) return;
    _calculate();
  }

  void _clearAll() {
    setState(() {
      _display = '0';
      _previousValue = null;
      _operator = null;
      _shouldResetInput = false;
      _error = null;
    });
  }

  void _clearEntry() {
    setState(() {
      _display = '0';
    });
  }

  void _toggleSign() {
    setState(() {
      if (_display.startsWith('-')) {
        _display = _display.substring(1);
      } else if (_display != '0') {
        _display = '-$_display';
      }
    });
  }

  void _percent() {
    final value = double.tryParse(_display);
    if (value == null) return;
    final result = value / 100;
    setState(() {
      _display = result == result.truncateToDouble()
          ? result.toInt().toString()
          : result.toString();
    });
  }

  void _addDecimal() {
    if (!_display.contains('.')) {
      setState(() {
        _display += '.';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        title: const Text('Calculator'),
        centerTitle: true,
      ),
      body: Column(
        children: [
          Expanded(
            child: Container(
              alignment: Alignment.bottomRight,
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.end,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  if (_error != null)
                    Text(
                      _error!,
                      style: const TextStyle(
                        fontSize: 20,
                        color: Colors.redAccent,
                      ),
                    )
                  else ...[
                    if (_previousValue != null)
                      Text(
                        '$_previousValue ${_operator ?? ''}',
                        style: const TextStyle(
                          fontSize: 24,
                          color: Colors.grey,
                        ),
                      ),
                    Text(
                      _display,
                      key: const Key('display'),
                      style: TextStyle(
                        fontSize: _display.length > 12 ? 36 : 48,
                        color: Colors.white,
                        fontWeight: FontWeight.w300,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
          _buildButtonGrid(),
        ],
      ),
    );
  }

  Widget _buildButtonGrid() {
    return Column(
      children: [
        _buildRow(['AC', 'C', '%', '/']),
        _buildRow(['7', '8', '9', '*']),
        _buildRow(['4', '5', '6', '-']),
        _buildRow(['1', '2', '3', '+']),
        _buildRow(['0', '.', '±', '=']),
      ],
    );
  }

  Widget _buildRow(List<String> labels) {
    return Row(
      children: labels.map((label) {
        final isOperator = ['+', '-', '*', '/', '='].contains(label);
        final isUtility = ['AC', 'C', '%', '±'].contains(label);
        final isZero = label == '0';

        Color bgColor;
        Color textColor;

        if (isOperator) {
          bgColor = Colors.orange.shade700;
          textColor = Colors.white;
        } else if (isUtility) {
          bgColor = Colors.grey.shade700;
          textColor = Colors.black;
        } else {
          bgColor = Colors.grey.shade800;
          textColor = Colors.white;
        }

        return Expanded(
          flex: isZero ? 2 : 1,
          child: Padding(
            padding: const EdgeInsets.all(4),
            child: SizedBox(
              height: 68,
              child: ElevatedButton(
                onPressed: () => _onButtonPressed(label),
                style: ElevatedButton.styleFrom(
                  backgroundColor: bgColor,
                  foregroundColor: textColor,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  textStyle: const TextStyle(fontSize: 24),
                  padding: EdgeInsets.zero,
                ),
                child: Text(label),
              ),
            ),
          ),
        );
      }).toList(),
    );
  }

  void _onButtonPressed(String label) {
    switch (label) {
      case 'AC':
        _clearAll();
        break;
      case 'C':
        _clearEntry();
        break;
      case '=':
        _onEqualsPressed();
        break;
      case '+':
      case '-':
      case '*':
      case '/':
        _onOperatorPressed(label);
        break;
      case '±':
        _toggleSign();
        break;
      case '%':
        _percent();
        break;
      case '.':
        _addDecimal();
        break;
      default:
        _onDigitPressed(label);
    }
  }
}
