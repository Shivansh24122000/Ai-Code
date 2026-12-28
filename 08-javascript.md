# Category 8: JavaScript — Interview Preparation Guide

> **Target Role:** .NET Full-Stack Developer (2–3 Years Experience)  
> **Runtime & Standards Baseline:** ECMAScript 2024+ (ES6–ES2024), Modern Browser APIs, Node.js LTS (ESM & CJS)  
> **Focus:** Core Language Mechanics, Asynchronous JavaScript, Browser/DOM Internals, Modern ES6+ Patterns, and Output-Based Interview Traps

---

## Table of Contents

- [Level 1 – Beginner (Q1–Q6)](#level-1--beginner)
- [Level 2 – Intermediate (Q7–Q13)](#level-2--intermediate)
- [Level 3 – Experienced (2–3 Years) (Q14–Q19)](#level-3--experienced-23-years)
- [Level 4 – Tricky and Follow-up Questions (Output-Based) (Q20–Q29)](#level-4--tricky-and-follow-up-questions)
- [Quick Revision Cheat Sheet](#quick-revision-cheat-sheet)

---

## Level 1 – Beginner

---

**Q1. What are the data types in JavaScript? Explain primitives vs reference types, why `typeof null === "object"`, and `==` vs `===`.**

**Difficulty:** Beginner  
**Priority:** Must Know

**Interview Answer:**  
JavaScript has **7 primitive data types** (`string`, `number`, `bigint`, `boolean`, `undefined`, `symbol`, `null`) and **1 non-primitive (reference) type** (`object`, which includes plain objects, arrays, functions, dates, `Map`, `Set`, etc.). Primitives are immutable and stored/copied by value, whereas objects are mutable and copied by reference. `typeof null` returns `"object"` due to a historic bug from the very first JavaScript engine implementation in 1995 where type tags used `000` for objects and `null` was represented as the null pointer (`0x00`). Finally, `==` (loose equality) performs type coercion before comparing, while `===` (strict equality) compares both value and type without coercion.

**Detailed Explanation:**  
- **Primitives (Immutable, Value Semantics):** When you assign a primitive `b = a`, a copy of the value is created. Changing `b` never affects `a`.
- **Reference Types (Mutable, Reference Semantics):** Variables hold a memory reference (pointer) to the object on the heap. Assigning `obj2 = obj1` copies the reference, not the object itself, so mutating `obj2.name` mutates `obj1.name`.
- **Why `typeof null === "object"`:** In the original C implementation of JS, values were stored with a 1–3 bit type tag. Objects had tag `000`, and `null` was represented as the machine `NULL` pointer (all zeros), so `typeof` misread `null` as an object. Changing it later would have broken existing web code, so it remains in the ECMAScript specification.
- **Loose (`==`) vs Strict (`===`) Equality:**

| Feature | `==` (Loose Equality) | `===` (Strict Equality) |
| :--- | :--- | :--- |
| **Type Coercion** | Yes — converts operands to a common type first | No — returns `false` immediately if types differ |
| **Example: `5 == "5"`** | `true` (`"5"` coerced to `5`) | `false` (`number` !== `string`) |
| **Example: `null == undefined`** | `true` (special spec rule) | `false` |
| **Example: `0 == false`** | `true` (`false` coerced to `0`) | `false` |
| **Best Practice** | Avoid except `x == null` (checks both `null` & `undefined`) | **Default choice** in modern JS/TS |

**Practical Example:**  
In Angular/React forms or API query parameters, values often arrive as strings (e.g., `"0"` or `""`). Using `==` can cause subtle bugs where `"" == 0` evaluates to `true`, whereas `===` prevents unintended coercion.

**Code Example:**
```javascript
// Primitives (by value) vs Objects (by reference)
let a = 10;
let b = a;
b = 20;
console.log(a); // 10 (unchanged)

let user1 = { name: "Shivansh" };
let user2 = user1;
user2.name = "Rahul";
console.log(user1.name); // "Rahul" (mutated via shared reference)

// typeof quirks
console.log(typeof null);        // "object" (legacy bug)
console.log(typeof []);          // "object" (use Array.isArray([]) -> true)
console.log(typeof (() => {}));  // "function" (callable object)
console.log(typeof NaN);         // "number" (Not-a-Number is still numeric type)
```

**Follow-up Questions:**
1. **How do you reliably check if a value is `null` or an array?**  
   Use `val === null` for `null` and `Array.isArray(val)` for arrays.
2. **What is `Object.is(a, b)` and how does it differ from `===`?**  
   `Object.is` behaves like `===` except `Object.is(NaN, NaN)` is `true` (whereas `NaN === NaN` is `false`) and `Object.is(+0, -0)` is `false` (whereas `+0 === -0` is `true`). React uses `Object.is` internally for state comparison.
3. **Why does `typeof NaN` return `"number"`?**  
   `NaN` represents an invalid numeric operation result (e.g., `0 / 0` or `Number("abc")`) under the IEEE 754 floating-point standard, so its type is still `number`. Use `Number.isNaN(val)` to test for it.

**Common Mistake:**  
Using `isNaN("hello")` instead of `Number.isNaN("hello")`. Global `isNaN` coerces `"hello"` to `NaN` and returns `true`, whereas `Number.isNaN` does not coerce and correctly returns `false`.

---

**Q2. What is the difference between `var`, `let`, and `const`? Explain Temporal Dead Zone (TDZ).**

**Difficulty:** Beginner  
**Priority:** Must Know

**Interview Answer:**  
`var` is function-scoped (or global-scoped), can be redeclared and reassigned, and is hoisted and initialized to `undefined`. `let` and `const` are block-scoped (`{ ... }`), cannot be redeclared in the same scope, and are hoisted without initialization—placing them in the **Temporal Dead Zone (TDZ)** from the start of the block until their declaration line is executed. Accessing a `let` or `const` variable in the TDZ throws a `ReferenceError`. `const` additionally requires immediate initialization and prevents reassignment of the binding (though object/array contents remain mutable).

**Detailed Explanation:**  
- **Legacy vs Modern:** `var` was the only declaration keyword before ES6 (2015). Modern JavaScript uses `const` by default, `let` only when reassignment is required, and avoids `var` completely.
- **Temporal Dead Zone (TDZ):** During the creation phase of an execution context, the JS engine allocates memory for `let`/`const` bindings, so it *knows* the variable exists in that block. However, they remain *uninitialized* until execution reaches the `let`/`const` statement. Any read or write during that window throws `ReferenceError: Cannot access 'x' before initialization`.

| Feature | `var` (Legacy) | `let` (ES6+) | `const` (ES6+) |
| :--- | :--- | :--- | :--- |
| **Scope** | Function / Global | Block (`{ }`) | Block (`{ }`) |
| **Hoisting & Init** | Hoisted, initialized to `undefined` | Hoisted, **uninitialized (TDZ)** | Hoisted, **uninitialized (TDZ)** |
| **Redeclaration (same scope)** | Allowed | `SyntaxError` | `SyntaxError` |
| **Reassignment** | Allowed | Allowed | `TypeError` |
| **Global Object (`window`) Property** | Yes (in global scope) | No | No |
| **Must Initialize on Declaration** | No | No | Yes (`SyntaxError` if omitted) |

**Practical Example:**  
In a loop or `if` block, `var` leaks outside `{ }` and can accidentally overwrite outer variables or attach to `window`, causing hard-to-trace bugs. `const` and `let` keep state strictly confined to the block.

**Code Example:**
```javascript
if (true) {
  var a = 1;
  let b = 2;
  const c = 3;
}
console.log(a); // 1 (leaked out of block)
// console.log(b); // ReferenceError: b is not defined

// Temporal Dead Zone (TDZ)
{
  // TDZ for `score` starts here
  // console.log(score); // ReferenceError: Cannot access 'score' before initialization
  let score = 100;       // TDZ ends here
  console.log(score);    // 100
}

// const prevents reassignment, NOT mutation
const user = { role: "Trainee" };
user.role = "ASE"; // Valid!
// user = {};      // TypeError: Assignment to constant variable
```

**Follow-up Questions:**
1. **How do you make a `const` object completely immutable?**  
   Use `Object.freeze(obj)` for shallow immutability, or write a recursive freeze helper for nested objects.
2. **Does `typeof undeclaredVar` throw an error inside the TDZ?**  
   For a truly undeclared variable, `typeof undeclaredVar` safely returns `"undefined"`. Inside a TDZ (where `let x` exists later in the block), `typeof x` *throws* `ReferenceError`!

**Common Mistake:**  
Thinking `const` makes objects or arrays immutable. `const` only freezes the *variable binding* (the reference), not the heap object it points to.

---

**Q3. Explain Scope in JavaScript (Global, Function, Block, and Lexical Scope).**

**Difficulty:** Beginner  
**Priority:** Must Know

**Interview Answer:**  
Scope determines the accessibility and lifetime of variables. JavaScript has **Global Scope** (accessible everywhere), **Function Scope** (variables declared inside a function with `var`/`let`/`const` are local to it), and **Block Scope** (variables declared with `let`/`const` inside `{ ... }` like `if` or `for` are confined to that block). JavaScript also uses **Lexical (Static) Scope**, meaning a function's outer scope is determined by *where it is written in the source code*, not where it is called at runtime.

**Detailed Explanation:**  
- **Scope Chain:** When a variable is referenced, the JS engine looks in the current scope first, then walks outward through parent lexical scopes until it reaches the global scope. If not found, it throws a `ReferenceError` (in strict mode) or implicitly creates a global property (in sloppy mode—another reason `"use strict"` / ES modules matter).
- **Lexical Scope vs Dynamic Scope:** Because JS is lexically scoped, an inner function always remembers the environment where it was *defined*, which is the foundation of closures.

**Practical Example:**  
When passing a callback function from a React/Angular component to a third-party utility library, the callback still has access to the component's local variables because of lexical scope—even though the utility invokes it from a completely different module.

**Code Example:**
```javascript
const appName = "MPOnline Portal"; // Global / Module scope

function outer() {
  const department = "Engineering"; // Function scope

  if (true) {
    const role = "Full-Stack"; // Block scope
    console.log(appName, department, role); // All accessible
  }
  // console.log(role); // ReferenceError (block-scoped)

  function inner() {
    console.log(department); // Lexical scope: accesses `department` from `outer`
  }
  return inner;
}

const fn = outer();
fn(); // "Engineering" — lexical scope is preserved at definition site
```

**Follow-up Questions:**
1. **What is Module Scope in ESM?**  
   In ECMAScript Modules (`import`/`export`), top-level variables are scoped to that module file rather than polluting the global `window` object.
2. **What happens if you assign to an undeclared variable without `"use strict"`?**  
   In non-strict mode, `x = 10` silently creates a property on `window` (global leak). In strict mode (and all ES modules), it throws a `ReferenceError`.

**Common Mistake:**  
Assuming a function's scope depends on *where it is called* (dynamic scope) rather than *where it is defined* (lexical scope).

---

**Q4. What is Hoisting in JavaScript? How does it behave for `var`, `let`/`const`, and function declarations vs function expressions?**

**Difficulty:** Beginner  
**Priority:** Must Know

**Interview Answer:**  
Hoisting is JavaScript's behavior of allocating memory for variable and function declarations during the **Creation Phase** of an execution context before code executes line-by-line. **Function declarations** are hoisted completely (both name and body), so they can be called before their definition. **`var` declarations** are hoisted and initialized to `undefined`. **`let` and `const`** are hoisted too, but remain uninitialized in the TDZ. **Function expressions** (including arrow functions assigned to `var`/`let`/`const`) follow the hoisting rules of their variable keyword—not function hoisting.

**Detailed Explanation:**  
Every execution context runs in two phases:
1. **Creation Phase:** Scans for declarations. `function foo() {}` gets its full reference stored. `var x` gets initialized to `undefined`. `let y` / `const z` are registered in the scope but left uninitialized (TDZ).
2. **Execution Phase:** Runs code top-to-bottom and assigns values.

**Code Example:**
```javascript
greet(); // "Hello!" (Function declaration is fully hoisted)
function greet() {
  console.log("Hello!");
}

console.log(a); // undefined (`var` hoisted & initialized to undefined)
var a = 5;

// Function expression with `var`
// sayHi(); // TypeError: sayHi is not a function (because `sayHi` is `undefined`)
var sayHi = function () {
  console.log("Hi!");
};

// Function expression with `const`
// arrowFn(); // ReferenceError: Cannot access 'arrowFn' before initialization (TDZ)
const arrowFn = () => console.log("Arrow");
```

**Follow-up Questions:**
1. **What happens if a `var` and a `function` have the same name?**  
   During hoisting, function declarations take precedence over `var` declarations, but once execution reaches `var x = 10`, the assignment overwrites the function reference.
2. **Are `class` declarations hoisted?**  
   Yes, like `let` and `const`, ES6 `class` declarations are hoisted into the TDZ, so instantiating `new MyClass()` before its declaration throws a `ReferenceError`.

**Common Mistake:**  
Saying "`let` and `const` are not hoisted." They *are* hoisted (the engine knows they exist in the block, which is why they shadow outer variables and throw `ReferenceError: Cannot access before initialization`), they just aren't initialized until their declaration line.

---

**Q5. Explain Destructuring, Spread (`...`), and Rest (`...`) operators with examples.**

**Difficulty:** Beginner  
**Priority:** Frequently Asked

**Interview Answer:**  
**Destructuring** unpacks values from arrays or properties from objects into distinct variables concisely. Although both use the `...` syntax, **Spread** expands an iterable or object into individual elements/properties (used in function calls, array/object literals), whereas **Rest** collects multiple remaining elements or function arguments into a single array or object (used in function parameters and destructuring).

**Detailed Explanation:**  
- **Destructuring** supports renaming (`const { name: userName } = user`), default values (`const { role = "Guest" } = user`), and nested unpacking.
- **Spread (`...`)** creates shallow copies and merges arrays/objects immutably—a core pattern in React state updates and Redux Toolkit reducers.
- **Rest (`...`)** must always be the *last* parameter or destructuring element; otherwise it throws a `SyntaxError`.

**Practical Example:**  
In a .NET + React/Angular full-stack app, you frequently destructure API response DTOs (Data Transfer Objects), merge updated form fields using spread (`{ ...formState, email: newEmail }`), and use rest to exclude sensitive fields like `password` before passing props.

**Code Example:**
```javascript
// Object destructuring with rename, default, and Rest
const apiUser = { id: 1, name: "Shivansh", password: "secret", role: "ASE" };
const { name: fullName, country = "India", password, ...safeUser } = apiUser;
console.log(fullName, country); // "Shivansh" "India"
console.log(safeUser);          // { id: 1, name: "Shivansh", role: "ASE" }

// Array destructuring
const [first, , third = 99] = [10, 20];
console.log(first, third); // 10 99

// Spread in arrays & objects (shallow merge)
const nums = [1, 2];
const combined = [...nums, 3, 4]; // [1, 2, 3, 4]

// Rest in function parameters (replaces legacy `arguments`)
function sumAll(multiplier, ...numbers) {
  return numbers.reduce((acc, n) => acc + n, 0) * multiplier;
}
console.log(sumAll(2, 1, 2, 3)); // 12
```

**Follow-up Questions:**
1. **What happens if you destructure `null` or `undefined`?**  
   It throws a `TypeError: Cannot destructure property ... of 'null'/'undefined'`. Always guard with `const { a } = obj ?? {}`.
2. **Does object spread copy non-enumerable or prototype properties?**  
   No, object spread (`{ ...obj }`) only copies own enumerable properties (shallow copy).

**Common Mistake:**  
Confusing Rest and Spread because both use `...`. Rule of thumb: **Rest** is on the *receiving/left* side (parameter list or destructuring target); **Spread** is on the *sending/right* side (array/object literal or function arguments).

---

**Q6. What are the essential ES6+ features every full-stack developer should know? (Optional Chaining `?.`, Nullish Coalescing `??`, ESM vs CJS, `Map` and `Set`)**

**Difficulty:** Beginner  
**Priority:** Must Know

**Interview Answer:**  
Key ES6+ features include **Optional Chaining (`?.`)** to safely access deeply nested properties without throwing `TypeError` on `null`/`undefined`; **Nullish Coalescing (`??`)** to provide fallback values *only* when the left side is `null` or `undefined` (preserving `0`, `false`, and `""`); **ECMAScript Modules (ESM)** (`import`/`export`) vs legacy **CommonJS (CJS)** (`require`/`module.exports`); and **`Map`** / **`Set`** collections for keyed lookups with non-string keys and unique value storage.

**Detailed Explanation:**  
- **`??` vs `||`:** Logical OR (`||`) falls back on *any* falsy value (`0`, `""`, `false`, `NaN`, `null`, `undefined`). `??` only falls back on `null` or `undefined`—crucial when `0` or `false` is a valid business value (e.g., `discount = 0`).
- **ESM vs CJS:**

| Feature | ESM (`import` / `export`) | CommonJS (`require` / `module.exports`) |
| :--- | :--- | :--- |
| **Loading** | Asynchronous, static analysis | Synchronous, dynamic at runtime |
| **Tree Shaking** | Supported (dead code eliminated by Vite/Webpack) | Difficult / limited |
| **Environment** | Browsers + Modern Node.js | Legacy Node.js |
| **Bindings** | Live read-only bindings | Value copies on `require` |

- **`Map` vs `Object` / `Set` vs `Array`:** `Map` allows any type (even objects) as keys, preserves insertion order, has `.size`, and performs better for frequent additions/deletions. `Set` stores unique values with $O(1)$ average lookup via `.has()`.

**Code Example:**
```javascript
// Optional Chaining (?.) & Nullish Coalescing (??)
const response = { user: { profile: { age: 0 } } };
const age = response?.user?.profile?.age ?? 18; // 0 (whereas || would give 18!)
const city = response?.user?.address?.city ?? "Unknown"; // "Unknown"

// Set for deduplication
const uniqueIds = [...new Set([101, 102, 101, 103])]; // [101, 102, 103]

// Map for O(1) lookup with any key type
const cache = new Map();
cache.set("token", { expires: 3600 });
console.log(cache.has("token"), cache.size); // true 1
```

**Follow-up Questions:**
1. **Can you mix `??` directly with `&&` or `||` without parentheses?**  
   No, JavaScript throws a `SyntaxError` to avoid operator precedence ambiguity. Always wrap one in parentheses: `(a ?? b) || c`.
2. **How do you call a method safely using optional chaining?**  
   `user.getProfile?.()` — if `getProfile` is `undefined` or `null`, it returns `undefined` instead of throwing.

**Common Mistake:**  
Using `||` for default numeric/boolean values like `const page = query.page || 1;` when `0` is a valid input, instead of `query.page ?? 1`.

---

## Level 2 – Intermediate

---

**Q7. What are Closures in JavaScript? Explain practical use cases, the classic `var` vs `let` in loops problem, and potential memory leaks.**

**Difficulty:** Intermediate  
**Priority:** Must Know

**Interview Answer:**  
A **closure** is a function bundled together with references to its surrounding lexical environment. It allows an inner function to remember and access variables from an outer function even after the outer function has finished executing. Practical use cases include **data privacy/encapsulation**, **function factories/currying**, **memoization**, and **debouncing/throttling**. In loops, `var` shares a single function-scoped binding across iterations (causing `setTimeout` callbacks to print the final value), whereas `let` creates a fresh block-scoped binding per iteration. Memory leaks occur if closures unintentionally retain large unused objects in memory, preventing Garbage Collection (GC).

**Detailed Explanation:**  
Normally, when a function returns, its local variables are popped off the call stack and garbage collected. However, if an inner function references those variables and is returned or passed to a timer/event listener, the JS engine keeps that lexical environment alive on the heap.

**Practical Example:**  
In frontend apps, a `debounce(fn, delay)` utility uses a closure to store `timerId` across multiple keystrokes in a search input without polluting the global scope.

**Code Example:**
```javascript
// 1. Practical Use Case: Encapsulated Counter (Private State)
function createCounter(initial = 0) {
  let count = initial; // private via closure
  return {
    increment: () => ++count,
    getValue: () => count,
  };
}
const counter = createCounter(5);
console.log(counter.increment()); // 6

// 2. Classic Loop Trap: var vs let
for (var i = 0; i < 3; i++) {
  setTimeout(() => console.log("var:", i), 10); // prints 3, 3, 3
}
for (let j = 0; j < 3; j++) {
  setTimeout(() => console.log("let:", j), 10); // prints 0, 1, 2
}
```

**Follow-up Questions:**
1. **How did developers fix the `var` loop problem before ES6 `let`?**  
   By wrapping the `setTimeout` inside an IIFE `(function(i) { ... })(i)` to capture each iteration's value in a new function scope.
2. **How do closures cause memory leaks in React/Angular?**  
   Registering an event listener or `setInterval` that closes over a large component state/DOM node and forgetting to remove it on unmount keeps the entire closure chain alive.

**Common Mistake:**  
Thinking closures copy the *value* of outer variables at creation time. Closures hold a *live reference* to the variable binding, which is why mutations to `i` in a `var` loop are seen by all callbacks.

---

**Q8. Explain Functions in JavaScript: declarations vs expressions, IIFE, first-class functions, the `this` keyword, and `call`, `apply`, `bind`.**

**Difficulty:** Intermediate  
**Priority:** Must Know

**Interview Answer:**  
JavaScript treats functions as **first-class citizens**, meaning they can be assigned to variables, passed as arguments, and returned from other functions. **Function declarations** are hoisted; **function expressions** are not. An **IIFE (Immediately Invoked Function Expression)** executes as soon as it is defined to isolate scope. The **`this`** keyword in regular functions is determined dynamically by *how* the function is called (call-site). `call`, `apply`, and `bind` explicitly set `this`: `call` invokes immediately with comma-separated arguments, `apply` invokes immediately with an array of arguments, and `bind` returns a new function with `this` permanently bound.

**Detailed Explanation:**  
The 4 rules of `this` binding (in precedence order):
1. **`new` binding:** `new Fn()` sets `this` to the newly created object.
2. **Explicit binding:** `fn.call(obj)`, `fn.apply(obj)`, `fn.bind(obj)`.
3. **Implicit binding:** `obj.fn()` sets `this` to `obj` (the object before the dot).
4. **Default binding:** Standalone `fn()` sets `this` to `undefined` (in strict mode) or `window` (in non-strict mode).

| Method | Invokes Immediately? | Arguments Format | Returns |
| :--- | :--- | :--- | :--- |
| `fn.call(thisArg, a, b)` | Yes | Comma-separated list | Return value of `fn` |
| `fn.apply(thisArg, [a, b])` | Yes | Single array / array-like | Return value of `fn` |
| `fn.bind(thisArg, a)` | No | Comma-separated (supports partial application) | New bound function |

**Code Example:**
```javascript
const dev = { name: "Shivansh" };
function introduce(role, city) {
  console.log(`${this.name} - ${role} in ${city}`);
}

introduce.call(dev, "ASE", "Bhopal");          // Shivansh - ASE in Bhopal
introduce.apply(dev, ["ASE", "Bhopal"]);       // Shivansh - ASE in Bhopal
const boundIntro = introduce.bind(dev, "ASE"); // Partial application
boundIntro("Pune");                            // Shivansh - ASE in Pune

// IIFE (legacy module isolation pattern)
(function () {
  const secret = "isolated";
  console.log("IIFE ran:", secret);
})();
```

**Follow-up Questions:**
1. **What happens if you call `.bind()` twice on the same function?**  
   Only the *first* `.bind()` takes effect. Subsequent `.bind()`, `.call()`, or `.apply()` calls cannot override an already-bound `this`.
2. **Where are IIFEs still useful today?**  
   For top-level `async` execution in environments that don't support top-level `await`: `(async () => { await fetchData(); })();`.

**Common Mistake:**  
Passing an object method as a callback (`setTimeout(user.greet, 100)`) and expecting `this` to stay `user`. Detaching the method loses implicit binding, so `this` becomes `undefined`/`window` unless you use `.bind(user)` or an arrow wrapper.

---

**Q9. How do Arrow Functions differ from regular functions? (Lexical `this`, no `arguments` object, cannot be constructor)**

**Difficulty:** Intermediate  
**Priority:** Must Know

**Interview Answer:**  
Arrow functions (`=>`) differ from regular functions in four major ways:
1. **Lexical `this`:** Arrow functions do not have their own `this`; they inherit `this` from the enclosing lexical scope at definition time.
2. **No `arguments` object:** They don't have an `arguments` array-like object (use `...rest` parameters instead).
3. **Cannot be used as constructors:** Calling `new ArrowFn()` throws a `TypeError` because they lack an internal `[[Construct]]` method and `.prototype`.
4. **Implicit return & no `call`/`apply`/`bind` override:** Single-expression bodies return implicitly, and `call`/`apply`/`bind` cannot change their `this`.

**Detailed Explanation:**  
Because arrow functions capture `this` lexically, they are ideal for callbacks (`map`, `setTimeout`, event handlers inside class methods) where you want `this` to remain the outer class/object instance. Conversely, they should **not** be used as object methods or prototype methods if you need dynamic `this` pointing to the receiver object.

**Code Example:**
```javascript
const team = {
  lead: "Shivansh",
  members: ["Aman", "Neha"],
  printMembers() {
    // Arrow function inherits `this` from `printMembers` (which is `team`)
    this.members.forEach((m) => {
      console.log(`${m} reports to ${this.lead}`);
    });
  },
  // BAD: arrow function as object method -> `this` is outer/window, NOT `team`
  badMethod: () => console.log(this.lead),
};

team.printMembers(); // Works!
team.badMethod();    // undefined

const Person = (name) => { this.name = name; };
// new Person("A"); // TypeError: Person is not a constructor
```

**Follow-up Questions:**
1. **Can an arrow function be `async`?**  
   Yes: `const load = async () => await fetch(...);`.
2. **How do you implicitly return an object literal from an arrow function?**  
   Wrap the object in parentheses so JS doesn't parse `{}` as a function block: `const makeUser = (name) => ({ name });`.

**Common Mistake:**  
Using arrow functions as object methods or event listener callbacks on DOM elements when you need `this` to refer to the DOM element (`button.addEventListener("click", () => this.classList...)` fails because `this` is `window`, not `button`).

---

**Q10. Explain Shallow Copy vs Deep Copy in JavaScript. How does `structuredClone()` work compared to `JSON.parse(JSON.stringify())` and spread?**

**Difficulty:** Intermediate  
**Priority:** Must Know

**Interview Answer:**  
A **shallow copy** (`{ ...obj }`, `Object.assign`, `[...arr]`, `arr.slice()`) duplicates only the top-level properties; nested objects or arrays still share the same memory references with the original. A **deep copy** recursively duplicates all nested levels so mutating the copy never affects the original. Modern JavaScript provides **`structuredClone(obj)`**, which natively deep-clones nested objects, arrays, `Date`, `Map`, `Set`, `RegExp`, and even circular references—far superior to the legacy `JSON.parse(JSON.stringify(obj))` hack, which silently drops `undefined`, functions, `Symbol`, and corrupts `Date` into strings.

**Detailed Explanation:**  

| Method | Copy Depth | Handles `Date`/`Map`/`Set`? | Handles Circular Refs? | Limitations |
| :--- | :--- | :--- | :--- | :--- |
| `{ ...obj }` / `Object.assign` | Shallow | N/A (references kept) | Yes | Nested mutations affect original |
| `JSON.parse(JSON.stringify())` | Deep | No (`Date` -> string, `Map`/`Set` -> `{}`) | No (throws `TypeError`) | Drops `undefined`, `NaN` -> `null`, functions |
| `structuredClone(obj)` (ES2022+) | Deep | **Yes** | **Yes** | Throws `DataCloneError` on functions & DOM nodes |

**Code Example:**
```javascript
const original = {
  name: "Order",
  createdAt: new Date(),
  items: [{ id: 1, qty: 2 }],
};

// Shallow copy trap
const shallow = { ...original };
shallow.items[0].qty = 99;
console.log(original.items[0].qty); // 99 (original mutated!)

// Deep copy with structuredClone
const deep = structuredClone(original);
deep.items[0].qty = 1;
console.log(original.items[0].qty); // 99 (isolated!)
console.log(deep.createdAt instanceof Date); // true (Date preserved!)
```

**Follow-up Questions:**
1. **What happens if you pass a function inside an object to `structuredClone()`?**  
   It throws a `DOMException` (`DataCloneError`) because functions cannot be serialized by the structured clone algorithm.
2. **When is `JSON.parse(JSON.stringify())` still acceptable?**  
   Only for plain JSON-serializable DTOs (strings, numbers, booleans, plain objects/arrays) in older environments without `structuredClone`.

**Common Mistake:**  
Assuming `[...arr]` or `Object.assign({}, obj)` creates a deep copy when dealing with arrays of objects (like React state lists).

---

**Q11. Explain key Array methods: `map`, `filter`, `reduce`, `find`, `some`, `every`, and `slice` vs `splice`.**

**Difficulty:** Intermediate  
**Priority:** Must Know

**Interview Answer:**  
`map`, `filter`, `reduce`, `find`, `some`, and `every` are non-mutating higher-order array methods:
- **`map`:** Transforms every element and returns a new array of the *same length*.
- **`filter`:** Returns a new array containing only elements passing a predicate.
- **`reduce`:** Accumulates elements into a single value (number, object, grouped map, etc.).
- **`find`:** Returns the *first* matching element (or `undefined`) and short-circuits.
- **`some` / `every`:** Return a boolean (`some` checks if *at least one* matches; `every` checks if *all* match) and short-circuit.
- **`slice` vs `splice`:** `slice(start, end)` is **immutable** (returns a shallow sub-array), whereas `splice(start, deleteCount, ...items)` **mutates** the original array in place and returns the removed elements.

**Code Example:**
```javascript
const orders = [
  { id: 1, total: 500, paid: true },
  { id: 2, total: 1200, paid: false },
  { id: 3, total: 800, paid: true },
];

const paidTotal = orders
  .filter((o) => o.paid)
  .reduce((sum, o) => sum + o.total, 0); // 1300

const hasUnpaid = orders.some((o) => !o.paid);   // true
const allPaid = orders.every((o) => o.paid);     // false
const bigOrder = orders.find((o) => o.total > 1000); // { id: 2, ... }

// slice (immutable) vs splice (mutating)
const arr = ["a", "b", "c", "d"];
console.log(arr.slice(1, 3));     // ["b", "c"] -> arr is still ["a", "b", "c", "d"]
console.log(arr.splice(1, 2, "x")); // ["b", "c"] -> arr is now ["a", "x", "d"]
```

**Follow-up Questions:**
1. **What happens if you omit the initial value in `reduce` on an empty array?**  
   `[].reduce((a, b) => a + b)` throws a `TypeError: Reduce of empty array with no initial value`. Always pass an initial value!
2. **What is the ES2023 immutable alternative to `splice` and `sort`?**  
   `toSpliced()`, `toSorted()`, and `toReversed()` return a new array without mutating the original.

**Common Mistake:**  
Using `forEach` when you want to transform an array (it returns `undefined`), or using `splice` in React state instead of `filter`/`slice`/`toSpliced` (mutating state directly breaks re-renders).

---

**Q12. What are Prototypes and Prototypal Inheritance in JavaScript? How do ES6 `class`es relate to prototypes?**

**Difficulty:** Intermediate  
**Priority:** Frequently Asked

**Interview Answer:**  
Every JavaScript object has an internal hidden link (`[[Prototype]]`, accessible via `Object.getPrototypeOf(obj)` or legacy `__proto__`) pointing to another object called its **prototype**. When you access a property or method not found on the object itself, JS walks up the **prototype chain** until it finds it or reaches `null`. **ES6 `class`es** are syntactic sugar over this exact prototypal inheritance—methods defined inside a `class` are placed on `ClassName.prototype`, and `extends` wires up the prototype chain (`Child.prototype.__proto__ === Parent.prototype`).

**Detailed Explanation:**  
- **Memory Efficiency:** Putting shared methods on `Constructor.prototype` (or inside a `class` body) means 1,000 instances share a single method function in memory instead of duplicating it per instance.
- **`__proto__` vs `prototype`:** `prototype` is a property on *constructor functions/classes* used as the blueprint for instances. `__proto__` (or `Object.getPrototypeOf`) is the actual reference on an *instance* pointing to its constructor's `prototype`.

**Code Example:**
```javascript
class Employee {
  constructor(name) {
    this.name = name;
  }
  work() {
    return `${this.name} is coding`;
  }
}

class Developer extends Employee {
  work() {
    return `${super.work()} in .NET & JS`;
  }
}

const dev = new Developer("Shivansh");
console.log(dev.work()); // "Shivansh is coding in .NET & JS"
console.log(Object.getPrototypeOf(dev) === Developer.prototype); // true
console.log(typeof Developer); // "function" (classes are functions under the hood!)
```

**Follow-up Questions:**
1. **How do you check if a property belongs directly to an object vs its prototype chain?**  
   Use `Object.hasOwn(obj, "prop")` (ES2022) or `obj.hasOwnProperty("prop")`.
2. **How do you create an object with *no* prototype at all?**  
   `const dict = Object.create(null);` — useful for pure hash maps without inherited `toString` or `hasOwnProperty` collisions.

**Common Mistake:**  
Confusing `fn.prototype` with `Object.getPrototypeOf(fn)`. `fn.prototype` is for *instances created by `new fn()`*, whereas `Object.getPrototypeOf(fn)` is `Function.prototype`.

---

**Q13. Explain Error Handling in JavaScript (`try`/`catch`/`finally`, synchronous vs asynchronous errors, and creating a Custom `Error` class).**

**Difficulty:** Intermediate  
**Priority:** Frequently Asked

**Interview Answer:**  
`try`/`catch`/`finally` handles **synchronous** runtime exceptions (and **awaited** Promise rejections inside `async` functions). `finally` always runs regardless of whether an error occurred, making it ideal for cleanup (like stopping a loading spinner). However, a `try`/`catch` block *cannot* catch errors thrown inside asynchronous callbacks like `setTimeout` or `.then()` unless handled inside those callbacks or via `async`/`await`. You can create domain-specific errors by extending the built-in `Error` class (`class ApiError extends Error`).

**Code Example:**
```javascript
class ApiError extends Error {
  constructor(message, statusCode) {
    super(message);
    this.name = "ApiError";
    this.statusCode = statusCode;
  }
}

function parseUser(json) {
  try {
    const data = JSON.parse(json);
    if (!data.id) throw new ApiError("Missing user ID", 400);
    return data;
  } catch (err) {
    if (err instanceof ApiError) {
      console.error(`[${err.statusCode}] ${err.message}`);
    } else {
      console.error("Unexpected error:", err.message);
    }
    return null;
  } finally {
    console.log("Cleanup complete");
  }
}
```

**Follow-up Questions:**
1. **If `try` has a `return 1` and `finally` has a `return 2`, what is returned?**  
   `2`! A `return` (or `throw`) inside `finally` overrides the `try`/`catch` return value, which is why you should avoid `return` in `finally`.
2. **How do you catch unhandled Promise rejections globally?**  
   Listen to `window.addEventListener("unhandledrejection", event => ...)` in browsers or `process.on("unhandledRejection", ...)` in Node.js.

**Common Mistake:**  
Wrapping `setTimeout(() => { throw new Error("fail"); }, 100)` in `try/catch`—the `try/catch` finishes before the timer callback even runs on the call stack.

---

## Level 3 – Experienced (2–3 Years)

---

**Q14. Explain DOM Manipulation best practices: `querySelector`, `DocumentFragment`, and how to minimize Reflow and Repaint for better performance.**

**Difficulty:** Experienced (2–3 Years)  
**Priority:** Frequently Asked

**Interview Answer:**  
`document.querySelector` / `querySelectorAll` select DOM (Document Object Model) elements using CSS selectors and return a static `NodeList` (unlike legacy `getElementsByClassName`, which returns a live `HTMLCollection`). Every time JavaScript modifies DOM geometry (width, height, appending elements), the browser may trigger **Reflow** (recalculating layout/positions—expensive) and **Repaint** (redrawing pixels). To optimize performance when inserting many nodes, batch them inside a **`DocumentFragment`** (an off-screen lightweight container) and append it to the live DOM in **one single operation**, triggering only one reflow instead of N reflows.

**Detailed Explanation:**  
- **Layout Thrashing:** Interleaving DOM reads (`element.offsetHeight`) and DOM writes (`element.style.height = ...`) inside a loop forces the browser to synchronously flush layout on every iteration. Always **batch reads first, then batch writes**.
- **GPU Compositing:** For animations, prefer CSS `transform` and `opacity` instead of `top`/`left`/`width`, because `transform` and `opacity` run on the GPU compositor thread without triggering Reflow or Repaint.

**Code Example:**
```javascript
const listEl = document.querySelector("#user-list");
const fragment = document.createDocumentFragment(); // Off-screen, no reflow yet

for (let i = 1; i <= 500; i++) {
  const li = document.createElement("li");
  li.textContent = `User #${i}`;
  fragment.appendChild(li); // Zero DOM reflows
}

listEl.appendChild(fragment); // Single reflow & repaint for all 500 items!
```

**Follow-up Questions:**
1. **What is the difference between `textContent` and `innerHTML`?**  
   `textContent` inserts plain text safely (fast, prevents XSS—Cross-Site Scripting). `innerHTML` parses HTML strings, which is slower and introduces XSS risks if given unsanitized user input.
2. **Why is `querySelectorAll` called "static"?**  
   If you add/remove matching elements later, the previously returned `NodeList` does not automatically update, avoiding unexpected infinite loops when mutating elements during iteration.

**Common Mistake:**  
Calling `parent.appendChild(el)` 1,000 times inside a `for` loop or reading `el.offsetTop` right after setting `el.style.marginTop` in a loop (causing layout thrashing).

---

**Q15. How do Events work in the DOM? Explain Event Bubbling, Capturing, Event Delegation, `stopPropagation()`, and `preventDefault()`.**

**Difficulty:** Experienced (2–3 Years)  
**Priority:** Must Know

**Interview Answer:**  
DOM events travel in three phases: **1. Capturing Phase** (root `window` down to the target), **2. Target Phase**, and **3. Bubbling Phase** (target back up to `window`). **Event Delegation** leverages bubbling by attaching a *single* event listener to a common parent instead of attaching listeners to hundreds of child elements, using `event.target` (the actual clicked element) to identify which child triggered it. `event.stopPropagation()` stops the event from bubbling/capturing further up/down the DOM tree, whereas `event.preventDefault()` cancels the browser's default action (like form submission page reload or link navigation) without stopping propagation.

**Practical Example:**  
In a dynamic table or list of 200 rows where rows can be added/deleted via API calls, attaching one `click` listener on `<tbody>` (with `e.target.closest("button[data-id]")`) uses minimal memory and automatically works for newly added rows.

**Code Example:**
```javascript
const tableBody = document.querySelector("#orders-body");

tableBody.addEventListener("click", (event) => {
  // Find the nearest delete button even if user clicked an icon inside it
  const btn = event.target.closest(".delete-btn");
  if (!btn) return;

  event.stopPropagation(); // Prevent parent row-click handler from firing
  console.log("Delete order ID:", btn.dataset.id);
});

// Form submit: prevent page reload
document.querySelector("#login-form").addEventListener("submit", (e) => {
  e.preventDefault(); // Stops default HTTP GET/POST reload, still bubbles
});
```

**Follow-up Questions:**
1. **What is the difference between `event.target` and `event.currentTarget`?**  
   `event.target` is the deepest element that actually triggered the event; `event.currentTarget` is the element to which the event listener is attached.
2. **What does `stopImmediatePropagation()` do?**  
   It stops bubbling *and* prevents any other listeners attached to the *same* element from executing.

**Common Mistake:**  
Confusing `stopPropagation()` with `preventDefault()`, or using `event.target` directly without `.closest()` when buttons contain child `<span>`/`<svg>` icons.

---

**Q16. Explain the JavaScript Event Loop, Call Stack, Web APIs, Microtask Queue, and Macrotask (Callback) Queue in detail.**

**Difficulty:** Experienced (2–3 Years)  
**Priority:** Must Know

**Interview Answer:**  
JavaScript is single-threaded with one **Call Stack**, executing synchronous code one frame at a time. Asynchronous operations (like `setTimeout`, `fetch`, DOM events) are offloaded to **Web APIs** (or Node's libuv). When complete, their callbacks are placed into either the **Microtask Queue** (Promises `.then/.catch/.finally`, `async/await` continuations, `queueMicrotask`, `MutationObserver`) or the **Macrotask (Callback) Queue** (`setTimeout`, `setInterval`, `I/O`, UI rendering). The **Event Loop** continuously checks: whenever the Call Stack is empty, it **drains the entire Microtask Queue first** before picking **one** task from the Macrotask Queue.

**Detailed Explanation:**  

| Feature | Microtask Queue | Macrotask (Task / Callback) Queue |
| :--- | :--- | :--- |
| **Priority** | **High** — drained completely after every macrotask/script | **Lower** — one task executed per event loop tick |
| **Sources** | `Promise.then/catch/finally`, `await` continuation, `queueMicrotask()`, `MutationObserver` | `setTimeout`, `setInterval`, `setImmediate` (Node), DOM events, `I/O` |
| **Starvation Risk** | Yes — recursive microtasks block rendering & macrotasks | No — browser can render between macrotasks |

**Code Example:**
```javascript
console.log("1: Sync");

setTimeout(() => console.log("2: Macrotask (setTimeout)"), 0);

Promise.resolve().then(() => {
  console.log("3: Microtask (Promise)");
  queueMicrotask(() => console.log("4: Nested Microtask"));
});

console.log("5: Sync end");
// Output: 1 -> 5 -> 3 -> 4 -> 2
```

**Follow-up Questions:**
1. **When does the browser repaint the UI?**  
   Typically between Macrotasks (at ~60fps, every 16.6ms), *after* the Microtask queue has been completely emptied.
2. **What happens if a Promise `.then()` schedules another `.then()`?**  
   Because the Microtask Queue is drained *until empty* before moving to the next Macrotask, the newly queued microtask also runs before any `setTimeout`.

**Common Mistake:**  
Thinking `setTimeout(fn, 0)` runs immediately or before Promises. `0ms` only means "enqueue as a macrotask after at least 0ms"—all synchronous code and all microtasks still run before it.

---

**Q17. What are Promises in JavaScript? Explain Promise states and compare `Promise.all`, `Promise.allSettled`, `Promise.race`, and `Promise.any`.**

**Difficulty:** Experienced (2–3 Years)  
**Priority:** Must Know

**Interview Answer:**  
A **Promise** is an object representing the eventual completion or failure of an asynchronous operation. It has three states: **`pending`**, **`fulfilled`** (resolved with a value), and **`rejected`** (failed with a reason); once settled (`fulfilled` or `rejected`), its state is immutable. JavaScript provides four combinators to coordinate multiple promises: `Promise.all` (fails fast if any rejects), `Promise.allSettled` (waits for all and returns each status), `Promise.race` (settles with the first promise to settle, whether fulfilled or rejected), and `Promise.any` (resolves with the first *fulfilled* promise, ignoring rejections unless all reject).

**Detailed Explanation:**  

| Combinator | Resolves When | Rejects When | Return Value | Best Use Case |
| :--- | :--- | :--- | :--- | :--- |
| **`Promise.all`** | **All** fulfill | **Any one** rejects (fail-fast) | Array of values | Dependent parallel API calls (e.g., dashboard widgets) |
| **`Promise.allSettled`** | **All** settle (never rejects) | Never | Array of `{ status, value/reason }` | Batch uploads / independent calls where partial success is OK |
| **`Promise.race`** | **First** settles (fulfill or reject) | **First** to settle rejects | Single value / error | Implementing request **timeouts** |
| **`Promise.any`** | **First** fulfills | **All** reject (`AggregateError`) | Single fulfilled value | Fetching from redundant/mirror CDNs |

**Code Example:**
```javascript
const p1 = Promise.resolve("User");
const p2 = Promise.reject(new Error("Notifications down"));
const p3 = Promise.resolve("Settings");

// allSettled: gracefully handle partial failures
const results = await Promise.allSettled([p1, p2, p3]);
// [{status:"fulfilled", value:"User"}, {status:"rejected", reason:Error}, {status:"fulfilled", value:"Settings"}]

// Timeout pattern with Promise.race
const timeout = (_, ms) =>
  new Promise((_, reject) => setTimeout(() => reject(new Error("Timeout")), ms));
// await Promise.race([fetch("/api/data"), timeout(null, 5000)]);
```

**Follow-up Questions:**
1. **What does `Promise.all([])` (empty array) return?**  
   It resolves immediately to `[]`. (`Promise.any([])` rejects with `AggregateError`; `Promise.race([])` stays `pending` forever!).
2. **Are Promise executor functions (`new Promise((res, rej) => { ... })`) synchronous or asynchronous?**  
   The executor callback runs **synchronously** when `new Promise` is constructed; only `.then`/`.catch` callbacks are asynchronous (microtasks).

**Common Mistake:**  
Using `Promise.all` for independent calls where one optional failure shouldn't crash the entire page—`Promise.allSettled` is the right tool there.

---

**Q18. Explain `async`/`await`: how to run async operations sequentially vs in parallel, and how to handle errors cleanly.**

**Difficulty:** Experienced (2–3 Years)  
**Priority:** Must Know

**Interview Answer:**  
`async`/`await` is syntactic sugar over Promises that lets asynchronous code read like synchronous code. An `async` function always returns a `Promise`, and `await` pauses execution *within that `async` function* until the awaited Promise settles (without blocking the main thread). Using `await` one after another runs requests **sequentially** (slower if independent); to run them **in parallel**, start the Promises first and pass them to `Promise.all` (or `Promise.allSettled`). Errors are handled cleanly using `try`/`catch` around `await`.

**Practical Example:**  
In a .NET + React/Angular checkout page, if `getUserProfile()` and `getCartItems()` are independent, awaiting them sequentially doubles latency. Running them with `Promise.all([getUserProfile(), getCartItems()])` cuts total wait time to `max(t1, t2)`.

**Code Example:**
```javascript
// BAD: Sequential (takes 2s + 2s = 4s for independent calls)
async function loadSequential() {
  const user = await fetchUser();     // 2s
  const orders = await fetchOrders(); // 2s
  return { user, orders };
}

// GOOD: Parallel (takes max(2s, 2s) = 2s)
async function loadParallel() {
  try {
    const [user, orders] = await Promise.all([fetchUser(), fetchOrders()]);
    return { user, orders };
  } catch (err) {
    console.error("Failed to load dashboard:", err.message);
    throw err;
  }
}
```

**Follow-up Questions:**
1. **Does `await` inside `array.forEach(async (item) => ...)` wait for each iteration?**  
   **No!** `forEach` does not await callbacks—all iterations fire simultaneously and `forEach` returns `undefined` immediately. Use `for...of` for sequential loops or `Promise.all(arr.map(...))` for parallel.
2. **What is the difference between `return promise` and `return await promise` inside `try/catch`?**  
   If you `return promise` without `await`, a rejection bypasses the `catch` block of that `async` function! Always use `return await promise` inside `try/catch`.

**Common Mistake:**  
Accidentally serializing independent `await` calls or using `async` inside `Array.prototype.forEach`.

---

**Q19. Compare the native `fetch` API with `axios`. How do you handle HTTP 4xx/5xx errors in `fetch` since it doesn't reject on HTTP error status codes?**

**Difficulty:** Experienced (2–3 Years)  
**Priority:** Must Know

**Interview Answer:**  
`fetch` is the built-in browser/Node 18+ HTTP (Hypertext Transfer Protocol) client, whereas `axios` is a popular third-party library. The biggest gotcha with `fetch` is that **it only rejects on network failures or aborted requests—it does NOT reject on HTTP 4xx or 5xx status codes** (like `404 Not Found` or `500 Internal Server Error`). You must explicitly check `if (!response.ok)` (which checks `status >= 200 && status < 300`) and throw an error manually.

**Detailed Explanation:**  

| Feature | Native `fetch` | `axios` |
| :--- | :--- | :--- |
| **Bundle Size** | 0 KB (built-in) | ~13 KB gzipped |
| **4xx / 5xx Handling** | Resolves! Must check `res.ok` | Automatically rejects Promise |
| **JSON Parsing** | Two steps (`await res.json()`) | Automatic (`res.data`) |
| **Request Timeout / Cancel** | `AbortController` + `AbortSignal.timeout(ms)` | Built-in `timeout` option + `signal` |
| **Interceptors** | Manual wrapper function | Built-in `interceptors.request/response` |

**Code Example:**
```javascript
async function apiFetch(url, options = {}) {
  const controller = new AbortController();
  const timeoutId = setTimeout(() => controller.abort(), 5000);

  try {
    const res = await fetch(url, { ...options, signal: controller.signal });

    if (!res.ok) {
      const errorBody = await res.json().catch(() => ({}));
      throw new Error(errorBody.message || `HTTP Error ${res.status}`);
    }
    return await res.json();
  } finally {
    clearTimeout(timeoutId);
  }
}
```

**Follow-up Questions:**
1. **Does `fetch` send cookies (e.g., for .NET cookie-based auth) by default on cross-origin requests?**  
   By default, `credentials` is `"same-origin"`. For cross-origin cookies, set `credentials: "include"` (and configure CORS `AllowCredentials` on the ASP.NET Core backend).
2. **How do you cancel an in-flight `fetch` request when a user types fast in a search box?**  
   Create an `AbortController`, pass `controller.signal` to `fetch`, and call `controller.abort()` in the cleanup/previous call.

**Common Mistake:**  
Writing `try { const res = await fetch(...); const data = await res.json(); } catch (e) {}` and assuming `catch` will handle a `401 Unauthorized` or `500` from the ASP.NET Core API.

---

## Level 4 – Tricky and Follow-up Questions

> **Note:** The following 10 questions (Q20–Q29) are **JavaScript Output-Based Interview Questions** covering hoisting, closures, `this`, event loop ordering, coercion, promises, references, and prototypes. Walk through each step-by-step before checking the answer!

---

**Q20. Output-Based (Hoisting & TDZ): What will this code output?**
```javascript
var x = 10;
function test() {
  console.log(x);
  var x = 20;
  console.log(x);
}
test();

function outer() {
  console.log(typeof a);
  console.log(typeof b);
  let b = 5;
}
outer();
```

**Difficulty:** Tricky / Follow-up  
**Priority:** Must Know

**Interview Answer:**  
`test()` logs `undefined` then `20` because the local `var x` inside `test` is hoisted to the top of `test`, shadowing the global `x = 10`. `outer()` logs `"undefined"` for `typeof a` (since `a` is completely undeclared) and then **throws a `ReferenceError`** on `typeof b` because `b` is in the Temporal Dead Zone (TDZ).

**Detailed Explanation:**  
1. Inside `test()`, hoisting rewrites the function conceptually to: `var x; console.log(x); x = 20; console.log(x);`. Thus, the first `console.log(x)` sees the local uninitialized `var x` (`undefined`), not global `10`.
2. Inside `outer()`, `a` does not exist anywhere, so `typeof a` safely evaluates to `"undefined"`.
3. However, `let b = 5` *does* exist in `outer`'s block scope, so `b` is in the TDZ at `typeof b`, throwing `ReferenceError: Cannot access 'b' before initialization`.

**Follow-up Questions:**
1. **What if `var x = 20` inside `test()` was `let x = 20`?**  
   Then `console.log(x)` inside `test()` would throw a `ReferenceError` (TDZ), still shadowing global `x = 10`.
2. **What if `test` has a parameter named `x` and `var x` inside?**  
   The parameter `x` is already initialized with the argument value; `var x` without assignment does not reset it to `undefined`.

**Common Mistake:**  
Thinking `console.log(x)` inside `test()` prints `10`, or thinking `typeof b` safely returns `"undefined"` inside the TDZ.

---

**Q21. Output-Based (Closures & Loops): What will be logged and why?**
```javascript
for (var i = 0; i < 3; i++) {
  setTimeout(() => console.log("A:", i), 0);
}
for (let j = 0; j < 3; j++) {
  setTimeout(() => console.log("B:", j), 0);
}
```

**Difficulty:** Tricky / Follow-up  
**Priority:** Must Know

**Interview Answer:**  
It outputs:
`A: 3`, `A: 3`, `A: 3`, followed by `B: 0`, `B: 1`, `B: 2`.  
`var i` is function/global-scoped, so all three `setTimeout` callbacks close over the **same** `i` variable, which is `3` by the time the timers run after the loop ends. `let j` is block-scoped, so JavaScript creates a **brand-new `j` binding for each iteration**, preserving `0`, `1`, and `2`.

**Detailed Explanation:**  
- **Step 1:** Loop 1 runs synchronously: `i` goes `0 -> 1 -> 2 -> 3`, queuing 3 macrotasks that all reference the single `i`.
- **Step 2:** Loop 2 runs synchronously: 3 macrotasks are queued, each closing over its own per-iteration `j` (`0`, `1`, `2`).
- **Step 3:** Call stack empties; macrotasks execute in FIFO (First-In, First-Out) order.

**Follow-up Questions:**
1. **How can you print `0, 1, 2` while still using `var`?**  
   Pass `i` as the 3rd argument to `setTimeout`: `setTimeout((val) => console.log(val), 0, i)` or wrap in an IIFE `((val) => setTimeout(() => console.log(val), 0))(i)`.
2. **What if the `let` loop was `let j = 0;` declared *outside* the `for` header?**  
   Then all iterations would share that single outer `j` and print `3, 3, 3`! Per-iteration binding only happens when `let` is in the `for (let j = 0; ...)` header.

**Common Mistake:**  
Assuming `setTimeout(..., 0)` runs during each iteration before `i++` executes.

---

**Q22. Output-Based (`this` Binding): What will this code output?**
```javascript
const user = {
  name: "Shivansh",
  greet() {
    console.log("1:", this.name);
  },
  greetArrow: () => {
    console.log("2:", this.name);
  },
};

user.greet();
user.greetArrow();
const detached = user.greet;
detached();
```

**Difficulty:** Tricky / Follow-up  
**Priority:** Must Know

**Interview Answer:**  
Assuming non-strict browser global scope (where `window.name` is `""`):  
`1: Shivansh`  
`2: ` (empty string, or `undefined` in Node/strict ESM)  
`1: ` (empty string, or throws `TypeError: Cannot read properties of undefined` in strict mode).

**Detailed Explanation:**  
- `user.greet()` uses **implicit binding**: the object left of the dot is `user`, so `this === user` -> `"1: Shivansh"`.
- `user.greetArrow()` is an **arrow function** defined in the outer (global/module) scope. Object literals `{}` do **not** create a `this` scope, so `this` inside `greetArrow` is the global/module `this`, not `user`.
- `const detached = user.greet; detached();` loses its implicit binding because it's invoked as a standalone function (**default binding**): `this` becomes `window` (sloppy mode) or `undefined` (strict mode, throwing `TypeError`).

**Follow-up Questions:**
1. **What if `greetArrow` was defined *inside* `greet()` and returned/called?**  
   Then `greetArrow` would inherit `this` from `greet()` (which is `user`), so it *would* log `"Shivansh"`.
2. **How do you fix `detached()`?**  
   `const detached = user.greet.bind(user);`.

**Common Mistake:**  
Thinking an object literal `{ ... }` creates a lexical `this` scope for arrow functions defined as properties on it.

---

**Q23. Output-Based (Event Loop Ordering #1): What is the exact output order?**
```javascript
console.log("Start");

setTimeout(() => console.log("Timeout 1"), 0);

Promise.resolve()
  .then(() => {
    console.log("Promise 1");
    setTimeout(() => console.log("Timeout 2"), 0);
  })
  .then(() => console.log("Promise 2"));

queueMicrotask(() => console.log("Microtask"));

console.log("End");
```

**Difficulty:** Tricky / Follow-up  
**Priority:** Must Know

**Interview Answer:**  
Output order:
1. `Start`
2. `End`
3. `Promise 1`
4. `Microtask`
5. `Promise 2`
6. `Timeout 1`
7. `Timeout 2`

**Detailed Explanation:**  
1. **Sync:** `"Start"` logs. `Timeout 1` queued in Macrotask Queue. `Promise.resolve().then(...)` callback (`Promise 1`) queued in Microtask Queue. `queueMicrotask` (`Microtask`) queued in Microtask Queue. `"End"` logs.
2. **Drain Microtask Queue (FIFO):**
   - `Promise 1` runs: logs `"Promise 1"`, queues `Timeout 2` in Macrotask Queue, and its returned Promise resolves, queuing `Promise 2` in Microtask Queue.
   - Next in Microtask Queue is `Microtask`: logs `"Microtask"`.
   - Next in Microtask Queue is `Promise 2`: logs `"Promise 2"`.
3. **Microtask Queue is now empty -> Macrotask Queue:**
   - `Timeout 1` runs: logs `"Timeout 1"`.
   - `Timeout 2` runs: logs `"Timeout 2"`.

**Follow-up Questions:**
1. **Between `Promise.then` and `queueMicrotask`, which has higher priority?**  
   Neither—both use the **same** Microtask Queue and execute in FIFO order of when they were queued.
2. **In Node.js, where does `process.nextTick()` fit?**  
   `process.nextTick()` has its own queue that runs *even before* the Promise Microtask Queue.

**Common Mistake:**  
Putting `Promise 2` *before* `Microtask`. Remember: `Promise 2` isn't queued until `Promise 1` finishes executing, by which time `Microtask` is already ahead of it in the Microtask Queue.

---

**Q24. Output-Based (Event Loop Ordering #2 – `async`/`await`): What is the exact output order?**
```javascript
async function async1() {
  console.log("async1 start");
  await async2();
  console.log("async1 end");
}

async function async2() {
  console.log("async2");
}

console.log("script start");
setTimeout(() => console.log("setTimeout"), 0);
async1();
new Promise((resolve) => {
  console.log("promise1");
  resolve();
}).then(() => console.log("promise2"));
console.log("script end");
```

**Difficulty:** Tricky / Follow-up  
**Priority:** Must Know

**Interview Answer:**  
Output order:
1. `script start`
2. `async1 start`
3. `async2`
4. `promise1`
5. `script end`
6. `async1 end`
7. `promise2`
8. `setTimeout`

**Detailed Explanation:**  
1. `"script start"` logs synchronously. `setTimeout` queued as Macrotask.
2. `async1()` is called: `"async1 start"` logs synchronously.
3. `await async2()` calls `async2()` **synchronously**, logging `"async2"`. Everything *after* `await` (`"async1 end"`) is suspended and queued as a **Microtask**.
4. `new Promise(...)` executor runs **synchronously**, logging `"promise1"`. `resolve()` queues `"promise2"` in the **Microtask** Queue.
5. `"script end"` logs synchronously.
6. Call stack empties -> Microtasks drain in FIFO order: `"async1 end"`, then `"promise2"`.
7. Macrotask runs: `"setTimeout"`.

**Follow-up Questions:**
1. **What if `async2()` returned a Promise that had a `setTimeout` before resolving?**  
   Then `"async1 end"` wouldn't be queued as a microtask until that `setTimeout` resolved the promise, so `"promise2"` and `"setTimeout"` would run before `"async1 end"`.
2. **Does `await 42` (a non-promise primitive) still pause?**  
   Yes! `await 42` wraps `42` in `Promise.resolve(42)`, so the lines after `await` still defer to the Microtask Queue.

**Common Mistake:**  
Thinking `async1()` or `new Promise` executor runs asynchronously from line 1. Both execute synchronously until the first `await` or `.then()`.

---

**Q25. Output-Based (Type Coercion & `==` Quirks): What do these expressions evaluate to?**
```javascript
console.log(1 + "2" + 3);
console.log(1 + 2 + "3");
console.log("5" - 3);
console.log([] == ![]);
console.log(null == undefined);
console.log(NaN === NaN);
```

**Difficulty:** Tricky / Follow-up  
**Priority:** Frequently Asked

**Interview Answer:**  
1. `"123"`
2. `"33"`
3. `2`
4. `true`
5. `true`
6. `false`

**Detailed Explanation:**  
- `1 + "2" + 3`: `+` with a string triggers string concatenation left-to-right: `(1 + "2") -> "12"`, `"12" + 3 -> "123"`.
- `1 + 2 + "3"`: `(1 + 2) -> 3` (numeric addition), `3 + "3" -> "33"`.
- `"5" - 3`: `-`, `*`, `/` always coerce operands to numbers: `5 - 3 = 2`.
- `[] == ![]`: `![]` is `false` (arrays are truthy). Now `[] == false`. Under `==` rules, `false` -> `0`, and `[]` -> `""` -> `0`. `0 == 0` is **`true`**!
- `null == undefined`: Special ECMAScript rule returns `true` (`null === undefined` is `false`).
- `NaN === NaN`: Per IEEE 754, `NaN` is never equal to anything, including itself (`false`).

**Follow-up Questions:**
1. **What does `typeof (+"42")` evaluate to?**  
   `"number"` — unary `+` is a shorthand to coerce a string to a number.
2. **What does `[1, 2] + [3, 4]` output?**  
   `"1,23,4"` — both arrays coerce via `.toString()` (`"1,2" + "3,4"`).

**Common Mistake:**  
Thinking `[]` is falsy because `[] == false` is `true`. In boolean context (`if ([])`), `[]` is **truthy**; it only becomes `0` during numeric coercion in `==`.

---

**Q26. Output-Based (Promise Chaining & Error Recovery): What will this output?**
```javascript
Promise.resolve("A")
  .then((val) => {
    console.log(val);
    throw new Error("Boom");
  })
  .then((val) => console.log("Skipped:", val))
  .catch((err) => {
    console.log("Caught:", err.message);
    return "Recovered";
  })
  .then((val) => console.log("Final:", val));
```

**Difficulty:** Tricky / Follow-up  
**Priority:** Frequently Asked

**Interview Answer:**  
Output:
`A`  
`Caught: Boom`  
`Final: Recovered`

**Detailed Explanation:**  
1. First `.then` logs `"A"` and throws `Error("Boom")`, returning a **rejected** promise.
2. Second `.then` has no rejection handler, so it is **skipped** and passes the rejection down.
3. `.catch` handles the error, logs `"Caught: Boom"`, and **returns `"Recovered"`**. Because `.catch` did not throw or return a rejected promise, it returns a **fulfilled** promise!
4. The final `.then` executes and logs `"Final: Recovered"`.

**Follow-up Questions:**
1. **How do you stop the final `.then` from running after `.catch`?**  
   Re-throw the error inside `.catch`: `throw err;` (or `return Promise.reject(err)`).
2. **What if a `.finally(() => "Ignored")` is placed before the final `.then`?**  
   `.finally` receives no arguments and its return value is ignored (unless it throws/rejects); it passes `"Recovered"` transparently to the next `.then`.

**Common Mistake:**  
Assuming `.catch()` terminates a Promise chain. Unless `.catch()` itself throws, the chain **recovers** and continues to subsequent `.then()` blocks.

---

**Q27. Output-Based (Reference Mutation & Sparse Arrays): What will this output?**
```javascript
const a = [1, 2, 3];
const b = a;
delete b[1];
console.log(a);
console.log(a.length);
console.log(1 in a);
```

**Difficulty:** Tricky / Follow-up  
**Priority:** Good to Know

**Interview Answer:**  
1. `[1, <1 empty item>, 3]` (or `[1, undefined, 3]` in older consoles)
2. `3`
3. `false`

**Detailed Explanation:**  
- `b = a` copies the array reference, so mutating `b` mutates `a` (even though `const` is used).
- The `delete` operator on an array **does not shift elements or update `.length`**; it leaves an empty slot (creating a sparse array).
- `1 in a` checks if index `1` exists as a property on `a`, which is `false` after `delete`. To actually remove an element, use `a.splice(1, 1)` or `a.filter((_, i) => i !== 1)`.

**Follow-up Questions:**
1. **What does `arr.map(x => x * 2)` do on a sparse array `[1, , 3]`?**  
   `map`, `forEach`, and `filter` **skip** empty slots, returning `[2, <1 empty item>, 6]`.
2. **What happens if you set `a.length = 1`?**  
   JavaScript truncates the array in place to `[1]`.

**Common Mistake:**  
Using `delete arr[index]` to remove an item from an array instead of `splice` or `filter`.

---

**Q28. Output-Based (Stale Closure & Currying): What will this output?**
```javascript
function createLogger() {
  let count = 0;
  const message = `Count is ${count}`;
  function increment() {
    count++;
  }
  function log() {
    console.log(message, count);
  }
  return [increment, log];
}

const [increment, log] = createLogger();
increment();
increment();
log();
```

**Difficulty:** Tricky / Follow-up  
**Priority:** Frequently Asked

**Interview Answer:**  
It logs: `Count is 0 2`.  
`count` is incremented to `2`, and `log()` reads the live `count` binding (`2`). However, `message` was evaluated **once** when `createLogger()` ran (`"Count is 0"`), so it remains `"Count is 0"`—a classic **stale closure** value!

**Detailed Explanation:**  
This exact pattern is the root cause of many React `useEffect` / `useCallback` stale-state bugs: `count` updates in later calls, but a string or callback captured with an old snapshot of `count` never updates unless recomputed inside `log()`.

**Follow-up Questions:**
1. **How do you fix `message` so it always reflects the latest `count`?**  
   Compute `const message = \`Count is ${count}\`` *inside* `log()` instead of inside `createLogger()`.
2. **Bonus: How do you write a curried `sum(1)(2)(3)()`?**  
   ```javascript
   const sum = (a) => (b) => (b !== undefined ? sum(a + b) : a);
   ```

**Common Mistake:**  
Assuming template literals (`\`Count is ${count}\``) dynamically re-evaluate when `count` changes later.

---

**Q29. Output-Based (Prototypes & `new` Keyword): What will this output?**
```javascript
function Dog(name) {
  this.name = name;
}
Dog.prototype.bark = function () {
  return `${this.name} woofs`;
};

const d1 = new Dog("Rex");
Dog.prototype = {
  bark() {
    return `${this.name} barks loudly`;
  },
};
const d2 = new Dog("Max");

console.log(d1.bark());
console.log(d2.bark());
```

**Difficulty:** Tricky / Follow-up  
**Priority:** Good to Know

**Interview Answer:**  
`Rex woofs`  
`Max barks loudly`

**Detailed Explanation:**  
When `d1` was created, its `[[Prototype]]` was linked to the **original** `Dog.prototype` object. Later, reassigning `Dog.prototype = { ... }` points `Dog.prototype` to a *brand-new* object—it does **not** change `d1`'s existing `[[Prototype]]` link. `d2`, created *after* the reassignment, links to the new `Dog.prototype` object.

**Follow-up Questions:**
1. **What if we had mutated `Dog.prototype.bark = ...` instead of reassigning `Dog.prototype = { ... }`?**  
   Then *both* `d1` and `d2` would see the updated `bark` method because they share the same prototype object reference.
2. **What happens if a constructor function explicitly returns `{ custom: true }` vs `return 42`?**  
   If a constructor returns an **object**, `new Dog()` evaluates to that returned object (`{ custom: true }`). If it returns a **primitive** (`42`), `new` ignores it and returns `this`.

**Common Mistake:**  
Thinking reassigning `Constructor.prototype = {}` updates already-instantiated objects.

---

## Quick Revision Cheat Sheet

- **Primitives (7):** `string`, `number`, `bigint`, `boolean`, `undefined`, `symbol`, `null` (immutable, by value). `typeof null === "object"` (1995 bug). Use `Array.isArray()`, `Number.isNaN()`, and `===` (strict equality).
- **`var` vs `let` vs `const`:** `var` = function-scoped, hoisted to `undefined`. `let`/`const` = block-scoped, hoisted into **TDZ** (`ReferenceError` before declaration). `const` prevents reassignment, not object mutation.
- **Closures:** Inner function + lexical environment. Enables private state, currying, debounce/throttle. Loops: `var` shares 1 binding; `let` creates 1 per iteration.
- **`this` & Arrow Functions:** Regular `this` = call-site (`new` > `call`/`apply`/`bind` > `obj.fn()` > `undefined`/`window`). Arrow `=>` = lexical `this`, no `arguments`, no `new`.
- **Copy:** `{ ...obj }` = shallow. `structuredClone(obj)` = deep (preserves `Date`/`Map`/`Set` & circular refs; fails on functions).
- **Arrays:** `map`/`filter`/`reduce`/`find`/`some`/`every`/`slice` = immutable. `splice`/`sort`/`reverse` = mutating (or use ES2023 `toSpliced`/`toSorted`).
- **DOM & Events:** Batch writes with `DocumentFragment` to avoid Reflow/Repaint. Event Delegation attaches 1 listener on parent using `e.target.closest(...)`. `stopPropagation()` stops bubbling; `preventDefault()` stops browser default action.
- **Event Loop:** Sync Call Stack -> **Drain ALL Microtasks** (`Promise.then`, `await` continuation, `queueMicrotask`) -> **1 Macrotask** (`setTimeout`, `setInterval`, I/O) -> UI Render -> Repeat.
- **Promises & `fetch`:** `all` (fail-fast), `allSettled` (never rejects), `race` (first settle), `any` (first fulfill). `fetch` **does NOT reject on 4xx/5xx** — always check `if (!res.ok) throw ...`.
- **ES6+ & Modules:** `?.` (optional chaining), `??` (nullish coalescing — only `null`/`undefined`, keeps `0`/`false`/`""`). ESM (`import`/`export`, static, tree-shakeable) vs CJS (`require`, synchronous).
