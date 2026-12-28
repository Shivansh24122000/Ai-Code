# Category 11: React and Frontend Ecosystem

> **Target Role:** .NET Full-Stack Developer (2–3 Years Experience)  
> **Tech Baseline:** React 18/19, TypeScript, Redux Toolkit (RTK), TanStack Query v5, React Router v6/v7, Tailwind CSS v3/v4, paired with .NET 9 Web APIs  
> **Context Note:** Contrasts modern React patterns (Hooks, Functional Components, RTK, TanStack Query) with legacy approaches (Class Components, legacy Redux boilerplate, Bootstrap/CSS Modules).

---

## Level 1 – Beginner

### **Q1. What is React, and how do Single Page Applications (SPA), declarative UI, and unidirectional data flow work?**
**Difficulty:** Beginner  
**Priority:** Must Know  

**Interview Answer:**  
React is an open-source JavaScript library maintained by Meta for building User Interfaces (UI) using reusable components. It powers Single Page Applications (SPAs), meaning the browser loads a single HTML shell once and dynamically updates the view via JavaScript without full-page reloads. React follows a **declarative UI** paradigm—you describe *what* the UI should look like for a given state rather than manually mutating the Document Object Model (DOM)—and enforces **unidirectional data flow**, where data flows top-down from parent to child via props, making state changes predictable and easy to debug.

**Detailed Explanation:**  
- **Single Page Application (SPA):** Unlike traditional Multi-Page Applications (MPAs) such as ASP.NET Web Forms or legacy MVC Razor views that request a fresh HTML page from the server on every navigation, an SPA loads `index.html` and a JavaScript bundle once. Subsequent route changes fetch only JSON (JavaScript Object Notation) data from a backend like a .NET 9 Web API and update the DOM in place.
- **Declarative vs. Imperative UI:** In imperative programming (e.g., jQuery or vanilla DOM manipulation), you write step-by-step instructions (`document.getElementById('btn').disabled = true`). In React's declarative model, you bind UI directly to state (`<button disabled={isSubmitting}>`), and React figures out the DOM updates.
- **Unidirectional Data Flow (One-Way Binding):** Parent components pass data down to children via `props`. Children cannot mutate those props directly; instead, they invoke callback functions passed down by the parent to request state updates. Contrast this with Angular's optional two-way binding (`[(ngModel)]`).

**Practical Example:**  
In a portal like PACE, when a user navigates from the Application Dashboard to a Profile Details page, the browser does not reload the entire page or re-download CSS/JS assets; React swaps out the active component tree and fetches only the JSON payload from the .NET 9 API.

**Code Example:**  
```tsx
// Declarative UI + Unidirectional Data Flow
interface SubmitButtonProps {
  isSubmitting: boolean; // Flows top-down from parent
  onSubmit: () => void;  // Callback flows bottom-up on user action
}

export function SubmitButton({ isSubmitting, onSubmit }: SubmitButtonProps) {
  return (
    <button
      onClick={onSubmit}
      disabled={isSubmitting}
      className="px-4 py-2 bg-blue-600 text-white rounded disabled:opacity-50"
    >
      {isSubmitting ? "Submitting..." : "Submit Application"}
    </button>
  );
}
```

**Follow-up Questions:**  
- *Q: Is React a framework or a library?*  
  **A:** React is a UI library (focusing only on the view layer), whereas Angular is a full-fledged framework with built-in routing, HTTP client, forms, and dependency injection.
- *Q: What is the main SEO drawback of a pure Client-Side Rendered (CSR) SPA?*  
  **A:** Initial HTML is nearly empty (`<div id="root"></div>`), so search crawlers that don't execute JS well may see blank content unless Server-Side Rendering (SSR) via Next.js or pre-rendering is used.

**Common Mistake:**  
Thinking React is a full framework like Angular, or trying to manipulate DOM elements directly with `document.querySelector` instead of letting React state drive the UI.

---

### **Q2. What is JSX (JavaScript XML), how is it transpiled, what are its rules, and why do we use Fragments?**
**Difficulty:** Beginner  
**Priority:** Must Know  

**Interview Answer:**  
JSX stands for JavaScript XML. It is a syntax extension that lets us write HTML-like markup directly inside JavaScript or TypeScript files. Browsers cannot execute JSX directly; build tools like Vite (esbuild/Rollup) or Babel transpile JSX into `React.createElement(...)` (or `_jsx(...)` in the modern React 17+ automatic JSX transform) calls that return plain JavaScript objects representing Virtual DOM nodes. Key JSX rules include returning a single root element, closing all tags, and using `camelCase` for attributes like `className` and `onClick`. Fragments (`<>...</>`) let us group multiple elements without adding extra wrapper `<div>` nodes to the real DOM.

**Detailed Explanation:**  
- **Transpilation:** Modern React uses the automatic JSX runtime (`react/jsx-runtime`), so you no longer need `import React from 'react'` in every file just to use JSX.
- **Core JSX Rules:**
  1. **Single Root Element:** A component must return one top-level element (or a Fragment).
  2. **All Tags Must Close:** Self-closing tags like `<input />`, `<br />`, and `<img />` require the trailing slash.
  3. **camelCase Attributes & Reserved Words:** HTML `class` becomes `className`, `for` becomes `htmlFor`, and `onclick` becomes `onClick`.
  4. **JavaScript Expressions in `{}`:** You can embed any valid JS expression (variables, ternary operators, `.map()`), but not statements like `if/else` or `for` loops directly.
- **Fragments (`<React.Fragment>` or `<>...</>`):** Wrapping sibling elements in `<div>` bloats the DOM and breaks CSS Flexbox/Grid layouts or HTML table structures (`<tr>` containing `<td>`s). Fragments group children with zero DOM overhead. Use `<React.Fragment key={id}>` when mapping a list that needs a `key`.

**Practical Example:**  
When rendering table columns inside a reusable component for a data grid, wrapping `<td>` elements in a `<div>` produces invalid HTML; using `<>...</>` keeps the `<table>` -> `<tr>` -> `<td>` structure valid.

**Code Example:**  
```tsx
// JSX Input
export function UserRow({ name, role }: { name: string; role: string }) {
  return (
    <>
      <td className="px-4 py-2">{name}</td>
      <td className="px-4 py-2">{role}</td>
    </>
  );
}

// Compiled Output (React 17+ automatic runtime)
// import { jsxs as _jsxs, Fragment as _Fragment } from "react/jsx-runtime";
// _jsxs(_Fragment, { children: [ ... ] });
```

**Follow-up Questions:**  
- *Q: Why can't we use `if-else` directly inside JSX `{}`?*  
  **A:** Because `{}` inside JSX only accepts expressions that evaluate to a value (which becomes an argument to `_jsx()`), whereas `if-else` is a statement. Use ternaries (`cond ? A : B`) or logical `&&` instead.
- *Q: What is the danger of `{count && <Badge count={count} />}`?*  
  **A:** If `count` is `0`, React renders the number `0` in the UI because `0` is falsy and short-circuits to `0`. Always use `{count > 0 && <Badge count={count} />}` or a ternary.

**Common Mistake:**  
Using `class` instead of `className`, or forgetting that `{0 && <Component />}` renders `"0"` on screen.

---

### **Q3. What is the difference between Functional Components and legacy Class Components?**
**Difficulty:** Beginner  
**Priority:** Must Know  

**Interview Answer:**  
Functional Components are plain JavaScript/TypeScript functions that accept `props` and return JSX, using React Hooks (`useState`, `useEffect`) for state and side effects. Legacy Class Components extend `React.Component`, manage state via `this.state` and `this.setState()`, and rely on lifecycle methods like `componentDidMount`, `componentDidUpdate`, and `componentWillUnmount`. Modern React (16.8+ through React 19) strongly standardizes on Functional Components because they eliminate `this`-binding bugs, reduce boilerplate, and allow stateful logic reuse via custom Hooks.

**Detailed Explanation:**  
- **Legacy Class Components:** Required understanding JavaScript `this` context binding (`this.handleClick = this.handleClick.bind(this)`), split related logic across multiple lifecycle methods (e.g., subscribing in `componentDidMount` and unsubscribing in `componentWillUnmount`), and relied on Higher-Order Components (HOCs) or Render Props for logic sharing (causing "wrapper hell").
- **Modern Functional Components:** Co-locate setup and cleanup inside `useEffect`, use lightweight custom Hooks (`useAuth`, `useDebounce`) for logic reuse, support React Compiler / Concurrent features seamlessly, and produce smaller bundle sizes.
- **Only Remaining Class Use Case:** **Error Boundaries** (`componentDidCatch` / `getDerivedStateFromError`) still require a Class Component (or a wrapper library like `react-error-boundary`) as of React 19.

**Practical Example:**  
When maintaining older React codebases, you may encounter Class Components using `componentDidMount` to fetch API data; in new modules like PACE, all components are written as typed Functional Components with Hooks and TanStack Query.

**Code Example:**  
```tsx
// Modern Functional Component
import { useState, useEffect } from "react";

export function Timer() {
  const [seconds, setSeconds] = useState(0);

  useEffect(() => {
    const id = setInterval(() => setSeconds((s) => s + 1), 1000);
    return () => clearInterval(id); // Cleanup co-located with setup
  }, []);

  return <p>Elapsed: {seconds}s</p>;
}
```

**Follow-up Questions:**  
- *Q: Are Class Components deprecated in React 19?*  
  **A:** No, they are still supported for backward compatibility and Error Boundaries, though not recommended for new code.
