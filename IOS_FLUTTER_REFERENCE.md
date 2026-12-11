# SwiftUI Reference for a Flutter Developer

A practical review guide for your first native iOS project: **LOTRConverter**.
The goal is to understand how this app works and connect each idea to Flutter knowledge you already have.

This guide describes the current source. Swift excerpts are either project code or explicitly simplified examples. Dart examples are learning equivalents, not a Flutter implementation included in this repository. Unless shown, assume Swift examples import `SwiftUI` and Flutter examples import `package:flutter/material.dart`. Fragments belong inside the surrounding view or state class described in the text.

## Reading order and project map

First read sections 1–4 to understand the language and UI. Spend the most time on sections 5–7: state ownership, focus, and sheets explain most of this app's behavior. Then review the model, collections, platform features, and walkthroughs.

- [1. App entry and scenes](#1-app-entry-and-scenes)
- [2. Swift essentials through Dart](#2-swift-essentials-through-dart)
- [3. Declarative UI and reusable views](#3-declarative-ui-and-reusable-views)
- [4. Layout, styling, and modifier order](#4-layout-styling-and-modifier-order)
- [5. State ownership, bindings, and callbacks](#5-state-ownership-bindings-and-callbacks)
- [6. Text input, focus, and change observation](#6-text-input-focus-and-change-observation)
- [7. Sheets, environment, and dismissal](#7-sheets-environment-and-dismissal)
- [8. Currency model and conversion](#8-currency-model-and-conversion)
- [9. Grids and stable identity](#9-grids-and-stable-identity)
- [10. Assets and SF Symbols](#10-assets-and-sf-symbols)
- [11. Tasks, TipKit, and symbol effects](#11-tasks-tipkit-and-symbol-effects)
- [12. Previews and experimental views](#12-previews-and-experimental-views)
- [13. Follow the complete app flows](#13-follow-the-complete-app-flows)
- [14. Limitations and review checklist](#14-limitations-and-review-checklist)

The app starts in [LOTRConverterApp.swift](LOTRConverter/LOTRConverterApp.swift), which displays [ContentView.swift](LOTRConverter/ContentView.swift).

- `ContentView` builds the main screen, owns keyboard focus, and presents `ExchangeInfo` from the information button.
- `CurrencyConversionSection` owns the two amounts, the selected currencies, and the currency selector sheet.
- `CurrencyAmountView` is reused for each amount field and tappable currency heading.
- `SelectedCurrency` displays two `IconGrid` views; each grid reuses `CurrencyIcon`.
- `ExchangeInfo` displays explanatory text and reusable `ExchangeRate` rows.
- `CurrencyEnum.swift` defines the `Currency` model and conversion method.
- `CurrencyTip` defines the TipKit teaching message.
- `TestView.swift` contains experiments and previews. It is outside the main app flow and is not an automated test suite.

## 1. App entry and scenes

**Purpose:** Understand where execution enters the app and where the first screen comes from.

### In this project: SwiftUI

```swift
@main
struct LOTRConverterApp: App {
    var body: some Scene {
        WindowGroup {
            ContentView()
        }
    }
}
```

`@main` identifies the app's entry type. Conforming to `App` supplies the SwiftUI app structure. Its `body` describes scenes; a scene represents a system-managed part of the app's UI. `WindowGroup` supplies the root view hierarchy for its windows. Here that root is `ContentView`. Window groups can support multiple windows on supported platforms with appropriate app configuration; this declaration alone does not prove this app enables that behavior. See [Apple: WindowGroup](https://developer.apple.com/documentation/swiftui/windowgroup).

### Flutter equivalent

```dart
void main() {
  runApp(const LOTRConverterApp());
}

class LOTRConverterApp extends StatelessWidget {
  const LOTRConverterApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(home: ContentView());
  }
}
```

`ContentView` above stands for a Flutter widget you would implement. The entry role of `@main` is comparable to `main()` plus `runApp()`. `WindowGroup` manages native scenes/windows; it is not a direct equivalent of `MaterialApp`, which also provides Material theme and navigation infrastructure.

**Common mistake:** Looking for a `main()` function or assuming that every new screen needs another scene. This app presents its additional screens as sheets.

**Review:** Which type is the entry point? Why does the app's `body` return `some Scene`, while a screen returns `some View`?

## 2. Swift essentials through Dart

**Purpose:** Read the syntax used in the app without needing to learn the entire Swift language first.

### Structs, protocols, and constants

```swift
struct ExchangeRate: View {
    let leftImage: ImageResource
    let rightImage: ImageResource
    let text: String

    var body: some View {
        Text(text) // Simplified UI for this example.
    }
}
```

- `struct` defines a value type. Swift structs and enums have value semantics; ordinary Dart class instances have reference semantics. An immutable Flutter widget is a useful UI analogy, but it is still a Dart object. See [Swift: Structures and Classes](https://docs.swift.org/swift-book/documentation/the-swift-programming-language/classesandstructures/).
- `: View` means protocol conformance. A protocol specifies requirements; a Dart `interface`/`implements` relationship is a useful language comparison. Flutter widgets normally **extend** a widget base class instead.
- Swift `let` prevents reassignment, much like Dart `final`. It is not Dart's compile-time `const`.
- Swift `var` allows changes. `@State var` adds SwiftUI-managed behavior; plain `var` alone does not make the UI reactive.
- `self` refers to the current instance, like Dart `this`.

### Computed properties and getters

The project computes a name from a currency rather than storing a second independently editable value:

```swift
var name: String {
    switch self {
    case .copperPenny: "Copper Penny"
    case .silverPenny: "Silver Penny"
    case .silverPiece: "Silver Peice"
    case .goldPenny: "Gold Penny"
    case .goldPiece: "Gold Peice"
    }
}
```

The `Peice` spelling above is the current source spelling. The getter has no parameters and derives a value when read. Swift can infer the enum type for `.goldPiece` from context. This single-expression `switch` returns the selected string.

In Dart, an enhanced enum can have a getter with the same purpose:

```dart
String get displayName => switch (this) {
  Currency.copperPenny => 'Copper Penny',
  Currency.silverPenny => 'Silver Penny',
  Currency.silverPiece => 'Silver Piece',
  Currency.goldPenny => 'Gold Penny',
  Currency.goldPiece => 'Gold Piece',
};
```

### Optionals and early returns

From `Currency.convert`:

```swift
guard let doubleAmount = Double(amountString) else {
    return ""
}
```

`Double(amountString)` can fail and returns `Double?`. `guard let` unwraps a successful result and exits early on failure. Swift uses `nil` for absence. Compare with Dart's nullable type and promotion:

```dart
final doubleAmount = double.tryParse(amountString);
if (doubleAmount == null) return '';
// doubleAmount can now be used as a non-null double.
```

The project also uses `Text?` and `Image?` for optional TipKit content. See [Swift: The Basics](https://docs.swift.org/swift-book/documentation/the-swift-programming-language/thebasics/) and [Dart: Null safety](https://dart.dev/null-safety).

### Functions, labels, and closures

```swift
func convert(_ amountString: String, to currency: Currency) -> String
```

This is a signature excerpt, not a complete function. `_` removes the external label for the first argument; `to` is the caller-facing label for the second; `currency` is its internal parameter name:

```swift
let result = Currency.silverPiece.convert("16", to: .goldPiece)
```

A Dart signature could be `String convert(String amountString, {required Currency to})`. Swift argument labels are not Dart optional named parameters: a label by itself does not make an argument optional. See [Dart: Functions](https://dart.dev/language/functions).

In `CurrencyAmountView`, `onCurrencyTap: () -> Void` is a function value taking no arguments and returning no result. The Flutter spelling is `VoidCallback` or `void Function()`:

```swift
Button("Done") { dismiss() }
```

```dart
TextButton(
  onPressed: () => Navigator.of(context).pop(),
  child: const Text('Done'),
)
```

The braces after Swift's `Button` are a trailing closure. They provide work to run later when the button is activated.

### What does `some View` mean?

`var body: some View` is a computed property with an opaque result type. The compiler knows its concrete view type; callers use the `View` interface without spelling that often complex type. It does not mean `dynamic` or “any unrelated view type at runtime.” SwiftUI's view-building machinery can represent conditional branches inside one composed type. Flutter commonly declares `Widget build(...)` using its base widget type; that is a practical comparison, not the same type-system mechanism. See [Swift: Opaque Types](https://docs.swift.org/swift-book/documentation/the-swift-programming-language/opaquetypes/).

**Common mistakes:** Treating structs as reference objects, equating `let` with `const`, force-unwrapping failed parsing, or assuming argument labels behave exactly like Dart named arguments.

**Review:** What is the difference between a stored property and a getter? What does `_` change at a call site? Why can parsing return `nil`?

## 3. Declarative UI and reusable views

**Purpose:** Describe the UI from current data, then extract repeated pieces into small views.

### In this project: SwiftUI

`ExchangeRate`, `CurrencyIcon`, and `CurrencyAmountView` are reusable view structs. Their inputs describe what they display; `body` composes the result:

```swift
// Inside a SwiftUI body:
ExchangeRate(
    leftImage: .goldpiece,
    rightImage: .goldpenny,
    text: "1 Gold Piece = 4 Gold Pennies"
)
```

A type conforming to `View` supplies its UI through `body`. Modifiers create adjusted views. Keep calculations with side effects, such as changing amounts, out of `body`; evaluating the UI description should not itself trigger another state update. See [Apple: View](https://developer.apple.com/documentation/swiftui/view).

### Flutter equivalent

```dart
class ExchangeRate extends StatelessWidget {
  const ExchangeRate({required this.text, super.key});
  final String text;

  @override
  Widget build(BuildContext context) => Text(text);
}
```

Both approaches describe UI from inputs and state. Flutter rebuilds widget descriptions; SwiftUI reevaluates view descriptions as needed. Neither means every update recreates every underlying platform or rendering object. See [Flutter: Declarative UI](https://docs.flutter.dev/flutter-for/declarative).

SwiftUI can recreate view struct values while keeping their managed state for the same view identity. Do not store something in a plain view property and assume it has the lifetime of Flutter's separate `State` object.

**Common mistake:** Performing initialization, expensive work, or state mutation every time `body` is evaluated. Extract reusable views by responsibility, as the app already does for amount fields and exchange-rate rows.

**Review:** What inputs make `ExchangeRate` reusable? Which component owns the displayed amount, and which component only edits it?

## 4. Layout, styling, and modifier order

**Purpose:** Build the screen using SwiftUI containers and understand how styling changes layout.

### In this project: SwiftUI

- `VStack` arranges children vertically, like Flutter `Column`.
- `HStack` arranges them horizontally, like `Row`.
- `ZStack` layers children, like `Stack`. `ContentView` places the background behind the content.
- `Spacer()` takes available space along a stack's main axis, similar to Flutter `Spacer` inside a `Flex` layout.

SwiftUI layout uses parent size proposals and child size responses. Flutter uses constraints passed down the tree. These are related ideas, but they have different rules; translating a `Row` into an `HStack` does not guarantee the same sizing. See [Apple: Laying out a simple view](https://developer.apple.com/documentation/swiftui/laying-out-a-simple-view) and [Flutter: Understanding constraints](https://docs.flutter.dev/ui/layout/constraints).

From `CurrencyConversionSection`:

```swift
// Applied to the HStack containing both amount fields:
.padding()
.padding(.horizontal, 8)
.background(.black.opacity(0.5))
.clipShape(.capsule)
```

Padding is applied before the background, so the background covers the padded area. Clipping then gives that result a capsule shape. An approximate Flutter wrapper structure is:

```dart
ClipRRect(
  borderRadius: BorderRadius.circular(100), // Approximate capsule.
  child: ColoredBox(
    color: Colors.black.withValues(alpha: 0.5),
    child: Padding(
      padding: const EdgeInsets.all(16), // Illustrative spacing.
      child: Row(children: [/* amount fields and equals icon */]),
    ),
  ),
)
```

SwiftUI's default `.padding()` is not a promise of Flutter's `16` on every platform. Match the intended layout, not just numbers.

### Modifier order is meaningful

```swift
Text("Gold").padding(12).background(.brown)
Text("Gold").background(.brown).padding(12)
```

The first background includes the padding; the second background sits behind the text with padding outside it. In Flutter, compare placing a `Padding` inside a colored container versus outside it. Read a SwiftUI chain from the original view outward as modifiers are applied.

Other patterns in this app:

- `.frame(width: 100, height: 100)` gives `CurrencyIcon` a fixed layout frame; compare with `SizedBox`. A frame does not automatically clip overflowing content.
- `.frame(maxWidth: .infinity)` lets the currency label expand within offered width; it does not create infinite screen width or exactly duplicate `Expanded`.
- `.overlay(...)` draws the selection border over an icon; compare with a foreground decoration or layered child in Flutter.
- `.font(...)`, `.foregroundStyle(...)`, and `.tint(...)` configure text/foreground/control appearance. Flutter often puts these in widget parameters or theme data.
- Background images use `.ignoresSafeArea()`. Flutter commonly places a background outside a `SafeArea` and puts interactive content inside it.
- `Image(...).resizable().scaledToFit().frame(height: 33)` preserves the currency image's aspect ratio inside the proposed area; compare with `Image.asset(..., height: 33, fit: BoxFit.contain)`.

**Common mistakes:** Assuming a frame clips, ignoring modifier order, or making all content ignore safe areas just because the background should reach the screen edges.

**Review:** Why does padding change a background's size? Where is a fixed frame used in this app? How would you preserve an image's aspect ratio in both frameworks?

## 5. State ownership, bindings, and callbacks

**Purpose:** Keep one source of truth and allow children to edit it intentionally.

### In this project: SwiftUI

`CurrencyConversionSection` owns amounts and currencies:

```swift
@State var leftAmount = ""
@State var rightAmount = ""
@State var leftCurrency: Currency = .silverPiece
@State var rightCurrency: Currency = .goldPiece
```

`@State` gives SwiftUI responsibility for storing a value and updating dependent UI when it changes. The usual declaration style for locally owned state is `@State private var`; the project currently omits `private`. State belongs to a view's identity: recomputing `body` is not a reset, but removing/replacing the identity can reset its storage. See [Apple: State](https://developer.apple.com/documentation/swiftui/state).

`CurrencyAmountView` receives access to its parent's amount:

```swift
@Binding var amount: String

// Inside its body:
TextField("Amount", text: $amount)
```

The parent passes `amount: $leftAmount`. `leftAmount` reads the string; `$leftAmount` supplies a `Binding<String>`. A binding is read/write access to another source of truth, not a second stored copy. `$amount` forwards that access to the text field. See [Apple: Binding](https://developer.apple.com/documentation/swiftui/binding).

Ownership in this app:

- `ContentView` owns the information-sheet flag and both focus values.
- `CurrencyConversionSection` owns amounts, currencies, and the selector-sheet flag.
- `CurrencyAmountView` receives an amount binding, focus binding, display values, and a tap callback.
- `SelectedCurrency` and `IconGrid` forward bindings to the currencies owned by the conversion section.

### Flutter equivalent

Flutter commonly expresses child editing as a value and callback. Here is a complete small comparison:

```dart
class CurrencyChoice extends StatelessWidget {
  const CurrencyChoice({
    required this.value,
    required this.onChanged,
    super.key,
  });

  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return Switch(value: value, onChanged: onChanged);
  }
}

// Inside a parent's State:
bool selected = false;

Widget buildChoice() => CurrencyChoice(
  value: selected,
  onChanged: (value) => setState(() => selected = value),
);
```

The comparable SwiftUI child would receive `@Binding var selected: Bool` and use `Toggle("Selected", isOn: $selected)`. SwiftUI has no need for a manual `setState` around these `@State` assignments. Bindings and Flutter value/callback pairs solve similar data-flow needs, using different APIs.

Use a callback for an **event**, as this app does with `onCurrencyTap()`. The amount view reports the tap; the parent decides to present the selector. Use plain values for display-only inputs such as `currencyName` and `currencyImage`.

**Common mistakes:** Giving a child its own `@State` copy when it should edit the parent's value, assuming `$` always means an ordinary `Binding` for every wrapper, or moving sheet ownership into a reusable display component.

**Review:** Who owns `leftCurrency`? What does `$leftAmount` pass? Why is `onCurrencyTap` a callback rather than an amount binding?

## 6. Text input, focus, and change observation

**Purpose:** Convert the amount the user is editing without repeatedly converting the calculated output back.

### In this project: SwiftUI

`ContentView` declares the focus state. The section and amount view receive it as `@FocusState.Binding`, which is a specialized focus binding, not ordinary `@Binding<Bool>`:

```swift
// Owner; explicit Bool annotations added for clarity:
@FocusState var leftTyping: Bool
@FocusState var rightTyping: Bool

// CurrencyAmountView:
@FocusState.Binding var isTyping: Bool

// Inside CurrencyAmountView.body:
TextField("Amount", text: $amount)
    .focused($isTyping)
    .keyboardType(.decimalPad)
```

Focus values track which attached field has focus; the variable name `isTyping` does not mean “a key was just pressed.” Setting both owner values to `false`, as the background tap handler does, removes focus and dismisses the keyboard. See [Apple: FocusState](https://developer.apple.com/documentation/swiftui/focusstate).

The conversion section observes the amount value:

```swift
.onChange(of: leftAmount) {
    if leftTyping {
        rightAmount = leftCurrency.convert(leftAmount, to: rightCurrency)
    }
}
```

The right side has the mirrored observer. `.onChange` observes value changes, including programmatic assignments, rather than only keyboard input. With the left field focused, a left edit updates the right amount. The right observer may then run, but its `rightTyping` condition is false, so it does not write back to the left. This prevents conversion feedback during normal single-field editing and avoids needless round-trip rounding.

### Flutter equivalent

Use controllers for programmatic field updates and `FocusNode`s for focus. Inside a Flutter `State` class, with a conversion helper/model available:

```dart
final leftController = TextEditingController();
final rightController = TextEditingController();
final leftFocus = FocusNode();
final rightFocus = FocusNode();

Widget buildLeftField() => TextField(
  controller: leftController,
  focusNode: leftFocus,
  keyboardType: const TextInputType.numberWithOptions(decimal: true),
  onChanged: (text) {
    if (leftFocus.hasFocus) {
      rightController.text = leftCurrency.convert(text, to: rightCurrency);
    }
  },
);

@override
void dispose() {
  leftController.dispose();
  rightController.dispose();
  leftFocus.dispose();
  rightFocus.dispose();
  super.dispose();
}
```

Dismiss Flutter's keyboard with `FocusScope.of(context).unfocus()`. Unlike SwiftUI `.onChange`, Flutter `TextField.onChanged` is for user text edits; assigning `controller.text` does not call it. Controller listeners do observe programmatic changes and need care to avoid feedback loops. See [Flutter: TextEditingController](https://api.flutter.dev/flutter/widgets/TextEditingController-class.html) and [TextField.onChanged](https://api.flutter.dev/flutter/material/TextField/onChanged.html).

**Common mistakes:** Treating a decimal keyboard as validation, equating focus with active typing, adding two unguarded observers, or allocating Flutter controllers inside `build()`.

**Review:** What stops the right field from converting a calculated value back? How does `.onChange` differ from Flutter `onChanged`? Why does the app need focus access at the screen level?

## 7. Sheets, environment, and dismissal

**Purpose:** Present another view and let it dismiss itself using its presentation context.

### In this project: SwiftUI

The conversion section presents the selector declaratively:

```swift
.sheet(isPresented: $showSelectCurrency) {
    SelectedCurrency(
        topCurrency: $leftCurrency,
        bottomCurrency: $rightCurrency
    )
}
```

Changing the Boolean to `true` presents the sheet. Dismissal synchronizes the presentation binding. The separate information sheet follows the same pattern.

Both `SelectedCurrency` and `ExchangeInfo` read a dismissal action:

```swift
@Environment(\.dismiss) private var dismiss

// Inside the presented view's body:
Button("Done") { dismiss() }
```

`@Environment` reads a value supplied through the SwiftUI hierarchy. `\.dismiss` is a key path selecting that value. A rough Flutter comparison is reading inherited framework data through `BuildContext`; SwiftUI does not require passing a context parameter into every `body`. The dismissal action applies to the environment where it was read. See [Apple: dismiss](https://developer.apple.com/documentation/swiftui/environmentvalues/dismiss).

### Flutter equivalent

```dart
// Inside the parent State; SelectedCurrency stands for a Flutter widget.
Future<void> openSelector() async {
  await showModalBottomSheet<void>(
    context: context,
    builder: (sheetContext) => SelectedCurrency(
      topCurrency: leftCurrency,
      bottomCurrency: rightCurrency,
      onTopChanged: (currency) {
        setState(() => leftCurrency = currency);
      },
      onBottomChanged: (currency) {
        setState(() => rightCurrency = currency);
      },
      onDone: () => Navigator.of(sheetContext).pop(),
    ),
  );
}
```

This illustrates presentation and callbacks. A real Flutter selector must also refresh its visible selected values, for example through its own local state or a shared listenable. Rebuilding the parent alone does not refresh an already presented modal builder. A Material bottom sheet is a behavioral comparison; SwiftUI sheet appearance and sizing adapt to the native platform. See [Flutter: showModalBottomSheet](https://api.flutter.dev/flutter/material/showModalBottomSheet.html).

**Important project behavior:** Selecting an icon writes through bindings immediately. Done only dismisses; it does not save a draft. Swiping the sheet away does not undo selections. A Flutter modal that only returns a selected value from `Navigator.pop(result)` would implement different timing.

### The dismissal-scope experiment in `TestView`

The private `DetailView` reads `dismiss` on the presenting view, then captures it inside sheet content. That action refers to `DetailView`'s environment; moving the button into the closure does not change where the action was obtained. It therefore does not dismiss the sheet as intended. In a root preview it may have nothing to dismiss.

To learn the correct pattern, compare it with `ExchangeInfo`: a separate presented view reads its own `@Environment(\.dismiss)`. Alternatively, the presenting owner can set its own presentation Boolean to `false`. These are explanations of possible fixes; this reference does not modify the experiment.

**Common mistakes:** Reading `dismiss` from the wrong view, treating Done as a save action, or assuming a Flutter modal automatically rebuilds when its parent calls `setState`.

**Review:** Where should a sheet read its dismissal action? Do selections survive swipe dismissal here? How would a draft-and-confirm selector change the data flow?

## 8. Currency model and conversion

**Purpose:** Keep currency identity, metadata, and conversion behavior in one understandable type.

### In this project: Swift

```swift
enum Currency: Double, CaseIterable, Identifiable {
    case copperPenny = 6400
    case silverPenny = 64
    case silverPiece = 16
    case goldPenny = 4
    case goldPiece = 1

    var id: Currency { self }
    // The source also defines image, name, and convert(_:to:).
}
```

`Double` is the raw-value type, not a superclass. Each raw value means **how many units of this currency equal one Gold Piece**. `CaseIterable` provides `allCases` for these cases. `Identifiable` supplies an `id` that UI collections can use. Returning `self` gives each currency a stable identity independent of its display name. See [Swift: Enumerations](https://docs.swift.org/swift-book/documentation/the-swift-programming-language/enumerations/).

The conversion formula is:

```swift
let convertedAmount = (doubleAmount / self.rawValue) * currency.rawValue
```

Divide by the source rate to get Gold Pieces, then multiply by the target rate. For example, `16` Silver Pieces becomes `(16 / 16) * 1 = 1` Gold Piece. `1` Gold Piece becomes `(1 / 1) * 6400 = 6400` Copper Pennies.

### Flutter/Dart equivalent

This learning model uses an explicit field because Dart enums do not have Swift-style numeric `rawValue`s. `displayName` avoids confusing the user-facing title with Dart's built-in enum `name`.

```dart
enum Currency {
  copperPenny(6400, 'Copper Penny'),
  silverPenny(64, 'Silver Penny'),
  silverPiece(16, 'Silver Piece'),
  goldPenny(4, 'Gold Penny'),
  goldPiece(1, 'Gold Piece');

  const Currency(this.unitsPerGoldPiece, this.displayName);
  final double unitsPerGoldPiece;
  final String displayName;

  String convert(String text, {required Currency to}) {
    final amount = double.tryParse(text);
    if (amount == null) return '';
    final result = amount / unitsPerGoldPiece * to.unitsPerGoldPiece;
    // A small safety guard added in this teaching example.
    if (!result.isFinite) return '';
    if (result == result.truncateToDouble()) return result.toInt().toString();
    return result.toStringAsFixed(2);
  }
}
```

Use `Currency.values` in Dart where the Swift app uses `Currency.allCases`. See [Dart: Enumerated types](https://dart.dev/language/enums).

### Parsing and formatting in the current app

Invalid or empty Swift input returns `""`. Whole results are displayed without decimal places; fractional results use `String(format: "%.2f", convertedAmount)`. For example, `1` Silver Piece to Gold Piece is `0.0625`, displayed as `0.06`.

The source converts the result to `Int` **before** checking whether it is whole. Nonfinite values or values outside the integer range can trap; a successful `Double` parse alone does not guarantee a safe integer conversion. This is a current limitation, not handled validation. See [Swift: BinaryInteger conversion](https://developer.apple.com/documentation/swift/binaryinteger).

This is a fantasy-currency learning model using binary floating point. Two-decimal display rounding loses precision, and converting a rounded output back may not recover the starting amount. Production monetary calculations need deliberate numeric and rounding policies.

**Common mistakes:** Reversing the rate formula, confusing an enum's identity with its name, or assuming parse success guarantees a finite, representable result.

**Review:** Why is the Silver Piece raw value `16`? What does `CaseIterable` add? Why can `1 → 0.06 → 0.96` happen when converting Silver Pieces to Gold Pieces and back?

## 9. Grids and stable identity

**Purpose:** Generate selectable UI from the model rather than writing a separate view for every currency.

### In this project: SwiftUI

```swift
LazyVGrid(columns: [GridItem(), GridItem(), GridItem()]) {
    ForEach(Currency.allCases, id: \.id) { currency in
        // The project renders CurrencyIcon and selection styling here.
        Text(currency.name)
    }
}
```

The three grid items define three columns. `ForEach` produces a view for each currency and uses its identity across updates. Since `Currency` is already `Identifiable`, the shorter `ForEach(Currency.allCases) { ... }` can express the same identity choice. See [Apple: ForEach](https://developer.apple.com/documentation/swiftui/foreach).

Inside `IconGrid`, the closure variable `currency` is the item being rendered. `self.currency` is the bound selected value. Assigning `self.currency = currency` changes the selection in the parent. The selected item gets a shadow and overlaid border; tapping an unselected item changes the binding.

### Flutter equivalent

```dart
// currency and onChanged are inputs on an illustrative Flutter grid widget.
GridView.count(
  crossAxisCount: 3,
  shrinkWrap: true,
  physics: const NeverScrollableScrollPhysics(),
  children: Currency.values.map((item) {
    return GestureDetector(
      key: ValueKey(item),
      onTap: () => onChanged(item),
      child: DecoratedBox(
        decoration: BoxDecoration(
          border: item == currency
              ? Border.all(color: Colors.brown, width: 3)
              : null,
        ),
        child: Text(item.displayName),
      ),
    );
  }).toList(),
)
```

`ValueKey(item)` serves a comparable identity purpose, but Flutter keys and SwiftUI identity rules are not interchangeable APIs. Lazy construction also does not make a SwiftUI grid scrollable: this selector currently has no `ScrollView`. Flutter's `GridView` includes scrolling machinery, disabled in this illustrative embedded grid. See [Flutter: GridView](https://api.flutter.dev/flutter/widgets/GridView-class.html).

**Common mistakes:** Creating a new random identifier during every render, using array positions for reorderable model identity, or confusing `currency` with `self.currency` in the grid closure.

**Review:** Why does `id` return `self`? What actually changes when an icon is tapped? Does `LazyVGrid` provide scrolling by itself?

## 10. Assets and SF Symbols

**Purpose:** Distinguish app-owned images from Apple's system icon library.

### In this project: SwiftUI

```swift
Image(.prancingpony) // Typed asset resource from the asset catalog.
Image(systemName: "info.circle.fill") // SF Symbol name.
```

`Assets.xcassets` contains image sets such as `background`, `parchment`, and the currencies. `ImageResource` is the typed asset input used by `CurrencyIcon` and `ExchangeRate`; generated resource names let the source refer to assets without repeating path strings. SF Symbols such as `equal`, `info.circle.fill`, and `hand.tap.fill` come from the system. Their availability depends on the symbol and OS. See [Apple: ImageResource](https://developer.apple.com/documentation/developertoolssupport/imageresource) and [SF Symbols](https://developer.apple.com/sf-symbols/).

### Flutter equivalent

```dart
Image.asset('assets/prancingpony.png', fit: BoxFit.contain);
const Icon(Icons.info);
```

Flutter asset files are usually declared under `flutter: assets:` in `pubspec.yaml`. A generator can provide typed names, but string paths are the basic API. Material `Icons` are a conceptual comparison and do not guarantee the same artwork as SF Symbols. See [Flutter: Assets and images](https://docs.flutter.dev/ui/assets/assets-and-images).

**Common mistakes:** Passing an asset name to `systemName`, expecting a system symbol to be a bundled PNG, or forgetting image resizing and aspect ratio when putting assets inside frames.

**Review:** Which images in this app are bundled assets? Which are SF Symbols? Why do reusable icon views receive `ImageResource`?

## 11. Tasks, TipKit, and symbol effects

**Purpose:** Understand view-associated work and native teaching/animation features without confusing them with normal rendering.

### In this project: SwiftUI and TipKit

The conversion section configures tips using a view task:

```swift
.task {
    try? Tips.configure()
}
```

`.task` associates asynchronous work with the view lifecycle. It can run again when the view reappears, and SwiftUI can cancel unfinished work when the view disappears; cancellation is cooperative. It is not a guarantee of once-per-app initialization. This particular closure makes a synchronous throwing call. `try?` suppresses a thrown error instead of reporting it. See [Apple: View task lifecycle](https://developer.apple.com/documentation/swiftui/view/task%28id%3Aname%3Apriority%3Afile%3Aline%3A_%3A%29) and [Swift: Task cancellation](https://developer.apple.com/documentation/swift/task).

`CurrencyTip` conforms to TipKit's `Tip` protocol and provides a title, optional message, and optional image. `CurrencyAmountView` attaches it to the tappable currency heading:

```swift
.popoverTip(currencyTip, arrowEdge: .bottom)
```

After the tap callback, the app calls `currencyTip.invalidate(reason: .actionPerformed)`. This records that the user performed the explained action. A tip is not guaranteed to appear every time a view is shown: TipKit manages eligibility and persisted tip state. Apple's guidance is to configure TipKit once per app session; the current view-level task is a learning implementation whose configuration errors are ignored. See [Apple: Highlighting app features with TipKit](https://developer.apple.com/documentation/tipkit/highlightingappfeatureswithtipkit).

The equals icon also uses `.symbolEffect(.pulse)`. This is an SF Symbol animation, separate from the conversion calculation. It does not cause conversion or indicate a network request. See [Apple: Symbols](https://developer.apple.com/documentation/symbols).

### Flutter equivalents

- View-associated startup work is often initiated from `State.initState()` with cleanup in `dispose()`. It is an approximate lifecycle comparison; Dart futures do not automatically inherit SwiftUI task cancellation.
- `Tooltip(message: 'Tap to change currency', child: ...)` provides a basic contextual hint. It is not a complete TipKit equivalent with persistent eligibility and invalidation rules. A guided onboarding flow needs additional state and presentation logic.
- `FadeTransition` or `AnimatedOpacity` can approximate a pulse, but a repeating effect needs animation state/controller logic and cleanup.

```dart
@override
void initState() {
  super.initState();
  // Start view-owned setup here; do not perform it in build().
}

// Inside build():
Tooltip(
  message: 'Tap to change currency',
  child: IconButton(
    icon: const Icon(Icons.currency_exchange),
    onPressed: openSelector,
  ),
)
```

See [Flutter: State lifecycle](https://api.flutter.dev/flutter/widgets/State-class.html) and [Tooltip](https://api.flutter.dev/flutter/material/Tooltip-class.html).

**Common mistakes:** Assuming `.task` runs once forever, treating `try?` as error handling, expecting invalidated tips to reappear on every launch, or equating a tooltip with TipKit's complete behavior.

**Review:** Where is TipKit configured now? What happens to a configuration error? Why might the tip disappear after tapping a currency heading?

## 12. Previews and experimental views

**Purpose:** Inspect a component in isolation and provide the state its bindings require.

### In this project: SwiftUI

Most view files include `#Preview`. The `IconGrid` preview creates an editable local selection:

```swift
#Preview {
    @Previewable @State var currency: Currency = .silverPiece
    IconGrid(currency: $currency)
}
```

`#Preview` describes content for Xcode's preview canvas. `@Previewable` lets a dynamic property such as `@State` be declared inline in that preview. It supplies real mutable preview state rather than a fixed value. The conversion-section preview similarly supplies focus state. See [Apple: Adding previews](https://developer.apple.com/documentation/xcode/adding-previews-to-your-interface-files) and [Previewable](https://developer.apple.com/documentation/swiftui/previewable()).

### Flutter equivalent

A small `StatefulWidget` demo page can own a selected currency and display an isolated grid. Hot reload helps iterate on that running demo; it is not the same mechanism as Xcode's preview macro. A widget test can mount the component with `pumpWidget`, interact with it, and assert results, but previews themselves do not provide those assertions.

```dart
// Inside a demo page's State, with an illustrative Flutter IconGrid widget:
Currency selected = Currency.silverPiece;

@override
Widget build(BuildContext context) => Scaffold(
  body: IconGrid(
    currency: selected,
    onChanged: (value) => setState(() => selected = value),
  ),
);
```

`TestView` demonstrates an extracted view-building helper. Its private `DetailView` demonstrates the dismissal-scope issue explained in section 7. Neither is connected to `ContentView`; their previews do not mean they execute in the normal app. See [Flutter: Hot reload](https://docs.flutter.dev/tools/hot-reload) and [Widget testing](https://docs.flutter.dev/cookbook/testing/widget/introduction).

**Common mistakes:** Treating a successful preview as a passing automated test, using a noneditable constant binding for an interaction demo, or assuming every Swift file is an app screen in the active flow.

**Review:** Why does the grid preview need state? What does `@Previewable` enable? Which experimental view currently reads `dismiss` from the wrong environment?

## 13. Follow the complete app flows

### Editing an amount

1. The app starts with Silver Piece on the left and Gold Piece on the right; both amount strings are empty.
2. The user focuses the left `TextField`. The focus binding updates the value owned by `ContentView`.
3. Typing `16` writes through `CurrencyAmountView.amount` into `CurrencyConversionSection.leftAmount`.
4. The left `.onChange` sees that `leftTyping` is true and invokes `leftCurrency.convert(leftAmount, to: rightCurrency)`.
5. The model calculates `(16 / 16) * 1`, formats the whole result as `"1"`, and assigns it to `rightAmount`.
6. The right field reflects its binding. Its observer does not convert back because `rightTyping` is false.
7. A background tap sets both focus values to false to dismiss the keyboard.

In Flutter, think of the parent owning controllers/selection values, the field reporting user edits, the conversion helper returning formatted output, and the other controller receiving that output.

### Changing a currency

1. Tapping either currency heading invokes its `onCurrencyTap` callback and invalidates the teaching tip.
2. The conversion section toggles `showSelectCurrency` and presents `SelectedCurrency` with bindings to both selections.
3. Both headings open the same screen containing both grids; there is no separate left-only or right-only selector.
4. Tapping a different top-grid currency assigns to the bound `leftCurrency`. Its observer recalculates **leftAmount from rightAmount**, using the new left currency.
5. Tapping a different bottom-grid currency assigns to `rightCurrency`. Its observer recalculates **rightAmount from leftAmount**, using the new right currency.
6. Selection styling and amounts reflect those state changes immediately. Done dismisses the sheet; it does not perform another save step.

These currency observers do not use the amount observers' focus guard. A Flutter port that aims to match behavior must explicitly recalculate after selection callbacks too; relying only on text-field `onChanged` would miss these updates.

### Opening exchange information

1. The information button toggles `ContentView.showExchangeInfo`.
2. Its sheet displays `ExchangeInfo`, which uses four `ExchangeRate` rows.
3. Done calls the dismissal action read inside `ExchangeInfo`.

## 14. Limitations and review checklist

### Current behavior to remember

- There is no networking or persisted amount/selection storage in this flow. View-owned defaults initialize the converter; TipKit may independently persist its own tip state.
- Input parsing is not locale-aware currency input handling. Decimal-pad layout does not validate pasted text, and decimal commas/localized numerals are not explicitly normalized.
- Invalid or empty parsing clears the calculated output without a validation message. Intermediate edits can therefore temporarily clear it too.
- Successful parsing is not sufficient protection against nonfinite or out-of-range results before `Int` conversion.
- Two-decimal strings are reused in later calculations, so rounding can accumulate when changing currencies or editing calculated values.
- Exchange-rate explanation strings are handwritten separately from enum rates, so future changes must keep them consistent.
- Fixed icon sizes, two fields in one horizontal capsule, and non-scrolling sheet content deserve checks on narrow screens, landscape, and larger accessibility text.
- Currency headings and grid items use tap gestures. Review accessible labels, selected state, and button semantics when improving accessibility.
- The name strings contain `Peice` typos. This guide records them without editing application code.

### Questions for a code review

- Can I trace the app entry point through the screen to the smallest reusable views?
- Does each editable value have one clear owner? Does each child need a value, binding, or callback?
- Is focus passed as `@FocusState.Binding` rather than confused with an ordinary Boolean binding?
- Can I explain why calculated output does not immediately convert back during normal typing?
- Do I understand which amount remains the conversion source when each currency changes?
- Does a sheet read its dismissal action from the presented view's environment?
- Are model identities stable, and are display names separate from identity?
- Does modifier order produce the intended background, spacing, border, and clipping?
- Have I separated current behavior from suggested future improvements?

### Practice scenarios

Use these as manual review exercises or future automated-test cases. They are expected from the source, not results of device testing performed for this document.

1. With default currencies, enter `16` on the left: expect `1` on the right.
2. Enter `2` on the right: expect `32` on the left.
3. Clear the focused field: expect the opposite calculated value to become empty.
4. Enter `1` Silver Piece: expect `0.06` Gold Piece, illustrating display rounding.
5. Start at `16` Silver Pieces and `1` Gold Piece. Change the left currency to Gold Penny: expect left `4`, right `1`.
6. From that state, change the right currency to Copper Penny: expect left `4`, right `6400`.
7. Swipe the selector away after a selection: expect the new selections to remain.
8. Dismiss `ExchangeInfo` using Done; compare that with the `DetailView` preview experiment.
9. Review invalid pasted input, decimal separators, very large values, narrow screens, and large text. Document current limitations instead of assuming those cases are handled.

Return to sections 5–7 whenever a SwiftUI update feels surprising: identify the owner, follow the binding or callback, and check the environment or focus involved.
