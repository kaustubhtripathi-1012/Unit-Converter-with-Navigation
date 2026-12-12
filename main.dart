import 'package:flutter/material.dart';

// Units as data: factor to a base unit (metre / kilogram)
const length = {'m': 1.0, 'km': 1000.0, 'mile': 1609.344, 'cm': 0.01};
const weight = {'kg': 1.0, 'g': 0.001, 'lb': 0.45359237};

// Pure conversion functions
double convert(double v, String from, String to, Map<String, double> u) =>
    v * u[from]! / u[to]!;

double convertTemp(double v, String from, String to) {
  final c = from == 'F' ? (v - 32) * 5 / 9 : v;
  return to == 'F' ? c * 9 / 5 + 32 : c;
}

// Each category = title + units + conversion function
typedef Conv = double Function(double, String, String);
final cats = <(String, List<String>, Conv)>[
  ('Length', length.keys.toList(), (v, f, t) => convert(v, f, t, length)),
  ('Weight', weight.keys.toList(), (v, f, t) => convert(v, f, t, weight)),
  ('Temperature', ['C', 'F'], convertTemp),
];

const icons = [
  Icons.straighten,
  Icons.monitor_weight_outlined,
  Icons.thermostat,
];

String fmt(double v) => double.parse(v.toStringAsFixed(4)).toString();

void main() {
  bool near(double a, double b) => (a - b).abs() < 0.0001;
  final checks = {
    '1 km = 1000 m': near(convert(1, 'km', 'm', length), 1000),
    '1 mile = 1609.344 m': near(convert(1, 'mile', 'm', length), 1609.344),
    '1 kg = 1000 g': near(convert(1, 'kg', 'g', weight), 1000),
    '1 lb = 0.45359237 kg': near(convert(1, 'lb', 'kg', weight), 0.45359237),
    '100 C = 212 F': near(convertTemp(100, 'C', 'F'), 212),
    '212 F = 100 C': near(convertTemp(212, 'F', 'C'), 100),
  };
  checks.forEach((k, ok) {
    print('${ok ? 'PASS' : 'FAIL'}: $k');
    assert(ok, k);
  });
  runApp(
    MaterialApp(
      theme: ThemeData(colorSchemeSeed: Colors.indigo),
      home: const Home(),
    ),
  );
}

class Home extends StatelessWidget {
  const Home({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Converters')),
    body: ListView(
      children: [
        for (final (i, c) in cats.indexed)
          Card(
            margin: const EdgeInsets.fromLTRB(16, 12, 16, 0),
            child: ListTile(
              leading: Icon(icons[i]),
              title: Text(c.$1),
              subtitle: Text(c.$2.join(', ')),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => ConverterPage(c)),
              ),
            ),
          ),
      ],
    ),
  );
}

// One shared screen for every category
class ConverterPage extends StatefulWidget {
  final (String, List<String>, Conv) cat;
  const ConverterPage(this.cat, {super.key});

  @override
  State<ConverterPage> createState() => _ConverterPageState();
}

class _ConverterPageState extends State<ConverterPage> {
  final input = TextEditingController();
  late String from = widget.cat.$2[0], to = widget.cat.$2[1];

  Widget dropdown(String value, ValueChanged<String> onPick) => Expanded(
    child: DropdownButton<String>(
      value: value,
      isExpanded: true,
      items: [
        for (final u in widget.cat.$2)
          DropdownMenuItem(value: u, child: Text(u)),
      ],
      onChanged: (v) => setState(() => onPick(v!)),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final text = input.text.trim();
    final v = double.tryParse(text);
    final result = text.isEmpty
        ? 'Enter a number'
        : v == null
        ? '—'
        : '${fmt(v)} $from = ${fmt(widget.cat.$3(v, from, to))} $to';

    return Scaffold(
      appBar: AppBar(title: Text(widget.cat.$1)),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            TextField(
              controller: input,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
                signed: true,
              ),
              decoration: InputDecoration(
                labelText: 'Value',
                border: const OutlineInputBorder(),
                errorText: text.isNotEmpty && v == null
                    ? 'Not a valid number'
                    : null,
              ),
              onChanged: (_) => setState(() {}),
            ),
            Row(
              children: [
                dropdown(from, (u) => from = u),
                IconButton(
                  icon: const Icon(Icons.swap_horiz),
                  onPressed: () => setState(() {
                    final t = from;
                    from = to;
                    to = t;
                  }),
                ),
                dropdown(to, (u) => to = u),
              ],
            ),
            const SizedBox(height: 24),
            Text(result, style: const TextStyle(fontSize: 22)),
            const Spacer(),
            OutlinedButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Back to menu'),
            ),
          ],
        ),
      ),
    );
  }
}
