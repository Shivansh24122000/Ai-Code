# Category 12: Dart and Flutter — Interview Preparation Guide

> **Target Role:** .NET Full-Stack & Cross-Platform Mobile Developer (2–3 Years Experience)  
> **Project Context:** Tailored for experience shipping production Flutter apps such as **OSMS (School Management System)** and **MPSS (Survey Mobile App)** with dashboards, push notifications, offline/local storage, and REST APIs.  
> **Baseline:** Dart 3.x (Sound Null Safety, Records/Patterns, `Isolate.run`) & Flutter 3.x (Impeller rendering engine, Material 3, GoRouter, Riverpod/BLoC).

---

## Level 1 – Beginner (Fundamentals, Definitions & Syntax)

### Q1. What is Dart, and how does it use AOT vs JIT compilation?
**Difficulty:** Beginner  
**Priority:** Must Know  

**Interview Answer:**  
Dart is a client-optimized, strongly typed, object-oriented programming language developed by Google. Its superpower for Flutter is that it supports both **JIT (Just-In-Time)** compilation and **AOT (Ahead-Of-Time)** compilation. During development, Dart uses JIT compilation, which enables Flutter's stateful **Hot Reload** so UI changes appear in sub-seconds without losing app state. For release builds, Dart uses AOT compilation to compile code directly into native ARM or x64 machine code, delivering fast startup times and consistent 60/120 FPS (Frames Per Second) performance without needing a JavaScript bridge. Additionally, Dart has a **sound type system**, meaning static types are guaranteed at both compile time and runtime.

**Detailed Explanation:**  
Many cross-platform frameworks (like early React Native) rely on a bridge to serialize messages between JavaScript and native platform threads, which can cause frame drops under heavy UI updates. Flutter avoids this because Dart compiles directly to native machine code in production.
- **JIT (Just-In-Time):** Compiles code on the fly while the app is running inside the Dart VM (Virtual Machine). This powers **Hot Reload** (injecting updated source code into the running VM) and **Hot Restart** (restarting the app from `main()`).
- **AOT (Ahead-Of-Time):** Compiles Dart code into optimized native machine code before the app is deployed to the Play Store or App Store. No Dart compiler is shipped in the release binary, keeping the app fast and predictable.
- **Sound Type System:** Unlike languages where type annotations are only hints or can be bypassed at runtime (unsound), Dart's compiler and runtime enforce that an expression of static type `T` can *never* evaluate to anything other than a `T` (or `null` if nullable `T?`). This allows AOT optimizations because the compiler knows exact memory layouts.

| Feature | JIT (Just-In-Time) | AOT (Ahead-Of-Time) |
| :--- | :--- | :--- |
| **Used In** | Debug / Development mode | Profile / Release builds |
| **Key Benefit** | Stateful Hot Reload & fast iteration | Fast startup, predictable 60/120 FPS, smaller runtime |
| **Execution** | Runs on Dart VM with dynamic compilation | Compiled directly to native ARM/x64 machine code |
| **DevTools Support** | Full debugging, observatory, hot reload | Minimal overhead, no hot reload |

**Practical Example:**  
While building dashboard cards for **OSMS**, you can tweak padding, colors, and chart layouts using Hot Reload (JIT) in under a second without logging back in. When you build the APK/IPA for school admins (`flutter build apk --release`), Flutter uses AOT so the dashboard scrolls smoothly even on budget Android devices.

**Follow-up Questions:**
1. *What is the difference between Hot Reload and Hot Restart?*  
   **Answer:** Hot Reload injects updated code into the running Dart VM and preserves the current widget state (e.g., you stay on the same screen with form inputs intact). Hot Restart resets the app state and re-runs `main()`, taking slightly longer.
2. *Why doesn't Flutter need a JavaScript bridge like traditional hybrid apps?*  
   **Answer:** Because Flutter compiles Dart AOT into native machine code and renders its own widgets directly onto the canvas via Skia/Impeller, rather than translating UI calls across a bridge to OEM widgets.

**Common Mistake:**  
Assuming Flutter is "slow" because you tested a `debug` build on a phone. Debug builds run in JIT mode with assertions and unoptimized code; always benchmark performance using `flutter run --profile` or `--release` (AOT).

---

### Q2. How does Sound Null Safety work in Dart (`?`, `!`, `late`, `??`, `?.`)?
**Difficulty:** Beginner  
**Priority:** Must Know  

**Interview Answer:**  
Dart has **Sound Null Safety**, which means variables are **non-nullable by default**—a `String` can never hold `null` unless you explicitly declare it as `String?`. This eliminates an entire class of runtime `NullPointerException` bugs at compile time. Dart provides five core null-safety operators: `?` to declare a nullable type, `?.` for null-aware member access, `??` to provide a fallback default value, `!` (the null assertion operator) to tell the compiler "I guarantee this isn't null," and `late` to defer initialization of a non-nullable variable until before it is first read.

**Detailed Explanation:**  
- **`?` (Nullable type):** `String? middleName;` allows `null`.
- **`?.` (Null-aware access):** `user?.name` evaluates to `null` if `user` is `null`, instead of throwing an error.
- **`??` (If-null / Null-coalescing operator):** `user?.name ?? 'Guest'` returns `'Guest'` if the left side is `null`. Also `??=` assigns only if the variable is currently `null`.
- **`!` (Null assertion / bang operator):** `middleName!` casts `String?` to `String`. If `middleName` is actually `null` at runtime, it throws a `TypeError` (null check operator used on a null value). Use sparingly.
- **`late`:** Tells the compiler "this non-nullable variable will be initialized before it is read" (common in `initState()`). Also supports lazy initialization for expensive fields.

**Practical Example:**  
In **MPSS (Survey Mobile App)**, optional survey remarks from field surveyors are typed as `String? remarks`, while mandatory survey IDs are `String surveyId`. When displaying remarks in the UI, `survey.remarks ?? 'No remarks added'` prevents crashes without manual `if (x != null)` boilerplate everywhere.

**Code Example:**
```dart
class StudentProfile {
  final String name;          // Non-nullable: must be initialized
  final String? guardianNote; // Nullable: can be null
  late final String rollCode; // Non-nullable: initialized later (e.g., in initState)

  StudentProfile({required this.name, this.guardianNote});

  void printSummary() {
    // Safe access (?.) and fallback (??)
    final int noteLength = guardianNote?.length ?? 0;
    print('$name has note length: $noteLength');

    // Only use ! when you have 100% proof it is non-null
    if (guardianNote != null) {
      // Flow analysis automatically promotes guardianNote to String here!
      print(guardianNote.toUpperCase());
    }
  }
}
```

**Follow-up Questions:**
1. *What is Dart's type promotion?*  
   **Answer:** If you check `if (x != null)` on a local nullable variable `x`, Dart's flow analysis automatically promotes `x` from `T?` to `T` inside that branch, so you don't need `!`. (Note: private final fields in Dart 3.2+ also support type promotion, whereas mutable class fields may not because another method could mutate them.)
2. *What is the difference between `??` and `??=`?*  
   **Answer:** `a ?? b` returns `a` if non-null, else `b` (does not mutate `a`). `a ??= b` assigns `b` to `a` only if `a` is currently `null`.

**Common Mistake:**  
Overusing the `!` operator everywhere just to silence compiler errors. That defeats the purpose of null safety and brings back runtime crashes. Prefer `?.`, `??`, or local variable promotion instead.

---

### Q3. What is the difference between `StatelessWidget` and `StatefulWidget`?
**Difficulty:** Beginner  
**Priority:** Must Know  

**Interview Answer:**  
A `StatelessWidget` is immutable and does not hold any mutable state that changes over time—its UI depends solely on the configuration arguments passed into its constructor (plus inherited widgets like `Theme`). A `StatefulWidget`, on the other hand, is paired with a separate `State` object that persists across rebuilds and can hold mutable data; calling `setState()` marks that `State` as dirty and schedules a `build()` call to update the UI.

**Detailed Explanation:**  
Every widget in Flutter is actually immutable (`@immutable`). Even a `StatefulWidget` itself is immutable and gets destroyed and recreated when its parent rebuilds. What persists is the **`State<T>` object** created by `createState()`, which Flutter attaches to the `Element` tree. This separation allows Flutter to throw away and recreate lightweight widget blueprints cheaply while preserving user state (like text input, scroll position, or toggle switches).

