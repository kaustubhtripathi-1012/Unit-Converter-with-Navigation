import 'package:flutter/material.dart';

// ---------------------------------------------------------------------------
// Pure Conversion Data & Functions (outside widgets, easy to test & reuse)
// ---------------------------------------------------------------------------

const Map<String, double> lengthUnits = {
  'm': 1.0,
  'km': 1000.0,
  'cm': 0.01,
  'mm': 0.001,
  'mile': 1609.344,
  'yd': 0.9144,
  'ft': 0.3048,
  'in': 0.0254,
};

const Map<String, double> weightUnits = {
  'kg': 1.0,
  'g': 0.001,
  'mg': 0.000001,
  'lb': 0.45359237,
  'oz': 0.028349523125,
};

const List<String> temperatureUnits = ['°C', '°F', 'K'];

/// Converts [value] from [from] unit to [to] unit using a base-unit factor map.
double convertByFactor(
  double value,
  String from,
  String to,
  Map<String, double> units,
) {
  final base = value * units[from]!;
  return base / units[to]!;
}

/// Converts temperature [value] between '°C', '°F', and 'K' via Celsius.
double convertTemperature(double value, String from, String to) {
  if (from == to) return value;

  final double celsius = switch (from) {
    '°C' => value,
    '°F' => (value - 32.0) * 5.0 / 9.0,
    'K' => value - 273.15,
    _ => throw ArgumentError('Unsupported temperature unit: $from'),
  };

  return switch (to) {
    '°C' => celsius,
    '°F' => celsius * 9.0 / 5.0 + 32.0,
    'K' => celsius + 273.15,
    _ => throw ArgumentError('Unsupported temperature unit: $to'),
  };
}

/// Formats a numeric result rounded to at most 4 decimal places for display.
String formatResult(double value) {
  if (value.isNaN || value.isInfinite) return 'Invalid';
  final rounded = double.parse(value.toStringAsFixed(4));
  if (rounded == 0) return '0';
  final text = rounded.toStringAsFixed(4);
  return text.replaceFirst(RegExp(r'\.?0+$'), '');
}

// ---------------------------------------------------------------------------
// Data Model Driving the Shared Converter Screen
// ---------------------------------------------------------------------------

class ConverterCategory {
  const ConverterCategory({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.color,
    required this.units,
    required this.convert,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final Color color;
  final List<String> units;
  final double Function(double value, String from, String to) convert;
}

final List<ConverterCategory> converterCategories = [
  ConverterCategory(
    title: 'Length',
    subtitle: 'm, km, cm, mm, mile, yd, ft, in',
    icon: Icons.straighten,
    color: Colors.indigo,
    units: lengthUnits.keys.toList(),
    convert: (value, from, to) => convertByFactor(value, from, to, lengthUnits),
  ),
  ConverterCategory(
    title: 'Weight',
    subtitle: 'kg, g, mg, lb, oz',
    icon: Icons.scale,
    color: Colors.teal,
    units: weightUnits.keys.toList(),
    convert: (value, from, to) => convertByFactor(value, from, to, weightUnits),
  ),
  ConverterCategory(
    title: 'Temperature',
    subtitle: '°C, °F, K',
    icon: Icons.thermostat,
    color: Colors.deepOrange,
    units: temperatureUnits,
    convert: convertTemperature,
  ),
];

// ---------------------------------------------------------------------------
// Entry Point & Assertions
// ---------------------------------------------------------------------------

void runConversionAssertions() {
  assert((convertByFactor(1, 'km', 'm', lengthUnits) - 1000).abs() < 0.0001);
  assert(
    (convertByFactor(1, 'mile', 'm', lengthUnits) - 1609.344).abs() < 0.0001,
  );
  assert((convertByFactor(1, 'kg', 'g', weightUnits) - 1000).abs() < 0.0001);
  assert(
    (convertByFactor(1, 'lb', 'kg', weightUnits) - 0.45359237).abs() < 0.0001,
  );
  assert((convertTemperature(100, '°C', '°F') - 212).abs() < 0.0001);
  assert((convertTemperature(32, '°F', '°C') - 0).abs() < 0.0001);
  assert((convertTemperature(0, '°C', 'K') - 273.15).abs() < 0.0001);
}

void main() {
  runConversionAssertions();
  runApp(const UnitConverterApp());
}

class UnitConverterApp extends StatelessWidget {
  const UnitConverterApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Unit Converter',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.indigo),
        useMaterial3: true,
      ),
      home: const HomePage(),
    );
  }
}

