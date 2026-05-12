import 'package:flutter/material.dart';
import 'package:math_expressions/math_expressions.dart';
import 'dart:math' as math;
import 'package:calcnest/widgets/banner_ad_widget.dart';
import 'package:calcnest/services/monetization_service.dart';

class ScientificTab extends StatefulWidget {
  const ScientificTab({super.key});

  @override
  State<ScientificTab> createState() => _ScientificTabState();
}

class _ScientificTabState extends State<ScientificTab> {
  String _expression = '';
  String _result = '0';
  double _memory = 0.0;
  bool _isRad = true;

  bool _needsMultiplication() {
    if (_expression.isEmpty) return false;
    String last = _expression[_expression.length - 1];
    // Ends with Digit, ), π, e, !
    return RegExp(r'[0-9)πe!]').hasMatch(last); 
  }

  void _onPressed(String text) {
    setState(() {
      if (text == 'C') {
        _expression = '';
        _result = '0';
      } else if (text == 'MC') {
         _memory = 0.0;
      } else if (text == 'MR') {
         _expression += _memory.toString().replaceAll(RegExp(r"([.]*0+)(?!.*\d)"), "");
      } else if (text == 'M+') {
         try {
           Parser p = Parser();
           String finalExp = _result
              .replaceAll('x', '*') 
              .replaceAll('÷', '/')
              .replaceAll('π', '${math.pi}')
              .replaceAll('e', '${math.e}');
           Expression exp = p.parse(finalExp);
           ContextModel cm = ContextModel();
           _memory += exp.evaluate(EvaluationType.REAL, cm);
         } catch (e) {
           // Ignore
         }
      } else if (text == 'M-') {
         try {
           Parser p = Parser();
           String finalExp = _result
              .replaceAll('x', '*') 
              .replaceAll('÷', '/')
              .replaceAll('π', '${math.pi}')
              .replaceAll('e', '${math.e}');
           Expression exp = p.parse(finalExp);
           ContextModel cm = ContextModel();
           _memory -= exp.evaluate(EvaluationType.REAL, cm);
         } catch (e) {
           // Ignore
         }
      } else if (text == '⌫') {
        if (_expression.isNotEmpty) {
          _expression = _expression.substring(0, _expression.length - 1);
        }
      } else if (text == 'RAD' || text == 'DEG') {
        _isRad = !_isRad;
      } else if (text == 'sqrt') {
        if (_needsMultiplication()) _expression += 'x';
        _expression += 'sqrt(';
      } else if (text == 'x²') {
        _expression += '^2';
      } else if (text == 'x^y') {
        _expression += '^';
      } else if (text == 'e^x') {
        if (_needsMultiplication()) _expression += 'x';
        _expression += 'e^';
      } else if (text == '1/x') {
        _expression += '^(-1)'; // Cleaner than (1/
      } else if (text == 'π') {
        if (_needsMultiplication()) _expression += 'x';
        _expression += 'π';
      } else if (text == 'e') {
        if (_needsMultiplication()) _expression += 'x';
        _expression += 'e';
      } else if (text == 'log') {
        if (_needsMultiplication()) _expression += 'x';
        _expression += 'log(10,';
      } else if (text == 'ln') {
        if (_needsMultiplication()) _expression += 'x';
        _expression += 'ln(';
      } else if (text == 'sin' || text == 'cos' || text == 'tan' || 
                 text == 'asin' || text == 'acos' || text == 'atan') {
        if (_needsMultiplication()) _expression += 'x';
        _expression += '$text(';
      } else if (text == '!') {
         _expression += '!';
      } else if (text == '(') {
         if (_needsMultiplication()) _expression += 'x';
         _expression += '(';
      } else if (text == ')') {
         _expression += ')';
      } else if (text == '=') {
        MonetizationService().incrementEqualsPressCount();
      } else {
        _expression += text;
      }
      
      if (text != 'C' && text != 'MC' && text != 'M+' && text != 'M-') {
        _calculateLiveResult(isFinal: text == '=');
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
      // Pre-processing
      String finalExp = _expression
          .replaceAll('x', '*') // multiplication
          .replaceAll('÷', '/')
          .replaceAll('π', '${math.pi}')
          .replaceAll('e', '${math.e}');
      
      if (finalExp.isEmpty) return;

      Expression exp = p.parse(finalExp);
      
      // Handle Degree Mode Transformation
      if (!_isRad) {
        exp = _transformForDeg(exp);
      }

      ContextModel cm = ContextModel();
      double eval = exp.evaluate(EvaluationType.REAL, cm);
      
      if (eval.isNaN) {
         if (isFinal) _result = 'NaN';
      } else if (eval.isInfinite) {
         if (isFinal) _result = 'Infinity'; // or Error
      } else {
         // Remove decimal if integer
        if (eval % 1 == 0) {
          _result = eval.toInt().toString();
        } else {
          _result = eval.toStringAsFixed(8).replaceAll(RegExp(r"([.]*0+)(?!.*\d)"), "");
        }
      }
    } catch (e) {
      if (isFinal) {
        _result = 'Error';
      }
    }
  }

  // Recursive Visitor to transform Trigonometry nodes for DEG mode
  Expression _transformForDeg(Expression e) {
    if (e is Number) return e;
    if (e is Variable) return e;

    // UnaryOperator: use 'exp' (standard math_expressions)
    if (e is UnaryMinus) return UnaryMinus(_transformForDeg(e.exp)); 
    
    // BinaryOperator: use 'first', 'second'
    if (e is Plus) return Plus(_transformForDeg(e.first), _transformForDeg(e.second));
    if (e is Minus) return Minus(_transformForDeg(e.first), _transformForDeg(e.second));
    if (e is Times) return Times(_transformForDeg(e.first), _transformForDeg(e.second));
    if (e is Divide) return Divide(_transformForDeg(e.first), _transformForDeg(e.second));
    if (e is Power) return Power(_transformForDeg(e.first), _transformForDeg(e.second)); // Power extends BinaryOperator
    
    // Functions
    // Use args for all functions
    if (e is Sin) return Sin(Times(_transformForDeg(e.args[0]), Number(math.pi / 180)));
    if (e is Cos) return Cos(Times(_transformForDeg(e.args[0]), Number(math.pi / 180)));
    if (e is Tan) return Tan(Times(_transformForDeg(e.args[0]), Number(math.pi / 180)));
    
    // Inverse Trig
    if (e is Asin) return Times(Asin(_transformForDeg(e.args[0])), Number(180 / math.pi));
    if (e is Acos) return Times(Acos(_transformForDeg(e.args[0])), Number(180 / math.pi));
    if (e is Atan) return Times(Atan(_transformForDeg(e.args[0])), Number(180 / math.pi));

    if (e is Ln) return Ln(_transformForDeg(e.args[0]));
    
    // Log(base, arg)
    if (e is Log) return Log(_transformForDeg(e.args[0]), _transformForDeg(e.args[1]));

    return e;
  }

  Widget _buildButton(String text, {Color? color, Color? textColor, double fontSize = 20}) {
    // Highlight RAD/DEG
    bool isActive = false;
    if (text == 'RAD' && _isRad) isActive = true;
    if (text == 'DEG' && !_isRad) isActive = true;
    
    Color bgColor = isActive ? Colors.blue : (color ?? Colors.white);
    Color txtColor = isActive ? Colors.white : (textColor ?? Colors.black87);

    return Expanded(
      child: Padding(
        padding: const EdgeInsets.all(2.0),
        child: LayoutBuilder(
          builder: (context, constraints) {
             return ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: bgColor,
                foregroundColor: txtColor,
                padding: EdgeInsets.zero,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
                elevation: 1,
              ),
              onPressed: () => _onPressed(text),
              child: Center(
                child: Text(
                  text,
                  style: TextStyle(fontSize: fontSize, fontWeight: FontWeight.bold),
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
        // Display
        Expanded(
          flex: 3,
          child: Container(
             alignment: Alignment.bottomRight,
            padding: const EdgeInsets.all(16),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.end,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  color: Theme.of(context).colorScheme.surfaceContainerHighest,
                  child: Text(_isRad ? 'RAD' : 'DEG', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Theme.of(context).colorScheme.onSurfaceVariant)),
                ),
                Expanded(
                  child: SingleChildScrollView(
                    reverse: true,
                    child: Text(
                      _expression,
                      style: TextStyle(fontSize: 24, color: Theme.of(context).colorScheme.onSurface.withOpacity(0.6)),
                      textAlign: TextAlign.right,
                    ),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  _result,
                  style: TextStyle(
                    fontSize: 36,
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
          flex: 7,
          child: Padding(
            padding: const EdgeInsets.all(4.0),
            child: Column(
              children: [
                 Expanded(
                   child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _buildButton('MC', color: Colors.orange[50], textColor: Colors.deepOrange, fontSize: 16),
                      _buildButton('MR', color: Colors.orange[50], textColor: Colors.deepOrange, fontSize: 16),
                      _buildButton('M+', color: Colors.orange[50], textColor: Colors.deepOrange, fontSize: 16),
                      _buildButton('M-', color: Colors.orange[50], textColor: Colors.deepOrange, fontSize: 16),
                      _buildButton('C', color: Colors.red[50], textColor: Colors.red, fontSize: 16),
                    ],
                  ),
                 ),
                 Expanded(
                   child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _buildButton('RAD', fontSize: 14),
                      _buildButton('DEG', fontSize: 14),
                      _buildButton('(', textColor: Colors.blue),
                      _buildButton(')', textColor: Colors.blue),
                      _buildButton('⌫', textColor: Colors.orange), // Moved Backspace
                    ],
                  ),
                 ),
                 Expanded(
                   child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _buildButton('sin', color: Colors.blue[50], textColor: Colors.blue[900], fontSize: 16),
                      _buildButton('cos', color: Colors.blue[50], textColor: Colors.blue[900], fontSize: 16),
                      _buildButton('tan', color: Colors.blue[50], textColor: Colors.blue[900], fontSize: 16),
                      _buildButton('log', color: Colors.blue[50], textColor: Colors.blue[900], fontSize: 16),
                      _buildButton('ln', color: Colors.blue[50], textColor: Colors.blue[900], fontSize: 16),
                    ],
                  ),
                 ),
                 Expanded(
                   child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _buildButton('asin', color: Colors.blue[50], textColor: Colors.blue[900], fontSize: 16),
                      _buildButton('acos', color: Colors.blue[50], textColor: Colors.blue[900], fontSize: 16),
                      _buildButton('atan', color: Colors.blue[50], textColor: Colors.blue[900], fontSize: 16),
                      _buildButton('e', color: Colors.blue[50], textColor: Colors.blue[900]),
                      _buildButton('!', color: Colors.blue[50], textColor: Colors.blue[900]),
                    ],
                  ),
                 ),
                 Expanded(
                   child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _buildButton('x^y', color: Colors.orange[50], textColor: Colors.deepOrange, fontSize: 16),
                      _buildButton('e^x', color: Colors.orange[50], textColor: Colors.deepOrange, fontSize: 16),
                      _buildButton('sqrt', color: Colors.orange[50], textColor: Colors.deepOrange, fontSize: 16),
                      _buildButton('x²', color: Colors.orange[50], textColor: Colors.deepOrange, fontSize: 16),
                      _buildButton('π', color: Colors.orange[50], textColor: Colors.deepOrange, fontSize: 18),
                    ],
                  ),
                 ),
                
                // Numeric Standard
                Expanded(
                  child: Row(
                     crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _buildButton('7'),
                      _buildButton('8'),
                      _buildButton('9'),
                      _buildButton('÷', color: Colors.blue[50], textColor: Colors.blue),
                      _buildButton('1/x', color: Colors.orange[50], textColor: Colors.deepOrange, fontSize: 16),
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
                      _buildButton('x', color: Colors.blue[50], textColor: Colors.blue),
                      _buildButton('^', color: Colors.orange[50], textColor: Colors.deepOrange, fontSize: 18), // Standard power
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
                      _buildButton('-', color: Colors.blue[50], textColor: Colors.blue),
                      _buildButton(',', color: Colors.grey[200]), // Separator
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
                      _buildButton('+', color: Colors.blue[50], textColor: Colors.blue),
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
