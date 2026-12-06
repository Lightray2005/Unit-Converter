import Foundation

// MARK: - Data model

// SWIFT: An `enum` lists a fixed set of cases. Unlike enums in C or Java, a
// Swift case can carry data with it, called "associated values". Here each
// case carries a Measurement.
//
// SWIFT: `Measurement<UnitLength>` is a GENERIC type: the part in angle
// brackets is a type parameter. Measurement<UnitLength> and
// Measurement<UnitMass> are therefore two different types, and the compiler
// will not let you mix them up. This is the core idea of the program: a length
// can never be used where a mass is expected.
enum Quantity {
    case length(Measurement<UnitLength>)
    case mass(Measurement<UnitMass>)
    case volume(Measurement<UnitVolume>)
    case temperature(Measurement<UnitTemperature>)
}

// The ways a conversion can fail.
//
// SWIFT: The names after the colon are PROTOCOLS (similar to interfaces in
// Java). `Error` lets values of this enum be thrown with `throw`.
// `CustomStringConvertible` means the type provides a `description` string,
// which Swift uses whenever the value is printed.
enum ConversionError: Error, CustomStringConvertible {
    case badNumber(String)
    case unknownUnit(String)
    case incompatible(from: String, to: String)   // associated values can have labels

    // SWIFT: A "computed property": it has no stored value; its body runs each
    // time `description` is read.
    var description: String {
        // SWIFT: `switch` must be EXHAUSTIVE, meaning every case must be
        // handled or the code will not compile. `let s` pulls the associated
        // value out of the case so we can use it.
        // SWIFT: "\(s)" is string interpolation: it inserts a value into a string.
        switch self {
        case .badNumber(let s):  return "'\(s)' is not a number"
        case .unknownUnit(let s): return "unknown unit '\(s)'"
        case .incompatible(let a, let b): return "cannot convert \(a) to \(b): different kinds of quantity"
        }
    }
}

// MARK: - Unit tables

// The unit symbols a user can type, grouped by dimension.
//
// SWIFT: `let` declares a constant; it can never be reassigned (`var` would
// declare a variable). `[String: UnitLength]` is a Dictionary type that maps
// String keys to UnitLength values.
// SWIFT: `.millimeters` is shorthand for `UnitLength.millimeters`. Swift infers
// the type from the declared dictionary type, so it can be left out.
let lengths: [String: UnitLength] = ["mm": .millimeters, "cm": .centimeters, "m": .meters,
                                     "km": .kilometers, "in": .inches, "ft": .feet, "mi": .miles]
let masses: [String: UnitMass] = ["g": .grams, "kg": .kilograms, "oz": .ounces, "lb": .pounds]
let volumes: [String: UnitVolume] = ["tsp": .teaspoons, "tbsp": .tablespoons, "cup": .cups,
                                     "floz": .fluidOunces, "ml": .milliliters, "l": .liters]
let temperatures: [String: UnitTemperature] = ["c": .celsius, "f": .fahrenheit, "k": .kelvin]

// MARK: - Parsing and converting

// Turns a number and a unit symbol (e.g. 2, "cup") into a typed Quantity.
//
// SWIFT: Function syntax is `func name(parameters) -> ReturnType`.
// The `_` before a parameter means callers don't write its label:
// `parse(2, "cup")` rather than `parse(value: 2, symbol: "cup")`.
// SWIFT: `throws` marks a function that can fail with an error. Callers must
// write `try` in front of the call, so a possible failure is always visible.
func parse(_ value: Double, _ symbol: String) throws -> Quantity {
    let s = symbol.lowercased()
    // SWIFT: A dictionary lookup returns an OPTIONAL: either a value or `nil`
    // (no value). `if let u = ...` runs the block only if a value was found,
    // and names that value `u`. Swift has no null-pointer crashes from this,
    // because you must unwrap an optional before you can use it.
    if let u = lengths[s] { return .length(Measurement(value: value, unit: u)) }
    if let u = masses[s] { return .mass(Measurement(value: value, unit: u)) }
    if let u = volumes[s] { return .volume(Measurement(value: value, unit: u)) }
    if let u = temperatures[s] { return .temperature(Measurement(value: value, unit: u)) }
    throw ConversionError.unknownUnit(symbol)
}

// Converts a measurement to another unit OF THE SAME KIND.
//
// SWIFT: `<D: Dimension>` makes this a GENERIC function. D is a placeholder
// for a type, and `: Dimension` is a constraint: D must be a unit type such as
// UnitLength or UnitMass. Because the measurement, the table and the result
// all use the same D, the compiler guarantees that a length is only ever
// converted to another length. There is no way to write a call that turns a
// length into grams.
func convert<D: Dimension>(_ m: Measurement<D>, to symbol: String, using table: [String: D]) throws -> Measurement<D> {
    // SWIFT: `guard ... else` checks a condition up front. If it fails, the
    // `else` block must leave the function (here by throwing). If it
    // succeeds, `target` can be used for the rest of the function.
    guard let target = table[symbol.lowercased()] else {
        // If the symbol isn't a unit at all, parse() throws "unknown unit".
        // SWIFT: `_ =` means "ignore the result"; we only want the error check.
        _ = try parse(0, symbol)
        // Otherwise it is a real unit, just of a different kind (e.g. ft -> g).
        throw ConversionError.incompatible(from: m.unit.symbol, to: symbol)
    }
    return m.converted(to: target)   // Foundation does the actual arithmetic
}

// Formats a measurement as text with two decimals, e.g. "480.00 mL".
// SWIFT: A function whose body is a single expression returns that
// expression automatically, so no `return` keyword is needed.
func format<D: Dimension>(_ m: Measurement<D>) -> String {
    "\(String(format: "%.2f", m.value)) \(m.unit.symbol)"
}

