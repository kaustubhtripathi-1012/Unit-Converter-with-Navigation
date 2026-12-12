# Unit Converter with Navigation

A multi-screen Flutter unit converter app built with a home menu and a shared, data-driven `ConverterPage` supporting **Length**, **Weight**, and **Temperature** conversions.

## Features

- **Home Menu (`HomePage`)**: Three category cards (Length, Weight, Temperature) that navigate to the shared converter screen via `Navigator.push`.
- **Reusable Converter Screen (`ConverterPage`)**: Driven by `ConverterCategory` data (title, icon, color, units list, and conversion function) with automatic back navigation.
- **Unit Dropdowns & Swap Button**: Two `DropdownButton` selectors for `From` and `To` units plus a quick swap button (`Icons.swap_horiz`).
- **Base-Unit & Formula Conversions**:
  - **Length** (via meters): `m`, `km`, `cm`, `mm`, `mile`, `yd`, `ft`, `in`
  - **Weight** (via kilograms): `kg`, `g`, `mg`, `lb`, `oz`
  - **Temperature** (formula-based via Celsius): `°C`, `°F`, `K`
- **Input Validation & Formatting**: Displays a clear error hint on invalid numeric input and formats results rounded to at most 4 decimal places.
- **Built-in Assertions & Tests**: Startup assertions in `runConversionAssertions()` plus unit and widget tests in `test/widget_test.dart`.

## Running the App & Tests

```bash
flutter pub get
flutter test
flutter run
```
