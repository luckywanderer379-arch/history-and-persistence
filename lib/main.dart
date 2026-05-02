import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() => runApp(const CalculatorApp());

class CalculatorApp extends StatelessWidget {
  const CalculatorApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Calculator',
      theme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.dark,
      ),
      home: const CalculatorScreen(),
    );
  }
}

class CalculatorScreen extends StatefulWidget {
  const CalculatorScreen({super.key});

  @override
  State<CalculatorScreen> createState() => _CalculatorScreenState();
}

class _CalculatorScreenState extends State<CalculatorScreen> {
  static const String _historyKey = 'calculation_history';

  String _display = '0';
  String _expression = '';
  String _firstNumber = '';
  String? _operator;
  bool _shouldResetDisplay = false;

  void _onButtonPressed(String label) {
    setState(() {
      if (_isDigit(label) || label == '.') {
        _inputNumber(label);
      } else if (_isOperator(label)) {
        _inputOperator(label);
      } else if (label == '=') {
        _calculateAndSave();
      } else if (label == 'AC') {
        _clear();
      } else if (label == '+/-') {
        _changeSign();
      } else if (label == '%') {
        _percentage();
      }
    });
  }

  bool _isDigit(String value) {
    return RegExp(r'^[0-9]$').hasMatch(value);
  }

  bool _isOperator(String value) {
    return value == '+' || value == '−' || value == '×' || value == '÷';
  }

  void _inputNumber(String value) {
    if (_display == 'Cannot divide by zero') {
      _clear();
    }

    if (_shouldResetDisplay) {
      _display = value == '.' ? '0.' : value;
      _shouldResetDisplay = false;
      return;
    }

    if (value == '.' && _display.contains('.')) {
      return;
    }

    if (_display == '0' && value != '.') {
      _display = value;
    } else {
      _display += value;
    }
  }

  void _inputOperator(String selectedOperator) {
    if (_display == 'Cannot divide by zero') {
      _clear();
      return;
    }

    _firstNumber = _display;
    _operator = selectedOperator;
    _expression = '${_formatNumber(_firstNumber)} $_operator';
    _shouldResetDisplay = true;
  }

  void _calculateAndSave() {
    if (_operator == null || _firstNumber.isEmpty) {
      return;
    }

    final double? first = double.tryParse(_firstNumber);
    final double? second = double.tryParse(_display);

    if (first == null || second == null) {
      return;
    }

    double result;

    switch (_operator) {
      case '+':
        result = first + second;
        break;
      case '−':
        result = first - second;
        break;
      case '×':
        result = first * second;
        break;
      case '÷':
        if (second == 0) {
          _display = 'Cannot divide by zero';
          _expression = '';
          _firstNumber = '';
          _operator = null;
          _shouldResetDisplay = true;
          return;
        }
        result = first / second;
        break;
      default:
        return;
    }

    final String formattedFirst = _formatNumber(_firstNumber);
    final String formattedSecond = _formatNumber(_display);
    final String formattedResult = _formatDouble(result);

    final String calculation =
        '$formattedFirst $_operator $formattedSecond = $formattedResult';

    _display = formattedResult;
    _expression = '$formattedFirst $_operator $formattedSecond =';
    _firstNumber = '';
    _operator = null;
    _shouldResetDisplay = true;

    _saveCalculation(calculation);
  }

  Future<void> _saveCalculation(String calculation) async {
    final prefs = await SharedPreferences.getInstance();

    final List<String> history =
        prefs.getStringList(_historyKey) ?? <String>[];

    final String time = _formatDateTime(DateTime.now());
    final String historyItem = '$calculation\n$time';

    history.insert(0, historyItem);

    await prefs.setStringList(_historyKey, history);
  }

  void _clear() {
    _display = '0';
    _expression = '';
    _firstNumber = '';
    _operator = null;
    _shouldResetDisplay = false;
  }

  void _changeSign() {
    if (_display == '0' || _display == 'Cannot divide by zero') {
      return;
    }

    if (_display.startsWith('-')) {
      _display = _display.substring(1);
    } else {
      _display = '-$_display';
    }
  }

  void _percentage() {
    if (_display == 'Cannot divide by zero') {
      return;
    }

    final double? value = double.tryParse(_display);

    if (value == null) {
      return;
    }

    _display = _formatDouble(value / 100);
  }

  String _formatNumber(String value) {
    final double? number = double.tryParse(value);

    if (number == null) {
      return value;
    }

    return _formatDouble(number);
  }

  String _formatDouble(double value) {
    if (value % 1 == 0) {
      return value.toInt().toString();
    }

    return value
        .toStringAsFixed(8)
        .replaceFirst(RegExp(r'0+$'), '')
        .replaceFirst(RegExp(r'\.$'), '');
  }

  String _formatDateTime(DateTime dateTime) {
    String twoDigits(int value) => value.toString().padLeft(2, '0');

    final String year = dateTime.year.toString();
    final String month = twoDigits(dateTime.month);
    final String day = twoDigits(dateTime.day);
    final String hour = twoDigits(dateTime.hour);
    final String minute = twoDigits(dateTime.minute);

    return '$year-$month-$day $hour:$minute';
  }

