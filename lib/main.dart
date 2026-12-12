import 'package:flutter/material.dart';

const lengthUnits = {
  'm': 1.0, 'km': 1000.0, 'cm': 0.01, 'mm': 0.001,
  'mile': 1609.344, 'yd': 0.9144, 'ft': 0.3048, 'in': 0.0254,
};

const weightUnits = {
  'kg': 1.0, 'g': 0.001, 'mg': 0.000001, 'lb': 0.45359237, 'oz': 0.028349523125,
};

const temperatureUnits = ['°C', '°F', 'K'];

double convertByFactor(double value, String from, String to, Map<String, double> units) =>
    (value * units[from]!) / units[to]!;

double convertTemperature(double value, String from, String to) {
  if (from == to) return value;
  final c = switch (from) {
    '°C' => value,
    '°F' => (value - 32) * 5 / 9,
    'K' => value - 273.15,
    _ => throw ArgumentError('Unsupported unit: $from'),
  };
  return switch (to) {
    '°C' => c,
    '°F' => c * 9 / 5 + 32,
    'K' => c + 273.15,
    _ => throw ArgumentError('Unsupported unit: $to'),
  };
}

String formatResult(double value) {
  if (value.isNaN || value.isInfinite) return 'Invalid';
  final rounded = double.parse(value.toStringAsFixed(4));
  return rounded == 0 ? '0' : rounded.toStringAsFixed(4).replaceFirst(RegExp(r'\.?0+$'), '');
}

class ConverterCategory {
  const ConverterCategory({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.color,
    required this.units,
    required this.convert,
  });

  final String title, subtitle;
  final IconData icon;
  final Color color;
  final List<String> units;
  final double Function(double value, String from, String to) convert;
}

final converterCategories = [
  ConverterCategory(
    title: 'Length',
    subtitle: 'm, km, cm, mm, mile, yd, ft, in',
    icon: Icons.straighten,
    color: Colors.indigo,
    units: lengthUnits.keys.toList(),
    convert: (v, f, t) => convertByFactor(v, f, t, lengthUnits),
  ),
  ConverterCategory(
    title: 'Weight',
    subtitle: 'kg, g, mg, lb, oz',
    icon: Icons.scale,
    color: Colors.teal,
    units: weightUnits.keys.toList(),
    convert: (v, f, t) => convertByFactor(v, f, t, weightUnits),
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

void runConversionAssertions() {
  assert((convertByFactor(1, 'km', 'm', lengthUnits) - 1000).abs() < 0.0001);
  assert((convertByFactor(1, 'mile', 'm', lengthUnits) - 1609.344).abs() < 0.0001);
  assert((convertByFactor(1, 'kg', 'g', weightUnits) - 1000).abs() < 0.0001);
  assert((convertByFactor(1, 'lb', 'kg', weightUnits) - 0.45359237).abs() < 0.0001);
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
  Widget build(BuildContext context) => MaterialApp(
        title: 'Unit Converter',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(colorScheme: ColorScheme.fromSeed(seedColor: Colors.indigo), useMaterial3: true),
        home: const HomePage(),
      );
}

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Unit Converters'), centerTitle: true),
        body: ListView.separated(
          padding: const EdgeInsets.all(16),
          itemCount: converterCategories.length,
          separatorBuilder: (_, _) => const SizedBox(height: 12),
          itemBuilder: (context, i) {
            final c = converterCategories[i];
            return Card(
              elevation: 2,
              clipBehavior: Clip.antiAlias,
              child: ListTile(
                contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                leading: CircleAvatar(
                  backgroundColor: c.color.withValues(alpha: 0.14),
                  foregroundColor: c.color,
                  child: Icon(c.icon),
                ),
                title: Text(c.title, style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600)),
                subtitle: Text(c.subtitle),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => Navigator.push(context, MaterialPageRoute<void>(builder: (_) => ConverterPage(category: c))),
              ),
            );
          },
        ),
      );
}

class ConverterPage extends StatefulWidget {
  const ConverterPage({super.key, required this.category});
  final ConverterCategory category;

  @override
  State<ConverterPage> createState() => _ConverterPageState();
}

class _ConverterPageState extends State<ConverterPage> {
  final _controller = TextEditingController(text: '1');
  late String _from = widget.category.units.first;
  late String _to = widget.category.units.length > 1 ? widget.category.units[1] : widget.category.units.first;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Widget _dropdown(String label, String value, ValueChanged<String?> onChanged) => InputDecorator(
        decoration: InputDecoration(
          labelText: label,
          border: const OutlineInputBorder(),
          contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
        ),
        child: DropdownButtonHideUnderline(
          child: DropdownButton<String>(
            value: value,
            isExpanded: true,
            items: widget.category.units.map((u) => DropdownMenuItem(value: u, child: Text(u))).toList(),
            onChanged: onChanged,
          ),
        ),
      );

  @override
  Widget build(BuildContext context) {
    final raw = _controller.text.trim();
    final value = double.tryParse(raw);
    final invalid = raw.isNotEmpty && value == null;
    final result = raw.isEmpty
        ? 'Enter a value to convert'
        : invalid
            ? 'Please enter a valid number'
            : '${formatResult(value!)} $_from = ${formatResult(widget.category.convert(value, _from, _to))} $_to';

    return Scaffold(
      appBar: AppBar(title: Text('${widget.category.title} Converter')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextField(
              controller: _controller,
              keyboardType: const TextInputType.numberWithOptions(decimal: true, signed: true),
              decoration: InputDecoration(
                labelText: 'Value in $_from',
                hintText: 'Enter a number (e.g. 12.5)',
                errorText: invalid ? 'Invalid number. Use digits only.' : null,
                border: const OutlineInputBorder(),
                prefixIcon: Icon(widget.category.icon),
                suffixIcon: raw.isNotEmpty
                    ? IconButton(tooltip: 'Clear input', icon: const Icon(Icons.clear), onPressed: () => setState(_controller.clear))
                    : null,
              ),
              onChanged: (_) => setState(() {}),
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                Expanded(child: _dropdown('From', _from, (u) => u != null ? setState(() => _from = u) : null)),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  child: IconButton.filledTonal(
                    tooltip: 'Swap units',
                    onPressed: () => setState(() { final t = _from; _from = _to; _to = t; }),
                    icon: const Icon(Icons.swap_horiz),
                  ),
                ),
                Expanded(child: _dropdown('To', _to, (u) => u != null ? setState(() => _to = u) : null)),
              ],
            ),
            const SizedBox(height: 28),
            Card(
              color: invalid ? Theme.of(context).colorScheme.errorContainer : widget.category.color.withValues(alpha: 0.1),
              elevation: 0,
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  children: [
                    Text('Result', style: Theme.of(context).textTheme.labelLarge),
                    const SizedBox(height: 8),
                    Text(
                      result,
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                            fontWeight: FontWeight.bold,
                            color: invalid ? Theme.of(context).colorScheme.onErrorContainer : null,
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