| Aspect | `StatelessWidget` | `StatefulWidget` |
| :--- | :--- | :--- |
| **Mutability of State** | No internal mutable state | Holds mutable state in a separate `State<T>` class |
| **Rebuild Trigger** | Only when parent rebuilds with new constructor args or `InheritedWidget` changes | Parent rebuild, `InheritedWidget` change, or internal `setState()` |
| **Lifecycle Methods** | Only `build(BuildContext context)` | `createState`, `initState`, `didChangeDependencies`, `build`, `didUpdateWidget`, `deactivate`, `dispose` |
| **Use Cases** | Static headers, icons, reusable cards, buttons | Forms, animations, API loading states, tabs, checkboxes |
| **Performance** | Slightly lighter (no `State` object allocation) | Needed whenever local UI state changes dynamically |

**Practical Example:**  
In **OSMS**, a student's fee receipt card that just displays passed-in amount and date is a `StatelessWidget`. The attendance-marking screen, where teachers toggle Present/Absent checkboxes and submit data, is a `StatefulWidget` (or managed via Riverpod/BLoC).

**Code Example:**
```dart
// StatelessWidget
class FeeBadge extends StatelessWidget {
  final String status;
  const FeeBadge({super.key, required this.status});

  @override
  Widget build(BuildContext context) => Chip(label: Text(status));
}

// StatefulWidget
class AttendanceToggle extends StatefulWidget {
  const AttendanceToggle({super.key});

  @override
  State<AttendanceToggle> createState() => _AttendanceToggleState();
}

class _AttendanceToggleState extends State<AttendanceToggle> {
  bool _isPresent = true;

  @override
  Widget build(BuildContext context) {
    return SwitchListTile(
      title: const Text('Present'),
      value: _isPresent,
      onChanged: (val) => setState(() => _isPresent = val),
    );
  }
}
```

**Follow-up Questions:**
1. *Why is `State` a separate class from `StatefulWidget`?*  
   **Answer:** Because widgets are ephemeral, immutable configuration objects recreated on every parent rebuild. Keeping `State` separate lets Flutter preserve the state on the `Element` tree even when the widget configuration instance is replaced.
2. *If I use Riverpod or BLoC, do I still need `StatefulWidget`?*  
   **Answer:** Much less often, though you still use `StatefulWidget` (or `ConsumerStatefulWidget`) when you need `initState()`, `dispose()`, `TextEditingController`, or `AnimationController`.

**Common Mistake:**  
Declaring mutable fields inside a `StatelessWidget` or `StatefulWidget` class instead of inside the `State` class. Any mutable state must live in `State<T>`.

---

### Q4. What are `Future`, `async`/`await`, and `Stream` in Dart?
**Difficulty:** Beginner  
**Priority:** Must Know  

**Interview Answer:**  
A `Future<T>` represents a single asynchronous operation that will complete in the future with either a value of type `T` or an error—similar to a `Task<T>` in C# or a `Promise` in JavaScript. `async` and `await` are syntactic sugar that let you write asynchronous `Future` code in a readable, sequential style. A `Stream<T>`, by contrast, represents a sequence of asynchronous events delivered over time (zero, one, or many values), such as WebSocket messages, Firebase snapshots, or GPS location updates.

**Detailed Explanation:**  
- **`Future<T>`:** One-shot async result. States: *Uncompleted* → *Completed with value* or *Completed with error*.
- **`async` / `await`:** Marking a function `async` makes it return a `Future`. `await` pauses execution of that function (without blocking the UI thread/isolate) until the awaited `Future` completes.
- **`Stream<T>`:** Continuous async data pipeline. Two types:
  - **Single-subscription stream:** Can only be listened to once (e.g., file read, HTTP response stream).
  - **Broadcast stream:** Multiple listeners can subscribe simultaneously (e.g., `StreamController.broadcast()`, event buses, auth state changes).

| Feature | `Future<T>` | `Stream<T>` |
| :--- | :--- | :--- |
| **Number of Values** | Single value (or error) | Zero, one, or multiple values over time |
| **C# Equivalent** | `Task<T>` | `IAsyncEnumerable<T>` / `IObservable<T>` |
| **Consuming Syntax** | `await myFuture` or `.then()` | `await for (var x in myStream)` or `.listen()` |
| **Flutter Widget** | `FutureBuilder<T>` | `StreamBuilder<T>` |
| **Common Use Case** | REST API `GET` call, reading a key from storage | Live notifications, WebSocket chat, search debounce, location tracking |

**Practical Example:**  
In **MPSS**, fetching the list of assigned survey forms from the REST API returns a `Future<List<Survey>>`, whereas listening to connectivity status changes (`connectivity_plus`) or Firebase Auth state changes uses a `Stream`.

**Code Example:**
```dart
// Future example
Future<String> fetchUserName() async {
  await Future.delayed(const Duration(seconds: 1));
  return 'Shivansh';
}

// Stream example (using async*)
Stream<int> countdown(int from) async* {
  for (int i = from; i >= 0; i--) {
    await Future.delayed(const Duration(seconds: 1));
    yield i; // Emits each value over time
  }
}
```

**Follow-up Questions:**
1. *What is the difference between `async` and `async*`?*  
   **Answer:** `async` is used for functions returning a `Future` (using `return`), while `async*` is used for generator functions returning a `Stream` (using `yield` or `yield*`).
