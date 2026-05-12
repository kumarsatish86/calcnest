import 'package:flutter/material.dart';
import 'package:math_expressions/math_expressions.dart';
import 'package:calcnest/widgets/banner_ad_widget.dart';
import 'package:calcnest/services/monetization_service.dart';

class CalculatorTab extends StatefulWidget {
  const CalculatorTab({super.key});

  @override
  State<CalculatorTab> createState() => _CalculatorTabState();
}

class _CalculatorTabState extends State<CalculatorTab> {
  String _expression = '';
  String _result = '0';
  double _memory = 0.0;

  void _onPressed(String text) {
    setState(() {
      if (text == 'C') {
        _expression = '';
        _result = '0';
      } else if (text == 'MC') {
        _memory = 0.0;
      } else if (text == 'MR') {
        _expression += _memory.toString().replaceAll(RegExp(r"([.]*0+)(?!.*\d)"), "");
        _calculateLiveResult();
      } else if (text == 'M+') {
        try {
           Parser p = Parser();
           Expression exp = p.parse(_result); // Use current result or expression? Standard is Result.
           ContextModel cm = ContextModel();
           _memory += exp.evaluate(EvaluationType.REAL, cm);
        } catch (e) {
           // Ignore or show error
        }
      } else if (text == 'M-') {
        try {
           Parser p = Parser();
           Expression exp = p.parse(_result);
           ContextModel cm = ContextModel();
           _memory -= exp.evaluate(EvaluationType.REAL, cm);
        } catch (e) {
           // Ignore
        }
      } else if (text == '⌫') {
        if (_expression.isNotEmpty) {
          _expression = _expression.substring(0, _expression.length - 1);
          _calculateLiveResult();
        }
      } else if (text == '=') {
        MonetizationService().incrementEqualsPressCount();
        _calculateLiveResult(isFinal: true);
      } else {
        _expression += text;
        _calculateLiveResult();
      }
    });
  }

  void _calculateLiveResult({bool isFinal = false}) {
    if (_expression.isEmpty) {
      _result = '0';
      return;
    }
    try {
      Parser p = Parser();
      Expression exp = p.parse(_expression.replaceAll('x', '*').replaceAll('÷', '/'));
      ContextModel cm = ContextModel();
      double eval = exp.evaluate(EvaluationType.REAL, cm);
      
      if (eval.isNaN || eval.isInfinite) {
         if (isFinal) _result = 'Error';
         return;
      }
      
      // Remove decimal if integer
      if (eval % 1 == 0) {
        _result = eval.toInt().toString();
      } else {
         _result = eval.toStringAsFixed(4).replaceAll(RegExp(r"([.]*0+)(?!.*\d)"), "");
      }
    } catch (e) {
      if (isFinal) {
        _result = 'Error';
      }
    }
  }

  Widget _buildButton(String text, {Color? color, Color? textColor}) {
    return Expanded(
      child: Padding(
        padding: const EdgeInsets.all(4.0),
        child: LayoutBuilder(
          builder: (context, constraints) {
             return ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: color ?? Colors.white,
                foregroundColor: textColor ?? Colors.black87,
                padding: EdgeInsets.zero, // Let constraints handle size
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                elevation: 2,
              ),
              onPressed: () => _onPressed(text),
              child: Center(
                child: Text(
                  text,
                  style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                ),
              ),
            );
          }
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // Display Area
        Expanded(
          flex: 2,
          child: Container(
            alignment: Alignment.bottomRight,
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.end,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Expanded(
                  child: SingleChildScrollView(
                    reverse: true,
                    child: Text(
                      _expression,
                      style: TextStyle(
                        fontSize: 32, 
                        color: Theme.of(context).colorScheme.onSurface.withOpacity(0.6),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  _result,
                  style: TextStyle(
                    fontSize: 48,
                    fontWeight: FontWeight.bold,
                    color: Theme.of(context).colorScheme.onSurface,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ),
        const Divider(height: 1),
        // Keypad
        Expanded(
          flex: 3,
          child: Padding(
            padding: const EdgeInsets.all(8.0),
            child: Column(
              children: [
                Expanded(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _buildButton('MC', color: Colors.orange[50], textColor: Colors.deepOrange),
                      _buildButton('MR', color: Colors.orange[50], textColor: Colors.deepOrange),
                      _buildButton('M+', color: Colors.orange[50], textColor: Colors.deepOrange),
                      _buildButton('M-', color: Colors.orange[50], textColor: Colors.deepOrange),
                    ],
                  ),
                ),
                Expanded(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _buildButton('C', color: Colors.red[50], textColor: Colors.red),
                      _buildButton('(', textColor: Colors.blue),
                      _buildButton(')', textColor: Colors.blue),
                      _buildButton('÷', color: Colors.blue[50], textColor: Colors.blue),
                    ],
                  ),
                ),
                Expanded(
                  child: Row(
                     crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _buildButton('7'),
                      _buildButton('8'),
                      _buildButton('9'),
                      _buildButton('x', color: Colors.blue[50], textColor: Colors.blue),
                    ],
                  ),
                ),
                Expanded(
                  child: Row(
                     crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _buildButton('4'),
                      _buildButton('5'),
                      _buildButton('6'),
                      _buildButton('-', color: Colors.blue[50], textColor: Colors.blue),
                    ],
                  ),
                ),
                Expanded(
                   child: Row(
                     crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _buildButton('1'),
                      _buildButton('2'),
                      _buildButton('3'),
                      _buildButton('+', color: Colors.blue[50], textColor: Colors.blue),
                    ],
                  ),
                ),
                Expanded(
                   child: Row(
                     crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _buildButton('.'),
                      _buildButton('0'),
                      _buildButton('⌫', textColor: Colors.orange),
                      _buildButton('=', color: Colors.blue, textColor: Colors.white),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        const BannerAdWidget(),
      ],
    );
  }
}
