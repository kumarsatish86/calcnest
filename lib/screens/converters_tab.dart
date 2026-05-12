import 'package:flutter/material.dart';
import 'package:calcnest/widgets/banner_ad_widget.dart';

import 'package:calcnest/services/history_service.dart';

class ConvertersTab extends StatefulWidget {
  const ConvertersTab({super.key});

  @override
  State<ConvertersTab> createState() => _ConvertersTabState();
}

class _ConvertersTabState extends State<ConvertersTab> {
  final List<String> _categories = [
    'Length', 'Weight', 'Temperature', 'Time', 'Volume', 'Energy', 
    'Area', 'Speed', 'Power', 'Angle', 'Pressure', 'Data'
  ];
  String _selectedCategory = 'Length';

  final TextEditingController _inputController = TextEditingController();
  String _output = '';

  // Unit definitions
  final Map<String, List<String>> _units = {
    'Length': ['Meter', 'Kilometer', 'Centimeter', 'Millimeter', 'Inch', 'Foot', 'Yard', 'Mile'],
    'Weight': ['Kilogram', 'Gram', 'Pound', 'Ounce', 'Ton'],
    'Temperature': ['Celsius', 'Fahrenheit', 'Kelvin'],
    'Time': ['Second', 'Minute', 'Hour', 'Day', 'Week', 'Year', 'Millisecond'],
    'Volume': ['Liter', 'Milliliter', 'Cubic Meter', 'Gallon (US)', 'Quart (US)', 'Pint (US)', 'Cup (US)', 'Fluid Ounce (US)'],
    'Energy': ['Joule', 'Kilojoule', 'Calorie', 'Kilocalorie', 'Watt-hour', 'Kilowatt-hour', 'Electronvolt'],
    'Area': ['Square Meter', 'Square Kilometer', 'Square Centimeter', 'Hectare', 'Acre', 'Square Mile', 'Square Yard', 'Square Foot', 'Square Inch'],
    'Speed': ['Meter/sec', 'Kilometer/hour', 'Mile/hour', 'Knot', 'Foot/sec'],
    'Power': ['Watt', 'Kilowatt', 'Horsepower', 'Milliwatt', 'Megawatt'],
    'Angle': ['Degree', 'Radian', 'Gradian'],
    'Pressure': ['Pascal', 'Bar', 'PSI', 'Atmosphere', 'Torr'],
    'Data': ['Byte', 'KB', 'MB', 'GB', 'TB'],
  };

  // Unified Conversion Factors (Relation to Base Unit of each category)
  // Base Units: Meter, Kilogram, Second, Liter, Joule, Sq Meter, m/s, Watt, Degree, Pascal, Byte
  final Map<String, Map<String, double>> _allFactors = {
    'Length': {
      'Meter': 1.0, 'Kilometer': 1000.0, 'Centimeter': 0.01, 'Millimeter': 0.001,
      'Inch': 0.0254, 'Foot': 0.3048, 'Yard': 0.9144, 'Mile': 1609.34,
    },
    'Weight': {
      'Kilogram': 1.0, 'Gram': 0.001, 'Pound': 0.453592, 'Ounce': 0.0283495, 'Ton': 1000.0,
    },
    'Time': {
      'Second': 1.0, 'Minute': 60.0, 'Hour': 3600.0, 'Day': 86400.0, 
      'Week': 604800.0, 'Year': 31536000.0, 'Millisecond': 0.001,
    },
    'Volume': {
      'Liter': 1.0, 'Milliliter': 0.001, 'Cubic Meter': 1000.0, 
      'Gallon (US)': 3.78541, 'Quart (US)': 0.946353, 'Pint (US)': 0.473176, 
      'Cup (US)': 0.24, 'Fluid Ounce (US)': 0.0295735,
    },
    'Energy': {
      'Joule': 1.0, 'Kilojoule': 1000.0, 'Calorie': 4.184, 'Kilocalorie': 4184.0,
      'Watt-hour': 3600.0, 'Kilowatt-hour': 3600000.0, 'Electronvolt': 1.6022e-19,
    },
    'Area': {
      'Square Meter': 1.0, 'Square Kilometer': 1.0e6, 'Square Centimeter': 0.0001,
      'Hectare': 10000.0, 'Acre': 4046.86, 'Square Mile': 2.59e6, 
      'Square Yard': 0.836127, 'Square Foot': 0.092903, 'Square Inch': 0.00064516,
    },
    'Speed': {
      'Meter/sec': 1.0, 'Kilometer/hour': 0.277778, 'Mile/hour': 0.44704, 
      'Knot': 0.514444, 'Foot/sec': 0.3048,
    },
    'Power': {
      'Watt': 1.0, 'Kilowatt': 1000.0, 'Horsepower': 745.7, 
      'Milliwatt': 0.001, 'Megawatt': 1.0e6,
    },
    'Angle': {
      'Degree': 1.0, 'Radian': 57.2958, 'Gradian': 0.9,
    },
    'Pressure': {
      'Pascal': 1.0, 'Bar': 100000.0, 'PSI': 6894.76, 
      'Atmosphere': 101325.0, 'Torr': 133.322,
    },
    'Data': {
      'Byte': 1.0, 'KB': 1024.0, 'MB': 1048576.0, 
      'GB': 1073741824.0, 'TB': 1099511627776.0,
    },
  };

