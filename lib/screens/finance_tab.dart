import 'package:flutter/material.dart';
import 'dart:math';
import 'package:calcnest/widgets/banner_ad_widget.dart';
import 'package:calcnest/services/monetization_service.dart';
import 'package:calcnest/services/history_service.dart';

class FinanceTab extends StatefulWidget {
  const FinanceTab({super.key});

  @override
  State<FinanceTab> createState() => _FinanceTabState();
}

class _FinanceTabState extends State<FinanceTab> with SingleTickerProviderStateMixin {
  late TabController _tabController;

  // EMI Controllers
  final _emiPrincipalController = TextEditingController();
  final _emiRateController = TextEditingController();
  final _emiTenureController = TextEditingController();
  bool _isTenureYears = true;
  String _emiResult = '';

  // SIP Controllers
  final _sipAmountController = TextEditingController();
  final _sipRateController = TextEditingController();
  final _sipDurationController = TextEditingController();
  String _sipResult = '';

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    _emiPrincipalController.dispose();
    _emiRateController.dispose();
    _emiTenureController.dispose();
    _sipAmountController.dispose();
    _sipRateController.dispose();
    _sipDurationController.dispose();
    super.dispose();
  }

  void _showHistory() async {
    final history = await HistoryService().getFinanceHistory();
    showModalBottomSheet(
      context: context,
      builder: (context) {
        return Column(
          children: [
            AppBar(
              title: const Text('Calculation History'),
              leading: const SizedBox(),
              actions: [
                IconButton(
                  icon: const Icon(Icons.delete),
                  onPressed: () async {
                    await HistoryService().clearFinanceHistory();
                    Navigator.pop(context);
                    _showHistory(); // Refresh
                  },
                ),
                IconButton(
                  icon: const Icon(Icons.close),
                  onPressed: () => Navigator.pop(context),
                ),
              ],
              backgroundColor: Colors.transparent,
              elevation: 0,
              foregroundColor: Theme.of(context).colorScheme.onSurface,
            ),
            Expanded(
              child: history.isEmpty
                  ? const Center(child: Text('No history'))
                  : ListView.separated(
                      itemCount: history.length,
                      separatorBuilder: (context, index) => const Divider(),
                      itemBuilder: (context, index) {
                        return ListTile(
                          title: Text(history[index], style: const TextStyle(fontSize: 14)),
                        );
                      },
                    ),
            ),
          ],
        );
      },
    );
  }

  void _calculateEMI() {
    MonetizationService().onFinanceCalculation();
    final double? p = double.tryParse(_emiPrincipalController.text);
    final double? r = double.tryParse(_emiRateController.text);
    final double? t = double.tryParse(_emiTenureController.text);

    if (p != null && r != null && t != null) {
      double ratePerMonth = r / (12 * 100);
      double months = _isTenureYears ? t * 12 : t;

      double emi = (p * ratePerMonth * pow(1 + ratePerMonth, months)) /
          (pow(1 + ratePerMonth, months) - 1);
      
      double totalPayment = emi * months;
      double totalInterest = totalPayment - p;

      final resultString = '''
EMI: ₹${emi.toStringAsFixed(2)}
Total Payment: ₹${totalPayment.toStringAsFixed(2)}
Total Interest: ₹${totalInterest.toStringAsFixed(2)}
''';

      setState(() {
        _emiResult = resultString;
      });
      
      HistoryService().saveFinanceHistory('EMI: P=$p, R=$r%, T=$t${_isTenureYears ? "Y" : "M"} -> EMI=₹${emi.toStringAsFixed(2)}');
    }
  }

  void _calculateSIP() {
    MonetizationService().onFinanceCalculation();
    final double? p = double.tryParse(_sipAmountController.text);
    final double? r = double.tryParse(_sipRateController.text);
    final double? y = double.tryParse(_sipDurationController.text);

    if (p != null && r != null && y != null) {
      double i = r / (12 * 100);
      double n = y * 12;

      // FV = P * (((1+i)^n - 1)/i) * (1+i)
      double fv = p * (((pow(1 + i, n) - 1) / i) * (1 + i));
      double invested = p * n;
      double returns = fv - invested;

      final resultString = '''
Future Value: ₹${fv.toStringAsFixed(2)}
Invested Amount: ₹${invested.toStringAsFixed(2)}
Est. Returns: ₹${returns.toStringAsFixed(2)}
''';

      setState(() {
        _sipResult = resultString;
      });
      
      HistoryService().saveFinanceHistory('SIP: Inv=₹$p/m, R=$r%, T=$y Years -> FV=₹${fv.toStringAsFixed(2)}');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          color: Colors.white,
          child: Row(
            children: [
              Expanded(
                child: TabBar(
                  controller: _tabController,
                  labelColor: Colors.blue,
                  unselectedLabelColor: Colors.grey,
                  indicatorColor: Colors.blue,
                  tabs: const [
                    Tab(text: 'EMI Calculator'),
                    Tab(text: 'SIP Calculator'),
                  ],
                ),
              ),
              IconButton(
                icon: const Icon(Icons.history, color: Colors.blue),
                onPressed: _showHistory,
                tooltip: 'History',
              ),
            ],
          ),
        ),
        Expanded(
          child: TabBarView(
            controller: _tabController,
            children: [
              // EMI Calculator
              SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    TextField(
                      controller: _emiPrincipalController,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(labelText: 'Loan Amount', border: OutlineInputBorder()),
                    ),
                    const SizedBox(height: 16),
                    TextField(
                      controller: _emiRateController,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(labelText: 'Interest Rate (%)', border: OutlineInputBorder()),
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: _emiTenureController,
                            keyboardType: TextInputType.number,
                            decoration: const InputDecoration(labelText: 'Tenure', border: OutlineInputBorder()),
                          ),
                        ),
                        const SizedBox(width: 16),
                        ToggleButtons(
                          isSelected: [_isTenureYears, !_isTenureYears],
                          onPressed: (index) {
                            setState(() {
                              _isTenureYears = index == 0;
                            });
                          },
                          children: const [
                            Padding(padding: EdgeInsets.symmetric(horizontal: 16), child: Text('Yrs')),
                            Padding(padding: EdgeInsets.symmetric(horizontal: 16), child: Text('Mos')),
                          ],
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.blue, 
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.all(16),
                      ),
                      onPressed: _calculateEMI,
                      child: const Text('Calculate EMI', style: TextStyle(fontSize: 18)),
                    ),
                    const SizedBox(height: 24),
                    if (_emiResult.isNotEmpty)
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: Colors.blue[50],
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: Colors.blue.withOpacity(0.3)),
                        ),
                        child: Text(
                          _emiResult,
                          style: const TextStyle(fontSize: 16, height: 1.5, color: Colors.black87),
                        ),
                      ),
                  ],
                ),
              ),

              // SIP Calculator
              SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    TextField(
                      controller: _sipAmountController,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(labelText: 'Monthly Investment', border: OutlineInputBorder()),
                    ),
                    const SizedBox(height: 16),
                    TextField(
                      controller: _sipRateController,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(labelText: 'Expected Return Rate (%)', border: OutlineInputBorder()),
                    ),
                    const SizedBox(height: 16),
                    TextField(
                      controller: _sipDurationController,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(labelText: 'Time Period (Years)', border: OutlineInputBorder()),
                    ),
                    const SizedBox(height: 24),
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.blue,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.all(16),
                      ),
                      onPressed: _calculateSIP,
                      child: const Text('Calculate SIP', style: TextStyle(fontSize: 18)),
                    ),
                    const SizedBox(height: 24),
                    if (_sipResult.isNotEmpty)
                      Container(
                        padding: const EdgeInsets.all(16),
                         decoration: BoxDecoration(
                          color: Colors.blue[50],
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: Colors.blue.withOpacity(0.3)),
                        ),
                        child: Text(
                          _sipResult,
                          style: const TextStyle(fontSize: 16, height: 1.5, color: Colors.black87),
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const BannerAdWidget(),
      ],
    );
  }
}
