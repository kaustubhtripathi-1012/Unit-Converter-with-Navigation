import 'package:flutter/material.dart';

const lengthUnits = {'m': 1.0, 'km': 1000.0, 'mile': 1609.344, 'cm': 0.01};
const weightUnits = {'kg': 1.0, 'g': 0.001, 'lb': 0.45359237};
const tempUnits = ['°C', '°F', 'K'];

double convert(double value, String from, String to, Map<String, double> units) =>
    (value * units[from]!) / units[to]!;

double convertTemp(double value, String from, String to) {
  if (from == to) return value;
  final c = from == '°C' ? value : (from == '°F' ? (value - 32) * 5 / 9 : value - 273.15);
  return to == '°C' ? c : (to == '°F' ? c * 9 / 5 + 32 : c + 273.15);
}

void main() {
  final kmToM = convert(1, 'km', 'm', lengthUnits);
  final kgToG = convert(1, 'kg', 'g', weightUnits);
  final cToF = convertTemp(100, '°C', '°F');
  assert((kmToM - 1000).abs() < 0.0001);
  assert((kgToG - 1000).abs() < 0.0001);
  assert((cToF - 212).abs() < 0.0001);
  debugPrint('1 km = ${kmToM.toStringAsFixed(0)} m');
  debugPrint('1 kg = ${kgToG.toStringAsFixed(0)} g');
  debugPrint('100 °C = ${cToF.toStringAsFixed(0)} °F');
  runApp(const MaterialApp(debugShowCheckedModeBanner: false, home: HomePage()));
}

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    final items = [
      ('Length', Icons.straighten, lengthUnits.keys.toList(), lengthUnits),
      ('Weight', Icons.scale, weightUnits.keys.toList(), weightUnits),
      ('Temperature', Icons.thermostat, tempUnits, null),
    ];
    return Scaffold(
      appBar: AppBar(title: const Text('Converters')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          for (final (title, icon, units, factors) in items)
            Card(
              child: ListTile(
                leading: Icon(icon),
                title: Text(title),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute<void>(
                    builder: (_) => ConverterPage(title: title, units: units, factors: factors),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class ConverterPage extends StatefulWidget {
  const ConverterPage({super.key, required this.title, required this.units, this.factors});
  final String title;
  final List<String> units;
  final Map<String, double>? factors;

  @override
  State<ConverterPage> createState() => _ConverterPageState();
}

class _ConverterPageState extends State<ConverterPage> {
  final _controller = TextEditingController(text: '1');
  late String _from = widget.units.first;
  late String _to = widget.units[1];

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final value = double.tryParse(_controller.text.trim());
    final isInvalid = _controller.text.trim().isNotEmpty && value == null;
    final resultText = _controller.text.trim().isEmpty
        ? 'Enter a number'
        : isInvalid
            ? 'Please enter a valid number'
            : '${value!.toStringAsFixed(4)} $_from = '
                '${(widget.factors != null ? convert(value, _from, _to, widget.factors!) : convertTemp(value, _from, _to)).toStringAsFixed(4)} $_to';

    return Scaffold(
      appBar: AppBar(title: Text('${widget.title} Converter')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextField(
              controller: _controller,
              keyboardType: const TextInputType.numberWithOptions(decimal: true, signed: true),
              decoration: InputDecoration(
                labelText: 'Value',
                hintText: 'Enter a number',
                errorText: isInvalid ? 'Invalid number' : null,
                border: const OutlineInputBorder(),
              ),
              onChanged: (_) => setState(() {}),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: DropdownButton<String>(
                    value: _from,
                    isExpanded: true,
                    items: widget.units.map((u) => DropdownMenuItem(value: u, child: Text(u))).toList(),
                    onChanged: (v) => v != null ? setState(() => _from = v) : null,
                  ),
                ),
                IconButton(
                  tooltip: 'Swap units',
                  icon: const Icon(Icons.swap_horiz),
                  onPressed: () => setState(() {
                    final temp = _from;
                    _from = _to;
                    _to = temp;
                  }),
                ),
                Expanded(
                  child: DropdownButton<String>(
                    value: _to,
                    isExpanded: true,
                    items: widget.units.map((u) => DropdownMenuItem(value: u, child: Text(u))).toList(),
                    onChanged: (v) => v != null ? setState(() => _to = v) : null,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            Text(resultText, textAlign: TextAlign.center, style: Theme.of(context).textTheme.headlineSmall),
          ],
        ),
      ),
    );
  }
}