2. *Do you need to cancel a `Future` vs a `StreamSubscription`?*  
   **Answer:** Dart `Future`s cannot be natively cancelled once started (though you can ignore the result or use Dio's `CancelToken`). A `StreamSubscription` returned by `stream.listen()` *must* be cancelled in `dispose()` to prevent memory leaks.

**Common Mistake:**  
Forgetting to `await` an async function inside a `try/catch` block—if you omit `await`, the `try/catch` finishes immediately and won't catch errors thrown asynchronously by the `Future`.

---

### Q5. How do `FutureBuilder` and `StreamBuilder` work in Flutter?
**Difficulty:** Beginner  
**Priority:** Must Know  

**Interview Answer:**  
`FutureBuilder<T>` and `StreamBuilder<T>` are Flutter widgets that listen to a `Future` or `Stream` and automatically rebuild their UI whenever the asynchronous state changes. Both provide an `AsyncSnapshot<T>` inside their `builder(context, snapshot)` callback, which lets you inspect `snapshot.connectionState` (`none`, `waiting`, `active`, `done`), `snapshot.hasData`, and `snapshot.hasError` to render loading spinners, error messages, or the actual data cleanly without manually calling `setState()`.

**Detailed Explanation:**  
- **`ConnectionState.waiting`:** The `Future` hasn't completed yet, or the `Stream` hasn't emitted its first event yet.
- **`ConnectionState.active`:** (`StreamBuilder` only) The stream is open and has emitted at least one value.
- **`ConnectionState.done`:** The `Future` completed or the `Stream` closed.
- Always check `snapshot.hasError` and `snapshot.hasData` rather than relying solely on `connectionState == ConnectionState.done`, because an error also transitions the state to `done`.
- You can pass `initialData` to avoid a flicker of `null` before the first emission.

**Code Example:**
```dart
class DashboardStatsWidget extends StatefulWidget {
  const DashboardStatsWidget({super.key});

  @override
  State<DashboardStatsWidget> createState() => _DashboardStatsWidgetState();
}

class _DashboardStatsWidgetState extends State<DashboardStatsWidget> {
  late final Future<int> _pendingSurveysFuture;

  @override
  void initState() {
    super.initState();
    _pendingSurveysFuture = _loadPendingCount(); // Cached in initState!
  }

  Future<int> _loadPendingCount() async {
    await Future.delayed(const Duration(seconds: 1));
    return 14;
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<int>(
      future: _pendingSurveysFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const CircularProgressIndicator();
        }
        if (snapshot.hasError) {
          return Text('Error: ${snapshot.error}');
        }
        return Text('Pending Surveys: ${snapshot.data ?? 0}');
      },
    );
  }
}
```

**Follow-up Questions:**
1. *What happens if you pass `future: apiCall()` directly inside `build()`?*  
   **Answer:** Every time `build()` runs (e.g., due to a parent rebuild or `setState`), `apiCall()` is re-invoked, causing infinite or repeated API calls and flickering loaders. Always store the `Future` in `initState()` (or a state manager).
2. *When would you prefer Riverpod's `FutureProvider` / `AsyncValue` over `FutureBuilder`?*  
   **Answer:** When the async state needs to be shared across multiple screens, cached, or refreshed cleanly without tying it to a single widget's lifecycle.

**Common Mistake:**  
Using `snapshot.data!` without checking `snapshot.hasData`, which throws a null-check error while the future is still loading or if it returned an error.

---

### Q6. How do you build responsive layouts in Flutter using `MediaQuery`, `LayoutBuilder`, `Expanded`, and `Flexible`?
**Difficulty:** Beginner  
**Priority:** Frequently Asked  

**Interview Answer:**  
Flutter provides several tools for responsive UI across phones, tablets, and web: `MediaQuery.sizeOf(context)` gives the overall screen dimensions and orientation (for global breakpoints like phone vs tablet); `LayoutBuilder` gives the exact `BoxConstraints` passed down by the parent widget (ideal for reusable components that adapt to their container); and `Expanded` and `Flexible` control how children share remaining space inside `Row` or `Column` without causing overflow errors.

**Detailed Explanation:**  
- **`MediaQuery`:** Prefer `MediaQuery.sizeOf(context)` (Flutter 3.10+) instead of `MediaQuery.of(context).size` because `.sizeOf` only subscribes the widget to size changes—not keyboard insets or text scale changes—avoiding unnecessary rebuilds.
- **`LayoutBuilder`:** Passes `(BuildContext context, BoxConstraints constraints)` so you can switch layouts based on `constraints.maxWidth` (e.g., 1 column on `< 600px`, 2 columns on `>= 600px`).
- **`Expanded` vs `Flexible`:** Both wrap children of `Row`, `Column`, or `Flex` and distribute remaining space using `flex` factors.
  - `Expanded` forces the child to fill **all** allocated space (`FlexFit.tight`).
  - `Flexible` allows the child to be **at most** the allocated space (`FlexFit.loose`), so it can be smaller if its content is small.

**Practical Example:**  
In **OSMS**, the admin dashboard renders KPI summary cards in a vertical list on mobile phones (`maxWidth < 600`) and switches to a 3-column grid on tablets using `LayoutBuilder`. Inside each card's `Row`, `Expanded` ensures long student names wrap cleanly instead of throwing a yellow-and-black `RenderFlex overflowed` banner.

**Code Example:**
```dart
class ResponsiveDashboard extends StatelessWidget {
  const ResponsiveDashboard({super.key});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isTablet = constraints.maxWidth >= 600;
        return Row(
          children: [
            Expanded(
              flex: isTablet ? 2 : 1,
              child: const Card(child: Padding(padding: EdgeInsets.all(16), child: Text('Main Chart'))),
            ),
            if (isTablet)
              const Flexible(
                flex: 1,
                child: Card(child: Padding(padding: EdgeInsets.all(16), child: Text('Side Summary'))),
              ),
          ],
        );
      },
    );
  }
}
```

**Follow-up Questions:**
1. *Why do we get `RenderFlex overflowed by X pixels` in a `Row`?*  
   **Answer:** Because a child (often a `Text` widget) wants more width than the `Row` has available, and `Row` passes unconstrained width to non-flexible children. Wrapping the child in `Expanded` or `Flexible` gives it bounded constraints.
2. *What is `SafeArea` used for?*  
   **Answer:** `SafeArea` uses `MediaQuery.paddingOf(context)` to inset its child away from OS notches, status bars, and home indicator bars.

**Common Mistake:**  
Calling `MediaQuery.of(context).size` inside deeply nested widgets when `LayoutBuilder` is actually needed—a widget inside a sidebar doesn't care about the full screen width, it cares about its parent's `BoxConstraints`.

---

## Level 2 – Intermediate (Internal Working, Architecture & Trade-offs)

### Q7. Explain the Flutter architecture: Widgets, Elements, RenderObjects, and Skia vs Impeller.
**Difficulty:** Intermediate  
**Priority:** Must Know  

**Interview Answer:**  
Flutter's rendering pipeline relies on three parallel trees: the **Widget tree** (immutable UI configuration blueprints), the **Element tree** (the mutable glue that manages lifecycle, `BuildContext`, and state), and the **RenderObject tree** (which handles layout constraints, sizing, painting, and hit-testing). On the graphics layer, Flutter traditionally used the **Skia** 2D graphics engine, and modern Flutter (3.x+) uses **Impeller** as the default on iOS and newer Android devices to eliminate shader compilation jank by pre-compiling shaders ahead of time.

**Detailed Explanation:**  
1. **Widget Tree (Configuration):** Lightweight, immutable Dart objects. Recreated frequently on `build()`.
2. **Element Tree (Lifecycle & State):** Created once when a widget is first mounted (`createElement()`). Each `Element` *is* the `BuildContext`. When a parent rebuilds with a new Widget of the same `runtimeType` and `key`, Flutter updates the existing `Element` rather than destroying it—this is why Flutter rebuilds are fast.
3. **RenderObject Tree (Layout & Paint):** Expensive objects created by `RenderObjectWidget`s (like `Padding`, `Container`, `RenderParagraph`). Flutter's layout algorithm works in a single pass: **Constraints go down, Sizes go up, Parent sets position**.
4. **Skia vs Impeller:**
   - **Skia:** Compiled GPU shaders at runtime the first time an animation/blur ran, causing occasional first-frame stutters ("shader compilation jank").
   - **Impeller:** Built specifically for Flutter; pre-compiles a fixed set of shaders at engine build time and leverages modern Metal (iOS) and Vulkan (Android) APIs for consistent, jank-free animations.

**Follow-up Questions:**
1. *What is the golden rule of Flutter layout?*  
   **Answer:** "Constraints go down. Sizes go up. Parent sets position." A parent passes `BoxConstraints` (min/max width/height) down to a child, the child chooses its `Size` within those constraints and reports it up, and the parent positions the child.
2. *Do all widgets create a `RenderObject`?*  
   **Answer:** No. `StatelessWidget` and `StatefulWidget` are `ComponentElement`s—they compose other widgets and don't create `RenderObject`s themselves. Only `RenderObjectWidget`s (like `Align`, `Opacity`, `RichText`) have `RenderObject`s.

**Common Mistake:**  
Thinking that calling `build()` recreates the entire screen's `RenderObject`s from scratch. In reality, `build()` only creates lightweight Widget objects; the `Element` tree diffs them and only updates changed `RenderObject` properties.

---

### Q8. Walk through the `StatefulWidget` lifecycle (`createState`, `initState`, `didChangeDependencies`, `build`, `didUpdateWidget`, `deactivate`, `dispose`).
**Difficulty:** Intermediate  
**Priority:** Must Know  

**Interview Answer:**  
A `StatefulWidget` lifecycle starts with `createState()` when mounted, followed by `initState()` (called once for one-time setup like initializing controllers or API futures). Next, `didChangeDependencies()` runs immediately after `initState()` and whenever an `InheritedWidget` it depends on changes. Then `build()` renders the UI. If the parent rebuilds and passes new arguments to the same widget, `didUpdateWidget(oldWidget)` is called before `build()`. Finally, when removed from the tree, `deactivate()` is called, followed by `dispose()` for permanent cleanup of controllers and subscriptions.

**Detailed Explanation:**  
- **`createState()`:** Called on the `StatefulWidget` to instantiate its `State` object.
- **`initState()`:** Called once when the `State` is inserted into the tree. `mounted` is `true`. Note: You **cannot** use `Theme.of(context)` or `MediaQuery.of(context)` safely here because inherited dependencies aren't wired up yet.
- **`didChangeDependencies()`:** Called right after `initState()` and whenever an `InheritedWidget` (like `Theme`, `Locale`, `Provider.of`) changes. Safe place for `context`-dependent initialization.
- **`build(BuildContext context)`:** Called after `initState` + `didChangeDependencies`, after `didUpdateWidget`, and after `setState()`. Must be pure and fast.
- **`didUpdateWidget(covariant T oldWidget)`:** Called when the parent rebuilds with a new `StatefulWidget` instance of the same type/key. Compare `widget.id != oldWidget.id` to re-fetch data if props changed.
- **`deactivate()`:** Called when the `State` is temporarily removed from the tree (e.g., moved via a `GlobalKey`).
- **`dispose()`:** Called permanently when the `Element` is destroyed. Always dispose `TextEditingController`, `AnimationController`, `ScrollController`, and cancel `StreamSubscription`s here.

**Code Example:**
```dart
class SurveyDetailView extends StatefulWidget {
  final String surveyId;
  const SurveyDetailView({super.key, required this.surveyId});

  @override
  State<SurveyDetailView> createState() => _SurveyDetailViewState();
}

class _SurveyDetailViewState extends State<SurveyDetailView> {
  late final TextEditingController _noteController;

  @override
  void initState() {
    super.initState();
    _noteController = TextEditingController();
    // Load initial data for widget.surveyId
  }

  @override
  void didUpdateWidget(covariant SurveyDetailView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.surveyId != widget.surveyId) {
      // Parent passed a different surveyId; reload data!
    }
  }

  @override
  void dispose() {
    _noteController.dispose(); // Prevent memory leak
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => TextField(controller: _noteController);
}
```

**Follow-up Questions:**
1. *Why shouldn't you call `Theme.of(context)` inside `initState()`?*  
   **Answer:** `initState()` runs before the element's inherited widget dependencies are fully registered. Use `didChangeDependencies()` or `build()` instead.
2. *What does `setState()` actually do internally?*  
   **Answer:** It runs the callback you pass, then calls `_element.markNeedsBuild()`, scheduling a rebuild on the next vsync frame. It does *not* rebuild synchronously on the spot.

**Common Mistake:**  
Forgetting `super.initState()` at the start of `initState()` or `super.dispose()` at the end of `dispose()`, or forgetting to dispose controllers—which causes memory leaks.

---

### Q9. What is `BuildContext` and why does it matter for `Theme.of(context)`, `Navigator.of(context)`, and `ScaffoldMessenger.of(context)`?
**Difficulty:** Intermediate  
**Priority:** Must Know  

**Interview Answer:**  
`BuildContext` is a handle to the location of a widget in the Element tree—in fact, `Element` implements `BuildContext`. When you call `Theme.of(context)`, `Navigator.of(context)`, or `ScaffoldMessenger.of(context)`, Flutter walks **up** the Element tree starting from that specific `context` until it finds the nearest ancestor `InheritedWidget` or `State` of that type. Therefore, passing the wrong `context` (for example, a `context` from *above* `MaterialApp` or *above* `Scaffold`) will fail to find the ancestor and throw an exception.

**Detailed Explanation:**  
- Every widget's `build(BuildContext context)` receives its *own* `BuildContext`, representing its position in the tree.
- `Theme.of(context)` calls `context.dependOnInheritedWidgetOfExactType<_InheritedTheme>()`, which both retrieves the theme and **registers** that widget to rebuild if the theme changes.
- `Navigator.of(context)` walks up to find the nearest `NavigatorState` (usually created by `MaterialApp`).
- `ScaffoldMessenger.of(context)` walks up to find `ScaffoldMessengerState` (also provided by `MaterialApp`, or a custom `ScaffoldMessenger`).

**Practical Example:**  
In **OSMS**, when showing a `SnackBar` after a teacher saves attendance, `ScaffoldMessenger.of(context).showSnackBar(...)` works anywhere below `MaterialApp`. However, if you try to call `Navigator.of(context)` inside the `build()` method of the root widget that *returns* `MaterialApp`, it crashes because `Navigator` is a *child* of `MaterialApp`, not an ancestor of that `context`.

**Follow-up Questions:**
1. *What is the difference between `context.watch<T>()` and `context.read<T>()` (or `dependOnInheritedWidgetOfExactType` vs `getInheritedWidgetOfExactType`)?*  
   **Answer:** `watch` / `dependOn...` subscribes the widget to rebuild when the value changes (used inside `build()`). `read` / `getInherited...` reads the value once without subscribing (used inside callbacks like `onPressed`).
2. *How do you access `Navigator` outside a widget's `build` method (e.g., from a notification click handler)?*  
   **Answer:** By passing a `GlobalKey<NavigatorState>` to `MaterialApp.navigatorKey` (or using `GoRouter`'s router instance directly).

**Common Mistake:**  
Confusing `BuildContext` with a global app context like Android's `ApplicationContext`. In Flutter, `BuildContext` is strictly positional—it only sees its ancestors, never its children or siblings.

---

### Q10. Explain Dart's Event Loop, Microtask Queue, Event Queue, and `Future.wait`.
**Difficulty:** Intermediate  
**Priority:** Frequently Asked  

**Interview Answer:**  
Dart executes code on a single-threaded **Isolate** using an **Event Loop** with two queues: the **Microtask Queue** and the **Event Queue**. After `main()` finishes synchronous execution, the Event Loop always drains the **entire Microtask Queue** first before picking a single item from the **Event Queue** (which holds I/O, timers, gestures, and `Future` completions). For running multiple independent async tasks concurrently, `Future.wait([f1, f2])` executes them in parallel and awaits until all complete.

**Detailed Explanation:**  
- **Synchronous code** runs first to completion.
- **Microtask Queue** (`scheduleMicrotask()`): High-priority, short internal tasks that must run before yielding back to UI rendering or I/O. If you queue infinite microtasks, you starve the Event Queue and freeze the UI.
- **Event Queue** (`Future(...)`, `Timer`, UI taps, HTTP responses): Processed one event per loop tick, checking the Microtask Queue again after each event.
- **`Future.wait`:** If you `await fetchA(); await fetchB();` sequentially, total time = `T(A) + T(B)`. Using `await Future.wait([fetchA(), fetchB()])` runs both concurrently, so total time = `max(T(A), T(B))`.

**Practical Example:**  
When **OSMS** opens the Principal Dashboard, it needs Student Attendance Summary, Fee Collection Stats, and Upcoming Events. Instead of awaiting three API calls one by one, `Future.wait` fires all three concurrently, cutting dashboard load time roughly by two-thirds.

**Code Example:**
```dart
Future<void> loadDashboard() async {
  // Runs all 3 API calls concurrently
  final results = await Future.wait([
    fetchAttendanceStats(),
    fetchFeeStats(),
    fetchNotices(),
  ]);
  print('Loaded ${results.length} dashboard sections');
}
```

**Follow-up Questions:**
1. *What happens if one `Future` inside `Future.wait` throws an error?*  
   **Answer:** By default, `Future.wait` fails fast and throws the first error once it occurs (though you can pass `eagerError: true` or handle each future with `.catchError()`).
2. *What is the execution order of `print('A')`, `Future(() => print('B'))`, and `scheduleMicrotask(() => print('C'))`?*  
   **Answer:** `A` (sync) → `C` (microtask queue) → `B` (event queue).

**Common Mistake:**  
Thinking `async`/`await` creates a background OS thread. It does not—it runs on the same single UI isolate and yields control back to the Event Loop while waiting for I/O. Heavy CPU loops still freeze the UI unless moved to an Isolate.

---

### Q11. What are Mixins in Dart, and how do they differ from inheritance and interfaces?
**Difficulty:** Intermediate  
**Priority:** Frequently Asked  

**Interview Answer:**  
A **Mixin** in Dart (`mixin MyMixin`) is a way to reuse a class's code across multiple class hierarchies without using single inheritance. Unlike `extends` (single parent inheritance) or `implements` (which forces you to override every method), `with` lets a class inherit concrete method implementations and state from multiple mixins. You can also restrict which classes can use a mixin using the `on` keyword.

**Detailed Explanation:**  
- Dart supports **single inheritance** (`extends` one class), **multiple interfaces** (`implements A, B`), and **multiple mixins** (`with M1, M2`).
- **Linearization:** If two mixins define the same method, the last one listed in `with M1, M2` wins (`M2`).
- **`mixin class` (Dart 3.0+):** Allows a type to be used both as a regular class (`extends`) and as a mixin (`with`). A plain `mixin` cannot be instantiated directly and has no constructors.
- **`on` constraint:** `mixin ValidationMixin on State<MyWidget>` restricts the mixin so it can only be applied to `State<MyWidget>` subclasses and can safely call `setState()` or access `widget`.

**Code Example:**
```dart
mixin LoggerMixin {
  void logInfo(String message) => print('[INFO] $message');
}

mixin RetryMixin {
  Future<T> retry<T>(Future<T> Function() task, {int attempts = 3}) async {
    for (var i = 0; i < attempts; i++) {
      try {
        return await task();
      } catch (_) {
        if (i == attempts - 1) rethrow;
      }
    }
    throw StateError('Unreachable');
  }
}

class SurveyApiService with LoggerMixin, RetryMixin {
  Future<void> syncSurvey() async {
    logInfo('Syncing survey...');
    await retry(() => Future.value());
  }
}
```

**Follow-up Questions:**
1. *Where have you seen mixins used in Flutter's own SDK?*  
   **Answer:** `SingleTickerProviderStateMixin` and `TickerProviderStateMixin` for `AnimationController`, and `AutomaticKeepAliveClientMixin` to keep tab views alive in a `TabBarView`.
2. *Can a `mixin` have a constructor?*  
   **Answer:** No, mixins cannot declare constructors.

**Common Mistake:**  
Using `extends` for shared utility behavior (like logging or form validation) when a `mixin` is cleaner and doesn't consume the single inheritance slot.

---

### Q12. Compare State Management approaches in Flutter: `setState`, `Provider`, `Riverpod`, and `BLoC`.
**Difficulty:** Intermediate  
**Priority:** Must Know  

**Interview Answer:**  
State management in Flutter ranges from built-in local state to scalable app-wide architectures:
- **`setState`**: Built-in, ideal for ephemeral local widget state (toggles, form tabs). Doesn't scale well across deep widget trees.
- **`Provider`**: Built on `InheritedWidget`; simple, official recommendation for small-to-medium apps, but relies on `BuildContext` and can throw runtime `ProviderNotFoundException`.
- **`Riverpod`**: Created by the author of Provider to fix its flaws—compile-time safe, independent of `BuildContext`, supports auto-dispose, caching, and `AsyncValue` out of the box.
- **`BLoC` (Business Logic Component)**: Event-driven architecture (`Events` → `Bloc` → `States`) using Streams. High boilerplate, but offers strict separation of concerns, great testability, and predictable state transitions for large enterprise teams.

**Comparison Table:**

| Criterion | `setState` | `Provider` | `Riverpod` | `BLoC` / `Cubit` |
| :--- | :--- | :--- | :--- | :--- |
| **Scope** | Single widget (ephemeral) | App / subtree | Global & scoped (no `BuildContext` needed) | Feature / App-wide |
| **Compile-Time Safety** | Yes | No (runtime `ProviderNotFoundException`) | Yes (compile-time safe) | Yes (with `BlocProvider` runtime lookup) |
| **Boilerplate** | Very Low | Low | Low–Medium | Medium (`Cubit`) to High (`BLoC`) |
| **Async Handling** | Manual (`bool isLoading`) | `FutureProvider` (basic) | Built-in `AsyncValue` (`when(data, loading, error)`) | Explicit `Loading`/`Loaded`/`Error` states |
| **Testability** | Widget tests only | Good | Excellent (pure Dart `ProviderContainer`) | Excellent (`blocTest` package) |
| **Best For** | UI-only local state | Small/medium apps, legacy codebases | Modern medium-to-large apps | Large teams needing strict event/state auditability |

**Practical Example:**  
In **OSMS** / **MPSS**, local UI state like expanding an accordion card uses `setState`, while shared app state like authentication, dashboard filters, and offline survey sync queues benefit from **Riverpod** or **BLoC/Cubit** so business logic stays decoupled from UI widgets and is easy to unit test.

**Follow-up Questions:**
1. *What is the difference between `Cubit` and `BLoC`?*  
   **Answer:** Both emit states, but `Cubit` exposes methods (like `increment()`) directly, whereas `BLoC` takes `Event` objects (`add(IncrementEvent())`) and maps them to states, enabling event transformations like `debounceTime`.
2. *Why did Riverpod drop the dependency on `BuildContext`?*  
   **Answer:** Because reading providers inside repositories, services, or `initState()` without `BuildContext` is much cleaner, and providers can depend on other providers safely without `ProxyProvider` hacks.

**Common Mistake:**  
Putting API calls or business logic inside `StatefulWidget` with `setState()` across dozens of screens, making unit testing impossible without rendering widgets.

---

### Q13. How does navigation work in Flutter? Compare `Navigator` 1.0 (`push`/`pop`), named routes, and `GoRouter`.
**Difficulty:** Intermediate  
**Priority:** Must Know  

**Interview Answer:**  
Flutter's **Navigator 1.0** is an imperative stack-based API using `Navigator.push()` and `Navigator.pop()` (or `pushNamed()`), which works well for simple mobile flows. However, Navigator 1.0 struggles with deep linking, web URLs, and complex nested navigation. **GoRouter** (built on Navigator 2.0's declarative `Router` API) solves this by offering declarative URL-based routing, path/query parameters, nested shell routes (for persistent bottom navigation bars), and built-in redirect guards for authentication.

**Detailed Explanation:**  
- **Imperative (`Navigator.push`):** You push a `MaterialPageRoute` onto a stack and optionally `await` a return value from `Navigator.pop(context, result)`.
- **Named Routes (`pushNamed`):** Maps string keys like `'/details'` in `MaterialApp.routes` or `onGenerateRoute`. Limited for dynamic URLs like `/surveys/42/edit` and web browser back/forward buttons.
- **`GoRouter`:** Official Flutter team package. Supports `context.go('/surveys/42')` (replaces stack to match URL) vs `context.push('/surveys/42')` (pushes onto stack), `redirect` callbacks for auth guards, and `StatefulShellRoute` for preserving tab state in `BottomNavigationBar`.

**Code Example:**
```dart
// Navigator 1.0
final result = await Navigator.push<bool>(
  context,
  MaterialPageRoute(builder: (_) => const EditProfileScreen()),
);

// GoRouter declarative setup with Auth Redirect
final router = GoRouter(
  redirect: (context, state) {
    final isLoggedIn = authService.isLoggedIn;
    if (!isLoggedIn && state.matchedLocation != '/login') return '/login';
    return null;
  },
  routes: [
    GoRoute(path: '/login', builder: (_, __) => const LoginScreen()),
    GoRoute(
      path: '/survey/:id',
      builder: (_, state) => SurveyScreen(id: state.pathParameters['id']!),
    ),
  ],
);
```

**Follow-up Questions:**
1. *In GoRouter, what is the difference between `context.go()` and `context.push()`?*  
   **Answer:** `context.go('/b')` replaces the navigation stack according to the route hierarchy (no back button if it's a top-level route), while `context.push('/b')` pushes `/b` on top of the current stack so the user can `pop()` back.
2. *How do you return data from a pushed screen in Navigator 1.0?*  
   **Answer:** `await Navigator.push(context, ...)` on the caller side, and `Navigator.pop(context, myResult)` on the popped screen.

**Common Mistake:**  
Using `Navigator.pushNamed` for complex deep links (like opening a specific student fee page from a push notification) instead of `GoRouter`, leading to fragile string parsing in `onGenerateRoute`.

---

### Q14. Compare `shared_preferences`, `flutter_secure_storage`, and `sqflite`/`Hive` for local storage in Flutter.
**Difficulty:** Intermediate  
**Priority:** Must Know  

**Interview Answer:**  
Choosing local storage in Flutter depends on data sensitivity and structure:
- **`shared_preferences`** stores small, non-sensitive key-value pairs (like dark mode or onboarding flags) using `NSUserDefaults` on iOS and `SharedPreferences` on Android—it is **not encrypted**.
- **`flutter_secure_storage`** stores sensitive secrets like JWT (JSON Web Token) access/refresh tokens using **Keychain** on iOS and **EncryptedSharedPreferences / Android Keystore** on Android.
- **`sqflite`** (relational SQLite) and **`Hive`** (fast NoSQL key-value box) are for structured, large, or offline-first datasets (like cached survey forms or student lists).

**Comparison Table:**

| Feature | `shared_preferences` | `flutter_secure_storage` | `sqflite` (SQLite) | `Hive` / `Isar` |
| :--- | :--- | :--- | :--- | :--- |
| **Data Model** | Simple key-value (`bool`, `int`, `String`) | Encrypted key-value (`String`) | Relational SQL tables | NoSQL key-value / object store |
| **Encryption** | None (plain text/XML) | Hardware-backed (Keychain / Keystore) | Optional (SQLCipher) | Built-in AES-256 support |
| **Performance (Large Data)** | Poor (loads all into memory) | Moderate (crypto overhead) | Good (indexed queries) | Very Fast (binary, lazy boxes) |
| **Best Use Case** | Theme, language, "Remember me" flag | JWT tokens, PINs, API keys | Complex relational offline data, joins | Fast offline caching of objects |

**Practical Example:**  
In **MPSS**, surveyors often work in rural areas with zero internet. We store the JWT auth token in `flutter_secure_storage`, user theme preference in `shared_preferences`, and draft survey responses in `sqflite` (or `Hive`) with a `isSynced` flag so they auto-upload once connectivity returns.

**Follow-up Questions:**
1. *Why shouldn't you store a JWT token in `shared_preferences`?*  
   **Answer:** On rooted Android devices or backups, `SharedPreferences` XML files can be read in plain text. `flutter_secure_storage` encrypts values using the OS Keystore/Keychain.
2. *When would you pick `sqflite` over `Hive`?*  
   **Answer:** When you need complex SQL queries, `JOIN`s, aggregations, or strict relational schemas with migrations.

**Common Mistake:**  
Storing large JSON arrays (e.g., 5,000 student records) as a single string inside `shared_preferences`, which slows down app startup because `SharedPreferences` loads its entire file into memory.

---

## Level 3 – Experienced (2–3 Years: Real-World Scenarios, Debugging & Architecture)

### Q15. How do you integrate REST APIs in Flutter? Compare `http` vs `dio`, and explain interceptors and auth token refresh.
**Difficulty:** Experienced (2–3 Years)  
**Priority:** Must Know  

**Interview Answer:**  
While Dart's official `http` package is lightweight and great for simple one-off requests, production apps like **OSMS** and **MPSS** typically use **`dio`** because it provides base URLs, timeouts, request cancellation (`CancelToken`), file upload/download progress, and **Interceptors**. An interceptor lets you globally attach `Authorization: Bearer <token>` headers to every outgoing request and automatically catch `401 Unauthorized` responses to refresh the JWT token and retry the failed request transparently.

**Comparison (`http` vs `dio`):**
- **`http`:** Minimalist, small binary footprint, no built-in interceptors or global base options.
- **`dio`:** Feature-rich HTTP client with `InterceptorsWrapper`, `BaseOptions` (timeouts, headers), `FormData` for multipart uploads, and `QueuedInterceptor` for serialized token refresh.

**Practical Example:**  
In **OSMS**, when a teacher's access token expires mid-session, a `QueuedInterceptor` in Dio pauses concurrent API calls, calls `/auth/refresh` once with the refresh token, saves the new access token in `flutter_secure_storage`, and retries the original requests without logging the user out.

**Code Example:**
```dart
class AuthInterceptor extends QueuedInterceptor {
  final Dio _dio;
  final FlutterSecureStorage _storage;

  AuthInterceptor(this._dio, this._storage);

  @override
  Future<void> onRequest(RequestOptions options, RequestInterceptorHandler handler) async {
    final token = await _storage.read(key: 'access_token');
    if (token != null) {
      options.headers['Authorization'] = 'Bearer $token';
    }
    handler.next(options);
  }

  @override
  Future<void> onError(DioException err, ErrorInterceptorHandler handler) async {
    if (err.response?.statusCode == 401) {
      // Refresh token logic here, then retry:
      // final response = await _dio.fetch(err.requestOptions);
      // return handler.resolve(response);
    }
    handler.next(err);
  }
}
```

**Follow-up Questions:**
1. *Why use `QueuedInterceptor` instead of a regular `Interceptor` for token refresh?*  
   **Answer:** If 3 dashboard API calls fail with `401` simultaneously, a regular `Interceptor` would trigger 3 parallel `/refresh` calls (causing a race condition). `QueuedInterceptor` processes them sequentially so only one refresh call happens.
2. *How do you handle API timeouts properly?*  
   **Answer:** Configure `connectTimeout`, `sendTimeout`, and `receiveTimeout` in Dio's `BaseOptions` so requests don't hang indefinitely on flaky mobile networks.

**Common Mistake:**  
Using `Interceptor` without `QueuedInterceptor` for JWT refresh, or forgetting to handle `SocketException` / `DioExceptionType.connectionTimeout` cleanly.

---

### Q16. How do you handle JSON serialization and deserialization in Flutter? Compare manual `fromJson`/`toJson` vs `json_serializable` and `freezed`.
**Difficulty:** Experienced (2–3 Years)  
**Priority:** Must Know  

**Interview Answer:**  
Dart does not allow runtime reflection (`dart:mirrors`) in Flutter AOT builds for tree-shaking and binary-size reasons. Therefore, JSON conversion uses either **manual `fromJson`/`toJson` factory constructors** (via `dart:convert`'s `jsonDecode`) or **compile-time code generation** using `json_serializable` and `freezed`. Manual parsing is fine for 2–3 simple models, whereas `json_serializable` + `freezed` eliminates typo bugs, generates `copyWith`, value equality (`==`), and union types for larger apps.

**Detailed Explanation:**  
- **Manual (`factory User.fromJson(Map<String, dynamic> json)`):** Zero build_runner setup, fast compilation, but error-prone for nested objects, nullable defaults, and `snake_case` to `camelCase` mapping.
- **`json_serializable`:** Annotate class with `@JsonSerializable()` and run `dart run build_runner build` to generate `.g.dart` files.
- **`freezed`:** Builds on top of `json_serializable` to generate **immutable** data classes, deep `copyWith()`, `==`/`hashCode`, `toString()`, and sealed/union classes (great for BLoC/Riverpod states).

**Code Example:**
```dart
// Manual approach (good for small DTOs)
class StudentDto {
  final int id;
  final String fullName;

  StudentDto({required this.id, required this.fullName});

  factory StudentDto.fromJson(Map<String, dynamic> json) {
    return StudentDto(
      id: json['id'] as int,
      fullName: json['full_name'] as String? ?? 'Unknown',
    );
  }

  Map<String, dynamic> toJson() => {'id': id, 'full_name': fullName};
}
```

**Follow-up Questions:**
1. *Why doesn't Flutter support runtime reflection like C#'s `System.Text.Json` or Java's Gson?*  
   **Answer:** Runtime reflection prevents AOT **tree-shaking** (removing unused code), which would bloat mobile app sizes and hurt startup performance.
2. *What happens if the backend sends an `int` where your model expects a `double` (e.g., `100` instead of `100.0`)?*  
   **Answer:** `json['amount'] as double` throws a `TypeError`! Always cast `(json['amount'] as num).toDouble()`.

**Common Mistake:**  
Casting `json['items'] as List<Item>` directly—`jsonDecode` returns `List<dynamic>`, so you must map each element: `(json['items'] as List).map((e) => Item.fromJson(e)).toList()`.

---

### Q17. How do you implement Push Notifications using Firebase Cloud Messaging (FCM) and Local Notifications in Flutter?
**Difficulty:** Experienced (2–3 Years)  
**Priority:** Frequently Asked  

**Interview Answer:**  
Push notifications in Flutter typically combine **`firebase_messaging`** (FCM) for remote delivery and **`flutter_local_notifications`** for displaying heads-up banners when the app is in the **foreground**. FCM handles three app states differently: **Terminated** (`getInitialMessage()`), **Background** (`onMessageOpenedApp` + top-level `@pragma('vm:entry-point')` background handler), and **Foreground** (`FirebaseMessaging.onMessage`, where OS does *not* auto-show a banner, so we trigger a local notification manually).

**Detailed Explanation:**  
1. **Setup & Permissions:** Request notification permission (`requestPermission()` on iOS and Android 13+ `POST_NOTIFICATIONS`), retrieve the FCM device token via `FirebaseMessaging.instance.getToken()`, and send it to the .NET backend API so the server can target that user/device. Also listen to `onTokenRefresh`.
2. **Three Notification States:**
   - **Foreground:** `FirebaseMessaging.onMessage.listen(...)` fires. Show a local notification via `flutter_local_notifications` using an Android `NotificationChannel`.
   - **Background (tapped):** `FirebaseMessaging.onMessageOpenedApp.listen(...)` fires when the user taps the notification. Navigate to the target screen using `payload`.
   - **Terminated (cold start):** Check `FirebaseMessaging.instance.getInitialMessage()` on app startup to handle deep-link navigation.

**Practical Example:**  
In **OSMS**, when the school admin publishes exam results or fee reminders from the .NET backend, FCM delivers a data+notification payload. Tapping it deep-links the parent directly to the Fee Due screen via `GoRouter`.

**Code Example:**
```dart
@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  await Firebase.initializeApp();
  // Handle silent data sync if needed
}

void setupNotifications() {
  FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);

  FirebaseMessaging.onMessage.listen((RemoteMessage message) {
    // App is in foreground -> trigger flutter_local_notifications.show(...)
    print('Foreground notification: ${message.notification?.title}');
  });

  FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
    final route = message.data['route'];
    if (route != null) {
      // Navigate using GoRouter / navigatorKey
    }
  });
}
```

**Follow-up Questions:**
1. *Why is `@pragma('vm:entry-point')` required on the FCM background handler?*  
   **Answer:** In AOT release builds, Flutter's tree-shaker will strip out functions that aren't called from Dart's main entry point. `@pragma('vm:entry-point')` tells the compiler to keep it so native Android/iOS code can invoke it in a background isolate.
2. *What is the difference between an FCM Notification message and a Data-only message?*  
   **Answer:** A Notification message has a `notification` block and is auto-displayed by the OS when backgrounded. A Data-only message only has `data` and wakes your background handler so you can customize or silently sync data.

**Common Mistake:**  
Expecting FCM to automatically show a popup banner while the app is open in the foreground, and wondering why nothing appears on screen.

---

### Q18. How do you design robust Error Handling in a production Flutter app (`try/catch`, `FlutterError.onError`, `PlatformDispatcher.instance.onError`, and retry UI)?
**Difficulty:** Experienced (2–3 Years)  
**Priority:** Must Know  

**Interview Answer:**  
Production error handling in Flutter has three layers:
1. **Local/API errors:** Catch specific exceptions (`DioException`, `FormatException`) in repositories and map them to user-friendly domain failures (e.g., "No internet connection" vs "Server error"), rendering a clean **Retry UI** with a button rather than raw stack traces.
2. **Framework (Widget/Layout) errors:** Override `FlutterError.onError` in `main()` to log widget build/layout exceptions to Crashlytics/Sentry, and optionally customize `ErrorWidget.builder` so users don't see the scary red screen in debug/release.
3. **Uncaught Async/Platform errors:** Set `PlatformDispatcher.instance.onError` (modern replacement for `runZonedGuarded`) to catch unhandled asynchronous exceptions globally.

**Code Example:**
```dart
void main() {
  WidgetsFlutterBinding.ensureInitialized();

  // 1. Catch Flutter framework errors (build, layout, paint)
  FlutterError.onError = (FlutterErrorDetails details) {
    FlutterError.presentError(details);
    // Crashlytics.recordFlutterFatalError(details);
  };

  // 2. Catch uncaught async/platform errors
  PlatformDispatcher.instance.onError = (error, stack) {
    // Crashlytics.recordError(error, stack, fatal: true);
    return true; // Mark as handled
  };

  runApp(const MyApp());
}
```

**Follow-up Questions:**
1. *What does a user see in release mode if a widget throws during `build()` and you haven't customized `ErrorWidget.builder`?*  
   **Answer:** In debug mode, they see the Red Screen of Death with the stack trace. In release mode, they see a plain **grey box**, which looks broken—so setting a friendly `ErrorWidget.builder` is a good practice.
2. *How do you structure API error handling cleanly with Riverpod or BLoC?*  
   **Answer:** Return a sealed `Result<T>` / `Either<Failure, T>` from the repository, or let `AsyncValue` / `Bloc` emit an `ErrorState(message, onRetry)` that renders an `ErrorRetryWidget`.

**Common Mistake:**  
Swallowing exceptions with empty `catch (e) {}` blocks or showing raw `e.toString()` (like `DioException [connection error]...`) directly to end users.

---

### Q19. How do you optimize Flutter app performance (`const` constructors, `ListView.builder`, avoiding heavy work in `build()`, image caching)?
**Difficulty:** Experienced (2–3 Years)  
**Priority:** Must Know  

**Interview Answer:**  
To maintain a smooth 60/120 FPS in Flutter, you minimize unnecessary widget rebuilds and keep the UI isolate under the 16ms (or 8ms) frame budget:
1. **Use `const` constructors:** `const` widgets are canonicalized at compile time and skipped during parent rebuilds (`identical(oldWidget, newWidget)` is `true`).
2. **Use `ListView.builder` / `SliverList`:** Lazily builds only the items currently visible on screen, rather than `ListView(children: [...])` or `SingleChildScrollView` + `Column` which builds all 1,000 items upfront.
3. **Keep `build()` pure and fast:** Never perform API calls, JSON parsing, sorting, or heavy filtering inside `build()`. Do it in `initState()`, state notifiers, or Isolates.
4. **Image Caching & Sizing:** Use `cached_network_image` for network photos and pass `cacheWidth` / `cacheHeight` (or `memCacheWidth`) so Flutter decodes images at display resolution instead of loading 4K bitmaps into RAM.

**Practical Example:**  
In **OSMS**, the student directory can have over `[Fill in: student count]` students with profile photos. Switching from `SingleChildScrollView` + `Column` to `ListView.builder` with `const` list tiles and `memCacheWidth: 120` on avatars eliminated scroll jank and cut memory usage dramatically.

**Code Example:**
```dart
ListView.builder(
  itemCount: students.length,
  itemBuilder: (context, index) {
    final student = students[index];
    return ListTile(
      leading: CachedNetworkImage(
        imageUrl: student.avatarUrl,
        memCacheWidth: 100, // Decode at thumbnail size, not 4K!
        placeholder: (_, __) => const CircleAvatar(child: Icon(Icons.person)),
      ),
      title: Text(student.name),
      trailing: const Icon(Icons.chevron_right), // const skipped on rebuild
    );
  },
)
```

**Follow-up Questions:**
1. *How do you profile jank in Flutter?*  
   **Answer:** Run in `--profile` mode (never debug!) and open **Flutter DevTools** → Performance tab to inspect UI thread vs Raster thread frame times and find shader or layout bottlenecks.
2. *When should you use `RepaintBoundary`?*  
   **Answer:** Wrap a frequently animating widget (like a spinning loader or live chart) in `RepaintBoundary` so its repainting doesn't force static sibling widgets to repaint.

**Common Mistake:**  
Using `Opacity` widget inside animations—`Opacity` triggers an expensive `saveLayer()` call on the GPU. Prefer `AnimatedOpacity` or `FadeTransition`, or apply alpha directly to `Color.withValues(alpha: ...)` for containers/text.

---

### Q20. What are Isolates in Dart, and when should you use `Isolate.run` or `compute()` in Flutter?
**Difficulty:** Experienced (2–3 Years)  
**Priority:** Frequently Asked  

**Interview Answer:**  
Unlike threads in C# or Java that share memory and require locks/mutexes, Dart uses **Isolates**—independent workers with their own **isolated memory heap** and **event loop**, communicating solely by passing messages over ports. Because memory isn't shared, there are no race conditions or locks. You should offload work to a background isolate using `Isolate.run()` (Dart 2.19+) or Flutter's `compute()` whenever you have CPU-intensive tasks—such as parsing a massive JSON payload, encrypting files, or processing images—that would take longer than 16ms and freeze the UI.

**Detailed Explanation:**  
- **UI Isolate (`main`):** Runs all widget builds, animations, and event handlers.
- **`Isolate.run(() => heavyWork())`:** Modern, clean API that spawns a short-lived isolate, runs the closure, returns the result as a `Future`, and automatically kills the isolate.
- **`compute(fn, arg)`:** Flutter's wrapper around `Isolate.run` (historically used before `Isolate.run` existed; now `Isolate.run` is preferred in pure Dart code).
- **Important limitation:** Background isolates cannot access Flutter UI (`BuildContext`, `setState`) or platform channel plugins easily (though `BackgroundIsolateBinaryMessenger` exists in Flutter 3.7+ for plugins).

**Code Example:**
```dart
// Heavy JSON parsing off the UI thread
Future<List<SurveyRecord>> parseLargeSurveyJson(String rawJson) async {
  return await Isolate.run(() {
    final List<dynamic> decoded = jsonDecode(rawJson) as List<dynamic>;
    return decoded
        .map((e) => SurveyRecord.fromJson(e as Map<String, dynamic>))
        .toList();
  });
}
```

**Follow-up Questions:**
1. *Should you use an Isolate for a normal REST API call?*  
   **Answer:** No! Network I/O is already asynchronous and non-blocking on the main isolate. Only use an Isolate if the *JSON parsing* or *encryption* of that response is huge enough to cause frame drops.
2. *What is the difference between `async/await` and `Isolate.run`?*  
   **Answer:** `async/await` runs on the same isolate (concurrency for I/O), whereas `Isolate.run` spawns a separate OS thread/isolate (true parallelism for CPU-bound work).

**Common Mistake:**  
Trying to pass non-sendable objects (like a `Socket`, `BuildContext`, or `StreamController`) into `Isolate.run()`, which throws an `ArgumentError` because only certain types can cross isolate boundaries.

---

## Level 4 – Tricky and Follow-up Questions (Edge Cases & Interviewer Traps)

### Q21. Why does calling `ScaffoldMessenger.of(context)` or `Navigator.of(context)` sometimes throw an error inside `build()`, and how does `Builder` fix it?
**Difficulty:** Tricky / Follow-up  
**Priority:** Must Know  

**Interview Answer:**  
If you create a `Scaffold` inside a widget's `build(BuildContext context)` method and immediately call `Scaffold.of(context)` (or `Navigator.of(context)` above `MaterialApp`) using that *same* `context`, it fails because `context` belongs to the **parent** widget *above* the `Scaffold`—not below it. Wrapping the child in a **`Builder`** widget creates a new, nested `BuildContext` located *underneath* the `Scaffold` in the Element tree, allowing `.of(innerContext)` to walk up and find the `Scaffold` successfully.

**Code Example:**
```dart
@override
Widget build(BuildContext context) {
  return Scaffold(
    body: Builder(
      // innerContext is a child of Scaffold, so Scaffold.of(innerContext) works!
      builder: (innerContext) => ElevatedButton(
        onPressed: () {
          Scaffold.of(innerContext).openDrawer();
        },
        child: const Text('Open Drawer'),
      ),
    ),
  );
}
```

**Follow-up Questions:**
1. *What is an even cleaner alternative to `Builder`?*  
   **Answer:** Extract the button or body into its own `StatelessWidget` / `StatefulWidget`—its `build(context)` automatically gets a child `BuildContext` below `Scaffold`.
2. *Why does `ScaffoldMessenger.of(context)` usually work even without `Builder`?*  
   **Answer:** Because `MaterialApp` provides a root `ScaffoldMessenger` above your pages, so `context` inside any page already has a `ScaffoldMessenger` ancestor.

**Common Mistake:**  
Thinking `Builder` is just a syntax wrapper with no purpose—its sole job is to introduce a fresh `BuildContext` deeper in the tree.

---

### Q22. Why does `FutureBuilder` re-trigger the API call on every `setState()` if you create the `Future` inside `build()`?
**Difficulty:** Tricky / Follow-up  
**Priority:** Must Know  

**Interview Answer:**  
`FutureBuilder` checks in its `didUpdateWidget` whether `widget.future != oldWidget.future`. If you write `FutureBuilder(future: fetchUsers(), ...)` directly inside `build()`, every single rebuild (from `setState`, keyboard opening, or parent animation) calls `fetchUsers()`, creating a **brand-new `Future` instance**. `FutureBuilder` sees a different `Future` reference, resets to `ConnectionState.waiting`, and fires the API call all over again.

**Code Example:**
```dart
// BAD: Triggers API call on every rebuild!
@override
Widget build(BuildContext context) {
  return FutureBuilder(future: api.getDashboard(), builder: ...);
}

// GOOD: Store the Future in initState()
late final Future<Dashboard> _dashboardFuture;
@override
void initState() {
  super.initState();
  _dashboardFuture = api.getDashboard();
}
```

**Follow-up Questions:**
1. *How do you implement a "Pull to Refresh" with a cached `_dashboardFuture`?*  
   **Answer:** Inside `onRefresh`, call `setState(() { _dashboardFuture = api.getDashboard(); });`—now intentionally assigning a new `Future` instance triggers `FutureBuilder` to reload.

**Common Mistake:**  
Blaming `FutureBuilder` for "being buggy" when the real issue is recreating the `Future` inside `build()`.

---

### Q23. What is the difference between `late` and nullable (`?`), and when can `late` cause a runtime crash?
**Difficulty:** Tricky / Follow-up  
**Priority:** Frequently Asked  

**Interview Answer:**  
A nullable variable (`String?`) explicitly allows `null` as a valid value and forces you to handle `null` at compile time. A `late` variable (`late String`) is **non-nullable**—it tells the compiler *"Trust me, I will assign a non-null value before anyone reads it."* If you read a `late` variable before initializing it, Dart throws a **`LateInitializationError`** at runtime—bringing back the exact runtime crash null safety was meant to prevent.

**Detailed Explanation:**  
Two extra subtleties of `late`:
1. **`late` + `final`:** Can only be assigned *once*; a second assignment throws `LateInitializationError: Field has already been initialized`.
2. **Lazy evaluation:** `late final data = expensiveCompute();` does **not** run `expensiveCompute()` when the object is constructed; it runs lazily the very first time `data` is accessed.

**Follow-up Questions:**
1. *When is `late` genuinely the right choice?*  
   **Answer:** When a field cannot be initialized in the constructor because it depends on `initState()` (like `TabController` or `AnimationController`), and is guaranteed to be set before `build()` reads it.

**Common Mistake:**  
Using `late` for API response fields on a model or state class instead of `String?`—if the user navigates or `build()` runs before the API completes, reading the `late` field crashes the app.

---

### Q24. Why should you NEVER use `setState()` after an `await` without checking `mounted`, and how do `Keys` prevent state bugs in lists?
**Difficulty:** Tricky / Follow-up  
**Priority:** Must Know  

**Interview Answer:**  
1. **`mounted` after `await`:** While an async API call is in flight, the user might press the Back button, destroying the widget and unmounting its `State`. When the `await` resumes and calls `setState()` on an unmounted `State`, Flutter throws `setState() called after dispose()`. Checking `if (!mounted) return;` (or `if (!context.mounted) return;` before using `BuildContext` across async gaps) prevents this crash.
2. **`Keys` in dynamic lists:** Flutter matches Widgets to Elements by `runtimeType` and position. If you reorder, insert, or delete `StatefulWidget` items in a list without `Key`s (like `ValueKey(item.id)`), Flutter reuses the `Element`/`State` at index 0 for the new item at index 0—causing the wrong item to stay checked or keep old text!

**Code Example:**
```dart
Future<void> _submitSurvey() async {
  await api.submit();
  if (!mounted) return; // Guard against user navigating away during await
  setState(() => _isSaved = true);
  ScaffoldMessenger.of(context).showSnackBar(
    const SnackBar(content: Text('Saved!')),
  );
}

// Dynamic list of stateful items MUST use Keys
ListView(
  children: surveys.map((s) => SurveyTile(key: ValueKey(s.id), survey: s)).toList(),
)
```

**Follow-up Questions:**
1. *What is the difference between `ValueKey`, `ObjectKey`, `UniqueKey`, and `GlobalKey`?*  
   **Answer:** `ValueKey` compares by value (e.g., `id`); `ObjectKey` compares object identity; `UniqueKey` creates a new unique key every time (forces recreation if placed in `build()`); `GlobalKey` is expensive and preserves state across different parts of the tree or lets you access `State` externally (e.g., `FormState`).

**Common Mistake:**  
Putting `UniqueKey()` inside `build()` for a `StatefulWidget`—that forces Flutter to destroy and recreate the `State` on *every single rebuild*, losing user input and restarting animations.

---

## Quick Revision Cheat Sheet

- **Compilation:** **JIT** in Debug (Hot Reload) | **AOT** in Release (Native ARM/x64, 60/120 FPS).
- **Null Safety:** Non-nullable by default; `?` (nullable), `?.` (safe access), `??` (fallback), `!` (avoid if possible), `late` (deferred init—crashes if read before set).
- **Async:** `Future<T>` (1 value) vs `Stream<T>` (many values). Event Loop drains **Microtask Queue** completely before each **Event Queue** item. Use `Future.wait` for parallel APIs; use `Isolate.run` for heavy CPU work (>16ms).
- **3 Trees:** **Widget** (immutable blueprint) → **Element** (mutable lifecycle, *is* `BuildContext`) → **RenderObject** (layout: *Constraints go down, Sizes go up, Parent sets position*). Engine: **Impeller** (pre-compiled shaders, no jank).
- **Lifecycle:** `createState` → `initState` (once, no `Theme.of`) → `didChangeDependencies` → `build` → `didUpdateWidget` (parent prop change) → `deactivate` → `dispose` (clean controllers/streams). Always check `if (!mounted) return;` after `await`.
- **State Management:** `setState` (local UI) | `Provider` (InheritedWidget wrapper) | `Riverpod` (compile-safe, no `BuildContext`, `AsyncValue`) | `BLoC` (Event → State streams, enterprise auditability).
- **Navigation:** `Navigator.push/pop` (imperative) vs `GoRouter` (declarative, deep links, auth `redirect`, `StatefulShellRoute`).
- **Storage:** `shared_preferences` (flags) | `flutter_secure_storage` (JWT tokens) | `sqflite` / `Hive` (offline structured data).
- **Networking & JSON:** `dio` + `QueuedInterceptor` (JWT refresh) + `json_serializable` / `freezed` (no runtime reflection in Flutter).
- **Performance:** `const` constructors, `ListView.builder`, `memCacheWidth` on images, `ValueKey(id)` on dynamic stateful lists, never do heavy work or create `Future`s inside `build()`.
