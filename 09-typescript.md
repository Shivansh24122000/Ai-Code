# Category 9: TypeScript Interview Preparation (2–3 Years Experience)

> **Target Audience:** .NET Full-Stack Developer (2–3 Years Experience) working with **C# / ASP.NET Core** on the backend and **Angular (Standalone / Signals)** or **React 18/19 (Hooks, Redux Toolkit, TanStack Query)** on the frontend.
> **Baseline:** TypeScript 5.x (with `strict: true`), modern ES2022+ compilation targets, and full-stack DTO/API contract alignment with .NET 9 / .NET 10.

---

## Table of Contents

- [Level 1 – Beginner (Q1–Q6)](#level-1--beginner)
- [Level 2 – Intermediate (Q7–Q13)](#level-2--intermediate)
- [Level 3 – Experienced (2–3 Years) (Q14–Q19)](#level-3--experienced-23-years)
- [Level 4 – Tricky and Follow-up Questions (Q20–Q24)](#level-4--tricky-and-follow-up-questions)
- [Quick Revision Cheat Sheet](#quick-revision-cheat-sheet)

---

## Level 1 – Beginner

**Q1. What is TypeScript, and how does it differ from JavaScript?**
**Difficulty:** Beginner
**Priority:** Must Know

**Interview Answer:**
TypeScript (TS) is an open-source, statically typed superset of JavaScript (JS) developed by Microsoft that compiles (transpiles) down to plain JavaScript. Every valid JavaScript program is also valid TypeScript, but TypeScript adds compile-time type checking, interfaces, generics, enums, and modern IDE tooling like refactoring and IntelliSense. Because browsers and Node.js only execute JavaScript, TypeScript types are completely erased during compilation—meaning TypeScript catches type bugs at build time with zero runtime overhead.

**Detailed Explanation:**
JavaScript is dynamically typed—a variable's type is determined at runtime, so typos in property names or passing a `string` where a `number` is expected only crash when that code path executes in production. TypeScript introduces a **type system** on top of JS that runs during development and CI/CD builds (`tsc` — TypeScript Compiler).

Key things to remember as a .NET Full-Stack developer:
- **Compilation to JS:** Unlike C# (which compiles to IL and runs on the CLR with runtime type metadata via reflection), TypeScript performs **type erasure**. Interfaces, type aliases, and type annotations disappear completely in the emitted `.js` file.
- **Superset nature:** You can adopt TypeScript incrementally in an existing JS codebase.

| Feature | JavaScript (JS) | TypeScript (TS) |
| :--- | :--- | :--- |
| **Typing** | Dynamic (checked at runtime) | Static (checked at compile time) |
| **Execution** | Directly executed by browser / Node.js | Must be transpiled to JS (`tsc`, Vite, esbuild) |
| **Error Detection** | Runtime crashes (`TypeError: undefined is not a function`) | Compile-time errors in IDE & build pipeline |
| **OOP & Contracts** | Prototypes & ES6 classes (no interfaces) | Interfaces, generics, access modifiers, abstract classes |
| **Runtime Overhead** | None | None for types (erased at compile time); small JS output only for `enum` / parameter properties |
| **Tooling / Refactoring** | Basic | Rich IntelliSense, safe symbol renaming, jump-to-definition |

**Practical Example:**
In an ASP.NET Core + Angular/React project, if a backend developer renames `userName` to `fullName` in a C# DTO (Data Transfer Object), updating the corresponding TypeScript interface immediately flags every frontend component referencing `user.userName` at compile time instead of silently rendering `undefined` on the UI.

**Code Example:**
```typescript
// TypeScript source (app.ts)
interface User {
  id: number;
  fullName: string;
}

function greet(user: User): string {
  return `Hello, ${user.fullName}`;
}

// Emitted JavaScript (app.js) — all types erased!
function greet(user) {
  return `Hello, ${user.fullName}`;
}
```

**Follow-up Questions:**
- **Q: Does TypeScript guarantee zero runtime type errors?**
  **A:** No. TypeScript only checks types at compile time. External data from APIs (`fetch`), `JSON.parse`, or `localStorage` is unvalidated at runtime unless you use runtime validation libraries like Zod or Valibot.
- **Q: Can browsers run `.ts` files directly?**
  **A:** No. Browsers only execute JS. Build tools (Angular CLI/esbuild, Vite, Webpack) or runtimes like Node.js 22+ (with type stripping) / Deno / Bun strip or transpile TS to JS first.

**Common Mistake:**
Assuming TypeScript validates API JSON payloads at runtime just because you wrote `const user: User = await response.json()`. TypeScript trusts your type assertion; it does not generate runtime validation code.

---

**Q2. What are Type Annotations and Type Inference in TypeScript? When should you rely on each?**
**Difficulty:** Beginner
**Priority:** Must Know

**Interview Answer:**
**Type annotation** is explicitly specifying the type of a variable, parameter, or return value using `: Type` syntax. **Type inference** is TypeScript's ability to automatically deduce the type from the assigned value or usage context without an explicit annotation. Best practice is to let TypeScript infer obvious local variables, while explicitly annotating function parameters, public API return types, and variables initialized without a value.

**Detailed Explanation:**
TypeScript's type inference is very strong—it tracks initialization values, array literals, return statements, and even contextual typing in callbacks (e.g., `array.map(item => ...)`). Over-annotating local variables makes code noisy without adding safety.

When to **annotate explicitly**:
1. **Function parameters** (TypeScript cannot infer parameter types unless it's a callback with contextual typing; under `strict`, unannotated parameters default to an `implicit any` error).
2. **Function return types** (especially in exported services/utilities—prevents accidental breaking changes if a `return` statement changes).
3. **Delayed initialization** (`let status: 'idle' | 'loading';`) or empty arrays (`const ids: number[] = [];`, otherwise inferred as `any[]` or `never[]`).

When to **rely on inference**:
1. Simple initialized variables (`const count = 10;`, `const isValid = true;`).
2. Variables assigned from typed function calls (`const user = getUserById(1);`).
3. Callback parameters inside `.map()`, `.filter()`, or `.subscribe()`.

**Practical Example:**
In an Angular service or React custom hook, annotating the method return type `Promise<ApiResponse<Order>>` ensures you don't accidentally return `undefined` from one branch without the compiler catching it.

**Code Example:**
```typescript
// 1. Type Inference (Clean & idiomatic)
const port = 5000; // inferred as 5000 (literal) or number with 'let'
const roles = ['Admin', 'User']; // inferred as string[]

// 2. Explicit Type Annotation (Necessary here)
let selectedId: number | null = null;
const pendingIds: number[] = []; // without annotation -> never[] in strict mode

// 3. Function parameters & return type
function calculateTax(amount: number, rate: number = 0.18): number {
  return amount * rate;
}
```

**Follow-up Questions:**
- **Q: What is the inferred type of `const x = 5` vs `let x = 5`?**
  **A:** `const x = 5` is inferred as the literal type `5` because it cannot be reassigned. `let x = 5` is widened to `number` because it can be reassigned to another number.
- **Q: What is contextual typing?**
  **A:** When TypeScript infers a function parameter's type from its position—for example, `['a', 'b'].forEach(s => s.toUpperCase())` infers `s` as `string` automatically.

**Common Mistake:**
Writing redundant annotations everywhere like `const name: string = "Shivansh";` or forgetting to annotate empty arrays (`const items = [];`), which under `strictNullChecks` gets inferred as `never[]` or `any[]`.

---

**Q3. Explain `tsconfig.json` and what `"strict": true` enables.**
**Difficulty:** Beginner
**Priority:** Must Know

**Interview Answer:**
`tsconfig.json` is the configuration file at the root of a TypeScript project that tells the TypeScript compiler (`tsc`) which files to include, what JavaScript version to target (`target`), which module system to emit (`module`), and how strict type checking should be. Setting `"strict": true` is an umbrella flag that turns on a suite of strict type-checking rules—most importantly `strictNullChecks`, `noImplicitAny`, `strictFunctionTypes`, and `strictPropertyInitialization`.

**Detailed Explanation:**
Key `compilerOptions` every 2–3 year developer should know:
- **`target`**: Output JS version (e.g., `"ES2022"`). Controls whether `async/await` or optional chaining are preserved or downleveled.
- **`module` & `moduleResolution`**: Controls module syntax (`"ESNext"`, `"NodeNext"`, `"Bundler"` for Vite/Angular).
- **`strict: true`**: Enables all strict family flags together:
  - `noImplicitAny`: Errors when TypeScript falls back to `any` because no type was provided or inferred.
  - `strictNullChecks`: `null` and `undefined` are distinct types and cannot be assigned to `string`, `number`, etc., unless explicitly allowed (`string | null`).
  - `strictFunctionTypes`: Enforces stricter parameter contravariance checking on function types.
  - `strictPropertyInitialization`: Class properties must be initialized in the declaration or constructor (unless marked optional `?` or definite assignment `!`).
  - `strictBindCallApply`: Type-checks arguments passed to `.bind()`, `.call()`, and `.apply()`.
  - `useUnknownInCatchVariables`: Types `catch (err)` variable as `unknown` instead of `any`.
- **Bonus strictness flags** (not in `"strict": true`, often added manually):
  - `noUncheckedIndexedAccess`: Makes `arr[0]` or `record[key]` return `T | undefined` instead of `T`.

**Practical Example:**
In C#, enabling `<Nullable>enable</Nullable>` in `.csproj` gives compile-time null safety. In TypeScript, `"strict": true` (specifically `strictNullChecks`) is the exact equivalent—eliminating the majority of `Cannot read properties of undefined` errors.

**Code Example:**
```json
{
  "compilerOptions": {
    "target": "ES2022",
    "module": "ESNext",
    "moduleResolution": "Bundler",
    "strict": true,
    "noUncheckedIndexedAccess": true,
    "skipLibCheck": true,
    "outDir": "./dist"
  },
  "include": ["src/**/*"]
}
```

**Follow-up Questions:**
- **Q: What does `skipLibCheck: true` do?**
  **A:** It skips type-checking `.d.ts` declaration files inside `node_modules`, significantly speeding up compilation while still type-checking your own source code against those declarations.
- **Q: What is the difference between `noEmit: true` and `outDir`?**
  **A:** `noEmit: true` tells `tsc` to only perform type checking without writing `.js` files (common when Vite, esbuild, or SWC handles the actual bundling/transpilation).

**Common Mistake:**
Turning off `strictNullChecks` or `noImplicitAny` when migrating or debugging—this defeats the main purpose of TypeScript and allows `null`/`undefined` bugs back into production.

---

**Q4. What are `any`, `unknown`, `never`, and `void` in TypeScript?**
**Difficulty:** Beginner
**Priority:** Must Know

**Interview Answer:**
- **`any`** disables type checking completely—you can assign anything to it and call any property on it without compiler errors.
- **`unknown`** is the type-safe counterpart of `any`—any value can be assigned to `unknown`, but you cannot perform operations on it until you narrow its type.
- **`void`** indicates a function does not return a useful value (returns `undefined`).
- **`never`** represents values that never occur—such as a function that always throws an error, has an infinite loop, or an impossible intersection/exhaustive branch.

**Detailed Explanation:**
Think of TypeScript's type hierarchy as sets of values:
- `unknown` is the **top type** (superset of all types). Everything is assignable to `unknown`, but nothing (except `any` and `unknown`) is assignable *from* `unknown` without narrowing.
- `never` is the **bottom type** (empty set). Nothing is assignable to `never` (except `never`), and `never` is assignable to every type.
- `any` is an **escape hatch** that breaks the type system—it acts as both top and bottom type.

| Type | Assign anything to it? | Use its properties directly? | Primary Use Case |
| :--- | :--- | :--- | :--- |
| **`any`** | Yes | Yes (unsafe, no errors) | Legacy JS migration, quick prototyping (avoid in production) |
| **`unknown`** | Yes | No (must narrow first) | `catch (err)`, `JSON.parse()`, untrusted API payloads |
| **`void`** | Only `undefined` | N/A (return type) | Functions/callbacks with no return value |
| **`never`** | No (nothing) | N/A | Functions that throw/loop forever, exhaustive `switch` checks |

**Practical Example:**
When catching errors in an API call (`try { ... } catch (error)`), TypeScript 4.4+ with `strict: true` types `error` as `unknown`. You must check `if (error instanceof Error)` before reading `error.message`.

**Code Example:**
```typescript
// any vs unknown
let a: any = "hello";
a.nonExistentMethod(); // No compile error -> crashes at runtime!

let u: unknown = "hello";
// u.toUpperCase(); // Compile Error: 'u' is of type 'unknown'
if (typeof u === "string") {
  console.log(u.toUpperCase()); // Safe!
}

// void
function logMessage(msg: string): void {
  console.log(msg);
}

// never
function throwError(message: string): never {
  throw new Error(message);
}
```

**Follow-up Questions:**
- **Q: Why does a callback typed as `() => void` allow returning a value like `arr.forEach(x => results.push(x))`?**
  **A:** In TypeScript, a `void` return type on a function *type* means "the caller ignores the return value," not "the function is forbidden from returning anything." (`Array.prototype.push` returns a `number`, and `forEach` expects `() => void`, which works intentionally.)
- **Q: What is the difference between `void` and `undefined` as a return type?**
  **A:** A function returning `undefined` *must* explicitly `return;` or `return undefined;`. A function returning `void` doesn't need a `return` statement at all.

**Common Mistake:**
Using `any` for API responses or `catch` blocks instead of `unknown` + type narrowing, which silently disables TypeScript's protection across downstream code.

---

**Q5. What are Optional Properties (`?`), Optional Chaining (`?.`), Nullish Coalescing (`??`), and the Non-Null Assertion Operator (`!`)?**
**Difficulty:** Beginner
**Priority:** Must Know

**Interview Answer:**
- **Optional Property (`?`)** marks an interface/type property or parameter as optional (`T | undefined`).
- **Optional Chaining (`?.`)** safely accesses nested properties or calls methods, short-circuiting to `undefined` if the left side is `null` or `undefined`.
- **Nullish Coalescing (`??`)** provides a fallback value only when the left side is `null` or `undefined` (unlike `||`, which triggers on `0`, `""`, or `false`).
- **Non-Null Assertion (`!`)** tells the compiler "trust me, this is not `null` or `undefined`," removing nullability at compile time with zero runtime check.

**Detailed Explanation:**
Notice how `?.` and `??` are **runtime JavaScript features** (ES2020) that emit actual JS logic, whereas `?` (on types) and `!` (postfix operator) are **compile-time TypeScript syntax** that disappear after compilation.

Using `!` (non-null assertion) is risky—if your assumption is wrong at runtime, the app crashes with a `TypeError`. Prefer `?.` + `??` or explicit `if` checks.

**Practical Example:**
In an e-commerce checkout form, a discount might be `0`. Using `discount || 10` would wrongly replace `0` with `10`, whereas `discount ?? 10` preserves `0` and only falls back to `10` if `discount` is `null` or `undefined`.

**Code Example:**
```typescript
interface Customer {
  id: number;
  address?: {
    city: string;
    zipCode?: string;
  };
}

function getCity(customer: Customer): string {
  // Optional chaining + Nullish coalescing (Safe at runtime)
  return customer.address?.city ?? "Unknown City";
}

// Non-null assertion (Avoid unless guaranteed, e.g., DOM element you know exists)
const rootEl = document.getElementById("root")!;
```

**Follow-up Questions:**
- **Q: What is the difference between `prop?: string` and `prop: string | undefined`?**
  **A:** With `prop?: string`, you can omit the property completely (`{}`). With `prop: string | undefined`, the key *must* be present (`{ prop: undefined }`).
- **Q: What is Definite Assignment Assertion (`!:` on class fields)?**
  **A:** Used in Angular components or ORM entities (`@Input() user!: User;`) to tell `strictPropertyInitialization` that a framework or lifecycle hook will initialize the field before use.

**Common Mistake:**
Overusing the `!` operator to silence `strictNullChecks` errors instead of handling `null`/`undefined` properly, leading to runtime crashes.

---

**Q6. What are Access Modifiers in TypeScript (`public`, `private`, `protected`, `readonly`) vs JavaScript private fields (`#`)?**
**Difficulty:** Beginner
**Priority:** Frequently Asked

**Interview Answer:**
TypeScript provides compile-time access modifiers—`public` (default, accessible everywhere), `private` (accessible only inside the declaring class), `protected` (accessible inside the class and its subclasses), and `readonly` (cannot be reassigned after initialization). However, TypeScript's `private` is erased at runtime. JavaScript's native `#field` syntax (ES2022) enforces **true runtime privacy** that cannot be accessed even via bracket notation or `any` casts.

**Detailed Explanation:**
- **`public`**: Default in TypeScript (unlike C#, where `private` is the default!).
- **`private` (TS)**: Enforced only by `tsc`. In the compiled JS, it's a normal property, so `(obj as any).secret` or plain JS callers can still read it.
- **`#private` (JS ES2022)**: Enforced by the JavaScript engine (V8) at runtime via WeakMap-like internal slots. Attempting to access `#secret` outside the class throws a `SyntaxError` or returns `undefined`.
- **`readonly`**: Prevents reassignment after the constructor (similar to C#'s `readonly`). Note that for objects/arrays, `readonly` only makes the *reference* readonly, not the nested properties (use `Readonly<T>` or `readonly T[]` for immutability).
- **Parameter Properties**: TypeScript shorthand in constructors (`constructor(private readonly http: HttpClient) {}`) that automatically declares and assigns the field—heavily used in Angular dependency injection!

**Practical Example:**
In Angular services, `constructor(private readonly authService: AuthService)` is the standard pattern for injecting dependencies cleanly without boilerplate field declarations.

**Code Example:**
```typescript
class BankAccount {
  public readonly accountId: string;
  protected balance: number;
  private pinCode: string;     // Compile-time private only
  #internalAuditKey = "XYZ";   // True runtime private (ES2022)

  constructor(accountId: string, initialBalance: number, pin: string) {
    this.accountId = accountId;
    this.balance = initialBalance;
    this.pinCode = pin;
  }

  // TypeScript parameter property shorthand:
  // constructor(private readonly logger: LoggerService) {}
}

const acc = new BankAccount("A101", 1000, "1234");
// (acc as any).pinCode -> "1234" (accessible at runtime!)
// (acc as any).#internalAuditKey -> Syntax error / inaccessible
```

**Follow-up Questions:**
- **Q: Can you use `#field` with parameter properties in a constructor?**
  **A:** No. Parameter properties only work with `public`, `private`, `protected`, and `readonly`. Native `#` fields must be declared in the class body.
- **Q: What is the default access modifier in TypeScript vs C#?**
  **A:** In TypeScript, class members are `public` by default. In C#, class members are `private` by default.

**Common Mistake:**
Thinking TypeScript's `private` keyword hides sensitive tokens or keys in the browser's DevTools/runtime—it does not; it is completely erased in the compiled JS.

---

## Level 2 – Intermediate

**Q7. What is Structural Typing (Duck Typing) in TypeScript, and how does it differ from Nominal Typing in C#?**
**Difficulty:** Intermediate
**Priority:** Must Know

**Interview Answer:**
TypeScript uses **structural typing** (often called duck typing): type compatibility is determined by the *shape* (properties and methods) of a value, not its explicit class or interface name. By contrast, C# uses **nominal typing**, where two classes with identical properties are incompatible unless they explicitly share a base class or implement the same interface.

**Detailed Explanation:**
In TypeScript, "if it walks like a duck and quacks like a duck, it's a duck." If `interface Point2D { x: number; y: number }` and `class Vector2D { x = 0; y = 0; }` have the same structure, a `Vector2D` instance can be passed to any function expecting a `Point2D`, even though `Vector2D` never wrote `implements Point2D`.

Furthermore, structural typing allows **extra properties** when passing a variable (a subtype has *at least* the required properties). However, when passing an **object literal directly**, TypeScript applies **Excess Property Checking** to catch typos (covered in Q21).

**Practical Example:**
When a .NET backend returns a DTO with 10 fields, and a React/Angular UI component only needs `{ id: number; name: string }`, you don't need an explicit adapter class—any object containing at least `id` and `name` satisfies the component's prop interface.

**Code Example:**
```typescript
interface Point {
  x: number;
  y: number;
}

class Coordinate {
  constructor(public x: number, public y: number, public z: number) {}
}

function printPoint(p: Point) {
  console.log(`(${p.x}, ${p.y})`);
}

const coord = new Coordinate(10, 20, 30);
printPoint(coord); // Valid! Coordinate has at least { x: number, y: number }
```

**Follow-up Questions:**
- **Q: How can you simulate Nominal Typing (Branded Types) in TypeScript?**
  **A:** By adding a phantom/branded property, e.g., `type UserId = string & { readonly __brand: unique symbol };` so a `ProductId` cannot accidentally be passed where a `UserId` is expected.
- **Q: Does structural typing apply to classes with `private` or `protected` members?**
  **A:** No! If a class has `private` or `protected` members, two classes are only compatible if those private/protected members originate from the *same* declaration (e.g., inheritance).

**Common Mistake:**
Expecting TypeScript to reject a `Customer` object passed to a function expecting a `Supplier` when both happen to have `{ id: number; name: string }`. Because of structural typing, TypeScript treats them as identical unless you use branded types or a discriminant property.

---

**Q8. What is the difference between `interface` and `type` (Type Alias)? When should you use which?**
**Difficulty:** Intermediate
**Priority:** Must Know

**Interview Answer:**
Both `interface` and `type` can describe object shapes and function signatures, and both can be extended. However, `interface` supports **declaration merging** (re-opening the same interface name to add properties) and is designed for object contracts and class `implements`. `type` is more flexible—it can alias **primitives, unions (`|`), intersections (`&`), tuples, and mapped/conditional types**, which `interface` cannot do.

**Detailed Explanation:**
In modern TypeScript (5.x), performance between `interface` and `type` is largely comparable, though `interface` gives slightly cleaner error messages for complex object hierarchies.

| Feature | `interface` | `type` (Type Alias) |
| :--- | :--- | :--- |
| **Object shapes & functions** | Yes | Yes |
| **Primitives, Unions (`\|`), Tuples** | No | Yes (`type ID = string \| number`) |
| **Extending / Combining** | `extends` (`interface B extends A`) | Intersection (`type B = A & { ... }`) |
| **Declaration Merging** | **Yes** (same name merges automatically) | **No** (duplicate identifier error) |
| **Mapped / Conditional Types** | No | Yes (`Partial<T>`, `keyof`, `infer`) |
| **Class `implements`** | Yes | Yes (if object-like, not a union) |

**Rule of thumb:**
- Use `interface` for **object shapes, API DTOs, and public library contracts** (where declaration merging or `extends` is helpful).
- Use `type` for **unions, intersections, tuples, function types, and utility/mapped types**.

**Practical Example:**
In React, component props are often `type Props = { ... }` (especially when combining with union variants), whereas in Angular services/models, `export interface UserDto { ... }` is the standard convention.

**Code Example:**
```typescript
// Interface: supports extends & declaration merging
interface BaseEntity {
  id: number;
}
interface User extends BaseEntity {
  name: string;
}
// Declaration merging (e.g., augmenting Express Request or Window)
interface User {
  role: string; // Merged into User!
}

// Type: supports unions, tuples, intersections
type Status = "pending" | "approved" | "rejected";
type Coordinates = [number, number];
type AdminUser = User & { permissions: string[] };
```

**Follow-up Questions:**
- **Q: Can an `interface` extend a `type`, and can a `type` intersect an `interface`?**
  **A:** Yes, as long as the `type` represents a statically known object shape (not a union like `A | B`).
- **Q: When is declaration merging actually useful in real projects?**
  **A:** When augmenting third-party library types—for example, adding `user?: JwtPayload` to Express's `Request` interface or adding custom theme properties to Material UI's `Theme` interface.

**Common Mistake:**
Trying to `implements` a union `type` on a class (`class Foo implements A | B`), which fails because a class must have a statically known single shape.

---

**Q9. Explain Union (`|`) and Intersection (`&`) types in TypeScript.**
**Difficulty:** Intermediate
**Priority:** Must Know

**Interview Answer:**
A **Union type (`A | B`)** means a value can be **either** type `A` **or** type `B`. When accessing members on a union, TypeScript only allows properties guaranteed to exist on *all* members of the union until you narrow the type. An **Intersection type (`A & B`)** combines multiple types into one—the resulting value must satisfy **all** properties of both `A` and `B`.

**Detailed Explanation:**
Think in terms of set theory (which often trips people up!):
- **Union (`A | B`)** is a *union of sets of values* (wider value set, smaller set of guaranteed common properties).
- **Intersection (`A & B`)** is an *intersection of sets of values* (narrower value set, larger set of combined properties).

**Practical Example:**
A search API might accept `id: number | string`. Meanwhile, a paginated table row in a UI might combine a base DTO with UI selection state: `type SelectableOrder = OrderDto & { isSelected: boolean }`.

**Code Example:**
```typescript
// Union type: either string or number
function formatId(id: string | number): string {
  // id.toUpperCase(); // Error: 'number' does not have 'toUpperCase'
  if (typeof id === "string") {
    return id.toUpperCase();
  }
  return id.toString().padStart(5, "0");
}

// Intersection type: must have ALL properties from both
interface Timestamped {
  createdAt: Date;
}
interface Auditable {
  createdBy: string;
}
type AuditRecord = Timestamped & Auditable;

const record: AuditRecord = {
  createdAt: new Date(),
  createdBy: "admin",
};
```

**Follow-up Questions:**
- **Q: What happens if you intersect two incompatible primitives, like `string & number`?**
  **A:** TypeScript reduces it to `never`, because no value can be both a `string` and a `number` at the same time.
- **Q: What happens if you intersect two interfaces that have the same property name with conflicting types (e.g., `id: number` and `id: string`)?**
  **A:** That property becomes `id: number & string`, which evaluates to `never`, making it impossible to construct a valid object.

**Common Mistake:**
Confusing `&` with "either" and `|` with "both." Remember: `A & B` has *all* properties of A and B; `A | B` can be *either* A or B.

---

**Q10. What are Discriminated Unions (Tagged Unions) and how do they enable exhaustive type checking?**
**Difficulty:** Intermediate
**Priority:** Must Know

**Interview Answer:**
A **Discriminated Union** is a union of object types that share a common literal property called the **discriminant** (or tag), such as `status` or `kind`. Switching or branching on that single tag property lets TypeScript automatically narrow the rest of the object's properties. Combined with a `never` check in the `default` branch, it guarantees **exhaustive checking** at compile time so you can't forget to handle a new case.

**Detailed Explanation:**
Without discriminated unions, developers often model async state with boolean flags like `{ isLoading: boolean; data?: T; error?: string }`, which allows impossible states (`isLoading: true` AND `error: "Failed"` simultaneously). A discriminated union models **only valid states**.

**Practical Example:**
Modeling Redux/NgRx actions, HTTP request states (`loading` | `success` | `error`), or payment methods (`card` | `upi` | `netbanking`) in a full-stack application.

**Code Example:**
```typescript
type ApiState<T> =
  | { status: "loading" }
  | { status: "success"; data: T }
  | { status: "error"; message: string };

function renderState(state: ApiState<string[]>) {
  switch (state.status) {
    case "loading":
      return "Loading...";
    case "success":
      return `Loaded ${state.data.length} items`; // 'data' is guaranteed here!
    case "error":
      return `Error: ${state.message}`; // 'message' is guaranteed here!
    default:
      // Exhaustiveness check: if a 4th status is added later, this line errors at compile time!
      const _exhaustive: never = state;
      return _exhaustive;
  }
}
```

**Follow-up Questions:**
- **Q: Can the discriminant property be a boolean or number literal?**
  **A:** Yes! For example, `{ success: true; data: T } | { success: false; error: string }` is a very common discriminated union pattern.
- **Q: Why does `const _exhaustive: never = state;` work?**
  **A:** After handling all union cases, TypeScript narrows `state` in `default` to `never`. If a new union member is added and not handled, `state` is no longer `never`, triggering a compile error.

**Common Mistake:**
Using optional properties on a single interface (`data?: T; error?: string`) instead of a discriminated union, forcing unnecessary null checks even when `status === "success"`.

---

**Q11. Explain Enums in TypeScript (Numeric, String, `const enum`) vs Union of String Literals.**
**Difficulty:** Intermediate
**Priority:** Must Know

**Interview Answer:**
TypeScript `enum`s define a set of named constants. **Numeric enums** auto-increment from `0` and generate reverse mappings at runtime; **String enums** map names to explicit string values (better for debugging/JSON); **`const enum`** is inlined at compile time and emits no JS object. Today, many TypeScript teams prefer a **Union of String Literals** (`type Role = 'Admin' | 'User'`) or `as const` objects because they produce zero runtime boilerplate and work seamlessly with JSON APIs.

**Detailed Explanation:**
Unlike interfaces, standard TypeScript `enum`s emit actual JavaScript IIFE objects at runtime (one of the few TS features with runtime output). Numeric enums also have a notorious quirk: in older TS versions or loose checks, any number could be assigned to a numeric enum (improved in TS 5.0+, where enums are unions of their literal members, though `const enum` has bundling caveats with `isolatedModules`).

| Feature | Numeric `enum` | String `enum` | `const enum` | Union of String Literals (`'A' \| 'B'`) |
| :--- | :--- | :--- | :--- | :--- |
| **Runtime JS emitted** | Yes (IIFE + reverse map) | Yes (IIFE object) | **No** (inlined values) | **No** (completely erased) |
| **Debugging / JSON readability** | Poor (`0`, `1` in logs/API) | Good (`"ADMIN"`) | Good/Poor (inlined) | Excellent (`"Admin"`) |
| **Reverse Mapping (`Enum[0]`)** | Yes | No | No | No |
| **Tree-shaking / `isolatedModules`** | Larger bundle | Larger bundle | Issues across files with Vite/esbuild | Best (zero runtime cost) |

**Practical Example:**
When an ASP.NET Core API serializes enums as strings (`JsonStringEnumConverter`), matching them on the frontend with `type OrderStatus = "Pending" | "Shipped" | "Delivered"` or a `const` object avoids runtime enum overhead while keeping strict autocomplete.

**Code Example:**
```typescript
// 1. String Enum (emits JS object)
enum OrderStatus {
  Pending = "PENDING",
  Shipped = "SHIPPED",
}

// 2. Union of String Literals (zero runtime code, preferred in modern TS)
type PaymentMode = "UPI" | "Card" | "NetBanking";

// 3. 'as const' object pattern (gives both runtime values + union type!)
const ROLES = {
  Admin: "ADMIN",
  User: "USER",
} as const;
type Role = (typeof ROLES)[keyof typeof ROLES]; // "ADMIN" | "USER"
```

**Follow-up Questions:**
- **Q: Why do tools like Vite, esbuild, and Angular (`isolatedModules: true`) warn against `const enum`?**
  **A:** Single-file transpilers compile one `.ts` file at a time without reading other files, so they cannot inline `const enum` values imported from another file.
- **Q: How do you iterate over all values of a Union of String Literals?**
  **A:** You can't iterate over a pure `type` at runtime. Instead, define a `const` array (`const STATUSES = ["Pending", "Shipped"] as const;`) and derive the type: `type Status = (typeof STATUSES)[number];`.

**Common Mistake:**
Using numeric enums in API contracts—if someone inserts a new enum member in the middle without explicit numbers, all subsequent integer values shift silently, breaking stored database values.

---

**Q12. What is Type Narrowing? Explain `typeof`, `instanceof`, the `in` operator, and custom type guards (`is`).**
**Difficulty:** Intermediate
**Priority:** Must Know

**Interview Answer:**
**Type narrowing** is the process by which TypeScript refines a broader type (like `string | number` or `unknown`) into a more specific type within a code block based on runtime checks. Built-in narrowing constructs include `typeof` (for primitives), `instanceof` (for classes), the `in` operator (checking if a property exists on an object), truthiness checks, and **custom type guards** using the `param is Type` return predicate.

**Detailed Explanation:**
TypeScript's control-flow analysis tracks `if`, `else`, `switch`, `return`, and `throw` statements to narrow types automatically:
- **`typeof x === "string"`**: Works for `"string"`, `"number"`, `"boolean"`, `"bigint"`, `"symbol"`, `"undefined"`, `"object"`, `"function"`. (Remember: `typeof null === "object"` in JS!)
- **`x instanceof Date`**: Checks the prototype chain at runtime—only works for classes/constructors, **not** TypeScript `interface`s (since interfaces don't exist at runtime).
- **`"prop" in obj`**: Checks if a property exists on an object, great for distinguishing two interfaces in a union.
- **Custom Type Guard (`x is MyType`)**: A helper function returning a `boolean` whose return type is `x is MyType`.

**Practical Example:**
Filtering out `null` and `undefined` from an array (`items.filter((x): x is Item => x !== null)`) or validating an unknown API error shape.

**Code Example:**
```typescript
interface Dog { bark(): void; }
interface Cat { meow(): void; }

// 1. Custom Type Guard ('is' predicate)
function isDog(pet: Dog | Cat): pet is Dog {
  return "bark" in pet; // 'in' operator narrowing
}

function handlePet(pet: Dog | Cat | Error | string) {
  if (typeof pet === "string") {
    console.log(pet.toUpperCase()); // string
  } else if (pet instanceof Error) {
    console.error(pet.message);     // Error
  } else if (isDog(pet)) {
    pet.bark();                     // Dog
  } else {
    pet.meow();                     // Cat
  }
}
```

**Follow-up Questions:**
- **Q: What are Assertion Functions (`asserts x is Type`)?**
  **A:** Similar to type guards, but instead of returning `boolean`, they throw an error if the condition fails (e.g., `function assertIsString(val: unknown): asserts val is string { if (typeof val !== 'string') throw new Error(); }`).
- **Q: Why can't you use `x instanceof MyInterface`?**
  **A:** Because interfaces are erased during compilation to JavaScript; there is no constructor function at runtime for `instanceof` to check.

**Common Mistake:**
Writing a filter like `arr.filter(x => x !== null)` in older TS versions (< 5.5) and wondering why the type remained `(T | null)[]`. (Note: TypeScript 5.5+ now infers type predicates for simple `.filter()` callbacks automatically, though explicit `x is T` is still needed for complex checks.)

---

**Q13. What are Generics in TypeScript? Explain generic functions, interfaces, classes, constraints (`extends`), and `keyof`.**
**Difficulty:** Intermediate
**Priority:** Must Know

**Interview Answer:**
**Generics** allow you to write reusable, type-safe components, functions, interfaces, and classes that work with multiple types while preserving the exact type relationship between inputs and outputs (unlike `any`, which loses type information). You can restrict what types are allowed using **generic constraints (`extends`)**, and use **`keyof T`** to safely reference property names of a generic type.

**Detailed Explanation:**
- **Generic Function:** `function identity<T>(val: T): T` preserves the caller's type.
- **Generic Interface / Class:** `interface ApiResponse<T> { data: T; success: boolean; }`.
- **Constraints (`T extends Something`):** Ensures `T` has required properties (e.g., `T extends { id: number }`).
- **`keyof` Operator:** Produces a union of all property keys of a type. Combining `K extends keyof T` lets you write type-safe property accessor functions.

**Practical Example:**
In a .NET + Angular/React app, a generic `PagedResult<T>` interface mirrors `PagedResult<T>` in C#, and a generic `getProperty<T, K extends keyof T>(obj: T, key: K)` utility prevents passing invalid column names to a reusable DataTable component.

**Code Example:**
```typescript
// Generic Interface
interface ApiResponse<T> {
  success: boolean;
  data: T;
}

// Generic Constraint + keyof
function getProperty<T, K extends keyof T>(obj: T, key: K): T[K] {
  return obj[key];
}

const user = { id: 1, name: "Shivansh", active: true };
const userName = getProperty(user, "name"); // inferred as string
// getProperty(user, "email"); // Compile Error! "email" is not in keyof typeof user

// Generic Class
class DataStore<T extends { id: number }> {
  private items: T[] = [];
  add(item: T): void { this.items.push(item); }
  findById(id: number): T | undefined {
    return this.items.find(x => x.id === id);
  }
}
```

**Follow-up Questions:**
- **Q: Can generics have default types?**
  **A:** Yes, just like default parameters: `interface ApiResponse<T = unknown> { data: T; }`.
- **Q: What does `T[K]` mean in `getProperty` above?**
  **A:** It is an **Indexed Access Type** (lookup type)—it resolves to the exact type of property `K` on type `T`.

**Common Mistake:**
Using `any` in wrapper functions like `function wrap(val: any): { data: any }` instead of `<T>(val: T): { data: T }`, which throws away autocomplete and type safety for every caller.

---

## Level 3 – Experienced (2–3 Years)

**Q14. Explain the essential TypeScript Utility Types: `Partial`, `Required`, `Readonly`, `Pick`, `Omit`, `Record`, `ReturnType`, `Awaited`, `Exclude`, and `Extract`.**
**Difficulty:** Experienced (2–3 Years)
**Priority:** Must Know

**Interview Answer:**
TypeScript includes built-in generic utility types to transform existing types without duplicating code:
- **Object modifiers:** `Partial<T>` (all properties optional), `Required<T>` (all required), `Readonly<T>` (all readonly).
- **Object filters:** `Pick<T, K>` (keep only keys `K`), `Omit<T, K>` (remove keys `K`).
- **Dictionary:** `Record<K, V>` (object mapping keys `K` to values `V`).
- **Function / Promise helpers:** `ReturnType<F>` (extracts function return type), `Awaited<T>` (unwraps `Promise<T>` recursively).
- **Union filters:** `Exclude<U, E>` (remove `E` from union `U`), `Extract<U, E>` (keep only members of `U` assignable to `E`).

**Detailed Explanation:**
Understanding *which utility type works on objects vs unions* is a classic senior/mid-level interview checkpoint:
- `Pick` / `Omit` operate on **object properties**.
- `Extract` / `Exclude` operate on **union members**.
- `Partial` / `Required` / `Readonly` are **shallow** (one level deep).

**Practical Example:**
- `Partial<User>` for HTTP `PATCH /users/:id` update payloads.
- `Omit<User, 'id' | 'createdAt'>` for `POST /users` creation forms.
- `Record<OrderStatus, string>` to guarantee every status has a corresponding CSS badge color.
- `ReturnType<typeof store.getState>` in Redux Toolkit to type `RootState` without manual duplication.

**Code Example:**
```typescript
interface User {
  id: number;
  name: string;
  email: string;
  role: "Admin" | "Editor" | "Viewer";
}

type CreateUserDto = Omit<User, "id">;          // { name, email, role }
type UpdateUserDto = Partial<CreateUserDto>;    // all optional
type UserPreview = Pick<User, "id" | "name">;   // { id, name }
type FrozenUser = Readonly<User>;

type RoleBadgeMap = Record<User["role"], string>;
type NonViewerRole = Exclude<User["role"], "Viewer">; // "Admin" | "Editor"
type ElevatedRole = Extract<User["role"], "Admin" | "SuperAdmin">; // "Admin"

async function fetchUser(): Promise<User> { /* ... */ return {} as User; }
type FetchResult = Awaited<ReturnType<typeof fetchUser>>; // User (unwrapped!)
```

**Follow-up Questions:**
- **Q: How is `Partial<T>` implemented under the hood?**
  **A:** Using a mapped type: `type Partial<T> = { [P in keyof T]?: T[P]; };`.
- **Q: Is `Readonly<T>` deep?**
  **A:** No, it is shallow. Nested objects inside `Readonly<T>` can still be mutated unless you write a recursive `DeepReadonly<T>` type.

**Common Mistake:**
Using `Omit<MyUnion, 'x'>` on a union type instead of `Exclude`, or using `Exclude` to remove a property from an interface.

---

**Q15. How do you type API responses, DTOs, and error states cleanly in a .NET + Angular/React full-stack application?**
**Difficulty:** Experienced (2–3 Years)
**Priority:** Must Know

**Interview Answer:**
I mirror the backend C# contracts using TypeScript `interface`s and generic wrappers like `ApiResponse<T>` or `PagedResult<T>`, enforce `unknown` on raw external boundaries, use discriminated unions for UI async state (`idle | loading | success | error`), and—for larger projects—automate TypeScript DTO generation from the ASP.NET Core **OpenAPI / Swagger** specification using tools like `openapi-typescript` or `NSwag` so frontend and backend types never drift.

**Detailed Explanation:**
In a full-stack team, manual DTO synchronization eventually breaks when a backend developer changes a property name or nullability in C#.
1. **Shared Generic Wrappers:** Mirror `PagedResult<T>` (`items`, `totalCount`, `pageNumber`, `pageSize`).
2. **Typed Error Handling:** Model ASP.NET Core's `ProblemDetails` (`type`, `title`, `status`, `detail`, `errors?: Record<string, string[]>`).
3. **Runtime Safety:** Type `catch (err: unknown)` and use a type guard `isProblemDetails(err)` before reading `err.errors`.
4. **Automation:** Generate `api.d.ts` from `swagger.json` in CI/CD.

**Practical Example:**
At [Fill in: your project, e.g., MPOnline portal], handling ASP.NET Core validation errors (`400 Bad Request` returning `ProblemDetails`) cleanly in a form component.

**Code Example:**
```typescript
export interface ProblemDetails {
  title: string;
  status: number;
  detail?: string;
  errors?: Record<string, string[]>;
}

export interface PagedResult<T> {
  items: T[];
  totalCount: number;
  page: number;
  pageSize: number;
}

export function isProblemDetails(err: unknown): err is ProblemDetails {
  return (
    typeof err === "object" &&
    err !== null &&
    "title" in err &&
    "status" in err
  );
}
```

**Follow-up Questions:**
- **Q: How do C# `DateTime` / `DateOnly` values map to TypeScript?**
  **A:** Over JSON, they arrive as ISO-8601 `string`s, not `Date` objects! Typing them as `string` (or parsing them explicitly into `Date`) avoids runtime bugs like calling `.getFullYear()` on a string.
- **Q: How do you handle `null` vs `undefined` from C# APIs?**
  **A:** C# nullable properties (`string?`) serialize as `null` in `System.Text.Json`, so type them as `string | null` (or `string | null | undefined` if omitted).

**Common Mistake:**
Typing a JSON date field from an API as `Date` in TypeScript—`JSON.parse` produces a `string`, so calling `user.createdAt.toISOString()` crashes at runtime.

---

**Q16. How do Mapped Types and Conditional Types work in TypeScript? Give a practical example.**
**Difficulty:** Experienced (2–3 Years)
**Priority:** Frequently Asked

**Interview Answer:**
**Mapped Types** create new object types by iterating over the keys of an existing type using `[K in keyof T]`, optionally adding or removing modifiers like `readonly` or `?`. **Conditional Types** act like ternary expressions at the type level (`T extends U ? X : Y`), allowing types to branch dynamically based on input types—and can extract inner types using the `infer` keyword.

**Detailed Explanation:**
Mapped and conditional types are the building blocks of TypeScript's built-in utilities (`Partial`, `ReturnType`, `Awaited`). You can also remap keys using `as` inside a mapped type (e.g., creating getter names `get${Capitalize<string & K>}`).

**Practical Example:**
Creating a `FormErrors<T>` mapped type that turns every field of a DTO into an optional `string` error message for form validation, or a conditional type that unwraps an array's element type.

**Code Example:**
```typescript
// Mapped Type: turns every property of T into an optional error string
type FormErrors<T> = {
  [K in keyof T]?: string;
};

interface LoginDto {
  email: string;
  password: string;
}
type LoginErrors = FormErrors<LoginDto>; // { email?: string; password?: string }

// Conditional Type with 'infer': unwraps array element type, else returns T
type UnwrapArray<T> = T extends (infer U)[] ? U : T;

type A = UnwrapArray<string[]>; // string
type B = UnwrapArray<number>;   // number
```

**Follow-up Questions:**
- **Q: What are Distributive Conditional Types?**
  **A:** When a conditional type acts on a naked generic union (`T extends U ? X : Y` where `T` is `A | B`), TypeScript distributes it over each member: `(A extends U ? X : Y) | (B extends U ? X : Y)`. Wrap in tuples `[T] extends [U]` to disable distribution.
- **Q: How do you remove `readonly` or `?` in a mapped type?**
  **A:** Using `-readonly` and `-?` (e.g., `{ -readonly [K in keyof T]-?: T[K] }`).

**Common Mistake:**
Forgetting that conditional types distribute over unions, which can cause unexpected union outputs unless `[T] extends [U]` is used.

---

**Q17. Explain the `satisfies` operator vs `as` type assertion vs explicit type annotation (`: Type`).**
**Difficulty:** Experienced (2–3 Years)
**Priority:** Frequently Asked

**Interview Answer:**
- **`: Type` (Type Annotation)** checks the value against `Type` and *widens* the variable's inferred type to `Type`, losing narrower literal details.
- **`as Type` (Type Assertion)** forces the compiler to treat a value as `Type`, bypassing safety checks (dangerous if wrong).
- **`satisfies Type` (TS 4.9+)** validates that a value conforms to `Type` *without* widening it—preserving the exact narrow inferred type for autocomplete and downstream checks.

**Detailed Explanation:**
Before TS 4.9, if you wrote `const palette: Record<string, string | number[]> = { red: [255, 0, 0], green: "#00ff00" };`, you lost the knowledge that `palette.red` is `number[]` and `palette.green` is `string`. Using `satisfies` gives you **both** contract validation and exact inference.

**Practical Example:**
Validating a route configuration object or theme palette while keeping exact key and value types for autocomplete.

**Code Example:**
```typescript
type Colors = "red" | "green" | "blue";
type RGB = [number, number, number];

// Using 'satisfies': validates keys & values, AND keeps exact types!
const palette = {
  red: [255, 0, 0],
  green: "#00ff00",
  blue: [0, 0, 255],
} satisfies Record<Colors, string | RGB>;

palette.green.toUpperCase(); // Works! TypeScript knows 'green' is specifically string
palette.red.map(n => n * 2); // Works! TypeScript knows 'red' is specifically RGB
```

**Follow-up Questions:**
- **Q: When is `as` still valid to use?**
  **A:** When you genuinely know more than the compiler—for example, `document.getElementById('canvas') as HTMLCanvasElement`—or when using `as const` to create readonly literal types.
- **Q: Why is `as unknown as TargetType` a code smell?**
  **A:** Double-casting through `unknown` completely bypasses TypeScript's compatibility checks and almost always hides a bug or broken type design.

**Common Mistake:**
Using `as MyType` on API responses or test mocks instead of typing them properly—`as` silences missing-property errors in mocks if you use `{} as User`.

---

**Q18. How does TypeScript handle `this` typing, function overloads, and generic defaults in real-world codebases?**
**Difficulty:** Experienced (2–3 Years)
**Priority:** Good to Know

**Interview Answer:**
TypeScript lets you explicitly type the `this` context as a fake first parameter (`function onClick(this: HTMLButtonElement, e: Event)`), which is erased in JS. **Function overloads** allow defining multiple call signatures above a single implementation signature when return types depend on input combinations. **Generic defaults** (`<T = string>`) let callers omit type arguments when a sensible default applies.

**Detailed Explanation:**
- **`this` parameter:** Crucial in callback-heavy libraries or event handlers where `this` is bound dynamically. With `noImplicitThis` (enabled by `strict: true`), unannotated `this` inside standalone functions triggers a compile error.
- **Function overloads:** The overload signatures are visible to callers; the implementation signature is *not* directly callable—it must be general enough to satisfy all overloads. (Note: Often a union return type or conditional type is cleaner than overloads!)

**Practical Example:**
A `createElement` or `formatDate` helper that returns `string` when given a `Date`, or `null` when given `null`.

**Code Example:**
```typescript
// Function Overloads
function parseInput(input: string): number;
function parseInput(input: number): string;
function parseInput(input: string | number): number | string {
  return typeof input === "string" ? Number(input) : input.toString();
}

const num = parseInput("42"); // inferred as number
const str = parseInput(42);   // inferred as string

// Explicit 'this' parameter
function handleClick(this: HTMLButtonElement, event: MouseEvent) {
  console.log(this.disabled, event.clientX);
}
```

**Follow-up Questions:**
- **Q: When should you prefer a conditional type over function overloads?**
  **A:** When the relationship between input and output is uniform across many types—overloads don't accept union arguments automatically unless you add a union overload signature.
- **Q: Are overload signatures present in the compiled JS?**
  **A:** No, only the single implementation function is emitted to JavaScript.

**Common Mistake:**
Trying to call the implementation signature directly—if you have overloads for `(a: string)` and `(a: number)`, calling `fn(maybeStrOrNum)` fails unless you also add a `(a: string | number)` overload.

---

**Q19. How do you migrate a legacy JavaScript project (or loose TS project) to TypeScript `strict: true` without breaking the build?**
**Difficulty:** Experienced (2–3 Years)
**Priority:** Frequently Asked

**Interview Answer:**
You migrate incrementally: first add `tsconfig.json` with `allowJs: true` and `checkJs: false` so `.js` and `.ts` files coexist. Next, rename critical/shared files (models, services, utilities) to `.ts` one module at a time. Finally, enable strict flags one by one—starting with `noImplicitAny`, then `strictNullChecks`—fixing errors per folder or using temporary `@ts-expect-error` comments with tracking tickets rather than `any`.

**Detailed Explanation:**
Flipping `"strict": true` on a 50,000-line codebase all at once creates thousands of errors and blocks feature delivery. A pragmatic migration strategy:
1. **Enable `allowJs: true`** so existing JS runs untouched alongside new TS files.
2. **Enforce strictness on new files** (via ESLint rules like `@typescript-eslint/no-explicit-any` or a separate `tsconfig.strict.json` for new modules).
3. **Turn on `strict` flags incrementally** (`noImplicitAny` -> `strictFunctionTypes` -> `strictNullChecks`).
4. **Prefer `// @ts-expect-error` over `// @ts-ignore`**: `@ts-expect-error` fails the build once the underlying error is fixed, preventing stale suppressions.

**Practical Example:**
Migrating an older AngularJS/React JS codebase or an older ASP.NET MVC frontend script folder to strict TypeScript without halting sprint deliverables.

**Code Example:**
```json
// Phase 1 tsconfig.json
{
  "compilerOptions": {
    "allowJs": true,
    "checkJs": false,
    "strict": false,
    "noImplicitAny": true // Enable one strict flag at a time
  }
}
```

**Follow-up Questions:**
- **Q: What is the difference between `// @ts-ignore` and `// @ts-expect-error`?**
  **A:** `@ts-ignore` silently suppresses errors forever, even after the code is fixed. `@ts-expect-error` requires an error on the next line and alerts you when it's no longer needed.
- **Q: What is a `.d.ts` declaration file?**
  **A:** A type-only file that describes the shape of existing JavaScript code (e.g., an untyped third-party JS library) without containing runtime implementation.

**Common Mistake:**
Replacing every migration error with `: any` just to make `tsc` pass—this hides bugs permanently and makes future strictness impossible.

---

## Level 4 – Tricky and Follow-up Questions

**Q20. Why does `Object.keys(obj)` return `string[]` instead of `(keyof typeof obj)[]` in TypeScript?**
**Difficulty:** Tricky / Follow-up
**Priority:** Frequently Asked

**Interview Answer:**
Because of **structural typing**, an object at runtime can legitimately contain extra properties that are not declared in its TypeScript type. If `Object.keys(obj)` returned `(keyof T)[]`, iterating over those keys and accessing `obj[key]` could yield unexpected runtime values that violate `T`'s type guarantees. Therefore, TypeScript intentionally types `Object.keys` as returning `string[]` for soundness.

**Detailed Explanation:**
Suppose `interface Point { x: number; y: number; }`, and you pass `const p3d = { x: 1, y: 2, z: "hello" }` to `function fn(p: Point)`. Structural typing allows this! At runtime, `Object.keys(p)` returns `["x", "y", "z"]`. If `Object.keys(p)` were typed as `("x" | "y")[]`, TypeScript would wrongly promise that `p[key]` is always `number`, when `"z"` is actually a `string`.

**Practical Example:**
Iterating over a dictionary or config object to build query parameters or display labels.

**Code Example:**
```typescript
interface User {
  id: number;
  name: string;
}

const user: User = { id: 1, name: "Shivansh" };
// Object.keys(user).forEach(key => console.log(user[key])); // Error: string can't index User

// Safe workaround when you know the object has no extra keys:
(Object.keys(user) as Array<keyof User>).forEach((key) => {
  console.log(key, user[key]);
});
```

**Follow-up Questions:**
- **Q: What about `Object.entries(obj)`?**
  **A:** For the same reason, `Object.entries<T>(obj)` returns `[string, T][]`, not `[keyof T, ...][]`.
- **Q: When is casting `Object.keys(obj) as (keyof typeof obj)[]` unsafe?**
  **A:** Whenever `obj` was received as a function parameter or from an external API where extra keys might exist at runtime.

**Common Mistake:**
Thinking TypeScript's standard library authors "forgot" to type `Object.keys` with `keyof T`—it is an intentional soundness decision.

---

**Q21. What is Excess Property Checking, and why does passing an object literal behave differently from passing a variable holding the same object?**
**Difficulty:** Tricky / Follow-up
**Priority:** Must Know

**Interview Answer:**
When you pass an **object literal** directly to a typed variable or function parameter, TypeScript performs **Excess Property Checking** and rejects any unknown properties—to catch typos like `colour` instead of `color`. However, when you assign that same object to a **variable** first and then pass the variable, TypeScript falls back to normal **structural typing** and allows the extra properties as long as all required properties exist.

**Detailed Explanation:**
This is one of the most surprising behaviors in TypeScript for developers coming from C#:
- Direct object literal: `{ name: "Pen", price: 10, typoProp: true }` -> **Error** (nobody else holds a reference to that literal, so an extra property is almost certainly a bug).
- Via variable: `const item = { name: "Pen", price: 10, extra: true }; fn(item);` -> **Allowed** (the variable might intentionally be a richer subtype used elsewhere).

**Code Example:**
```typescript
interface Product {
  name: string;
  price: number;
}

function printProduct(p: Product) {
  console.log(p.name, p.price);
}

// 1. Direct object literal -> Excess Property Checking triggers Error!
// printProduct({ name: "Book", price: 20, discout: 5 }); // Error: 'discout' does not exist in type 'Product'

// 2. Variable -> Structural Typing allows extra properties!
const book = { name: "Book", price: 20, discount: 5 };
printProduct(book); // Valid!
```

**Follow-up Questions:**
- **Q: How can you allow arbitrary extra properties on an object literal if needed?**
  **A:** Add an index signature to the interface: `[key: string]: unknown;`, or assign it to a variable first.
- **Q: Does Excess Property Checking apply to empty interfaces (`interface Empty {}`)?**
  **A:** Wait—`{}` in TypeScript actually means "any non-nullish value" (even primitives like `"hello"` or `42`!), though excess property checking still flags extra properties on object literals assigned to an empty interface.

**Common Mistake:**
Thinking `printProduct(book)` failed because of `book`'s properties, or conversely assuming `Product` guarantees no extra properties exist at runtime.

---

**Q22. What is the difference between `Exclude`/`Extract` and `Omit`/`Pick`? Why do people confuse them?**
**Difficulty:** Tricky / Follow-up
**Priority:** Frequently Asked

**Interview Answer:**
`Exclude` and `Extract` operate on **Union types** (filtering union members), whereas `Omit` and `Pick` operate on **Object types** (filtering object properties). People confuse them because their names sound synonymous—`Omit` vs `Exclude` both mean "remove," and `Pick` vs `Extract` both mean "keep"—but they work at completely different levels of the type system.

**Detailed Explanation:**
- `Pick<Obj, Keys>` / `Omit<Obj, Keys>`: Produce a new **object type** with a subset of keys. (`Omit<T, K>` is literally implemented as `Pick<T, Exclude<keyof T, K>>`!).
- `Extract<Union, SubUnion>` / `Exclude<Union, SubUnion>`: Produce a new **union type**.

**Code Example:**
```typescript
type Events = "click" | "hover" | "scroll" | "keydown";
type MouseEvents = Extract<Events, "click" | "hover">; // "click" | "hover"
type NonKeyEvents = Exclude<Events, "keydown">;        // "click" | "hover" | "scroll"

interface ButtonProps {
  label: string;
  onClick: () => void;
  disabled: boolean;
}
type SimpleButton = Pick<ButtonProps, "label" | "onClick">;
type EnabledButton = Omit<ButtonProps, "disabled">;
```

**Follow-up Questions:**
- **Q: What happens if you run `Pick<Events, "click">` on a union?**
  **A:** It does not filter the union; it tries to pick a property named `"click"` from `String.prototype`!
- **Q: What happens if you run `Omit` on a discriminated union?**
  **A:** `Omit` distributes poorly over unions and collapses the union into a single object with only common keys. You have to write a distributive helper: `type DistributiveOmit<T, K extends keyof any> = T extends any ? Omit<T, K> : never;`.

**Common Mistake:**
Applying `Omit<ApiState, "status">` directly to a discriminated union—it flattens the union and loses all variant-specific fields (`data`, `message`).

---

**Q23. Explain Covariance, Contravariance, and `strictFunctionTypes` in TypeScript. Why does a method syntax behave differently from a property arrow-function syntax?**
**Difficulty:** Tricky / Follow-up
**Priority:** Good to Know

**Interview Answer:**
In type systems:
- **Covariance** means a subtype can be used where a supertype is expected (e.g., function **return types** and readonly arrays: `Dog` is assignable to `Animal`).
- **Contravariance** means the direction reverses for **function parameters**: a function accepting `Animal` can be passed where a function accepting `Dog` is expected, because it can safely handle any `Dog`.
Under `strictFunctionTypes: true`, function **property** syntax (`fn: (a: T) => void`) is checked **contravariantly** (sound & safe), whereas **method** syntax (`fn(a: T): void`) remains **bivariant** for backwards compatibility (e.g., `Array.prototype.push`).

**Detailed Explanation:**
Why did TypeScript keep method syntax bivariant? Because if `Array<Dog>` were not assignable to `Array<Animal>`, common JS patterns would break. However, for your own interfaces and callbacks, using property syntax (`onSelect: (item: T) => void`) enables `strictFunctionTypes` to catch unsafe callbacks at compile time.

**Code Example:**
```typescript
interface Animal { name: string; }
interface Dog extends Animal { bark(): void; }

// Property syntax (Contravariant under strictFunctionTypes)
interface SafeHandler {
  handle: (animal: Animal) => void;
}
// Method syntax (Bivariant — less safe!)
interface BivariantHandler {
  handle(animal: Animal): void;
}

const dogOnly = (d: Dog) => d.bark();

// const s: SafeHandler = { handle: dogOnly }; // Error! Passing a Cat would crash dogOnly!
const b: BivariantHandler = { handle: dogOnly }; // Allowed (unsafe at runtime if passed a Cat)
```

**Follow-up Questions:**
- **Q: Are TypeScript mutable arrays (`T[]`) covariant?**
  **A:** Yes, `Dog[]` is assignable to `Animal[]` in TypeScript (unlike C# `List<T>` which is invariant), which is a deliberate trade-off for ergonomics even though mutating it as `Animal[]` by pushing a `Cat` can cause a runtime bug.
- **Q: What is Invariance?**
  **A:** When a type is neither covariant nor contravariant—both input and output use `T` (e.g., `(x: T) => T`).

**Common Mistake:**
Assuming method syntax and arrow-property syntax in interfaces are 100% identical—in `strict` mode, arrow-property syntax provides stricter parameter type checking.

---

**Q24. What are `const` assertions (`as const`) and Template Literal Types, and what traps exist when combining `as const` with `readonly` arrays/objects?**
**Difficulty:** Tricky / Follow-up
**Priority:** Frequently Asked

**Interview Answer:**
`as const` tells TypeScript to infer the **narrowest possible literal types** and mark all properties and array elements as **`readonly`** recursively. **Template Literal Types** let you construct new string literal types using backticks (`` `on${Capitalize<EventName>}` ``). A common trap with `as const` is that the resulting `readonly` tuple/array cannot be passed to functions expecting a mutable `T[]` parameter, and `as const` only works on literal expressions—not variables.

**Detailed Explanation:**
- Without `as const`: `const dirs = ["up", "down"]` is inferred as `string[]`.
- With `as const`: `const dirs = ["up", "down"] as const` is inferred as `readonly ["up", "down"]`.
- Template literal types combine with unions multiplicatively: `` `${'sm' | 'md'}-${'red' | 'blue'}` `` generates all 4 combinations (`"sm-red" | "sm-blue" | "md-red" | "md-blue"`).

**Practical Example:**
Defining strongly typed Redux action types, CSS design-system tokens, or API route paths without manual string duplication.

**Code Example:**
```typescript
const HTTP_METHODS = ["GET", "POST", "PUT", "DELETE"] as const;
type HttpMethod = (typeof HTTP_METHODS)[number]; // "GET" | "POST" | "PUT" | "DELETE"

// Template Literal Type
type ApiEndpoint = `/api/v1/${"users" | "orders"}`; // "/api/v1/users" | "/api/v1/orders"

// Trap: passing 'readonly' array to a mutable T[] parameter
function processList(items: string[]) { /* ... */ }
// processList(HTTP_METHODS); // Error: 'readonly ["GET", ...]' is not assignable to 'string[]'
// Fix: accept 'readonly string[]' in processList!
```

**Follow-up Questions:**
- **Q: What built-in string manipulation utility types exist for Template Literal Types?**
  **A:** `Uppercase<S>`, `Lowercase<S>`, `Capitalize<S>`, and `Uncapitalize<S>`.
- **Q: Can you use `as const` on a function call result like `getData() as const`?**
  **A:** No! `as const` can only be applied to literal expressions (objects, arrays, strings, numbers, booleans).

**Common Mistake:**
Typing utility function parameters as `T[]` instead of `readonly T[]` when the function doesn't mutate the array—which blocks callers from passing `as const` tuples.

---

## Quick Revision Cheat Sheet

### 1. Core Type Hierarchy & Special Types
- **`unknown`**: Top type (safe `any`). Must narrow (`typeof`, `instanceof`, `in`, `is`) before using.
- **`any`**: Escape hatch; disables type checking (avoid in production).
- **`never`**: Bottom type (impossible values, thrown errors, exhaustive `switch` checks).
- **`void`**: Function returns nothing useful (`undefined`).

### 2. `interface` vs `type`
- **`interface`**: Object shapes, `extends`, class `implements`, **declaration merging**.
- **`type`**: Primitives, unions (`|`), intersections (`&`), tuples, mapped & conditional types.

### 3. Essential Utility Types
| Utility | Target | Effect |
| :--- | :--- | :--- |
| `Partial<T>` / `Required<T>` | Object | Makes all properties optional / required (shallow) |
| `Readonly<T>` | Object | Makes all properties `readonly` (shallow) |
| `Pick<T, K>` / `Omit<T, K>` | Object | Keeps / removes keys `K` |
| `Record<K, V>` | Object | Dictionary mapping keys `K` to values `V` |
| `Exclude<U, E>` / `Extract<U, E>` | Union | Removes / keeps union members |
| `ReturnType<F>` / `Parameters<F>` | Function | Extracts return type / parameter tuple |
| `Awaited<T>` | Promise | Recursively unwraps `Promise<T>` |

### 4. Operators at a Glance
- `?` (Optional property) | `?.` (Optional chaining) | `??` (Nullish coalescing) | `!` (Non-null assertion—avoid!)
- `as const` (Deep readonly literal inference) | `satisfies` (Validates type without widening)
- `keyof T` (Union of keys) | `typeof x` (Type of runtime value) | `T[K]` (Indexed access)

### 5. Top 5 Interview Traps to Remember
1. **Type Erasure:** Interfaces, generics, and TS `private` vanish at runtime. Only `enum`, classes, and `#private` exist at runtime.
2. **Structural Typing vs Excess Property Checking:** Variables allow extra properties; direct object literals reject them.
3. **Discriminated Unions:** Share a literal tag (`status`) + `never` in `default` for exhaustive compile-time checks.
4. **`Object.keys(obj)`:** Returns `string[]` (not `(keyof T)[]`) because structural typing allows extra runtime keys.
5. **Strict Mode (`"strict": true`):** Always enable it—gives `strictNullChecks`, `noImplicitAny`, `strictFunctionTypes`, and `useUnknownInCatchVariables`.
