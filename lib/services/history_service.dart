import 'package:shared_preferences/shared_preferences.dart';

class HistoryService {
  static final HistoryService _instance = HistoryService._internal();
  factory HistoryService() => _instance;
  HistoryService._internal();

  static const String _financeHistoryKey = 'finance_history';
  static const String _converterHistoryKey = 'converter_history';

  Future<List<String>> getFinanceHistory() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getStringList(_financeHistoryKey) ?? [];
  }

  Future<void> saveFinanceHistory(String record) async {
    final prefs = await SharedPreferences.getInstance();
    List<String> history = prefs.getStringList(_financeHistoryKey) ?? [];
    history.insert(0, record); // Add to top
    if (history.length > 50) history = history.sublist(0, 50); // Limit to 50
    await prefs.setStringList(_financeHistoryKey, history);
  }

  Future<void> clearFinanceHistory() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_financeHistoryKey);
  }

  Future<List<String>> getConverterHistory() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getStringList(_converterHistoryKey) ?? [];
  }

  Future<void> saveConverterHistory(String record) async {
    final prefs = await SharedPreferences.getInstance();
    List<String> history = prefs.getStringList(_converterHistoryKey) ?? [];
    history.insert(0, record);
    if (history.length > 50) history = history.sublist(0, 50);
    await prefs.setStringList(_converterHistoryKey, history);
  }

  Future<void> clearConverterHistory() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_converterHistoryKey);
  }
}
