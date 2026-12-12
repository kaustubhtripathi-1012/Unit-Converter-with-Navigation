# Unit Converter with Navigation

A multi-screen Flutter unit converter app in [`main.dart`](main.dart) featuring a `Home` menu and a shared, data-driven `ConverterPage` for **Length**, **Weight**, and **Temperature** conversions.

## Features

- **Home Menu (`Home`)**: Lists the three categories from `cats` (`Length`, `Weight`, `Temperature`) and navigates to `ConverterPage` via `Navigator.push`.
- **Shared Converter Screen (`ConverterPage`)**: Reused for all categories using a `(String, List<String>, Conv)` record, with both the `AppBar` back arrow and a `Back to menu` `OutlinedButton` (`Navigator.pop`).
- **Data-Driven Conversions**:
  - **Length (`length`)**: `m`, `km`, `mile`, `cm` converted through meters via `convert()`.
  - **Weight (`weight`)**: `kg`, `g`, `lb` converted through kilograms via `convert()`.
  - **Temperature (`convertTemp`)**: `C` and `F` converted using Fahrenheit/Celsius formulas.
- **UI Controls & Validation**:
  - Numeric `TextField` with invalid-input `errorText` (`'Not a valid number'`).
  - Two `DropdownButton<String>` selectors and a swap button (`Icons.swap_horiz`).
  - Output formatted with `fmt()` to up to 4 decimal places.
- **Startup Checks**: `main()` prints and asserts 6 conversion checks (`1 km = 1000 m`, `1 mile = 1609.344 m`, `1 kg = 1000 g`, `1 lb = 0.45359237 kg`, `100 C = 212 F`, `212 F = 100 C`) before launching the app.

## Screenshots

| Home | Length | Weight | Temperature |
| :---: | :---: | :---: | :---: |
| <img src="screenshots/HomePage.png" alt="Home Screen" width="200" /> | <img src="screenshots/Length.png" alt="Length Converter" width="200" /> | <img src="screenshots/Weight.png" alt="Weight Converter" width="200" /> | <img src="screenshots/Temperature.png" alt="Temperature Converter" width="200" /> |

## Running

Paste the contents of [`main.dart`](main.dart) into [DartPad](https://dartpad.dev) or run it inside a Flutter project.