  String _fromUnit = 'Meter';
  String _toUnit = 'Kilometer';

  @override
  void initState() {
    super.initState();
    _resetUnits(_selectedCategory);
  }

  void _resetUnits(String category) {
    setState(() {
      _fromUnit = _units[category]![0];
      _toUnit = _units[category]![1];
      _convert();
    });
  }

  void _onCategoryChanged(String? newValue) {
    if (newValue != null) {
      setState(() {
        _selectedCategory = newValue;
        _resetUnits(newValue);
      });
    }
  }

  void _convert() {
    double? input = double.tryParse(_inputController.text);
    if (input == null) {
      setState(() => _output = '');
      return;
    }

    double result = 0.0;

    if (_selectedCategory == 'Temperature') {
      result = _convertTemperature(input, _fromUnit, _toUnit);
    } else {
       // Generalized Factor Conversion
       Map<String, double>? factors = _allFactors[_selectedCategory];
       
       if (factors != null) {
          // Convert to Base
          double toBase = input * factors[_fromUnit]!;
          // Convert from Base to Target
          result = toBase / factors[_toUnit]!;
       }
    }

    setState(() {
      // Format output reasonably
      if (result == result.toInt()) {
        _output = result.toInt().toString();
      } else {
         _output = result.toStringAsFixed(6).replaceAll(RegExp(r"([.]*0+)(?!.*\d)"), "");
      }
    });
  }

  double _convertTemperature(double value, String from, String to) {
    if (from == to) return value;

    double celsius;
    // To Celsius
    if (from == 'Fahrenheit') celsius = (value - 32) * 5 / 9;
    else if (from == 'Kelvin') celsius = value - 273.15;
    else celsius = value;

    // From Celsius
    if (to == 'Fahrenheit') return (celsius * 9 / 5) + 32;
    if (to == 'Kelvin') return celsius + 273.15;
    return celsius;
  }

  void _swapUnits() {
    setState(() {
      String temp = _fromUnit;
      _fromUnit = _toUnit;
      _toUnit = temp;
      _convert();
    });
  }
  
