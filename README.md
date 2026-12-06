# Unit-Converter

This is our unit-converter project to demonstrate our understanding of Swift and to meet this desire: Reliable Unit Conversion in STEM fields, safe against errors.

The program converts lengths, masses, volumes and temperatures. It uses Swift's type system (`Measurement<UnitLength>`, `Measurement<UnitMass>`, and so on) so that a value of one kind of quantity can never be mixed up with another. For example, trying to add a mass to a volume is a compile error, and converting feet to grams is rejected with a clear error message.

## Project structure

```
Unit-Converter/
├── Package.swift                     # Swift Package Manager manifest
├── README.md
└── Sources/
    └── UnitConverter/
        └── main.swift                # All program code
```

## 1. Installing the required compiler

The project needs **Swift 5.9 or newer** (the manifest declares `swift-tools-version:5.9`).

**macOS**

Install either Xcode from the Mac App Store, or only the Command Line Tools:

```bash
xcode-select --install
```

**Linux**

Download and install the Swift toolchain for your distribution from <https://www.swift.org/install/linux/> (the recommended way is the `swiftly` installer shown on that page).

**Windows**

Follow the instructions at <https://www.swift.org/install/windows/> (for example, `winget install --id Swift.Toolchain`, plus the Visual Studio build tools listed on that page).

**Check the installation**

```bash
swift --version
```

This should print a version of 5.9 or higher.

## 2. Installing dependencies

There are **no third-party dependencies**. `Package.swift` lists no external packages. The program only uses `Foundation`, which ships with the Swift toolchain on every platform. Nothing else needs to be installed.

## 3. Compiling the program

Get the code and move into the project folder (the folder that contains `Package.swift`):

```bash
git clone https://github.com/Lightray2005/Unit-Converter_1.git
cd Unit-Converter_1
```

Build it with Swift Package Manager:

```bash
swift build
```

The compiled program is placed in `.build/debug/UnitConverter`.

## 4. Running the program

### Demo mode (no arguments)

```bash
swift run UnitConverter
```

This prints a recipe card: a US cookie recipe that is doubled and converted to metric (the oven temperature is converted but not doubled), followed by an engineering example. Expected output:

```
Recipe card: US cookie recipe, doubled and converted to metric
  flour            1080.00 mL
  butter           453.59 g
  vanilla          9.86 mL
  dough thickness  2.54 cm
  oven             190.56 °C
  total liquid     284.36 mL

Engineering: 12 ft beam = 3.66 m
```

### Converting a single value

```bash
swift run UnitConverter <value> <unit> to <unit>
```

The word `to` is optional, and unit names are not case sensitive. Results are printed with two decimal places.

| Command | Output |
|---|---|
| `swift run UnitConverter 2 cup to ml` | `480.00 mL` |
| `swift run UnitConverter 100 c to f` | `212.00 °F` |
| `swift run UnitConverter 5 km to mi` | `3.11 mi` |
| `swift run UnitConverter 12 ft to m` | `3.66 m` |
| `swift run UnitConverter 16 oz to g` | `453.59 g` |

You can also run the compiled program directly after `swift build`, for example `.build/debug/UnitConverter 2 cup to ml`.

Note: `cup` uses Foundation's metric cup (240 mL), not the US customary cup (about 236.6 mL).

### Supported units

| Kind | Units you can type |
|---|---|
| Length | `mm`, `cm`, `m`, `km`, `in`, `ft`, `mi` |
| Mass | `g`, `kg`, `oz`, `lb` |
| Volume | `tsp`, `tbsp`, `cup`, `floz`, `ml`, `l` |
| Temperature | `c`, `f`, `k` |

### Error handling

Invalid input prints a message to standard error and exits with status 1:

| Command | Output |
|---|---|
| `swift run UnitConverter 12 ft to g` | `error: cannot convert ft to g: different kinds of quantity` |
| `swift run UnitConverter 2 cup to xyz` | `error: unknown unit 'xyz'` |
| `swift run UnitConverter abc cup to ml` | `error: 'abc' is not a number` |

Giving the wrong number of arguments prints the usage line:

```
usage: UnitConverter <value> <unit> to <unit>   (e.g. 2 cup to ml)
```

## Reproducing the results

1. Install Swift 5.9 or newer (section 1) and check it with `swift --version`.
2. Clone the repository and `cd` into it (section 3).
3. Run `swift build`.
4. Run `swift run UnitConverter` and compare with the demo output above.
5. Run the example commands in section 4 and compare with the tables.
