import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:math_expressions/math_expressions.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../utils/format_utils.dart';

class CalculatorProvider extends ChangeNotifier {
  String _input = '';
  double _currentValue = 0.0;
  bool _shouldResetInput = false; 
  int? _activeGstRate;
  
  // New History List
  List<String> _history = [];

  CalculatorProvider() {
    _loadSavedState();
  }

  String get input => _input.isEmpty ? '0' : _input;
  int? get activeGstRate => _activeGstRate;
  List<String> get history => _history;
  
  bool get isAddGst => (_activeGstRate ?? 0) > 0;
  int get absGstPercentage => (_activeGstRate ?? 0).abs();

  // ... (All Math Getters stay exactly the same)
  double get baseAmount {
    if (_activeGstRate == null) return _currentValue;
    if (isAddGst) {
      return _currentValue;
    } else {
      return _currentValue / (1 + (absGstPercentage / 100));
    }
  }

  double get gstAmount {
    if (_activeGstRate == null) return 0.0;
    if (isAddGst) {
      return _currentValue * (absGstPercentage / 100);
    } else {
      return _currentValue - baseAmount;
    }
  }

  double get finalAmount {
    if (_activeGstRate == null) return _currentValue;
    if (isAddGst) return _currentValue + gstAmount;
    return baseAmount; 
  }

  double get totalInclusiveAmount {
    if (_activeGstRate == null) return _currentValue;
    if (isAddGst) return _currentValue + gstAmount;
    return _currentValue; 
  }

  // --- STATE PERSISTENCE LOGIC ---
  Future<void> _loadSavedState() async {
    final prefs = await SharedPreferences.getInstance();
    _input = prefs.getString('calc_input') ?? '';
    _currentValue = prefs.getDouble('calc_value') ?? 0.0;
    
    int? savedGst = prefs.getInt('calc_gst');
    if (savedGst != null && savedGst != 0) {
      _activeGstRate = savedGst;
    }
    
    _history = prefs.getStringList('calc_history') ?? [];
    notifyListeners();
  }

  Future<void> _saveState() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('calc_input', _input);
    await prefs.setDouble('calc_value', _currentValue);
    await prefs.setInt('calc_gst', _activeGstRate ?? 0);
    await prefs.setStringList('calc_history', _history);
  }

  void clearHistory() {
    _history.clear();
    _saveState();
    notifyListeners();
  }

  void _addToHistory(String expression, String result) {
    // Add to the top of the list
    _history.insert(0, '$expression = $result');
    if (_history.length > 30) {
      _history.removeLast(); // Keep only the last 30 calculations
    }
  }

  // --- CALCULATOR LOGIC ---
  void setGst(int rate) {
    HapticFeedback.lightImpact();
    if (_activeGstRate == rate) {
      _activeGstRate = null; 
    } else {
      _activeGstRate = rate;
    }
    _saveState();
    notifyListeners();
  }

  void onButtonPress(String label) {
    HapticFeedback.lightImpact();

    if (label == 'AC') {
      _input = '';
      _activeGstRate = null;
      _shouldResetInput = false;
      _evaluate();
      _saveState();
      return;
    }

    if (label == '⌫') {
      if (_input.isNotEmpty) {
        _input = _input.substring(0, _input.length - 1);
        _shouldResetInput = false;
        _evaluate();
        _saveState();
      }
      return;
    }

    if (label == '=') {
      if (_input.isNotEmpty) {
        _evaluate();
        
        // Build History Expression Before Overwriting Input
        String historyExpression = _input;
        if (_activeGstRate != null) {
          String sign = _activeGstRate! > 0 ? '+' : '';
          historyExpression += ' $sign$_activeGstRate% GST';
        }
        
        // Format Result
        String formattedResult = FormatUtils.formatNumber(finalAmount);
        _addToHistory(historyExpression, formattedResult);

        // Finalize state
        if (_activeGstRate != null) {
          _currentValue = finalAmount;
          _activeGstRate = null;
        }
        
        _input = _currentValue.toStringAsFixed(2);
        if (_input.endsWith('.00')) {
          _input = _input.substring(0, _input.length - 3);
        } else if (_input.endsWith('0') && _input.contains('.')) {
          _input = _input.substring(0, _input.length - 1);
        }
        
        _shouldResetInput = true; 
        _saveState();
        notifyListeners();
      }
      return;
    }

    if (_input.isEmpty && ['+', '×', '÷', '%'].contains(label)) return;

    if (['+', '-', '×', '÷'].contains(label)) {
      _shouldResetInput = false; 
      if (_input.isNotEmpty) {
        String lastChar = _input[_input.length - 1];
        if (['+', '-', '×', '÷'].contains(lastChar)) {
          _input = _input.substring(0, _input.length - 1) + label;
          notifyListeners();
          _saveState();
          return;
        }
      }
    } else if (!['%', 'AC', '⌫', '='].contains(label)) {
      if (_shouldResetInput) {
        _input = '';
        _shouldResetInput = false;
      }
    }

    _input += label;
    _evaluate();
    _saveState();
  }

  void _evaluate() {
    if (_input.isEmpty) {
      _currentValue = 0.0;
      notifyListeners();
      return;
    }
    try {
      String cleanInput = _input;
      while (cleanInput.isNotEmpty && ['+', '-', '×', '÷'].contains(cleanInput[cleanInput.length - 1])) {
        cleanInput = cleanInput.substring(0, cleanInput.length - 1);
      }

      if (cleanInput.isEmpty) {
         _currentValue = 0.0;
         notifyListeners();
         return;
      }

      String parsedInput = cleanInput
          .replaceAll('×', '*')
          .replaceAll('÷', '/')
          .replaceAll('%', '/100');
          
      Parser p = Parser();
      Expression exp = p.parse(parsedInput);
      ContextModel cm = ContextModel();
      double eval = exp.evaluate(EvaluationType.REAL, cm);
      
      if (!eval.isInfinite && !eval.isNaN) {
        _currentValue = eval;
      }
    } catch (e) {
      // Ignore incomplete syntax errors during real-time typing
    }
    notifyListeners();
  }
}