- *Q: How do you replicate `componentDidMount` and `componentWillUnmount` in a Functional Component?*  
  **A:** `useEffect(() => { /* mount logic */ return () => { /* unmount cleanup */ }; }, [])` with an empty dependency array.

**Common Mistake:**  
Assuming Functional Components are "stateless"—that was only true before React 16.8 introduced Hooks.

---

### **Q4. What are Props and State in React, why is immutability important, and what is "lifting state up"?**
**Difficulty:** Beginner  
**Priority:** Must Know  

**Interview Answer:**  
**Props** (properties) are read-only inputs passed from a parent component to a child component, whereas **State** is private, mutable-over-time data managed internally by a component. **Immutability** is critical because React detects state changes by comparing object references (`Object.is`); mutating an array or object in place keeps the same reference, so React skips re-rendering. **Lifting state up** means moving shared state to the closest common ancestor of two or more sibling components so they stay synchronized via props and callbacks.

**Detailed Explanation:**  
| Feature | Props | State |
| :--- | :--- | :--- |
| **Ownership** | Passed from parent component | Owned and managed inside the component |
| **Mutability** | Strictly read-only (immutable in child) | Updated via `useState` setter / `useReducer` |
| **Purpose** | Configure child UI and pass callbacks | Track dynamic UI data (inputs, toggles, modals) |
| **Triggers Re-render?** | Yes, when parent passes new prop values | Yes, when state setter receives a new reference/value |
| **Scope** | Flows top-down | Local to the component (unless lifted or shared) |

- **Why Immutability Matters:** If you do `items.push(newItem); setItems(items);`, `Object.is(prevItems, items)` returns `true`, so React bails out of re-rendering. Always create a new reference: `setItems([...items, newItem])`.
- **Lifting State Up:** If a `SearchBar` and a `UserTable` are siblings and both need the `searchTerm`, move `const [searchTerm, setSearchTerm] = useState("")` to their parent `UsersPage`, passing `searchTerm` and `onSearchChange` down as props.

**Practical Example:**  
In a filterable dashboard, lifting filter state (`status`, `dateRange`) up to the page container ensures both the Filter Bar and the Results Grid stay in sync.

**Code Example:**  
```tsx
// Lifting State Up + Immutable Array Update
function ParentDashboard() {
  const [tasks, setTasks] = useState<string[]>(["Review PR"]);

  const addTask = (task: string) => {
    setTasks((prev) => [...prev, task]); // New array reference (immutable)
  };

  return (
    <>
      <TaskInput onAdd={addTask} />
      <TaskList tasks={tasks} />
    </>
  );
}
```