  void _openHistoryScreen() {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => const HistoryScreen(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0B0B0F),
      appBar: AppBar(
        backgroundColor: const Color(0xFF0B0B0F),
        title: const Text('Calculator'),
        actions: [
          IconButton(
            onPressed: _openHistoryScreen,
            icon: const Icon(Icons.history),
            tooltip: 'History',
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              flex: 3,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                alignment: Alignment.bottomRight,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.end,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      _expression,
                      style: const TextStyle(
                        fontSize: 24,
                        color: Colors.white54,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      _display,
                      textAlign: TextAlign.right,
                      style: const TextStyle(
                        fontSize: 56,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Expanded(
              flex: 7,
              child: Container(
                padding: const EdgeInsets.all(14),
                child: Column(
                  children: [
                    _row([
                      CalcButton(
                        label: 'AC',
                        type: BtnType.function,
                        onPressed: _onButtonPressed,
                      ),
                      CalcButton(
                        label: '+/-',
                        type: BtnType.function,
                        onPressed: _onButtonPressed,
                      ),
                      CalcButton(
                        label: '%',
                        type: BtnType.function,
                        onPressed: _onButtonPressed,
                      ),
                      CalcButton(
                        label: '÷',
                        type: BtnType.op,
                        onPressed: _onButtonPressed,
                      ),
                    ]),
                    _row([
                      CalcButton(label: '7', onPressed: _onButtonPressed),
                      CalcButton(label: '8', onPressed: _onButtonPressed),
                      CalcButton(label: '9', onPressed: _onButtonPressed),
                      CalcButton(
                        label: '×',
                        type: BtnType.op,
                        onPressed: _onButtonPressed,
                      ),
                    ]),
                    _row([
                      CalcButton(label: '4', onPressed: _onButtonPressed),
                      CalcButton(label: '5', onPressed: _onButtonPressed),
                      CalcButton(label: '6', onPressed: _onButtonPressed),
                      CalcButton(
                        label: '−',
                        type: BtnType.op,
                        onPressed: _onButtonPressed,
                      ),
                    ]),
                    _row([
                      CalcButton(label: '1', onPressed: _onButtonPressed),
                      CalcButton(label: '2', onPressed: _onButtonPressed),
                      CalcButton(label: '3', onPressed: _onButtonPressed),
                      CalcButton(
                        label: '+',
                        type: BtnType.op,
                        onPressed: _onButtonPressed,
                      ),
                    ]),
                    _row([
                      CalcButton(
                        label: '0',
                        isWide: true,
                        onPressed: _onButtonPressed,
                      ),
                      CalcButton(label: '.', onPressed: _onButtonPressed),
                      CalcButton(
                        label: '=',
                        type: BtnType.equals,
                        onPressed: _onButtonPressed,
                      ),
                    ]),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  static Widget _row(List<CalcButton> children) {
    return Expanded(
      child: Row(
        children: children
            .map(
              (button) => Expanded(
            flex: button.isWide ? 2 : 1,
            child: Padding(
              padding: const EdgeInsets.all(6),
              child: button,
            ),
          ),
        )
            .toList(),
      ),
    );
  }
}

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  static const String _historyKey = 'calculation_history';

  List<String> _history = [];

  @override
  void initState() {
    super.initState();
    _loadHistory();
  }

  Future<void> _loadHistory() async {
    final prefs = await SharedPreferences.getInstance();

    setState(() {
      _history = prefs.getStringList(_historyKey) ?? <String>[];
    });
  }

  Future<void> _clearHistory() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_historyKey);

    setState(() {
      _history = [];
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0B0B0F),
      appBar: AppBar(
        backgroundColor: const Color(0xFF0B0B0F),
        title: const Text('History'),
        actions: [
          IconButton(
            onPressed: _history.isEmpty ? null : _clearHistory,
            icon: const Icon(Icons.delete_outline),
            tooltip: 'Clear history',
          ),
        ],
      ),
      body: _history.isEmpty
          ? const Center(
        child: Text(
          'No calculations yet',
          style: TextStyle(
            color: Colors.white70,
            fontSize: 18,
          ),
        ),
      )
          : ListView.separated(
        padding: const EdgeInsets.all(16),
        itemCount: _history.length,
        separatorBuilder: (context, index) => const SizedBox(height: 10),
        itemBuilder: (context, index) {
          final parts = _history[index].split('\n');
          final calculation = parts.isNotEmpty ? parts[0] : '';
          final time = parts.length > 1 ? parts[1] : '';

          return Card(
            color: const Color(0xFF14141B),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(18),
            ),
            child: ListTile(
              title: Text(
                calculation,
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w600,
                ),
              ),
              subtitle: Padding(
                padding: const EdgeInsets.only(top: 6),
                child: Text(
                  time,
                  style: const TextStyle(
                    color: Colors.white54,
                    fontSize: 14,
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

enum BtnType { normal, op, function, equals }

class CalcButton extends StatelessWidget {
  final String label;
  final BtnType type;
  final bool isWide;
  final void Function(String label) onPressed;

  const CalcButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.type = BtnType.normal,
    this.isWide = false,
  });

  @override
  Widget build(BuildContext context) {
    final Color bg;
    final Color fg;

    switch (type) {
      case BtnType.op:
        bg = const Color(0xFF2A2A35);
        fg = Colors.white;
        break;
      case BtnType.function:
        bg = const Color(0xFF1E1E26);
        fg = Colors.white70;
        break;
      case BtnType.equals:
        bg = const Color(0xFFFFB020);
        fg = Colors.black;
        break;
      case BtnType.normal:
        bg = const Color(0xFF14141B);
        fg = Colors.white;
        break;
    }

    return ElevatedButton(
      onPressed: () => onPressed(label),
      style: ElevatedButton.styleFrom(
        backgroundColor: bg,
        foregroundColor: fg,
        elevation: 0,
        padding: const EdgeInsets.symmetric(vertical: 18),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
        ),
      ),
      child: Text(
        label,
        style: const TextStyle(
          fontSize: 22,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}