  void _saveConversion() {
    if (_inputController.text.isNotEmpty && _output.isNotEmpty) {
      HistoryService().saveConverterHistory(
        '$_selectedCategory: ${_inputController.text} $_fromUnit = $_output $_toUnit'
      );
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Saved to history'), duration: Duration(seconds: 1)),
      );
    }
  }

  void _showHistory() async {
    final history = await HistoryService().getConverterHistory();
    showModalBottomSheet(
      context: context,
      builder: (context) {
        return Column(
          children: [
            AppBar(
              title: const Text('Conversion History'),
              leading: const SizedBox(),
              actions: [
                IconButton(
                  icon: const Icon(Icons.delete),
                  onPressed: () async {
                    await HistoryService().clearConverterHistory();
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

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Expanded(
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: SingleChildScrollView(
              child: Column(
                children: [
                  // Category Selector
                  Row(
                    children: [
                      Expanded(
                        child: Container(
                           padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6), // Add vertical padding for better height
                           decoration: BoxDecoration(
                             color: Colors.blue[50],
                             borderRadius: BorderRadius.circular(12),
                           ),
                          child: DropdownButtonHideUnderline(
                            child: DropdownButton<String>(
                              value: _selectedCategory,
                              isExpanded: true,
                              isDense: true,
                              itemHeight: null, 
                              items: _categories.map((String value) {
                                return DropdownMenuItem<String>(
                                  value: value,
                                  child: Text(
                                    value,
                                    style: TextStyle(
                                      fontWeight: FontWeight.w500, // Medium weight
                                      fontSize: 16, // Standard reading size
                                      color: Theme.of(context).colorScheme.onSurface,
                                    ),
                                  ),
                                );
                              }).toList(),
                              onChanged: _onCategoryChanged,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      IconButton(
                        icon: const Icon(Icons.history, size: 28, color: Colors.blue),
                        onPressed: _showHistory,
                        tooltip: 'History',
                      ),
                    ],
                  ),
                  const SizedBox(height: 32),
                  
                  // Input
                  TextField(
                    controller: _inputController,
                    keyboardType: TextInputType.number,
                    onChanged: (val) => _convert(),
                    style: const TextStyle(fontSize: 24),
                    decoration: const InputDecoration(
                      labelText: 'Input Value',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 24),

                  // Units Row
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                       Expanded(
                         child: DropdownButtonFormField<String>(
                           value: _fromUnit,
                           isExpanded: true, // Prevent overflow
                            decoration: const InputDecoration(labelText: 'From', border: OutlineInputBorder()),
                           items: _units[_selectedCategory]!.map((String value) {
                             return DropdownMenuItem<String>(
                               value: value,
                               child: Text(
                                 value,
                                 overflow: TextOverflow.ellipsis, // Handle long text
                               ),
                             );
                           }).toList(),
                           onChanged: (val) {
                             setState(() {
                               _fromUnit = val!;
                               _convert();
                             });
                           },
                         ),
                       ),
                       IconButton(
                         icon: const Icon(Icons.swap_horiz, size: 32, color: Colors.blue),
                         onPressed: _swapUnits,
                       ),
                       Expanded(
                         child: DropdownButtonFormField<String>(
                           value: _toUnit,
                           isExpanded: true, // Prevent overflow
                           decoration: const InputDecoration(labelText: 'To', border: OutlineInputBorder()),
                           items: _units[_selectedCategory]!.map((String value) {
                             return DropdownMenuItem<String>(
                               value: value,
                               child: Text(
                                 value,
                                 overflow: TextOverflow.ellipsis, // Handle long text
                               ),
                             );
                           }).toList(),
                           onChanged: (val) {
                             setState(() {
                               _toUnit = val!;
                               _convert();
                             });
                           },
                         ),
                       ),
                    ],
                  ),
                  const SizedBox(height: 32),
                  
                  // Output
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      color: Colors.grey[100],
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: Colors.grey[300]!),
                    ),
                    child: Stack(
                      children: [
                        Positioned(
                          right: -10,
                          top: -10,
                          child: IconButton(
                            icon: const Icon(Icons.save_alt, color: Colors.blueGrey),
                            onPressed: _saveConversion,
                            tooltip: 'Save',
                          ),
                        ),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            const SizedBox(height: 8), // For spacing with Save button
                            const Text('Result', style: TextStyle(color: Colors.grey)),
                            const SizedBox(height: 8),
                            Text(
                              _output,
                              style: const TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: Colors.black87),
                              textAlign: TextAlign.center,
                            ),
                            Text(_toUnit, style: TextStyle(color: Colors.grey[600])),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        const BannerAdWidget(),
      ],
    );
  }
}