**Follow-up Questions:**  
- *Q: What happens if you lift state too high in a large component tree?*  
  **A:** It causes **prop drilling** (passing props through intermediate components that don't need them) and unnecessary re-renders. At that point, consider component composition, Context API, or Redux Toolkit.
- *Q: How does React compare state values to decide whether to re-render?*  
  **A:** React uses `Object.is` (shallow reference equality for objects/arrays, value equality for primitives).

**Common Mistake:**  
Mutating state directly (`user.name = "Shiv"; setUser(user);`) and wondering why the UI never updates.

---

### **Q5. What are Controlled and Uncontrolled components in React forms, and when should you use each?**
**Difficulty:** Beginner  
**Priority:** Frequently Asked  

**Interview Answer:**  
In a **Controlled Component**, form input data is managed by React state (`value={state}` and `onChange={handler}`), making React the "single source of truth." In an **Uncontrolled Component**, the DOM itself stores the input value, and React reads it on demand (typically on submit) using a `ref` (`useRef`). Controlled components are ideal for instant validation, conditional disabling, and formatted inputs; uncontrolled components (or libraries like React Hook Form that leverage refs) excel in large forms where minimizing re-renders per keystroke matters, or for `<input type="file" />`.

**Detailed Explanation:**  
- **Controlled:** Every keystroke triggers `onChange`, updates state, and re-renders the component. This gives full programmatic control (e.g., uppercasing input, live character count, disabling Submit until valid).
- **Uncontrolled:** Uses `defaultValue` instead of `value` and attaches a `ref` (`inputRef.current?.value`). Note that `<input type="file" />` in React is *always* uncontrolled because its value can only be set by the user for browser security reasons.

**Practical Example:**  
For a quick search bar with live debounced filtering, a controlled input is straightforward; for a 40-field government/enterprise registration form, React Hook Form (uncontrolled under the hood) avoids 40-field re-renders on every keystroke.

**Code Example:**  
```tsx
// Controlled vs Uncontrolled
function FormComparison() {
  const [email, setEmail] = useState("");          // Controlled
  const fileRef = useRef<HTMLInputElement>(null);  // Uncontrolled

  const handleSubmit = (e: React.FormEvent) => {
    e.preventDefault();
    const file = fileRef.current?.files?.[0];
    console.log({ email, fileName: file?.name });
  };

  return (
    <form onSubmit={handleSubmit}>
      <input
        type="email"
        value={email}
        onChange={(e) => setEmail(e.target.value)}
      />
      <input type="file" ref={fileRef} />
      <button type="submit">Save</button>
    </form>
  );
}
```

**Follow-up Questions:**  
- *Q: What warning does React throw if you switch an input from uncontrolled to controlled?*  
  **A:** `"A component is changing an uncontrolled input to be controlled."` This happens when `value` starts as `undefined` and later becomes a string. Always initialize state to `""` instead of `undefined`.
- *Q: Why is `<input type="file" />` always uncontrolled?*  
  **A:** Browser security prevents JavaScript from programmatically setting the value of a file input.

**Common Mistake:**  
Passing `value={someState}` without an `onChange` handler (unless `readOnly` is set), which locks the input so the user cannot type.

---

### **Q6. How do components communicate in React (Props, Callbacks, Context, Redux)?**
**Difficulty:** Beginner  
**Priority:** Must Know  

**Interview Answer:**  
React supports four primary component communication patterns depending on component distance:  
1. **Parent to Child:** Pass data down via **Props**.  
2. **Child to Parent:** Pass **Callback functions** as props so the child invokes them with data.  
3. **Sibling to Sibling:** **Lift state up** to the nearest common parent and pass props/callbacks down.  
4. **Distant/Cross-Tree Components:** Use **Context API** for low-frequency global values (theme, locale, auth user) or **Redux Toolkit (RTK)** for complex, frequently changing global client state.

**Detailed Explanation:**  
- **Props & Callbacks:** Best for direct parent-child relationships (1–2 levels deep). Keeps components decoupled and easy to test.
- **Component Composition (`children` prop):** Often overlooked! Instead of prop drilling through 4 layout wrappers, pass the rendered child element directly via `children`, avoiding both prop drilling and Context overhead.
- **Context API:** Eliminates prop drilling across deeply nested trees without external dependencies.
- **Redux Toolkit:** Centralizes complex client state (multi-step wizards, notifications, UI filters) with DevTools time-travel debugging and middleware support.

**Practical Example:**  
In an enterprise app, a `Header` and `Sidebar` (distant siblings) both need the current collapsed state and user role—`Sidebar` toggles UI state via Redux Toolkit, while `children` composition keeps layout wrappers clean.

**Code Example:**  
```tsx
// Parent-Child + Composition (avoiding prop drilling)
function PageLayout({ header, children }: { header: React.ReactNode; children: React.ReactNode }) {
  return (
    <div>
      <header>{header}</header>
      <main>{children}</main>
    </div>
  );
}
```

**Follow-up Questions:**  
- *Q: How can you avoid prop drilling without using Context or Redux?*  
  **A:** Use **Component Composition** (`children` or named slot props like `header={<UserMenu user={user} />}`), so intermediate layout components don't need to know about `user`.
- *Q: Can you pass data directly from a sibling to another sibling in React?*  
  **A:** Not directly; data must flow through a shared parent (lifted state) or a shared store/context.

**Common Mistake:**  
Jumping straight to Redux or Context for state that is only shared between a parent and its immediate child.

---

### **Q7. What is Tailwind CSS, how do utility-first styling, Just-In-Time (JIT) compilation, and responsive prefixes work, and how does it compare to Bootstrap and CSS Modules?**
**Difficulty:** Beginner  
**Priority:** Frequently Asked  

**Interview Answer:**  
Tailwind CSS is a **utility-first** Cascading Style Sheets (CSS) framework where you style elements directly in JSX using small, composable utility classes like `flex`, `p-4`, and `text-slate-700` instead of writing custom CSS files. Its **Just-In-Time (JIT)** engine scans your source files and generates *only* the CSS classes you actually use, keeping production CSS bundles tiny (often under 10 KB gzipped). Responsive design uses mobile-first breakpoint prefixes like `md:grid-cols-2` and `lg:px-8`. Compared to Bootstrap (pre-built opinionated components) and CSS Modules (scoped custom `.module.css` files), Tailwind offers faster iteration, zero naming fatigue, and strict design-system consistency.

**Detailed Explanation:**  
- **Utility-First & Design Tokens:** Instead of inventing `.card-header-wrapper-v2` in a separate stylesheet, you compose utilities constrained to a spacing/color scale (`p-4` = `1rem`, `bg-blue-600`), preventing inconsistent magic numbers.
- **JIT Engine (Tailwind v3+ / v4 Oxide engine):** Watches `.tsx`/`.html` files and compiles only used classes on demand, even supporting arbitrary values like `w-[342px]` or `bg-[#1e293b]`.
- **Mobile-First Responsive Prefixes:** Unprefixed utilities apply to all screen sizes; `sm:`, `md:`, `lg:`, `xl:` apply at `min-width` breakpoints (`640px`, `768px`, `1024px`, `1280px`).
- **Tailwind vs. Bootstrap vs. CSS Modules:**
  - **Bootstrap:** Ships pre-styled components (`.btn-primary`, `.modal`), great for quick prototypes, but hard to customize without fighting specificity overrides (`!important`) and ships unused CSS unless customized via Sass.
  - **CSS Modules:** Scopes CSS per component (`styles.button` -> `Button_button__x92a`), preventing global collisions, ideal for complex custom animations, but requires switching between `.tsx` and `.module.css` files.

**Practical Example:**  
In PACE, we use Tailwind CSS to build responsive data tables and dashboards rapidly—for instance, `grid grid-cols-1 md:grid-cols-3 gap-4` switches from 1 column on mobile to 3 columns on tablets/desktops without writing a single media query.

**Code Example:**  
```tsx
export function StatCard({ title, value }: { title: string; value: number }) {
  return (
    <div className="rounded-xl border border-slate-200 bg-white p-4 shadow-sm hover:shadow-md transition-shadow sm:p-6">
      <p className="text-sm font-medium text-slate-500">{title}</p>
      <p className="mt-1 text-2xl font-bold text-slate-900 md:text-3xl">{value}</p>
    </div>
  );
}
```

**Follow-up Questions:**  
- *Q: How do you handle conditional Tailwind classes cleanly in React?*  
  **A:** Use utilities like `clsx` combined with `tailwind-merge` (`cn()` helper) so conflicting classes like `p-2` and `p-4` resolve deterministically.
- *Q: How do you avoid repeating long class strings across buttons or badges?*  
  **A:** Extract a reusable React component (e.g., `<Button variant="primary" />`) rather than overusing `@apply` in CSS.

**Common Mistake:**  
Constructing dynamic class names via string interpolation like `` `bg-${color}-500` ``—Tailwind's JIT scanner only detects complete static class strings and will purge dynamically concatenated ones.

---

## Level 2 – Intermediate

### **Q8. How do the Virtual DOM (VDOM), Reconciliation, and React Fiber work under the hood, and why is the `key` prop critical?**
**Difficulty:** Intermediate  
**Priority:** Must Know  

**Interview Answer:**  
The **Virtual DOM (VDOM)** is a lightweight, in-memory JavaScript representation of the real DOM. When state or props change, React creates a new VDOM tree, compares it with the previous one (**diffing**), and computes the minimal set of real DOM mutations (**reconciliation**). **React Fiber** (introduced in React 16) is the rewritten reconciliation engine that breaks rendering work into small, interruptible units ("fibers") so React can pause low-priority updates (like rendering a large list) to handle high-priority ones (like typing or clicks). The **`key` prop** uniquely identifies list items across renders so React reuses existing DOM nodes and preserves state instead of destroying and recreating them.

**Detailed Explanation:**  
- **Diffing Heuristics ($O(n)$ instead of $O(n^3)$):**
  1. **Different Element Types:** If `<div>` changes to `<span>` (or `<ComponentA>` to `<ComponentB>`), React tears down the old subtree completely (destroying its state) and mounts a fresh one.
  2. **Same Element Type:** React keeps the same DOM node and updates only changed attributes/props.
  3. **Lists & `key`:** When recursing on children, `key` lets React match items by identity rather than position, handling insertions, deletions, and reordering accurately.
- **React Fiber Two-Phase Architecture:**
  - **Render / Reconciliation Phase (Asynchronous & Interruptible):** Walks the Fiber tree, calls component functions, and builds a `workInProgress` tree with effect flags. Can be paused, aborted, or restarted.
  - **Commit Phase (Synchronous & Uninterruptible):** Applies the computed DOM changes in one atomic pass so the user never sees a half-rendered UI, then runs `useLayoutEffect` and schedules `useEffect`.

**Practical Example:**  
In a dynamic multi-row invoice or application form where users can add, delete, or reorder rows, giving each row a stable database/UUID `key` ensures input focus and validation state stay attached to the right row.

**Code Example:**  
```tsx
// Good: stable unique ID as key
{items.map((item) => (
  <InvoiceRow key={item.id} item={item} onDelete={handleDelete} />
))}
```

**Follow-up Questions:**  
- *Q: Is the Virtual DOM faster than the real DOM?*  
  **A:** Not strictly faster for a single targeted update—vanilla JS `element.textContent = "x"` is faster. The VDOM is fast *enough* while enabling a declarative programming model and batching minimal DOM writes.
- *Q: What is the difference between `key` and a normal prop?*  
  **A:** `key` is consumed internally by React's reconciler and is **not** passed down in `props` to the child component.

**Common Mistake:**  
Using `Math.random()` as a `key` during render, which forces React to unmount and remount every item on every single render, destroying state and killing performance.

---

### **Q9. What are the Rules of Hooks, and how does React track hook state internally?**
**Difficulty:** Intermediate  
**Priority:** Must Know  

**Interview Answer:**  
The two **Rules of Hooks** are:  
1. **Only call Hooks at the top level**—never inside loops, `if` conditions, or nested functions.  
2. **Only call Hooks from React function components or custom Hooks**—never from regular JavaScript utility functions.  

React enforces these rules because internally it stores a component's hooks in a **singly linked list** on its Fiber node (`memoizedState`) and relies on **call order** being identical across every render to match each `useState` or `useEffect` call to its corresponding slot.

**Detailed Explanation:**  
- **Why Call Order Matters:** Unlike named properties (`this.state.count`), `useState(0)` has no name or key—React only knows "this is the 1st hook, this is the 2nd hook." If the 2nd hook is skipped inside an `if` block on a re-render, the 3rd hook shifts into slot 2, corrupting state and throwing `"Rendered fewer hooks than expected"`.
- **ESLint Enforcement:** `eslint-plugin-react-hooks` catches violations at build/lint time.
- **Note on React 19 `use()`:** React 19 introduced the `use(promiseOrContext)` API, which is *not* a standard Hook in that it *can* be called conditionally inside `if` blocks or loops.

**Practical Example:**  
When writing a custom Hook like `usePermissions(role)`, you must call `useSelector` or `useState` at the top of the hook before any early `if (!role) return null;` check.

**Code Example:**  
```tsx
// WRONG: Conditional Hook breaks linked-list order
function BadProfile({ isLoggedIn }: { isLoggedIn: boolean }) {
  if (!isLoggedIn) return <LoginPrompt />;
  const [name, setName] = useState(""); // Error on login toggle!
  return <p>{name}</p>;
}

// RIGHT: Hook at top level, conditional return after
function GoodProfile({ isLoggedIn }: { isLoggedIn: boolean }) {
  const [name, setName] = useState("");
  if (!isLoggedIn) return <LoginPrompt />;
  return <p>{name}</p>;
}
```

**Follow-up Questions:**  
- *Q: Why must custom hooks start with the prefix `use`?*  
  **A:** It's a convention that allows React's ESLint plugin (`react-hooks/rules-of-hooks`) to automatically detect that the function is a Hook and verify it obeys the Rules of Hooks.
- *Q: Can two components using the same custom Hook share state?*  
  **A:** No. Custom Hooks share *stateful logic*, not state itself—each component calling the hook gets its own isolated Fiber hook list.

**Common Mistake:**  
Putting an early `return` statement *before* `useState` or `useEffect` calls when handling loading or null-prop guards.

---

### **Q10. How does `useEffect` work (dependency array, cleanup function), and what are common pitfalls?**
**Difficulty:** Intermediate  
**Priority:** Must Know  

**Interview Answer:**  
`useEffect` synchronizes a React component with an external system (such as browser APIs, WebSockets, timers, or subscriptions) after React commits the render to the DOM. Its **dependency array** controls when the effect re-runs:  
- **Omitted:** Runs after *every* render.  
- **Empty `[]`:** Runs once after mount (and twice in React 18/19 `StrictMode` in development to surface missing cleanups).  
- **`[a, b]`:** Runs after mount and whenever `a` or `b` changes (compared via `Object.is`).  
The optional **cleanup function** returned from `useEffect` runs before the next effect re-execution and when the component unmounts, preventing memory leaks and race conditions.

**Detailed Explanation:**  
- **Lifecycle Timing:** `useEffect` runs asynchronously *after* the browser paints, so it doesn't block visual updates (use `useLayoutEffect` only when you must measure DOM layout before paint to prevent flicker).
- **Race Conditions in Fetching:** If you fetch inside `useEffect` and `userId` changes rapidly (`1` -> `2`), request `1` might resolve *after* request `2` and overwrite newer data. Use an `AbortController` or an `ignore` boolean flag in the cleanup function.
- **When NOT to use `useEffect`:** Do not use `useEffect` to compute derived state (compute it directly during render) or to handle user events (put that in event handlers). And for data fetching in production apps, prefer **TanStack Query** over raw `useEffect`.

**Practical Example:**  
Subscribing to a window resize listener or cancelling an in-flight `.NET` API search request with `AbortController` when the user types a new character.

**Code Example:**  
```tsx
useEffect(() => {
  const controller = new AbortController();

  fetch(`/api/users/${userId}`, { signal: controller.signal })
    .then((res) => res.json())
    .then((data) => setUser(data))
    .catch((err) => {
      if (err.name !== "AbortError") setError(err.message);
    });

  // Cleanup cancels stale request on unmount or userId change
  return () => controller.abort();
}, [userId]);
```

**Follow-up Questions:**  
- *Q: Why does `useEffect` run twice in development in React 18/19?*  
  **A:** `<React.StrictMode>` intentionally mounts, unmounts, and remounts components in development to verify that your cleanup function properly tears down subscriptions/timers.
- *Q: What causes an infinite loop in `useEffect`?*  
  **A:** Updating a state variable inside `useEffect` that is also in its dependency array, or putting an unstable object/array literal in dependencies that gets recreated on every render.

**Common Mistake:**  
Suppressing `react-hooks/exhaustive-deps` ESLint warnings by omitting dependencies, which leads to stale closures and subtle bugs.

---

### **Q11. How does `useRef` work, and what is the difference between using it for DOM references vs mutable instance values?**
**Difficulty:** Intermediate  
**Priority:** Frequently Asked  

**Interview Answer:**  
`useRef(initialValue)` returns a persistent mutable object `{ current: initialValue }` that survives across re-renders for the entire lifetime of the component. Unlike `useState`, mutating `ref.current` **does not trigger a re-render**. It has two primary use cases:  
1. **DOM References:** Attaching `ref={myRef}` to a JSX element to imperatively access DOM APIs like `.focus()`, `.scrollIntoView()`, or measuring element dimensions.  
2. **Mutable Instance Values:** Storing non-visual values across renders without causing re-renders, such as `setInterval` IDs, previous state values, or debounce timers.

**Detailed Explanation:**  
- **Why not a plain `let` variable inside the component?** A local `let timerId` resets to `undefined` on every re-render. `useRef` preserves the value on the Fiber node across renders.
- **React 19 Ref Improvement:** In React 19, `ref` can be passed directly as a regular prop to custom function components without needing `React.forwardRef`.

**Practical Example:**  
Focusing an OTP or search input automatically when a modal opens, or storing a debounce timeout ID in `useRef` so typing doesn't trigger extra state-driven renders.

**Code Example:**  
```tsx
function SearchBox() {
  const inputRef = useRef<HTMLInputElement>(null);      // Use case 1: DOM ref
  const timerRef = useRef<number | null>(null);         // Use case 2: Mutable value

  useEffect(() => {
    inputRef.current?.focus();
  }, []);

  const handleChange = (value: string) => {
    if (timerRef.current) clearTimeout(timerRef.current);
    timerRef.current = window.setTimeout(() => console.log("Search:", value), 300);
  };

  return <input ref={inputRef} onChange={(e) => handleChange(e.target.value)} />;
}
```

**Follow-up Questions:**  
- *Q: When is `inputRef.current` populated?*  
  **A:** During the Commit Phase, right before `useEffect` and `useLayoutEffect` run. It is `null` during the initial render pass.
- *Q: Should you read or write `ref.current` during render?*  
  **A:** No (except for lazy initialization). Reading/writing refs during render breaks React's purity assumptions; do it inside event handlers or `useEffect`.

**Common Mistake:**  
Trying to display `{countRef.current}` in JSX expecting the UI to update when `countRef.current++` runs—it won't, because refs do not trigger re-renders.

---

### **Q12. What is the difference between `useMemo` and `useCallback`, and when should you NOT overuse them?**
**Difficulty:** Intermediate  
**Priority:** Must Know  

**Interview Answer:**  
`useMemo` caches the **computed result** of an expensive function (`useMemo(() => compute(a), [a])`), whereas `useCallback` caches the **function reference itself** (`useCallback(fn, [a])`) so the function isn't recreated on every render. In fact, `useCallback(fn, deps)` is equivalent to `useMemo(() => fn, deps)`. You should **NOT** overuse them for trivial calculations or regular DOM event handlers—memoization adds memory overhead and dependency-comparison cost on every render. Only use them when passing callbacks/objects to `React.memo`-wrapped children, stabilizing `useEffect` dependencies, or guarding genuinely expensive computations (e.g., filtering/sorting thousands of rows).

**Detailed Explanation:**  
| Aspect | `useMemo` | `useCallback` |
| :--- | :--- | :--- |
| **What it memoizes** | Return value of a function | Function reference itself |
| **Syntax** | `useMemo(() => calc(x), [x])` | `useCallback(() => doWork(x), [x])` |
| **Primary Use Case** | Expensive calculations; stable object/array props | Stable callbacks for `React.memo` children or `useEffect` |
| **Executes on render?** | Yes, if dependencies changed | No, it only returns the cached function |

- **When NOT to Overuse:**
  1. Wrapping `const fullName = useMemo(() => `${first} ${last}`, [first, last])`—string concatenation is orders of magnitude faster than `useMemo`'s dependency array check.
  2. Wrapping `onClick` passed to a plain `<button>` (not `React.memo`'d)—the `<button>` re-renders with the parent anyway.
  3. Note: React 19's **React Compiler** (formerly React Forget) automates much of this memoization at build time.

**Practical Example:**  
In a dashboard displaying 5,000 filtered application records, `useMemo` avoids re-filtering on unrelated UI toggles (like opening a sidebar), while `useCallback` stabilizes `onRowSelect` passed to a `React.memo`-wrapped `TableRow`.

**Code Example:**  
```tsx
function ReportView({ rows, query }: { rows: Row[]; query: string }) {
  // Good useMemo: expensive filter/sort
  const filteredRows = useMemo(
    () => rows.filter((r) => r.name.toLowerCase().includes(query.toLowerCase())),
    [rows, query]
  );

  // Good useCallback: passed to MemoizedTable
  const handleSelect = useCallback((id: number) => {
    console.log("Selected:", id);
  }, []);

  return <MemoizedTable rows={filteredRows} onSelect={handleSelect} />;
}
```

**Follow-up Questions:**  
- *Q: Does `useCallback` prevent a child component from re-rendering by itself?*  
  **A:** No! If the child is not wrapped in `React.memo`, it still re-renders whenever the parent re-renders, regardless of `useCallback`.
- *Q: Is `useMemo` guaranteed to keep cached values forever?*  
  **A:** React reserves the right to discard memoized values to free memory (e.g., for offscreen components), so use it as a performance optimization, not for semantic guarantees.

**Common Mistake:**  
Wrapping every single function in `useCallback` by default without measuring or pairing it with `React.memo` / `useEffect`.

---

### **Q13. How does React Router (v6/v7) work with `BrowserRouter`, `Routes`, dynamic URL parameters, and `ProtectedRoute`?**
**Difficulty:** Intermediate  
**Priority:** Must Know  

**Interview Answer:**  
React Router enables client-side navigation in an SPA by syncing the UI with the browser's URL using the HTML5 History API (`pushState`). `<BrowserRouter>` provides routing context at the app root, `<Routes>` matches the best `<Route>` based on specificity, `useParams()` reads dynamic URL segments like `/applications/:id`, and a `<ProtectedRoute>` wrapper checks authentication/authorization state—rendering `<Outlet />` if allowed or redirecting via `<Navigate to="/login" replace />` if unauthorized.

**Detailed Explanation:**  
- **Dynamic Params vs. Query Params:** Use `useParams()` for resource identifiers (`/users/42`), and `useSearchParams()` for filtering/pagination (`?page=2&status=active`).
- **`<Outlet />` for Nested & Protected Routes:** Wrapping multiple private `<Route>`s inside `<Route element={<ProtectedRoute />}>` avoids repeating auth checks on every route.
- **`replace` prop on `<Navigate>`:** Replaces the current history entry so pressing the browser Back button doesn't bounce the user back into the protected route and trigger an infinite redirect loop.

**Practical Example:**  
In PACE, public routes (`/login`) sit outside `<ProtectedRoute>`, while `/dashboard` and `/applications/:id` are nested inside `<ProtectedRoute allowedRoles={["Admin", "Officer"]} />`.

**Code Example:**  
```tsx
import { BrowserRouter, Routes, Route, Navigate, Outlet, useParams } from "react-router-dom";

function ProtectedRoute({ isAuthenticated }: { isAuthenticated: boolean }) {
  return isAuthenticated ? <Outlet /> : <Navigate to="/login" replace />;
}

function ApplicationDetail() {
  const { id } = useParams<{ id: string }>();
  return <h1>Application #{id}</h1>;
}

export function AppRoutes({ isAuthenticated }: { isAuthenticated: boolean }) {
  return (
    <BrowserRouter>
      <Routes>
        <Route path="/login" element={<LoginPage />} />
        <Route element={<ProtectedRoute isAuthenticated={isAuthenticated} />}>
          <Route path="/applications/:id" element={<ApplicationDetail />} />
        </Route>
      </Routes>
    </BrowserRouter>
  );
}
```

**Follow-up Questions:**  
- *Q: What happens on a production server (like IIS or Nginx hosting a .NET + React SPA) when a user refreshes `/applications/42`?*  
  **A:** Without server fallback configuration, the server looks for a physical `/applications/42` file and returns `404`. You must configure a URL rewrite / `MapFallbackToFile("index.html")` in ASP.NET Core so React Router handles the route.
- *Q: What is the difference between `<Link>` and `useNavigate()`?*  
  **A:** `<Link>` renders an accessible `<a>` tag for declarative user clicks; `useNavigate()` performs imperative navigation (e.g., after a form submission succeeds).

**Common Mistake:**  
Using `<a href="/dashboard">` for internal navigation, which triggers a full browser reload and wipes out all Redux/React state.

---

### **Q14. How does the Context API work, and what are its re-render pitfalls?**
**Difficulty:** Intermediate  
**Priority:** Must Know  

**Interview Answer:**  
The Context API (`createContext`, `Provider`, `useContext`) lets you pass data through the component tree without prop drilling. However, its biggest pitfall is **performance**: whenever the `value` prop of a Context `Provider` changes (checked by reference equality), **every component calling `useContext(ThatContext)` re-renders**, even if it only uses one unchanging property of a large context object.

**Detailed Explanation:**  
- **Pitfall 1 – Inline Object Literals:** Writing `<AuthContext.Provider value={{ user, login }}>` creates a brand-new object on every parent render, forcing *all* consumers to re-render even when `user` didn't change. Fix: wrap `value` in `useMemo`.
- **Pitfall 2 – Monolithic Context:** Putting `theme`, `user`, `notifications`, and `cartItems` in one `AppContext` means updating `notifications` re-renders components that only read `theme`. Fix: split contexts by update frequency or use Redux Toolkit selectors (`useSelector` only re-renders when the selected slice changes).

**Practical Example:**  
Using Context for `ThemeContext` (dark/light) or `AuthContext` (user profile + logout) works great because they change rarely, whereas using Context for a rapidly updating table filter or live notification counter causes cascading re-renders.

**Code Example:**  
```tsx
// Fixing Context Re-render Pitfall with useMemo + Split Contexts
const AuthContext = createContext<{ user: User | null; logout: () => void } | null>(null);

export function AuthProvider({ children }: { children: React.ReactNode }) {
  const [user, setUser] = useState<User | null>(null);
  const logout = useCallback(() => setUser(null), []);

  // Memoize value so unrelated parent renders don't re-render all consumers
  const value = useMemo(() => ({ user, logout }), [user, logout]);

  return <AuthContext.Provider value={value}>{children}</AuthContext.Provider>;
}
```

**Follow-up Questions:**  
- *Q: Does `React.memo` on a consumer component stop Context re-renders?*  
  **A:** No. `React.memo` only blocks re-renders from parent props; if a component calls `useContext`, a change in the context value bypasses `React.memo` and forces a re-render.
- *Q: How do you make Context updates even more selective without Redux?*  
  **A:** Split State and Dispatch into two separate contexts (`StateContext` and `DispatchContext`) so components that only dispatch actions never re-render when state changes.

**Common Mistake:**  
Using Context API as a drop-in replacement for Redux for high-frequency global state, leading to laggy UIs.

---

### **Q15. How do Redux and Redux Toolkit (RTK) work (`configureStore`, `createSlice`, `createAsyncThunk`, and immutability via Immer)?**
**Difficulty:** Intermediate  
**Priority:** Must Know  

**Interview Answer:**  
Redux is a predictable state container based on a single immutable Store, Actions, and pure Reducers. **Redux Toolkit (RTK)** is the official modern standard that eliminates legacy Redux boilerplate (manual action types, switch statements, `combineReducers`, and spread-operator nesting). `configureStore` sets up the store with Redux DevTools and Thunk middleware automatically; `createSlice` generates actions and reducers together; `createAsyncThunk` handles async lifecycle states (`pending`, `fulfilled`, `rejected`); and **Immer** runs under the hood inside reducers so you can write clean "mutating" syntax (`state.items.push(x)`) that safely produces an immutable copy.

**Detailed Explanation:**  
- **Legacy Redux vs. RTK:** Legacy Redux required separate `constants.js`, `actions.js`, `reducers.js`, manual `redux-thunk` setup, and error-prone nested spreads (`{ ...state, user: { ...state.user, name } }`). RTK consolidates all of this into a single typed slice file.
- **How Immer Works:** Immer wraps `state` in a JavaScript `Proxy` (a `draft`). Any mutations you write (`state.sidebarOpen = !state.sidebarOpen`) are recorded on the draft and converted into a new immutable state object via structural sharing.
- **Typed Hooks:** In TypeScript, export `useAppDispatch` and `useAppSelector` typed with `RootState` and `AppDispatch`.

**Practical Example:**  
In PACE, we use an RTK slice (`uiSlice` / `authSlice`) to manage sidebar collapse state, active workspace filters, and current authenticated user metadata across the app.

**Code Example:**  
```tsx
import { createSlice, createAsyncThunk, PayloadAction } from "@reduxjs/toolkit";

interface AuthState {
  token: string | null;
  status: "idle" | "loading" | "failed";
}

export const loginUser = createAsyncThunk(
  "auth/login",
  async (creds: { email: string; password: string }) => {
    const res = await fetch("/api/auth/login", { method: "POST", body: JSON.stringify(creds) });
    return (await res.json()) as { token: string };
  }
);

const authSlice = createSlice({
  name: "auth",
  initialState: { token: null, status: "idle" } as AuthState,
  reducers: {
    logout: (state) => {
      state.token = null; // Safe via Immer
    },
  },
  extraReducers: (builder) => {
    builder
      .addCase(loginUser.pending, (state) => { state.status = "loading"; })
      .addCase(loginUser.fulfilled, (state, action: PayloadAction<{ token: string }>) => {
        state.status = "idle";
        state.token = action.payload.token;
      })
      .addCase(loginUser.rejected, (state) => { state.status = "failed"; });
  },
});

export const { logout } = authSlice.actions;
export default authSlice.reducer;
```

**Follow-up Questions:**  
- *Q: Can you both mutate `state` AND `return` a new state in an RTK reducer?*  
  **A:** No! Immer throws an error if you mutate the draft *and* return a value. Either mutate `state` or return a new object, never both.
- *Q: When should you use RTK Query / TanStack Query instead of `createAsyncThunk`?*  
  **A:** For standard server data fetching, caching, and pagination—`createAsyncThunk` doesn't provide automatic caching, deduplication, or `staleTime` out of the box.

**Common Mistake:**  
Writing `createAsyncThunk` for every single GET endpoint when TanStack Query or RTK Query handles caching, loading states, and invalidation with 80% less code.

---

## Level 3 – Experienced (2–3 Years)

### **Q16. What is the difference between Client State and Server State, and why are Redux Toolkit and TanStack Query (React Query) used together in modern apps?**
**Difficulty:** Experienced (2–3 Years)  
**Priority:** Must Know  

**Interview Answer:**  
**Client State** is synchronous, owned entirely by the browser (e.g., modal open/closed, theme, selected tab, multi-step form drafts). **Server State** is asynchronous, persisted remotely (e.g., in SQL Server via a .NET 9 API), shared by multiple users, and can become stale the moment it's fetched. Using Redux Toolkit for **Client State** and TanStack Query for **Server State** gives each tool what it excels at: RTK manages predictable synchronous UI state, while TanStack Query handles caching, background refetching, request deduplication, and cache invalidation automatically.

**Detailed Explanation:**  

| Dimension | Client State | Server State |
| :--- | :--- | :--- |
| **Ownership** | Local to the user's browser session | Owned by backend database (.NET + SQL Server) |
| **Synchronicity** | Synchronous & immediately available | Asynchronous (loading, error, success states) |
| **Freshness** | Always up to date | Becomes stale; may be changed by other users |
| **Examples** | Sidebar toggle, toast queue, auth UI flags | User list, paginated orders, application details |
| **Best Tool** | Redux Toolkit / `useState` / Context | TanStack Query / RTK Query |

**Context API vs. Redux Toolkit vs. TanStack Query:**

| Feature | Context API | Redux Toolkit (RTK) | TanStack Query |
| :--- | :--- | :--- | :--- |
| **Primary Purpose** | Dependency injection / avoid prop drilling | Complex global client state | Server state caching & synchronization |
| **Re-render Control** | Poor (re-renders all consumers on change) | Granular via `useSelector` | Granular per query key & tracked properties |
| **Caching / Stale Refetch** | Manual | Manual (unless using RTK Query) | Built-in (`staleTime`, `gcTime`, auto-refetch) |
| **DevTools** | React DevTools only | Redux DevTools (time-travel) | React Query DevTools |

**Practical Example:**  
In PACE, Redux Toolkit manages global UI/session state (sidebar state, active role/permissions, global notifications), while TanStack Query manages all .NET 9 API data (fetching citizen/application lists, mutations, and automatic cache refreshes after approvals).

**Code Example:**  
```tsx
// Using RTK (Client State) + TanStack Query (Server State) together
function ApplicationsPage() {
  const statusFilter = useAppSelector((s) => s.ui.statusFilter); // Client state from RTK

  const { data, isLoading } = useQuery({
    queryKey: ["applications", statusFilter],                    // Server state via TanStack Query
    queryFn: () => fetchApplications(statusFilter),
  });

  if (isLoading) return <Spinner />;
  return <ApplicationGrid items={data} />;
}
```

**Follow-up Questions:**  
- *Q: Why not use RTK Query instead of TanStack Query if you already use Redux Toolkit?*  
  **A:** RTK Query is a great alternative if you want one unified Redux store. Teams often choose TanStack Query for its richer feature set (window-focus refetching, optimistic update ergonomics, infinite queries, and framework-agnostic core) while keeping RTK minimal for client state.
- *Q: What happens if you duplicate Server State inside Redux slices?*  
  **A:** You end up writing manual `isLoading`, `error`, caching timestamps, and refetch logic—and risk showing stale data after mutations.

**Common Mistake:**  
Storing API responses fetched via `useEffect` in Redux just because "we use Redux," instead of letting TanStack Query own the server cache.

---

### **Q17. How does TanStack Query work (`useQuery`, `useMutation`, caching, `staleTime` vs `gcTime`, and query invalidation)?**
**Difficulty:** Experienced (2–3 Years)  
**Priority:** Must Know  

**Interview Answer:**  
TanStack Query manages server state around unique **Query Keys** (e.g., `["applications", page]`). `useQuery` fetches, caches, and deduplicates GET requests; `useMutation` handles POST/PUT/DELETE side effects. Two critical caching timers govern its lifecycle: **`staleTime`** (default `0ms`) defines how long fetched data is considered "fresh" before needing a background refetch, while **`gcTime`** (Garbage Collection Time, formerly `cacheTime`, default `5 minutes`) defines how long *unused/inactive* cached data stays in memory before being purged. After a `useMutation` succeeds, calling `queryClient.invalidateQueries({ queryKey: [...] })` marks matching queries stale and triggers an automatic background refetch.

**Detailed Explanation:**  
- **`staleTime` vs. `gcTime`:**
  - If `staleTime: 60_000` (1 minute), navigating away and back within 1 minute serves cached data **instantly with zero network request**.
  - Once `staleTime` expires, data is marked *stale*: TanStack Query still shows the cached data immediately (stale-while-revalidate) while fetching fresh data in the background.
  - When a component unmounts and has 0 active observers, the `gcTime` countdown starts; if 5 minutes pass with no component using that key, it is garbage-collected from memory.
- **Query Key Design:** Always include every variable that `queryFn` depends on inside `queryKey` (e.g., `["users", { page, search }]`) so changing filters automatically caches and fetches distinct results.

**Practical Example:**  
When an officer approves an application via `useMutation`, `onSuccess` calls `queryClient.invalidateQueries({ queryKey: ["applications"] })`, immediately updating the dashboard list without manual array splicing.

**Code Example:**  
```tsx
const queryClient = useQueryClient();

// 1. Fetching with staleTime & gcTime
const { data, isPending, error } = useQuery({
  queryKey: ["applications", filter],
  queryFn: () => api.get(`/applications?status=${filter}`).then((r) => r.data),
  staleTime: 1000 * 60 * 2,  // Fresh for 2 minutes
  gcTime: 1000 * 60 * 10,    // Kept in memory 10 mins after unmount
});

// 2. Mutating + Invalidating Cache
const approveMutation = useMutation({
  mutationFn: (id: number) => api.post(`/applications/${id}/approve`),
  onSuccess: () => {
    queryClient.invalidateQueries({ queryKey: ["applications"] });
  },
});
```

**Follow-up Questions:**  
- *Q: What is the difference between `isPending` and `isFetching` in TanStack Query v5?*  
  **A:** `isPending` is true only when there is no cached data yet (initial load); `isFetching` is true whenever an HTTP request is in flight—including background refetches when cached data is already visible.
- *Q: How do optimistic updates work in `useMutation`?*  
  **A:** Use `onMutate` to cancel outgoing queries, snapshot previous cache with `getQueryData`, update cache immediately with `setQueryData`, and roll back in `onError` if the API fails.

**Common Mistake:**  
Confusing `staleTime` with `gcTime`—setting `gcTime: 0` deletes cache immediately on unmount (causing loading spinners on every navigation), whereas `staleTime: Infinity` keeps data fresh without background refetches.

---

### **Q18. How do you architect API integration in React with a .NET 9 backend using Axios interceptors vs `fetch`, including JWT (JSON Web Token) auth headers and token refresh?**
**Difficulty:** Experienced (2–3 Years)  
**Priority:** Must Know  

**Interview Answer:**  
For enterprise React + .NET 9 apps, I create a centralized **Axios instance** (`apiClient`) with a `baseURL` and configure **request/response interceptors**. The request interceptor automatically attaches `Authorization: Bearer <token>` headers to every outgoing call. The response interceptor catches `401 Unauthorized` responses, triggers a silent token refresh (using a single shared promise/queue so concurrent 401s don't fire multiple refresh calls), updates the token, and retries the original failed request. Compared to native `fetch`, Axios offers built-in interceptors, automatic JSON parsing, request timeouts, upload progress tracking, and throws on non-2xx HTTP status codes.

**Detailed Explanation:**  
- **`fetch` Gotcha:** `fetch` does **not** reject on `400`, `401`, `404`, or `500` responses—it only rejects on network failure. You must manually check `if (!res.ok) throw new Error(...)`.
- **Handling Concurrent 401s (Refresh Stampede):** If 3 parallel queries fail with `401` when the JWT expires, you must store the in-flight `refreshPromise` so only *one* `/api/auth/refresh` call hits the .NET 9 backend while the other requests await that promise.
- **Security Note (XSS vs. CSRF):** Storing JWTs in `HttpOnly; Secure; SameSite=Strict` cookies set by .NET 9 is safer against Cross-Site Scripting (XSS) than `localStorage`; if using `localStorage` or in-memory tokens, pair with short-lived access tokens and Content Security Policy (CSP).

**Practical Example:**  
In PACE, a centralized `api.ts` Axios client injects the JWT and handles `401` refresh or redirects to `/login` cleanly so individual TanStack Query `queryFn`s stay 1–2 lines long.

**Code Example:**  
```tsx
import axios from "axios";

export const api = axios.create({
  baseURL: import.meta.env.VITE_API_BASE_URL,
  timeout: 15000,
});

api.interceptors.request.use((config) => {
  const token = localStorage.getItem("accessToken");
  if (token) config.headers.Authorization = `Bearer ${token}`;
  return config;
});

api.interceptors.response.use(
  (response) => response,
  async (error) => {
    const original = error.config;
    if (error.response?.status === 401 && !original._retry) {
      original._retry = true;
      // Refresh token call, update storage, and retry original request
      const { data } = await axios.post("/api/auth/refresh", {}, { withCredentials: true });
      localStorage.setItem("accessToken", data.accessToken);
      original.headers.Authorization = `Bearer ${data.accessToken}`;
      return api(original);
    }
    return Promise.reject(error);
  }
);
```

**Follow-up Questions:**  
- *Q: How do you handle CORS (Cross-Origin Resource Sharing) between a React dev server (`localhost:5173`) and a .NET 9 API (`localhost:5001`)?*  
  **A:** Configure `builder.Services.AddCors()` and `app.UseCors()` in .NET 9 `Program.cs` (allowing specific origins and `.AllowCredentials()` if using cookies), or use a Vite dev proxy (`server.proxy` in `vite.config.ts`).
- *Q: What if the refresh token itself returns `401`?*  
  **A:** Clear auth state, cancel pending queries, and redirect the user to `/login` to prevent an infinite retry loop.

**Common Mistake:**  
Using the same `api` Axios instance (with the 401 interceptor) to call `/api/auth/refresh`, causing an infinite 401 loop if the refresh token is expired.

---

### **Q19. How do you handle errors in a React application (Error Boundaries for render errors vs API error states)?**
**Difficulty:** Experienced (2–3 Years)  
**Priority:** Frequently Asked  

**Interview Answer:**  
React separates error handling into two layers: **Error Boundaries** for unexpected JavaScript errors during rendering/lifecycle, and **explicit error states** for asynchronous/API failures. An Error Boundary is a Class Component implementing `getDerivedStateFromError` and `componentDidCatch` (or `react-error-boundary`) that catches render crashes in its child tree and displays a fallback UI instead of a blank white screen. Error Boundaries do **not** catch errors inside event handlers, `setTimeout`, or async API calls—those must be handled via `try/catch`, TanStack Query's `isError`/`error` state, or Axios response interceptors paired with toast notifications.

**Detailed Explanation:**  
- **Granular Error Boundaries:** Wrap individual widgets (e.g., a Chart widget or Sidebar) in addition to the root app, so one broken widget doesn't crash the entire page.
- **Standardizing .NET 9 API Errors:** ASP.NET Core 9 returns RFC 9457 `ProblemDetails` JSON (`{ title, status, detail, errors }`) for validation and server errors. Parse `ProblemDetails` in your Axios interceptor or `useMutation` `onError` to display field-specific validation messages.

**Practical Example:**  
Wrapping each dashboard route in `react-error-boundary` with a "Retry" button (`resetErrorBoundary`), while showing inline `ProblemDetails` validation banners on form submission errors.

**Code Example:**  
```tsx
import { Component, ReactNode } from "react";

interface Props { children: ReactNode; fallback: ReactNode; }
interface State { hasError: boolean; }

export class ErrorBoundary extends Component<Props, State> {
  state: State = { hasError: false };

  static getDerivedStateFromError(): State {
    return { hasError: true };
  }

  componentDidCatch(error: Error, info: React.ErrorInfo) {
    console.error("UI Crash:", error, info.componentStack); // Send to Sentry/AppInsights
  }

  render() {
    return this.state.hasError ? this.props.fallback : this.props.children;
  }
}
```

**Follow-up Questions:**  
- *Q: Why don't Error Boundaries catch errors in `onClick` event handlers?*  
  **A:** Event handlers run outside the React render phase. React doesn't need an Error Boundary to recover from an event handler crash because the UI is already rendered; use `try/catch` instead.
- *Q: How can you trigger an Error Boundary from an async error if you actually want to?*  
  **A:** Store the error in `useState` and throw it during render, or use `useErrorBoundary().showBoundary(err)` from `react-error-boundary`.

**Common Mistake:**  
Assuming an Error Boundary at the root of the app will catch failed `fetch`/Axios calls automatically.

---

### **Q20. How do you optimize React application performance (`React.memo`, code splitting with `React.lazy` & `Suspense`, and list virtualization)?**
**Difficulty:** Experienced (2–3 Years)  
**Priority:** Must Know  

**Interview Answer:**  
React performance optimization targets two bottlenecks: **initial bundle load time** and **runtime re-render/DOM cost**.  
1. **Code Splitting (`React.lazy` + `Suspense`):** Splits large route bundles into smaller chunks loaded on demand, shrinking initial JavaScript download.  
2. **`React.memo`:** Higher-Order Component that skips re-rendering a child component if its props are shallowly equal to the previous render (best for heavy, pure components).  
3. **List Virtualization (`@tanstack/react-virtual` or `react-window`):** Renders only the 15–20 rows currently visible in the viewport instead of mounting 10,000 DOM nodes at once.

**Detailed Explanation:**  
- **Always Profile First:** Use React DevTools Profiler ("Highlight updates when components render" and Flamegraph) before optimizing.
- **Debouncing / Throttling:** Debounce search inputs (300ms) before triggering API queries or heavy filtering.
- **State Colocation:** Moving fast-changing state (like a hover tooltip or input value) *down* into a smaller child component prevents the entire parent page from re-rendering.

**Practical Example:**  
In PACE, lazy-loading heavy admin/reporting routes with `React.lazy` reduces initial login bundle size, while `@tanstack/react-virtual` keeps 5,000+ record tables scrolling at 60 FPS (Frames Per Second).

**Code Example:**  
```tsx
import { lazy, Suspense, memo } from "react";

// 1. Route-based Code Splitting
const ReportsPage = lazy(() => import("./pages/ReportsPage"));

export function AppShell() {
  return (
    <Suspense fallback={<div className="p-6">Loading module...</div>}>
      <ReportsPage />
    </Suspense>
  );
}

// 2. React.memo for heavy row component
const HeavyRow = memo(function HeavyRow({ title }: { title: string }) {
  return <div className="p-2 border-b">{title}</div>;
});
```

**Follow-up Questions:**  
- *Q: What happens if you forget `<Suspense>` around a `React.lazy` component?*  
  **A:** React throws an error because it needs a fallback UI to display while the lazy chunk is downloading over the network.
- *Q: When can `React.memo` actually hurt performance?*  
  **A:** On lightweight components whose props change on almost every render—React pays the shallow-comparison cost *and* still re-renders.

**Common Mistake:**  
Rendering 5,000 rows in a `.map()` without pagination or virtualization and trying to fix the lag with `useMemo` instead of reducing DOM node count.

---

### **Q21. How does Angular compare to React in enterprise .NET full-stack architectures?**
**Difficulty:** Experienced (2–3 Years)  
**Priority:** Must Know  

**Interview Answer:**  
Angular is a **complete, opinionated TypeScript framework** with built-in routing, `HttpClient`, Reactive Forms, Dependency Injection (DI), and RxJS observables—very familiar to C#/.NET developers due to its class/decorator/DI structure. React is a **lightweight UI library** where you compose your own stack (React Router, TanStack Query, Redux Toolkit, Tailwind CSS). Angular excels when large enterprise teams want strict standardization out of the box; React excels in flexibility, faster onboarding, a massive ecosystem, and fine-grained control over bundle size and state architecture.

**Detailed Explanation:**  

| Dimension | Angular (v17–v19+) | React (v18–v19) |
| :--- | :--- | :--- |
| **Type** | Full-featured, opinionated framework | UI library (composable ecosystem) |
| **Language** | TypeScript mandatory | JavaScript or TypeScript (TS standard in enterprise) |
| **Data Binding** | One-way & Two-way (`[(ngModel)]`) | Strictly Unidirectional (one-way) |
| **DOM / Rendering** | Real DOM + Incremental DOM / Signals (zoneless) | Virtual DOM + React Fiber |
| **State & Async** | Services + RxJS / Signals / NgRx | Hooks + TanStack Query + Redux Toolkit |
| **Built-in Tooling** | Router, Forms, `HttpClient`, DI included | Bring your own (Router, Axios, RHF, etc.) |
| **Learning Curve** | Steeper (DI, RxJS, decorators, modules/standalone) | Gentler core; complexity comes from ecosystem choices |
| **.NET Alignment** | Feels like ASP.NET Core (DI, Services, Decorators) | Clean separation; pairs cleanly with Minimal APIs / REST |

**Practical Example:**  
Enterprise teams with heavy C# backgrounds often adopt Angular for standardized internal ERPs, whereas teams building modern, fast-iterating portals like PACE choose React + TypeScript + TanStack Query + Tailwind CSS for speed, ecosystem flexibility, and smaller initial bundles.

**Follow-up Questions:**  
- *Q: How have modern Angular (Signals, Standalone Components) and modern React converged?*  
  **A:** Angular removed mandatory `NgModule`s with Standalone Components and introduced Signals for fine-grained reactivity without Zone.js overhead, making Angular feel much lighter than Angular 2–13.
- *Q: What is the biggest risk when choosing React over Angular for a large team?*  
  **A:** Decision fatigue and architectural inconsistency if the team doesn't enforce strict conventions (folder structure, linting, approved state/query libraries).

**Common Mistake:**  
Saying "Angular uses two-way binding everywhere and is slow because of digest cycles"—that was AngularJS (v1.x) from 2010, not modern Angular.

---

### **Q22. How do you structure a scalable React + TypeScript + RTK + TanStack Query + Tailwind CSS frontend integrating with a .NET 9 Web API?**
**Difficulty:** Experienced (2–3 Years)  
**Priority:** Frequently Asked  

**Interview Answer:**  
For a production app, I use a **feature-based folder architecture** (`src/features/applications`, `src/features/auth`) rather than grouping all files by technical type (`components/`, `hooks/`, `services/`). Each feature encapsulates its own components, TypeScript DTOs (Data Transfer Objects) matching the .NET 9 API contracts, TanStack Query hooks, and RTK slices. Shared primitives (Axios instance, Tailwind UI buttons/modals, Error Boundaries, `ProtectedRoute`) live in `src/shared/` or `src/components/ui/`. This keeps features decoupled, easy to lazy-load, and straightforward to onboard new developers onto.

**Detailed Explanation:**  
- **Recommended Structure:**
  - `src/app/` — Store config (`store.ts`), `QueryClientProvider`, `AppRoutes.tsx`.
  - `src/features/<domain>/` — `api.ts`, `hooks.ts` (TanStack Query), `slice.ts` (RTK if needed), `types.ts`, and feature components.
  - `src/shared/` — `apiClient.ts` (Axios + interceptors), `ui/` (reusable Tailwind components), `utils/`.
- **Type Safety Across Stack:** Mirror .NET 9 response/request models in TypeScript interfaces (or generate them automatically from Swagger/OpenAPI using `openapi-typescript`) so backend contract changes break at compile time rather than runtime.

**Practical Example:**  
In PACE, keeping feature-specific API hooks and DTOs inside `src/features/` allows us to code-split entire modules with `React.lazy` and prevents one feature's refactoring from breaking unrelated pages.

**Code Example:**  
```text
src/
├── app/
│   ├── store.ts
│   ├── queryClient.ts
│   └── AppRoutes.tsx
├── features/
│   ├── auth/
│   │   ├── authSlice.ts
│   │   └── LoginPage.tsx
│   └── applications/
│       ├── applicationsApi.ts
│       ├── useApplications.ts
│       └── ApplicationsPage.tsx
└── shared/
    ├── api/axiosClient.ts
    └── ui/Button.tsx
```

**Follow-up Questions:**  
- *Q: How do you ensure environment-specific API URLs work across Dev, UAT, and Production?*  
  **A:** Use Vite environment variables (`VITE_API_BASE_URL` in `.env.development`, `.env.production`) accessed via `import.meta.env`.
- *Q: How do you handle global loading or toast notifications cleanly?*  
  **A:** Configure global `onError` handlers on `QueryCache` / `MutationCache` in `QueryClient` or in the Axios response interceptor.

**Common Mistake:**  
Putting 150 unrelated components in a single flat `src/components/` folder, making the codebase hard to navigate as the project grows.

---

## Level 4 – Tricky and Follow-up Questions

### **Q23. What is a stale closure in `useEffect` or event handlers, and how do you fix it without causing infinite re-renders?**
**Difficulty:** Tricky / Follow-up  
**Priority:** Must Know  

**Interview Answer:**  
A **stale closure** occurs when a function (like a `setInterval` callback inside `useEffect`) captures variables from an older render's lexical scope and continues reading those outdated values on subsequent executions—most commonly when `useEffect` has an empty dependency array `[]` and references state like `count`. You fix it by:  
1. Using **functional state updates** (`setCount(prev => prev + 1)`), which always receives the latest state without needing `count` in the dependency array.  
2. Including the dependency in `[deps]` with proper cleanup.  
3. Storing the latest value/callback in a `useRef` when you specifically must not restart an interval or WebSocket connection.

**Detailed Explanation:**  
Every render in React is a snapshot with its own `props`, `state`, and functions. If `useEffect(..., [])` runs only on mount, its closure permanently freezes `count = 0`. Calling `setCount(count + 1)` every second will keep setting `0 + 1 = 1` forever.

**Code Example:**  
```tsx
function CounterBugVsFix() {
  const [count, setCount] = useState(0);

  useEffect(() => {
    const id = setInterval(() => {
      // BUG: setCount(count + 1) -> always sets 1 (stale closure over count = 0)
      // FIX: Functional updater always receives latest state
      setCount((prev) => prev + 1);
    }, 1000);
    return () => clearInterval(id);
  }, []);

  return <span>{count}</span>;
}
```

**Follow-up Questions:**  
- *Q: What if the callback inside `setInterval` needs to read 3 different state values without restarting the timer?*  
  **A:** Either combine them into `useReducer` (dispatching an action doesn't need state in deps) or sync a `latestRef.current = value` on render/effect.
- *Q: Does React 19 introduce anything to help with this?*  
  **A:** React's `useEffectEvent` (experimental/canary pattern) is designed to separate non-reactive logic from reactive Effects.

**Common Mistake:**  
Adding `count` to `[count]` on a `setInterval` effect—this fixes the stale value but destroys and recreates the `setInterval` every single second.

---

### **Q24. Why does using an array index as a React `key` break component state or cause subtle UI bugs, and when is index-as-key actually safe?**
**Difficulty:** Tricky / Follow-up  
**Priority:** Must Know  

**Interview Answer:**  
When you use `key={index}`, React identifies items by their **position** in the array rather than their **identity**. If you prepend, delete, or sort items, every subsequent item's index shifts (`1` becomes `0`, `2` becomes `1`). React reuses the DOM node and internal component state (like an uncontrolled `<input>`'s text or a checkbox's local state) from the old index `0` and attaches it to the *new* item at index `0`, causing state to visually jump to the wrong row. Index-as-key is **only safe** when: (1) the list is static and never reordered/filtered/prepended, and (2) items have no internal state or unique IDs.

**Detailed Explanation:**  
If Row 0 ("Alice") has an uncontrolled `<input defaultValue="Note A" />` and you delete Alice from the array, "Bob" shifts to index 0. React sees `key={0}` still exists, keeps the DOM `<input>` containing `"Note A"`, and now Bob displays Alice's note!

**Code Example:**  
```tsx
// BUGGY when items can be deleted or prepended:
{users.map((user, index) => (
  <UserNoteRow key={index} name={user.name} /> // State shifts on delete!
))}

// SAFE:
{users.map((user) => (
  <UserNoteRow key={user.id} name={user.name} />
))}
```

**Follow-up Questions:**  
- *Q: What if items come from an API without an `id` field?*  
  **A:** Assign a stable client-side ID (e.g., `crypto.randomUUID()`) *once* when the data is created or fetched—never inside `.map()` during render.
- *Q: Can changing a `key` intentionally be used as a feature?*  
  **A:** Yes! Changing `key={selectedUserId}` on a `<ProfileForm key={selectedUserId} />` is a clean idiomatic way to reset all internal form state when switching users.

**Common Mistake:**  
Thinking `key={index}` is only a console warning with no real impact—it actively corrupts UI state in editable or animated lists.

---

### **Q25. Why does `useState` setter not update the variable immediately on the next line, and how does React 18/19 automatic batching work?**
**Difficulty:** Tricky / Follow-up  
**Priority:** Frequently Asked  

**Interview Answer:**  
Calling `setCount(count + 1)` does **not** mutate `count` in the current render; it schedules a state update for the *next* render. Therefore, `console.log(count)` on the very next line still prints the old value. Additionally, in React 18 and 19, **Automatic Batching** groups multiple `setState` calls—even inside `setTimeout`, Promises, and native event handlers—into a **single re-render** for performance. Calling `setCount(count + 1)` three times in a row only increments by `1` because all three read the same snapshot of `count`; use `setCount(prev => prev + 1)` to queue sequential updates.

**Detailed Explanation:**  
- **React 17 vs. React 18/19 Batching:** React 17 only batched state updates inside React synthetic event handlers (`onClick`). Async callbacks (`fetch().then(...)`, `setTimeout`) triggered a separate re-render for *each* `setState`. React 18+ batches all of them automatically when using `createRoot`.
- **Opting out of batching:** In rare DOM-measurement cases, `flushSync(() => setCount(c => c + 1))` forces an immediate synchronous DOM update.

**Code Example:**  
```tsx
function handleClick() {
  setCount(count + 1);
  console.log(count); // Still logs old value (e.g., 0)!

  // Calling 3x with value: still results in 0 + 1 = 1
  // Calling 3x with updater: queues 0 -> 1 -> 2 -> 3
  setCount((prev) => prev + 1);
  setCount((prev) => prev + 1);
}
```

**Follow-up Questions:**  
- *Q: How do you run logic right after a state update has been rendered?*  
  **A:** Put the logic in a `useEffect` that depends on that state, or compute the next value in a local `const nextCount = count + 1` variable inside the event handler and use `nextCount` directly.
- *Q: Does `useRef` behave the same way?*  
  **A:** No, `ref.current = 5` mutates synchronously and is immediately readable on the next line (without triggering a render).

**Common Mistake:**  
Calling `setState(newVal)` and immediately passing the old state variable to an API call on the next line instead of passing `newVal`.

---

### **Q26. Why does passing a new object or inline function to a `React.memo`-wrapped child component defeat memoization, and what happens if you mutate state directly inside RTK vs `useState`?**
**Difficulty:** Tricky / Follow-up  
**Priority:** Must Know  

**Interview Answer:**  
`React.memo` uses **shallow equality** (`Object.is`) to compare previous and next props. Passing an inline object (`style={{ color: "red" }}`) or inline arrow function (`onClick={() => doSomething(id)}`) creates a **brand-new reference** on every parent render, so `Object.is(prevProp, nextProp)` returns `false` and `React.memo` re-renders anyway—making `React.memo` useless overhead. Fix this with `useMemo` / `useCallback` or moving static objects outside the component. Regarding state mutation: mutating `state` directly in `useState` breaks re-rendering (same reference), whereas mutating `state` inside a Redux Toolkit `createSlice` reducer works safely because **Immer** intercepts mutations on a `Proxy` draft and produces a new immutable reference.

**Detailed Explanation:**  
- **Memoization Trap:** Even if `id` didn't change, `() => handleSelect(id)` allocates a new function object in memory on every render. If `Child` is `React.memo`, either pass `handleSelect` (stabilized with `useCallback`) + `id` separately, or memoize the object prop.
- **RTK vs. `useState` Mutation:** Outside RTK reducers (e.g., inside a component's `useState` or a plain `useReducer` without Immer), `state.items.push(x)` mutates the existing array in memory—`Object.is(prev, next)` is `true`, so React skips the render. Inside RTK's `createSlice`, Immer records the `.push(x)` on a draft and returns a brand-new array reference.

**Code Example:**  
```tsx
// Defeats React.memo:
<MemoizedCard config={{ theme: "dark" }} onSave={() => save(id)} />

// Preserves React.memo:
const CARD_CONFIG = { theme: "dark" }; // Static outside component
// Inside component:
const handleSave = useCallback(() => save(id), [id]);
<MemoizedCard config={CARD_CONFIG} onSave={handleSave} />
```

**Follow-up Questions:**  
- *Q: Does `children` JSX (`<MemoCard><span>Hi</span></MemoCard>`) also break `React.memo`?*  
  **A:** Yes! JSX `<span />` compiles to `_jsx("span", ...)` which returns a new object on every parent render, so `props.children` fails shallow equality unless memoized with `useMemo`.
- *Q: Can you use Immer with `useState` or `useReducer`?*  
  **A:** Yes, via the `use-immer` package (`useImmer`), which brings the same draft-mutation ergonomics to local component state.

**Common Mistake:**  
Wrapping a component in `React.memo` and assuming it never re-renders while still passing inline `{{ ... }}` style/config objects or `() => ...` callbacks from the parent.

---

## Quick Revision Cheat Sheet

- **React Core:** Library (not framework), SPA (single HTML + dynamic JS updates), Declarative UI, Unidirectional data flow (top-down props, bottom-up callbacks).
- **JSX & Fragments:** Transpiled to `_jsx(...)` calls; single root element, `className`/`htmlFor`/`camelCase`; `<>...</>` avoids extra DOM nodes; beware `{0 && <Comp />}` rendering `0`.
- **VDOM, Diffing & Fiber:** Diffs same-type vs different-type elements in $O(n)$; Fiber splits rendering into interruptible **Render Phase** + synchronous **Commit Phase**; `key` must be stable & unique (never `Math.random()`, avoid `index` on dynamic lists).
- **Hooks & Rules:** Top-level only, React functions/custom hooks only (linked-list order on Fiber).
  - `useState`: Asynchronous scheduled updates, automatic batching (React 18/19), immutable updates (`[...arr]`), functional updater `prev => prev + 1` avoids stale closures.
  - `useEffect`: Runs after paint; `[]` = mount (2x in dev `StrictMode`), cleanup prevents memory leaks & race conditions (`AbortController`).
  - `useRef`: `{ current }` persists across renders without triggering re-renders (DOM refs + mutable instance values).
  - `useMemo` (caches value) vs `useCallback` (caches function ref)—don't overuse on trivial ops; pair with `React.memo`.
- **State Architecture (PACE Stack):**
  - **Local UI State:** `useState` / `useReducer`.
  - **Global Client State:** **Redux Toolkit** (`configureStore`, `createSlice` + Immer, typed `useAppSelector`/`useAppDispatch`).
  - **Server State:** **TanStack Query** (`useQuery`, `useMutation`, `queryKey`, `staleTime` = freshness window, `gcTime` = memory retention after unmount, `invalidateQueries` after mutations).
  - **Context API:** Great for low-frequency global values (theme/auth); memoize `value` or split contexts to avoid re-rendering all consumers.
- **API & Error Handling:** Axios instance with request interceptor (JWT `Bearer` header) + response interceptor (`401` single-flight token refresh); Error Boundaries catch render crashes (not async/event errors); parse .NET 9 `ProblemDetails`.
- **Performance & Styling:** `React.lazy` + `Suspense` (code splitting), `React.memo` (shallow prop comparison), `@tanstack/react-virtual` (virtualization). **Tailwind CSS**: utility-first, JIT compiler (no dynamic string interpolation like `` `bg-${c}-500` ``), mobile-first (`sm:`, `md:`, `lg:`).
- **Angular vs React:** Angular = full opinionated framework (DI, RxJS, Signals, built-in router/forms, C#-like structure); React = flexible UI library + composable ecosystem (RTK + TanStack Query + Router + Tailwind).