// Converts a Quantity (whose kind is only known at runtime) to a unit symbol.
//
// SWIFT: This function has the same name as the generic convert above, but
// different parameter labels and types. Swift picks the right one at compile
// time. This is called OVERLOADING.
// The switch unwraps the enum to get the typed Measurement, then hands it to
// the generic function together with the matching unit table.
func convert(_ q: Quantity, to symbol: String) throws -> String {
    switch q {
    case .length(let m):      return format(try convert(m, to: symbol, using: lengths))
    case .mass(let m):        return format(try convert(m, to: symbol, using: masses))
    case .volume(let m):      return format(try convert(m, to: symbol, using: volumes))
    case .temperature(let m): return format(try convert(m, to: symbol, using: temperatures))
    }
}

// MARK: - Recipe helpers

// Scales an ingredient amount, e.g. by 2 to double a recipe.
//
// SWIFT: `by factor` gives the parameter two names. Callers use the outside
// label `by`, so the call reads like English: scaled(q, by: 2). Inside the
// function, the parameter is called `factor`.
// SWIFT: `m * factor` works because Foundation defines the `*` operator for a
// Measurement times a Double (operator overloading). The result keeps its unit
// type.
func scaled(_ q: Quantity, by factor: Double) -> Quantity {
    switch q {
    case .length(let m): return .length(m * factor)
    case .mass(let m):   return .mass(m * factor)
    case .volume(let m): return .volume(m * factor)
    case .temperature:   return q   // doubling a recipe does not double the oven temperature
    }
}

// Converts any quantity to the metric unit a cook would use.
// SWIFT: `.centimeters` here is inferred as UnitLength.centimeters, because
// `m` is a Measurement<UnitLength> in that case. Writing `.grams` in the
// length case would be a compile error.
func metric(_ q: Quantity) -> String {
    switch q {
    case .length(let m):      return format(m.converted(to: .centimeters))
    case .mass(let m):        return format(m.converted(to: .grams))
    case .volume(let m):      return format(m.converted(to: .milliliters))
    case .temperature(let m): return format(m.converted(to: .celsius))
    }
}

// MARK: - Demo

// Runs when the program is started with no arguments.
func demo() throws {
    print("Recipe card: US cookie recipe, doubled and converted to metric")

    // SWIFT: `[(String, Quantity)]` is an array of TUPLES. A tuple groups
    // several values together without declaring a new type.
    let recipe: [(String, Quantity)] = [
        ("flour", try parse(2.25, "cup")), ("butter", try parse(8, "oz")),
        ("vanilla", try parse(1, "tsp")), ("dough thickness", try parse(0.5, "in")),
        ("oven", try parse(375, "f")),
    ]

    // SWIFT: `for (name, q) in recipe` loops over the array and splits each
    // tuple into two named constants. `padding` (from Foundation) pads the
    // name with spaces so the amounts line up in a column.
    for (name, q) in recipe {
        print("  \(name.padding(toLength: 16, withPad: " ", startingAt: 0)) \(metric(scaled(q, by: 2)))")
    }

    // Adding two volumes in DIFFERENT units is allowed, because both have the
    // same type, Measurement<UnitVolume>. Foundation converts them for us.
    let liquid = Measurement(value: 1, unit: UnitVolume.cups) + Measurement(value: 3, unit: UnitVolume.tablespoons)
    print("  total liquid     \(format(liquid.converted(to: .milliliters)))")

    // COMPILE-TIME SAFETY: if you uncomment the next line, the program will
    // not compile. It tries to add a mass to a volume, and the types
    // Measurement<UnitVolume> and Measurement<UnitMass> don't match. In a
    // language that stores units as plain numbers, this would silently produce
    // a wrong answer.
    // let bad = liquid + Measurement(value: 8, unit: UnitMass.ounces)

    // SWIFT: "\n" is a newline. `try` inside the string interpolation is
    // allowed because demo() itself is marked `throws`.
    print("\nEngineering: 12 ft beam = \(try convert(parse(12, "ft"), to: "m"))")
}

// MARK: - Program entry point

// SWIFT: In a file named main.swift, code outside any function runs top to
// bottom when the program starts, so no `main()` function is needed.
//
// SWIFT: `CommandLine.arguments` is an array of the words typed on the command
// line; the first one is the program's own name, which `dropFirst()` removes.
// `filter { ... }` keeps only the elements for which the CLOSURE (an inline,
// unnamed function) returns true. `$0` is shorthand for the closure's first
// argument. Here we drop the optional word "to", so that "2 cup to ml"
// becomes ["2", "cup", "ml"].
let args = CommandLine.arguments.dropFirst().filter { $0.lowercased() != "to" }

// SWIFT: `do { ... } catch { ... }` handles errors. If any `try` inside the
// `do` block throws, execution jumps to `catch`, where the error is available
// as a constant named `error`.
do {
    if args.isEmpty {
        try demo()
    } else if args.count == 3 {
        // SWIFT: `Double(args[0])` returns an optional, which is nil if the
        // text isn't a number. `guard let` unwraps it or throws an error.
        guard let value = Double(args[0]) else { throw ConversionError.badNumber(args[0]) }
        print(try convert(parse(value, args[1]), to: args[2]))
    } else {
        print("usage: UnitConverter <value> <unit> to <unit>   (e.g. 2 cup to ml)")
    }
} catch {
    // Print the error to standard error (not standard output), and exit with
    // status 1 so scripts can tell that the program failed.
    FileHandle.standardError.write(Data("error: \(error)\n".utf8))
    exit(1)
}