// ---------------------------------------------------------------------------
// Home Menu Screen
// ---------------------------------------------------------------------------

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Unit Converters'),
        centerTitle: true,
      ),
      body: ListView.separated(
        padding: const EdgeInsets.all(16),
        itemCount: converterCategories.length,
        separatorBuilder: (_, _) => const SizedBox(height: 12),
        itemBuilder: (context, index) {
          final category = converterCategories[index];
          return Card(
            elevation: 2,
            clipBehavior: Clip.antiAlias,
            child: ListTile(
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 20,
                vertical: 12,
              ),
              leading: CircleAvatar(
                backgroundColor: category.color.withValues(alpha: 0.14),
                foregroundColor: category.color,
                radius: 24,
                child: Icon(category.icon),
              ),
              title: Text(
                category.title,
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              subtitle: Text(category.subtitle),
              trailing: const Icon(Icons.chevron_right),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute<void>(
                    builder: (_) => ConverterPage(category: category),
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Shared Reusable Converter Screen
// ---------------------------------------------------------------------------

class ConverterPage extends StatefulWidget {
  const ConverterPage({super.key, required this.category});

  final ConverterCategory category;

  @override
  State<ConverterPage> createState() => _ConverterPageState();
}

class _ConverterPageState extends State<ConverterPage> {
  final TextEditingController _inputController = TextEditingController(
    text: '1',
  );
  late String _fromUnit;
  late String _toUnit;

  @override
  void initState() {
    super.initState();
    _fromUnit = widget.category.units.first;
    _toUnit = widget.category.units.length > 1
        ? widget.category.units[1]
        : widget.category.units.first;
  }

  @override
  void dispose() {
    _inputController.dispose();
    super.dispose();
  }

  void _swapUnits() {
    setState(() {
      final previousFrom = _fromUnit;
      _fromUnit = _toUnit;
      _toUnit = previousFrom;
    });
  }

  @override
  Widget build(BuildContext context) {
    final rawText = _inputController.text.trim();
    final parsedValue = double.tryParse(rawText);
    final bool hasInput = rawText.isNotEmpty;
    final bool isInvalid = hasInput && parsedValue == null;

    String resultDisplay;
    if (!hasInput) {
      resultDisplay = 'Enter a value to convert';
    } else if (isInvalid) {
      resultDisplay = 'Please enter a valid number';
    } else {
      final converted = widget.category.convert(
        parsedValue!,
        _fromUnit,
        _toUnit,
      );
      resultDisplay =
          '${formatResult(parsedValue)} $_fromUnit = ${formatResult(converted)} $_toUnit';
    }

    return Scaffold(
      appBar: AppBar(
        title: Text('${widget.category.title} Converter'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextField(
              controller: _inputController,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
                signed: true,
              ),
              decoration: InputDecoration(
                labelText: 'Value in $_fromUnit',
                hintText: 'Enter a number (e.g. 12.5)',
                errorText: isInvalid ? 'Invalid number. Use digits only.' : null,
                border: const OutlineInputBorder(),
                prefixIcon: Icon(widget.category.icon),
                suffixIcon: hasInput
                    ? IconButton(
                        tooltip: 'Clear input',
                        icon: const Icon(Icons.clear),
                        onPressed: () {
                          _inputController.clear();
                          setState(() {});
                        },
                      )
                    : null,
              ),
              onChanged: (_) => setState(() {}),
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                Expanded(
                  child: _UnitDropdown(
                    label: 'From',
                    value: _fromUnit,
                    units: widget.category.units,
                    onChanged: (unit) {
                      if (unit != null) {
                        setState(() => _fromUnit = unit);
                      }
                    },
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  child: IconButton.filledTonal(
                    tooltip: 'Swap units',
                    onPressed: _swapUnits,
                    icon: const Icon(Icons.swap_horiz),
                  ),
                ),
                Expanded(
                  child: _UnitDropdown(
                    label: 'To',
                    value: _toUnit,
                    units: widget.category.units,
                    onChanged: (unit) {
                      if (unit != null) {
                        setState(() => _toUnit = unit);
                      }
                    },
                  ),
                ),
              ],
            ),
            const SizedBox(height: 28),
            Card(
              color: isInvalid
                  ? Theme.of(context).colorScheme.errorContainer
                  : widget.category.color.withValues(alpha: 0.1),
              elevation: 0,
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  children: [
                    Text(
                      'Result',
                      style: Theme.of(context).textTheme.labelLarge,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      resultDisplay,
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: isInvalid
                            ? Theme.of(context).colorScheme.onErrorContainer
                            : null,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _UnitDropdown extends StatelessWidget {
  const _UnitDropdown({
    required this.label,
    required this.value,
    required this.units,
    required this.onChanged,
  });

  final String label;
  final String value;
  final List<String> units;
  final ValueChanged<String?> onChanged;

  @override
  Widget build(BuildContext context) {
    return InputDecorator(
      decoration: InputDecoration(
        labelText: label,
        border: const OutlineInputBorder(),
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: value,
          isExpanded: true,
          items: units
              .map(
                (unit) => DropdownMenuItem<String>(
                  value: unit,
                  child: Text(unit),
                ),
              )
              .toList(),
          onChanged: onChanged,
        ),
      ),
    );
  }
}
