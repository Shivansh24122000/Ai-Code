# Category 10: Angular (Traditional & Modern v17–v19+)

> **Target Audience:** .NET Full-Stack Developer (2–3 Years Experience)  
> **Version Baseline:** Modern Angular (v17–v19+: Standalone Components, Signals, `@if`/`@for` control flow, `@defer`, `inject()`, functional guards/interceptors, Zoneless) contrasted with Traditional Angular (`NgModule`, RxJS-heavy patterns, `Zone.js`, `*ngIf`/`*ngFor`) and integrated with ASP.NET Core (.NET 9 / .NET 10 Web API).

---

## Table of Contents

- [Level 1 – Beginner (Q1–Q7)](#level-1--beginner)
- [Level 2 – Intermediate (Q8–Q16)](#level-2--intermediate)
- [Level 3 – Experienced (2–3 Years) (Q17–Q24)](#level-3--experienced-23-years)
- [Level 4 – Tricky and Follow-up Questions (Q25–Q28)](#level-4--tricky-and-follow-up-questions)
- [Quick Revision Cheat Sheet](#quick-revision-cheat-sheet)

---

## Level 1 – Beginner

### **Q1. What is Angular's architecture, and how do Standalone Components differ from NgModules in bootstrapping an application?**

**Difficulty:** Beginner  
**Priority:** Must Know  

**Interview Answer:**  
Angular is a TypeScript-based SPA (Single Page Application) framework built around components, templates, services, and Dependency Injection (DI). Traditionally, Angular used `NgModule` classes (`@NgModule`) to group components, directives, and pipes, and bootstrapped the app via `platformBrowserDynamic().bootstrapModule(AppModule)`. Since Angular 14+ and as the default in Angular 17–19+, Angular uses **Standalone Components** (`standalone: true`, implicit in Angular 19+), where components declare their own `imports` directly and the app boots with `bootstrapApplication(AppComponent, appConfig)`. This removes `NgModule` boilerplate, simplifies lazy loading, and enables better tree-shaking.

**Detailed Explanation:**  
In legacy Angular (v2–v16 default), every component had to belong to an `NgModule` (`AppModule`, `SharedModule`, feature modules). Understanding which module owned a component or re-exported a pipe was a common source of confusion and bloated bundles.

In modern Angular (v17–v19+):
- **Standalone by default:** In Angular 19, `standalone: true` is the default, so you only specify `imports: [CommonModule, RouterOutlet, ...]` inside `@Component`.
- **Bootstrapping:** `main.ts` calls `bootstrapApplication(AppComponent, appConfig)`, where `appConfig` (`ApplicationConfig`) registers providers using functions like `provideRouter(routes)`, `provideHttpClient(withInterceptors([...]))`, and `provideExperimentalZonelessChangeDetection()`.

| Feature | Traditional (`NgModule`) | Modern (Standalone Components) |
| :--- | :--- | :--- |
| **Bootstrapping** | `bootstrapModule(AppModule)` | `bootstrapApplication(AppComponent, appConfig)` |
| **Dependency Declaration** | Declared in `@NgModule({ declarations, imports })` | Declared directly in `@Component({ imports })` |
| **Boilerplate** | High (requires `AppModule`, `SharedModule`, etc.) | Low (no module files needed) |
| **Lazy Loading** | `loadChildren: () => import(...).then(m => m.AdminModule)` | `loadComponent` or `loadChildren` with route arrays |
| **Tree-Shaking** | Harder (entire module often pulled in) | Better (component-level granularity) |
| **Default Status** | Legacy (still supported for backward compatibility) | Default in Angular 17–19+ |

**Practical Example:**  
When migrating a legacy ASP.NET Web Forms portal (such as RSK) to Angular + .NET 10 Web API, using Standalone Components lets each migrated module (e.g., Registration, Verification, Reports) be built and lazy-loaded independently without maintaining a massive `SharedModule`.

**Code Example:**  
```typescript
// Modern Angular (v17–v19+) — main.ts
import { bootstrapApplication } from '@angular/platform-browser';
import { provideRouter } from '@angular/router';
import { provideHttpClient } from '@angular/common/http';
import { AppComponent } from './app/app.component';
import { routes } from './app/app.routes';

bootstrapApplication(AppComponent, {
  providers: [
    provideRouter(routes),
    provideHttpClient()
  ]
}).catch(err => console.error(err));
```

```typescript
// Modern Standalone Component (Angular 19: standalone: true is implicit)
@Component({
  selector: 'app-student-card',
  imports: [DatePipe],
  template: `<p>{{ name() }} - {{ createdAt() | date }}</p>`
})
export class StudentCardComponent { ... }
```

**Follow-up Questions:**  
1. *Can Standalone Components coexist with `NgModule` in the same project?*  
   Yes. A standalone component can import an `NgModule` in its `imports` array, and an `NgModule` can import a standalone component in its `imports` array.
2. *What is `importProvidersFrom()` used for?*  
   It bridges legacy `NgModule.forRoot(...)` libraries into `appConfig.providers` when bootstrapping with `bootstrapApplication`.
3. *Did Angular 19 change the `standalone` flag?*  
   Yes, in Angular 19, `standalone: true` is the default, so you only write `standalone: false` if you explicitly want an `NgModule`-based component.

**Common Mistake:**  
Putting a standalone component inside `@NgModule({ declarations: [...] })`. Standalone components must go in `imports`, never in `declarations`.

---

### **Q2. How do you use Angular CLI (`ng generate`, `ng build`, `environments`) for development and production deployments?**

**Difficulty:** Beginner  
**Priority:** Must Know  

**Interview Answer:**  
The Angular CLI (Command Line Interface) automates scaffolding, building, testing, and bundling. Key commands include `ng new` to create a workspace, `ng generate` (or `ng g`) to scaffold components, services, guards, and pipes, `ng serve` for the local dev server with HMR (Hot Module Replacement), and `ng build` to compile TypeScript and bundle assets using AOT (Ahead-of-Time) compilation. For environment-specific API URLs, we use `environment.ts` and `environment.development.ts` configured via `fileReplacements` in `angular.json`.

**Detailed Explanation:**  
- **Scaffolding:** `ng g c features/students/student-list` creates a standalone component by default in modern Angular. Similarly, `ng g s core/services/auth`, `ng g guard core/guards/auth`, and `ng g interceptor core/interceptors/jwt` generate functional or class-based artifacts.
- **Build System:** Modern Angular (v17+) uses the **esbuild + Vite** application builder (`@angular/build:application`) by default, making `ng serve` and `ng build` dramatically faster than the legacy Webpack builder.
- **Environments:** Angular 15+ removed `environments/` from the default `ng new` template to keep it minimal, but running `ng generate environments` adds `environment.ts` and `environment.development.ts` and wires `fileReplacements` in `angular.json`.

**Practical Example:**  
In a .NET + Angular project, `environment.development.ts` points `apiBaseUrl` to `https://localhost:7001/api`, while `environment.ts` (used during `ng build --configuration production`) points to the production IIS/Azure App Service URL or `/api` when hosted on the same origin.

**Code Example:**  
```bash
# Generate standalone component, service, and environments
ng g c features/dashboard/dashboard
ng g s core/services/api
ng generate environments

# Production build (AOT, minification, tree-shaking, hashing)
ng build --configuration production
```

```json
// angular.json (fileReplacements under configurations.development)
"fileReplacements": [
  {
    "replace": "src/environments/environment.ts",
    "with": "src/environments/environment.development.ts"
  }
]
```

**Follow-up Questions:**  
1. *What is the difference between JIT and AOT compilation?*  
   JIT (Just-in-Time) compiles templates in the browser at runtime; AOT (Ahead-of-Time) compiles templates during `ng build`, catching template errors early and reducing bundle size. AOT is the default in Angular.
2. *What does `ng build --configuration production` do?*  
   It enables AOT, minification, dead-code elimination (tree-shaking), output hashing for cache busting, and budget checks.

**Common Mistake:**  
Hardcoding `https://localhost:5001/api` inside services instead of reading from `environment.apiBaseUrl` or using a relative `/api` path with a proxy.

---

### **Q3. What are Components, Templates, `ViewEncapsulation`, and Content Projection (`ng-content`) in Angular?**

**Difficulty:** Beginner  
**Priority:** Must Know  

**Interview Answer:**  
A Component is the fundamental UI building block in Angular, consisting of a TypeScript class (`@Component`), an HTML template, and scoped CSS/SCSS. `ViewEncapsulation` controls how component styles are scoped—`Emulated` (default, adds unique attributes like `_ngcontent-xyz`), `ShadowDom` (uses native browser Shadow DOM), or `None` (styles leak globally). Content Projection (`<ng-content>`) lets a parent component pass HTML markup into a child component's template, similar to slots in Web Components or `children` in React.

**Detailed Explanation:**  
- **ViewEncapsulation:**
  - `ViewEncapsulation.Emulated` (default): Angular rewrites CSS selectors with unique host attributes so styles don't leak out.
  - `ViewEncapsulation.None`: Styles are added to the global `<head>` and affect the entire app.
  - `ViewEncapsulation.ShadowDom`: Uses native browser Shadow DOM; isolates styles completely.
- **Content Projection (`ng-content`):**
  - **Single-slot:** `<ng-content></ng-content>` renders whatever the parent places inside `<app-card>...</app-card>`.
  - **Multi-slot:** Uses `select` attributes like `<ng-content select="[card-header]"></ng-content>` and `<ng-content select=".card-body"></ng-content>` to place projected content into specific regions.

**Practical Example:**  
Building a reusable `<app-modal>` or `<app-card>` wrapper component for an admin dashboard where the header, body, and footer buttons are projected from different feature pages.

**Code Example:**  
```typescript
@Component({
  selector: 'app-card',
  encapsulation: ViewEncapsulation.Emulated, // default
  template: `
    <div class="card">
      <div class="card-header">
        <ng-content select="[card-title]"></ng-content>
      </div>
      <div class="card-body">
        <ng-content></ng-content> <!-- default slot -->
      </div>
    </div>
  `
})
export class CardComponent {}
```

```html
<!-- Parent Usage -->
<app-card>
  <h3 card-title>Student Details</h3>
  <p>Roll No: 1024</p>
</app-card>
```

**Follow-up Questions:**  
1. *How do you style projected content from inside the child component?*  
   By default, projected content is styled by the parent. To style it from the child, use `::ng-deep` (deprecated but still used carefully) or CSS custom properties, or use `ViewEncapsulation.None`.
2. *What is `@if` / `@ContentChild` used for with `ng-content`?*  
   `contentChild()` / `@ContentChild` lets the child component query a projected element or component reference passed from the parent.

**Common Mistake:**  
Using `ViewEncapsulation.None` on a feature component and accidentally overriding `.btn` or `.table` styles across the entire application.

---

### **Q4. How does Data Binding work in Angular? Explain Interpolation, Property Binding, Event Binding, and Two-way Binding (`[(ngModel)]`).**

**Difficulty:** Beginner  
**Priority:** Must Know  

**Interview Answer:**  
Data binding connects the component's TypeScript state to its HTML template. Angular has four types:
1. **Interpolation (`{{ value }}`)**: One-way from component to DOM, converts values to strings.
2. **Property Binding (`[property]="value"`)**: One-way from component to a DOM/directive property (works for booleans, objects, arrays).
3. **Event Binding (`(event)="handler($event)"`)**: One-way from DOM event to component method.
4. **Two-Way Binding (`[(ngModel)]="prop"` or `model()` signals)**: Combines property and event binding ("banana in a box") to keep UI input and component state synchronized.

**Detailed Explanation:**  
- **Interpolation vs Property Binding:** Use `{{ }}` for text content, and `[disabled]="isDisabled"` for non-string attributes/properties. If you write `disabled="{{ isDisabled }}"`, HTML treats `"false"` as a truthy string and disables the button!
- **Two-Way Binding:** `[(ngModel)]` requires importing `FormsModule`. In Angular 17.2+, `model()` creates a writable signal input that supports two-way binding `[(value)]="mySignal"` without `FormsModule`.

**Practical Example:**  
A search input where `[(ngModel)]="searchText"` binds the input value, `[disabled]="isLoading()"` disables the submit button during an API call, `(click)="onSearch()"` triggers the search, and `{{ totalCount() }}` displays the result count.

**Code Example:**  
```html
<!-- Interpolation -->
<h2>Welcome, {{ userName() }}</h2>

<!-- Property Binding -->
<button [disabled]="isSubmitting()" [class.active]="isActive()">Save</button>

<!-- Event Binding -->
<button (click)="saveForm($event)">Submit</button>

<!-- Two-Way Binding (requires FormsModule) -->
<input [(ngModel)]="searchQuery" placeholder="Search by Roll No" />
```

**Follow-up Questions:**  
1. *What is the difference between `[attr.colspan]` and `[colspan]`?*  
   `[prop]` binds to a DOM element's JavaScript property; `[attr.name]` binds to an HTML attribute (necessary when no corresponding DOM property exists, like `colspan` or `aria-label`).
2. *What does `[(ngModel)]` desugar to?*  
   It desugars to `[ngModel]="prop"` and `(ngModelChange)="prop = $event"`.

**Common Mistake:**  
Using interpolation `disabled="{{ isDisabled }}"` on boolean attributes, which evaluates `"false"` as truthy in HTML. Always use `[disabled]="isDisabled"`.

---

### **Q5. What are the differences between Structural Directives (`*ngIf`/`*ngFor` vs `@if`/`@for`) and Attribute Directives, and how do you create a custom directive?**

**Difficulty:** Beginner  
**Priority:** Must Know  

**Interview Answer:**  
**Structural directives** alter the DOM layout by adding, removing, or repeating elements. Traditionally, Angular used `*ngIf`, `*ngFor`, and `*ngSwitch` (requiring `CommonModule`), whereas modern Angular (v17+) introduces built-in **Control Flow** syntax: `@if`, `@else`, `@for` (with mandatory `track`), and `@switch`, which are faster, require no imports, and have better type narrowing. **Attribute directives** (like `ngClass`, `ngStyle`, or custom directives) modify the appearance or behavior of an existing DOM element without changing DOM structure.

**Detailed Explanation:**  
- **Why `@if` / `@for` replaced `*ngIf` / `*ngFor`:**
  - Built directly into the Angular template compiler—no `CommonModule` import needed.
  - `@for` enforces `track` (e.g., `track item.id`), preventing accidental performance bugs from missing `trackBy`.
  - `@for` supports an `@empty` block natively.
  - `@if` provides clean `@else if` / `@else` blocks without `<ng-template #elseBlock>`.
- **Custom Attribute Directive:** Uses `@Directive({ selector: '[appHighlight]' })`, `ElementRef`, and `@HostListener` (or `host` metadata) to react to events like `mouseenter`.

**Practical Example:**  
A custom `[appHasRole]` structural directive or `[appNumericOnly]` attribute directive on legacy-migrated form inputs to restrict input to digits only.

**Code Example:**  
```html
<!-- Modern Control Flow (Angular 17+) -->
@if (isLoading()) {
  <p>Loading records...</p>
} @else {
  @for (student of students(); track student.id) {
    <div>{{ student.name }}</div>
  } @empty {
    <p>No students found.</p>
  }
}
```

```typescript
// Custom Attribute Directive
@Directive({
  selector: '[appHighlight]'
})
export class HighlightDirective {
  private el = inject(ElementRef);
  appHighlight = input<string>('yellow');

  @HostListener('mouseenter') onMouseEnter() {
    this.el.nativeElement.style.backgroundColor = this.appHighlight();
  }

  @HostListener('mouseleave') onMouseLeave() {
    this.el.nativeElement.style.backgroundColor = '';
  }
}
```

**Follow-up Questions:**  
1. *What does the asterisk (`*`) in `*ngIf` actually mean?*  
   It is syntactic sugar that wraps the host element inside an `<ng-template>` and applies `[ngIf]` to it.
2. *Why is `track` mandatory in `@for`?*  
   Without `track`, Angular cannot identify which items were added, moved, or removed, causing it to destroy and recreate all DOM nodes on array updates.

**Common Mistake:**  
Using `track $index` in `@for` when items are added, removed, or reordered by ID—this breaks component state and animations. Always use a unique identifier like `track item.id`.

---

### **Q6. What are Pipes in Angular? Explain built-in pipes, Pure vs Impure pipes, and the `async` pipe.**

**Difficulty:** Beginner  
**Priority:** Must Know  

**Interview Answer:**  
Pipes transform displayed values directly inside HTML templates (e.g., `{{ amount | currency:'INR' }}`, `{{ createdAt | date:'dd/MM/yyyy' }}`). A **Pure pipe** (default, `pure: true`) only re-executes when its input value or object reference changes. An **Impure pipe** (`pure: false`) executes on every change detection cycle, which can hurt performance. The **`async` pipe** automatically subscribes to an `Observable` or `Promise`, renders the latest emitted value, and unsubscribes on component destruction to prevent memory leaks.

**Detailed Explanation:**  
- **Built-in Pipes:** `date`, `currency`, `uppercase`, `lowercase`, `decimal` (`number`), `json`, `slice`, `async`.
- **Pure vs Impure:**
  - If you push an item into an array (`items.push(x)`), a pure pipe won't re-run because the array reference didn't change. Returning a new array (`[...items, x]`) triggers the pure pipe.
  - Impure pipes run on every mouse move or keystroke if `Default` change detection is active—avoid them for heavy filtering/sorting.
- **`async` Pipe:** Works seamlessly with `OnPush` change detection because it calls `markForCheck()` whenever a new value arrives.

**Practical Example:**  
Creating a custom `MaskAadhaarPipe` (pure) to display `XXXX-XXXX-1234` in a citizen/student portal without mutating the underlying DTO.

**Code Example:**  
```typescript
@Pipe({
  name: 'maskId',
  pure: true // default
})
export class MaskIdPipe implements PipeTransform {
  transform(value: string | null | undefined): string {
    if (!value || value.length < 4) return '';
    return 'XXXX-XXXX-' + value.slice(-4);
  }
}
```

```html
<!-- Using custom pipe and async pipe -->
<p>ID: {{ studentId | maskId }}</p>
@if (students$ | async; as list) {
  <p>Total: {{ list.length }}</p>
}
```

**Follow-up Questions:**  
1. *Why should you avoid calling component methods like `{{ formatName(user) }}` in templates and use a Pure Pipe instead?*  
   Template method calls execute on every change detection cycle, whereas pure pipes memoize and only re-run when inputs change.
2. *Do you still need the `async` pipe when using Signals?*  
   No. Signals are read directly as functions (`{{ user() }}`), or you can convert an Observable to a Signal using `toSignal(obs$)`.

**Common Mistake:**  
Writing an impure search/filter pipe (`pure: false`) over a large list, causing sluggish typing and high CPU usage. Filter data in the component/service (or via `computed()` signal) instead.

---

### **Q7. What is the difference between Observables and Promises in Angular?**

**Difficulty:** Beginner  
**Priority:** Must Know  

**Interview Answer:**  
A **Promise** handles a single asynchronous value, starts executing immediately upon creation (eager), and cannot be cancelled. An **Observable** (from RxJS—Reactive Extensions for JavaScript) handles a stream of zero, one, or multiple values over time, is lazy (doesn't execute until `.subscribe()` is called), is cancellable via `unsubscribe()`, and supports powerful operators like `map`, `switchMap`, `debounceTime`, and `retry`.

**Detailed Explanation:**  
Angular's `HttpClient` returns `Observable<T>` rather than `Promise<T>` because:
1. If a user navigates away or types a new search term, `switchMap` or `unsubscribe()` cancels the in-flight HTTP request.
2. You can retry failed requests (`retry(2)`), debounce user input, and compose multiple streams declaratively.
3. If you ever need a Promise (e.g., inside `async/await` in an `APP_INITIALIZER` or guard), RxJS provides `firstValueFrom(obs$)` and `lastValueFrom(obs$)`.

| Feature | Promise | Observable (RxJS) |
| :--- | :--- | :--- |
| **Values Emitted** | Single value (resolve or reject) | 0, 1, or multiple values over time |
| **Execution** | Eager (runs immediately when created) | Lazy (runs only when subscribed) |
| **Cancellable** | No (native Promises cannot be cancelled) | Yes (`subscription.unsubscribe()` / `takeUntilDestroyed()`) |
| **Operators** | `.then()`, `.catch()`, `.finally()` | Rich pipeline (`map`, `filter`, `switchMap`, `retry`, `debounceTime`) |
| **Multicast vs Unicast** | Multicast | Unicast by default (each subscriber gets an independent execution) |

**Practical Example:**  
Using an Observable with `debounceTime(300)` + `distinctUntilChanged()` + `switchMap()` for a live roll-number search box, which would be cumbersome and non-cancellable with raw Promises.

**Code Example:**  
```typescript
import { firstValueFrom } from 'rxjs';

// Observable (lazy, cancellable)
const user$ = this.http.get<UserDto>('/api/users/1');
const sub = user$.subscribe(user => console.log(user));
sub.unsubscribe(); // Cancels the HTTP request if still in flight

// Converting Observable to Promise when async/await is needed
async loadUser(): Promise<UserDto> {
  return await firstValueFrom(this.http.get<UserDto>('/api/users/1'));
}
```

**Follow-up Questions:**  
1. *Why was `toPromise()` deprecated in RxJS 7/8?*  
   `toPromise()` returned `Promise<T | undefined>` and was ambiguous on multi-value streams. It was replaced by `firstValueFrom()` and `lastValueFrom()`.
2. *What happens if an Observable errors out?*  
   The stream terminates and no further values are emitted unless caught with `catchError`.

**Common Mistake:**  
Calling `this.http.post('/api/save', data)` without `.subscribe()` (or `firstValueFrom`), expecting the API call to fire. Because Observables are lazy, no HTTP request is sent until subscribed.

---

## Level 2 – Intermediate

### **Q8. Explain the Angular Component Lifecycle hooks (`ngOnChanges`, `ngOnInit`, `ngAfterViewInit`, `ngOnDestroy`) and modern `DestroyRef` / `takeUntilDestroyed()`.**

**Difficulty:** Intermediate  
**Priority:** Must Know  

**Interview Answer:**  
Angular components follow a predictable lifecycle:
1. `constructor` (DI setup only, inputs are not ready yet).
2. `ngOnChanges` (runs whenever `@Input()` properties change; receives `SimpleChanges`).
3. `ngOnInit` (runs once after first `ngOnChanges`; best for initial API calls and setup).
4. `ngAfterViewInit` (runs once after the component's template and `@ViewChild` elements are rendered; best for DOM/chart initialization).
5. `ngOnDestroy` (runs just before the component is destroyed; used for cleanup).

In modern Angular (v16+), `DestroyRef` and `takeUntilDestroyed()` replace verbose `ngOnDestroy` + `Subject` boilerplate for unsubscribing from RxJS streams.

**Detailed Explanation:**  
- **Order of execution:** `constructor` -> `ngOnChanges` -> `ngOnInit` -> `ngDoCheck` -> `ngAfterContentInit` -> `ngAfterContentChecked` -> `ngAfterViewInit` -> `ngAfterViewChecked` -> `ngOnDestroy`.
- **Modern `DestroyRef`:** You can inject `DestroyRef` and register `destroyRef.onDestroy(() => ...)` even inside a helper function or service, not just a component class!
- **`takeUntilDestroyed()`:** When called inside an injection context (field initializer or constructor), it automatically binds to `DestroyRef`. Outside the constructor (e.g., in `ngOnInit`), pass `this.destroyRef`.

**Practical Example:**  
Initializing a Chart.js canvas in `ngAfterViewInit` (when the `<canvas>` element exists in the DOM) and auto-unsubscribing from a polling Observable using `takeUntilDestroyed()`.

**Code Example:**  
```typescript
@Component({ selector: 'app-report', template: `<canvas #chart></canvas>` })
export class ReportComponent implements OnInit, AfterViewInit {
  private destroyRef = inject(DestroyRef);
  private dataService = inject(DataService);
  chartCanvas = viewChild<ElementRef>('chart');

  ngOnInit(): void {
    this.dataService.getStats$()
      .pipe(takeUntilDestroyed(this.destroyRef))
      .subscribe(stats => console.log(stats));
  }

  ngAfterViewInit(): void {
    // Safe to access DOM elements here
    console.log(this.chartCanvas()?.nativeElement);
  }
}
```

**Follow-up Questions:**  
1. *Why shouldn't you make HTTP calls in the `constructor`?*  
   The constructor should only initialize DI dependencies; `@Input()` values are still `undefined` in the constructor, and keeping it lightweight makes unit testing easier.
2. *Do Signal `input()` properties trigger `ngOnChanges`?*  
   Yes, Signal inputs still trigger `ngOnChanges` for backward compatibility, though using `computed()` or `effect()` is the idiomatic Signal approach.

**Common Mistake:**  
Accessing `@ViewChild` elements inside `ngOnInit()` where they are still `undefined` (unless `static: true` is set for non-structural elements). Always use `ngAfterViewInit()`.

---

### **Q9. How does Parent-Child communication work in Angular (`@Input`/`@Output`, Signal `input()`/`output()`, `viewChild()`, and shared services)?**

**Difficulty:** Intermediate  
**Priority:** Must Know  

**Interview Answer:**  
Angular supports four main communication patterns:
1. **Parent to Child:** Traditional `@Input() item!: Item;` or modern Signal `item = input.required<Item>();`.
2. **Child to Parent:** Traditional `@Output() saved = new EventEmitter<void>();` or modern `saved = output<void>();` (or `model()` for two-way binding).
3. **Parent calling Child directly:** `viewChild(ChildComponent)` (Signal query) or `@ViewChild(ChildComponent)` to invoke child methods or read properties.
4. **Unrelated / Sibling Components:** A shared Injectable service holding a Signal or `BehaviorSubject`.

**Detailed Explanation:**  
Modern Signal-based `input()` and `output()` (Angular 17.1+ / 17.3+) provide compile-time type safety for required inputs (`input.required<string>()`) and eliminate the need for `ngOnChanges` because `computed()` reacts automatically to input changes.

**Practical Example:**  
A parent `StudentListComponent` passes a `student` object down via `input.required<Student>()` to `StudentRowComponent`, and `StudentRowComponent` emits `(deleted)="onDelete($event)"` back up when the user clicks Delete.

**Code Example:**  
```typescript
// Child Component (Modern Angular 17.3+)
@Component({
  selector: 'app-student-row',
  template: `
    <span>{{ student().name }}</span>
    <button (click)="deleted.emit(student().id)">Delete</button>
  `
})
export class StudentRowComponent {
  student = input.required<StudentDto>();
  deleted = output<number>();
}
```

```html
<!-- Parent Template -->
<app-student-row [student]="s" (deleted)="handleDelete($event)" />
```

**Follow-up Questions:**  
1. *What is the difference between `output()` and `@Output() EventEmitter`?*  
   `output()` does not extend RxJS `Subject` (lighter weight, no `.complete()` or `.pipe()`), making it cleaner and safer for component events.
2. *When should you use `viewChild()` vs `@Input()`?*  
   Prefer `@Input()`/`input()` for data flow. Use `viewChild()` only when the parent needs imperative access to a child's DOM element or method (e.g., `child.resetForm()`).

**Common Mistake:**  
Mutating an `@Input()` object directly inside the child component, which causes unexpected side effects in the parent and breaks `OnPush` change detection.

---

### **Q10. How do Services and Dependency Injection (DI) work in Angular? Explain hierarchical injectors, `providedIn: 'root'`, and the `inject()` function.**

**Difficulty:** Intermediate  
**Priority:** Must Know  

**Interview Answer:**  
Dependency Injection (DI) is a design pattern where Angular's injector creates and supplies service instances rather than components instantiating them with `new`. Marking a service with `@Injectable({ providedIn: 'root' })` registers it in the root injector as an application-wide singleton and enables tree-shaking (unused services are excluded from the bundle). Angular has a **hierarchical injector tree** (Environment/Root Injector -> Route Injector -> Element/Component Injector). In modern Angular, the `inject()` function replaces constructor injection, enabling cleaner inheritance and reusable functional utilities.

**Detailed Explanation:**  
- **Resolution Order:** When a component requests a service, Angular checks the component's own `providers` array first, then walks up parent component injectors, then route injectors, and finally the root injector.
- **`inject()` Function:** Must be called inside an **injection context** (field initializer, constructor, or `runInInjectionContext`). It allows you to write composable functions like `useAuth()` or functional guards/interceptors without constructors.

**Practical Example:**  
A `NotificationService` provided in `'root'` shares toast notifications globally, while a `FormWizardStateService` provided in a parent `WizardComponent`'s `providers` array creates a fresh isolated instance for each wizard dialog.

**Code Example:**  
```typescript
@Injectable({ providedIn: 'root' })
export class StudentApiService {
  private http = inject(HttpClient);
  private baseUrl = `${environment.apiBaseUrl}/students`;

  getAll(): Observable<StudentDto[]> {
    return this.http.get<StudentDto[]>(this.baseUrl);
  }
}

// Component using inject()
@Component({ ... })
export class StudentListComponent {
  private studentApi = inject(StudentApiService);
}
```

**Follow-up Questions:**  
1. *What are `@Optional()`, `@Self()`, `@SkipSelf()`, and `@Host()` (or `{ optional: true, self: true }` in `inject()`)?*  
   They are resolution modifiers: `optional` prevents `NullInjectorError` if missing; `self` checks only the current injector; `skipSelf` starts searching from the parent injector.
2. *What is an `InjectionToken`?*  
   A token used to inject non-class dependencies (like configuration objects, `API_URL` strings, or `localStorage`) into DI.

**Common Mistake:**  
Adding a service to a component's `providers: [MyService]` array when you intended it to be a global singleton—this creates a brand new instance for every instance of that component.

---

### **Q11. What are Angular Signals (`signal`, `computed`, `effect`, `input()`, `output()`), and when should you use Signals vs RxJS?**

**Difficulty:** Intermediate  
**Priority:** Must Know  

**Interview Answer:**  
**Signals** (introduced in Angular 16, stabilized in 17–19) are synchronous, fine-grained reactive primitives that wrap a value and notify consumers when it changes:
- `signal(initialValue)`: Writable state (`.set()`, `.update()`).
- `computed(() => ...)`: Derived, memoized, read-only state that automatically tracks dependencies.
- `effect(() => ...)`: Runs side effects (logging, `localStorage` sync) when tracked signals change.

Use **Signals** for synchronous UI state (counters, selected tabs, derived totals, form visibility) and **RxJS** for asynchronous event streams (HTTP requests, WebSockets, `debounceTime`, complex race-condition cancellation like `switchMap`).

**Detailed Explanation:**  
Signals and RxJS complement each other via `@angular/core/rxjs-interop`:
- `toSignal(obs$, { initialValue: [] })`: Converts an Observable into a read-only Signal (auto-unsubscribes!).
- `toObservable(mySignal)`: Converts a Signal into an Observable when you need RxJS operators like `debounceTime` or `switchMap`.

| Feature | Signals | RxJS Observables |
| :--- | :--- | :--- |
| **Nature** | Synchronous state container (always has a current value) | Asynchronous stream of events over time |
| **Subscription** | No manual subscribe/unsubscribe needed | Requires `.subscribe()` and cleanup (`takeUntilDestroyed`) |
| **Derived State** | `computed()` (automatic dependency tracking, memoized) | `combineLatest` + `map` |
| **Best For** | Component/app state, template rendering, Zoneless CD | HTTP calls, WebSockets, debouncing, `switchMap` |
| **Glitch-Free** | Yes (lazy evaluation, avoids diamond problem) | Can emit intermediate states without careful operators |

**Practical Example:**  
Fetching a list of fees from a .NET Web API with RxJS (`HttpClient`), converting it with `toSignal()`, and calculating the total payable amount using `computed()`.

**Code Example:**  
```typescript
@Component({
  selector: 'app-fee-summary',
  template: `
    <p>Items: {{ items().length }}</p>
    <p>Total Fee: ₹{{ totalFee() }}</p>
    <button (click)="addLateFee()">Add Late Fee</button>
  `
})
export class FeeSummaryComponent {
  private feeService = inject(FeeService);

  // RxJS -> Signal (auto-unsubscribes!)
  items = toSignal(this.feeService.getFees$(), { initialValue: [] as FeeItem[] });
  lateFee = signal(0);

  // Derived, memoized state
  totalFee = computed(() =>
    this.items().reduce((sum, item) => sum + item.amount, 0) + this.lateFee()
  );

  constructor() {
    effect(() => console.log('Total updated:', this.totalFee()));
  }

  addLateFee() {
    this.lateFee.update(v => v + 100);
  }
}
```

**Follow-up Questions:**  
1. *What is `linkedSignal()` in Angular 19?*  
   A writable signal whose value automatically resets based on another source signal (e.g., resetting `selectedCity` when `selectedCountry` changes, while still allowing the user to change `selectedCity`).
2. *Does `computed()` re-run if you read it multiple times in the template without its dependencies changing?*  
   No, `computed()` is memoized and only recalculates when its tracked signals change.

**Common Mistake:**  
Trying to replace `HttpClient` or debounced search inputs with pure Signals instead of keeping RxJS for async pipelines and converting the result with `toSignal()`.

---

### **Q12. Compare `Subject`, `BehaviorSubject`, and `ReplaySubject` in RxJS with real-world use cases.**

**Difficulty:** Intermediate  
**Priority:** Must Know  

**Interview Answer:**  
All three are multicast RxJS Subjects (acting as both `Observable` and `Observer`):
- **`Subject`:** Has no initial value and does not replay past values. New subscribers only receive values emitted *after* they subscribe (e.g., an event bus or `destroy$` notifier).
- **`BehaviorSubject`:** Requires an initial value and stores the **latest** value. New subscribers immediately receive the current value upon subscribing (e.g., current logged-in user, loading state).
- **`ReplaySubject(n)`:** Has no initial value requirement, buffers the last `n` emitted values, and replays them to any new subscriber (e.g., caching recent notifications or API responses).

**Detailed Explanation:**  
- `BehaviorSubject` exposes `.getValue()` (or `.value`) for synchronous reads, though subscribing via `async` pipe or `toSignal()` is preferred.
- Always expose `.asObservable()` publicly from services so external components cannot accidentally call `.next()` and corrupt state.

**Practical Example:**  
In an `AuthService`, storing `currentUserSubject = new BehaviorSubject<UserDto | null>(null)` ensures that any component loading later (like a navbar or profile page) immediately gets the current user.

**Code Example:**  
```typescript
@Injectable({ providedIn: 'root' })
export class AuthStateService {
  // BehaviorSubject: holds latest user state
  private userSubject = new BehaviorSubject<UserDto | null>(null);
  user$ = this.userSubject.asObservable();

  // ReplaySubject(3): keeps last 3 audit log messages
  private auditSubject = new ReplaySubject<string>(3);
  auditLogs$ = this.auditSubject.asObservable();

  setUser(user: UserDto | null) {
    this.userSubject.next(user);
    if (user) this.auditSubject.next(`Logged in: ${user.email}`);
  }
}
```

**Follow-up Questions:**  
1. *What is `AsyncSubject`?*  
   A Subject that only emits the *last* value, and only when `.complete()` is called.
2. *Why use `asObservable()`?*  
   To enforce encapsulation—consumers can subscribe to `user$`, but only the service can call `userSubject.next(...)`.

**Common Mistake:**  
Using a plain `Subject` for `currentUser$`—if the `NavbarComponent` subscribes after the login call already emitted `user`, it misses the emission and stays stuck showing "Login".

---

### **Q13. Compare `switchMap`, `mergeMap`, `concatMap`, and `exhaustMap` in RxJS.**

**Difficulty:** Intermediate  
**Priority:** Must Know  

**Interview Answer:**  
These four are RxJS higher-order mapping (flattening) operators used when an outer Observable emits a value that triggers an inner Observable (like an HTTP call):
- **`switchMap`:** Cancels the previous in-flight inner Observable when a new value arrives (best for live search / typeahead).
- **`mergeMap`:** Runs all inner Observables concurrently in parallel without cancelling (best for independent parallel deletes or uploads).
- **`concatMap`:** Queues inner Observables and runs them sequentially in strict order (best for ordered writes/saves).
- **`exhaustMap`:** Ignores new outer emissions while an inner Observable is still running (best for preventing double-click form submissions or duplicate login requests).

| Operator | Concurrency Behavior | Cancellation | Ideal Use Case |
| :--- | :--- | :--- | :--- |
| **`switchMap`** | Latest only | Cancels previous inner observable | Typeahead search, route param changes |
| **`mergeMap`** | Parallel (all run at once) | None | Bulk delete, independent parallel requests |
| **`concatMap`** | Sequential (FIFO queue) | None | Ordered multi-step saves, sequential animations |
| **`exhaustMap`** | Ignores new until current finishes | Ignores new outer emissions | Login button, payment/form submit (anti-double-click) |

**Practical Example:**  
Using `switchMap` on a search `FormControl.valueChanges` so typing `"abc"` cancels the `"a"` and `"ab"` HTTP requests to the .NET API, preventing out-of-order responses.

**Code Example:**  
```typescript
// Live Search: cancel stale requests with switchMap
this.searchControl.valueChanges.pipe(
  debounceTime(300),
  distinctUntilChanged(),
  switchMap(term => this.studentApi.search(term)),
  takeUntilDestroyed()
).subscribe(results => this.students.set(results));

// Login Submit: ignore double-clicks with exhaustMap
this.loginClick$.pipe(
  exhaustMap(() => this.authService.login(this.form.getRawValue()))
).subscribe();
```

**Follow-up Questions:**  
1. *What happens if you use `mergeMap` instead of `switchMap` for a search box?*  
   Race conditions: if the request for `"a"` takes longer than `"ab"`, `"a"`'s results will overwrite `"ab"`'s results in the UI.
2. *What is the legacy name for `mergeMap`?*  
   `flatMap` (deprecated alias).

**Common Mistake:**  
Nesting `.subscribe()` inside another `.subscribe()` instead of using `switchMap` or `concatMap`, which leads to callback hell and uncancelled subscriptions.

---

### **Q14. Compare Reactive Forms and Template-Driven Forms. How do you use `FormGroup`, `FormBuilder`, and custom validators?**

**Difficulty:** Intermediate  
**Priority:** Must Know  

**Interview Answer:**  
**Template-Driven Forms** (`FormsModule`, `[(ngModel)]`) define validation and structure in HTML and are best for simple forms like a single search box. **Reactive Forms** (`ReactiveFormsModule`, `FormGroup`, `FormControl`, `FormBuilder`) define the form model explicitly in TypeScript, making them synchronous, immutable-friendly, easier to unit test, and ideal for complex enterprise forms with dynamic fields, cross-field validation, and `valueChanges` streams.

| Feature | Template-Driven Forms | Reactive Forms |
| :--- | :--- | :--- |
| **Module** | `FormsModule` | `ReactiveFormsModule` |
| **Form Model** | Implicit (created by directives in HTML) | Explicit (`FormGroup` / `FormControl` in TS) |
| **Data Flow** | Asynchronous (`ngModel`) | Synchronous |
| **Validation** | HTML attributes (`required`, `minlength`) | Functions (`Validators.required`, custom `ValidatorFn`) |
| **Unit Testing** | Harder (requires DOM / TestBed) | Easy (pure TypeScript testing) |
| **Best For** | Simple login/search forms | Complex multi-step, dynamic (`FormArray`) forms |

**Practical Example:**  
A student registration form using `NonNullableFormBuilder` (`inject(NonNullableFormBuilder)`) with typed controls and a custom cross-field validator ensuring `confirmPassword` matches `password`.

**Code Example:**  
```typescript
// Custom cross-field validator
export function passwordMatchValidator(control: AbstractControl): ValidationErrors | null {
  const password = control.get('password')?.value;
  const confirm = control.get('confirmPassword')?.value;
  return password && confirm && password !== confirm ? { passwordMismatch: true } : null;
}

@Component({
  selector: 'app-register',
  imports: [ReactiveFormsModule],
  template: `
    <form [formGroup]="form" (ngSubmit)="onSubmit()">
      <input formControlName="email" />
      <input formControlName="password" type="password" />
      <input formControlName="confirmPassword" type="password" />
      @if (form.hasError('passwordMismatch') && form.touched) {
        <span>Passwords do not match</span>
      }
      <button [disabled]="form.invalid">Register</button>
    </form>
  `
})
export class RegisterComponent {
  private fb = inject(NonNullableFormBuilder);

  form = this.fb.group({
    email: ['', [Validators.required, Validators.email]],
    password: ['', [Validators.required, Validators.minLength(8)]],
    confirmPassword: ['', Validators.required]
  }, { validators: passwordMatchValidator });

  onSubmit() {
    if (this.form.valid) {
      console.log(this.form.getRawValue());
    }
  }
}
```

**Follow-up Questions:**  
1. *What is the difference between `form.value` and `form.getRawValue()`?*  
   `form.value` omits disabled controls; `form.getRawValue()` includes all controls, even disabled ones.
2. *What is `NonNullableFormBuilder`?*  
   Introduced in Angular 14 Typed Forms, calling `form.reset()` resets controls back to their initial value (e.g., `''`) instead of `null`.

**Common Mistake:**  
Mixing `[(ngModel)]` with `formControlName` on the same input element, which Angular deprecates/forbids.

---

### **Q15. How do Routing and Route Guards (`CanActivate`, `CanDeactivate`, functional guards) work in modern Angular?**

**Difficulty:** Intermediate  
**Priority:** Must Know  

**Interview Answer:**  
Angular's `Router` maps URLs to components using `Routes` and `<router-outlet>`. **Route Guards** control navigation: `CanActivateFn` checks if a user can enter a route (e.g., checking JWT auth or role), and `CanDeactivateFn` checks if a user can leave a route (e.g., warning about unsaved form changes). Modern Angular (v15+) prefers **functional guards** (`CanActivateFn`, `CanDeactivateFn`) using `inject()` over legacy class-based `@Injectable()` guards implementing `CanActivate`.

**Detailed Explanation:**  
- Returning `true` allows navigation; returning `false` cancels it; returning a `UrlTree` (via `router.createUrlTree(['/login'])`) cleanly redirects without race conditions.
- Other functional guards include `CanMatchFn` (controls whether a route even matches—useful for feature flags or role-based route switching) and `ResolveFn` (pre-fetches data before activating a route).

**Practical Example:**  
Protecting an `/admin` route with `authGuard` (`CanActivateFn`) and protecting a multi-page RSK data-entry form with `unsavedChangesGuard` (`CanDeactivateFn`).

**Code Example:**  
```typescript
// Functional CanActivate Guard
export const authGuard: CanActivateFn = (route, state) => {
  const auth = inject(AuthService);
  const router = inject(Router);

  if (auth.isAuthenticated()) {
    return true;
  }
  return router.createUrlTree(['/login'], { queryParams: { returnUrl: state.url } });
};

// Functional CanDeactivate Guard
export interface HasUnsavedChanges {
  hasUnsavedChanges(): boolean;
}

export const unsavedChangesGuard: CanDeactivateFn<HasUnsavedChanges> = (component) => {
  return component.hasUnsavedChanges()
    ? confirm('You have unsaved changes. Leave anyway?')
    : true;
};

// app.routes.ts
export const routes: Routes = [
  {
    path: 'application-form',
    canActivate: [authGuard],
    canDeactivate: [unsavedChangesGuard],
    loadComponent: () => import('./app-form/app-form.component').then(m => m.AppFormComponent)
  }
];
```

**Follow-up Questions:**  
1. *What is the difference between `CanActivate` and `CanMatch`?*  
   `CanActivate` runs after a route matches and blocks activation; `CanMatch` prevents the route from matching at all (and skips lazy-loading its JS bundle if it returns `false`).
2. *How do you read route parameters in modern Angular?*  
   Either via `ActivatedRoute.paramMap` or by enabling `withComponentInputBinding()` in `provideRouter(routes, withComponentInputBinding())`, which binds route params directly to component `input()`!

**Common Mistake:**  
Calling `router.navigate(['/login'])` and returning `false` inside a guard instead of returning `router.createUrlTree(['/login'])`. Returning `UrlTree` is atomic and avoids navigation cancellation conflicts.

---

### **Q16. How do Lazy Loading (`loadComponent`, `loadChildren`) and `@defer` blocks improve initial load performance?**

**Difficulty:** Intermediate  
**Priority:** Must Know  

**Interview Answer:**  
**Lazy loading** splits the application into smaller JavaScript chunks that are downloaded only when the user navigates to a specific route. In standalone Angular, `loadComponent` lazy-loads a single component, while `loadChildren` lazy-loads an entire child route array. **`@defer` blocks** (Angular 17+) take this further by lazy-loading heavy components *inside* a template (e.g., charts, rich-text editors) based on triggers like `on viewport`, `on interaction`, or `on idle`.

**Detailed Explanation:**  
- **Route-level lazy loading:** Keeps the initial `main.js` bundle small, improving FCP (First Contentful Paint) and TTI (Time to Interactive).
- **Template-level `@defer`:** Even on a loaded route, a heavy dashboard widget below the fold doesn't need to be in the route's bundle. `@defer (on viewport)` downloads its chunk only when the user scrolls to it, while showing `@placeholder` or `@loading` in the meantime.

**Practical Example:**  
Lazy-loading the `/reports` section via `loadChildren` and deferring a heavy PDF preview or analytics chart component with `@defer (on interaction)`.

**Code Example:**  
```typescript
// app.routes.ts
export const routes: Routes = [
  {
    path: 'reports',
    loadChildren: () => import('./features/reports/reports.routes').then(m => m.REPORTS_ROUTES)
  },
  {
    path: 'profile',
    loadComponent: () => import('./features/profile/profile.component').then(m => m.ProfileComponent)
  }
];
```

```html
<!-- Template-level lazy loading with @defer -->
@defer (on viewport) {
  <app-heavy-analytics-chart [data]="chartData()" />
} @placeholder {
  <div class="skeleton">Scroll down to load chart...</div>
} @loading (minimum 300ms) {
  <p>Loading chart...</p>
} @error {
  <p>Failed to load chart.</p>
}
```

**Follow-up Questions:**  
1. *What makes a component eligible to be lazy-loaded by `@defer`?*  
   It must be a standalone component and must not be eagerly referenced elsewhere in the same template or component code.
2. *What is `PreloadAllModules`?*  
   A router preloading strategy (`withPreloading(PreloadAllModules)`) that loads lazy routes in the background after the initial app boots.

**Common Mistake:**  
Importing a lazy-loaded component directly in `app.component.ts` or another eager component's `imports` array—this pulls it back into the main bundle and defeats lazy loading.

---

## Level 3 – Experienced (2–3 Years)

### **Q17. How do `HttpClient` and functional `HttpInterceptorFn` work for attaching JWT tokens and handling Refresh Token rotation?**

**Difficulty:** Experienced (2–3 Years)  
**Priority:** Must Know  

**Interview Answer:**  
`HttpClient` executes HTTP requests returning Observables, and `HttpInterceptorFn` (modern functional interceptors registered via `provideHttpClient(withInterceptors([authInterceptor]))`) intercepts outgoing requests and incoming responses. To attach a JWT (JSON Web Token), the interceptor clones the immutable `HttpRequest` and adds `Authorization: Bearer <token>`. For **Refresh Token handling**, if the API returns `401 Unauthorized`, the interceptor catches it with `catchError`, queues concurrent requests using a `BehaviorSubject` + `filter` + `take(1)` so only *one* refresh call is sent, updates the token, and retries the failed request.

**Detailed Explanation:**  
- **Why clone?** `HttpRequest` is immutable; `req.clone({ setHeaders: { Authorization: ... } })` creates a modified copy.
- **Concurrency trap:** If 5 API calls fire simultaneously when the JWT expires, all 5 return `401`. Without a `isRefreshing` flag and a `BehaviorSubject<string | null>(null)`, the app would fire 5 simultaneous `/refresh-token` calls, causing token rotation failures on the .NET backend.

**Practical Example:**  
Integrating an Angular SPA with an ASP.NET Core (.NET 10) Web API using short-lived JWT access tokens and HttpOnly/rotated refresh tokens.

**Code Example:**  
```typescript
let isRefreshing = false;
const refreshTokenSubject = new BehaviorSubject<string | null>(null);

export const authInterceptor: HttpInterceptorFn = (req, next) => {
  const auth = inject(AuthService);
  const token = auth.getAccessToken();

  const authReq = token
    ? req.clone({ setHeaders: { Authorization: `Bearer ${token}` } })
    : req;

  return next(authReq).pipe(
    catchError((error: HttpErrorResponse) => {
      if (error.status === 401 && !req.url.includes('/auth/refresh')) {
        return handle401Error(authReq, next, auth);
      }
      return throwError(() => error);
    })
  );
};

function handle401Error(
  req: HttpRequest<unknown>,
  next: HttpHandlerFn,
  auth: AuthService
): Observable<HttpEvent<unknown>> {
  if (!isRefreshing) {
    isRefreshing = true;
    refreshTokenSubject.next(null);

    return auth.refreshToken().pipe(
      switchMap(res => {
        isRefreshing = false;
        refreshTokenSubject.next(res.accessToken);
        return next(req.clone({ setHeaders: { Authorization: `Bearer ${res.accessToken}` } }));
      }),
      catchError(err => {
        isRefreshing = false;
        auth.logout();
        return throwError(() => err);
      })
    );
  }

  return refreshTokenSubject.pipe(
    filter(token => token !== null),
    take(1),
    switchMap(token => next(req.clone({ setHeaders: { Authorization: `Bearer ${token}` } })))
  );
}
```

**Follow-up Questions:**  
1. *How do you register functional interceptors in `app.config.ts`?*  
   `provideHttpClient(withInterceptors([authInterceptor, errorInterceptor]))`.
2. *How do you skip an interceptor for public endpoints (like `/auth/login`)?*  
   Check `req.url.includes('/auth/login')` or attach an `HttpContextToken` (e.g., `new HttpContext().set(SKIP_AUTH, true)`).

**Common Mistake:**  
Not excluding `/auth/refresh` from the `401` retry logic, which causes an infinite loop of `401 -> refresh -> 401 -> refresh` when the refresh token itself is expired.

---

### **Q18. How does Change Detection work in Angular (`Default` vs `OnPush`, `Zone.js` vs Signals / Zoneless)?**

**Difficulty:** Experienced (2–3 Years)  
**Priority:** Must Know  

**Interview Answer:**  
Change Detection (CD) is how Angular syncs component state with the DOM.
- **`Default` strategy:** Uses `Zone.js` to monkey-patch async browser APIs (`click`, `setTimeout`, `XHR`). Whenever *any* async event finishes, Angular checks the **entire** component tree from top to bottom.
- **`OnPush` strategy:** Only checks a component and its subtree when: (1) an `@Input()`/`input()` reference changes, (2) an event originates inside the component/children, (3) an `async` pipe emits, or (4) a Signal read in the template updates.
- **Zoneless (Angular 18+ experimental / 19+):** Removes `Zone.js` completely (`provideExperimentalZonelessChangeDetection()`). Signals, `async` pipe, and DOM events notify Angular directly to mark only affected views dirty—cutting bundle size and boosting runtime performance.

**Detailed Explanation:**  
With `OnPush` + Signals, Angular achieves **local change detection**: if a Signal changes inside a leaf component, Angular doesn't need to re-evaluate the entire parent tree. In legacy `Zone.js` apps without `OnPush`, even a `mousemove` listener or `setInterval` could trigger hundreds of unnecessary template checks.

**Practical Example:**  
Setting `changeDetection: ChangeDetectionStrategy.OnPush` on all data-heavy table/grid components in an admin portal so typing in a filter box doesn't re-check unrelated sidebar or header components.

**Code Example:**  
```typescript
@Component({
  selector: 'app-student-table',
  changeDetection: ChangeDetectionStrategy.OnPush,
  template: `
    @for (s of students(); track s.id) {
      <tr><td>{{ s.name }}</td></tr>
    }
  `
})
export class StudentTableComponent {
  students = input.required<StudentDto[]>();
}
```

```typescript
// Zoneless bootstrapping (Angular 18/19)
bootstrapApplication(AppComponent, {
  providers: [
    provideExperimentalZonelessChangeDetection(),
    provideRouter(routes)
  ]
});
```

**Follow-up Questions:**  
1. *How do you manually trigger change detection in `OnPush` when integrating a third-party non-Angular library?*  
   Inject `ChangeDetectorRef` and call `cdr.markForCheck()` (or update a Signal).
2. *What is `ExpressionChangedAfterItHasBeenCheckedError` (`NG0100`)?*  
   In dev mode, Angular runs a second CD pass to verify bindings didn't change during CD. Modifying a parent property inside `ngAfterViewInit` triggers `NG0100`.

**Common Mistake:**  
Mutating an array (`this.items.push(newItem)`) in an `OnPush` component instead of creating a new reference (`this.items = [...this.items, newItem]` or `this.items.update(list => [...list, newItem])`), causing the UI not to update.

---

### **Q19. How do you choose a State Management strategy in Angular: Services + `BehaviorSubject`/Signals vs NgRx?**

**Difficulty:** Experienced (2–3 Years)  
**Priority:** Frequently Asked  

**Interview Answer:**  
State management should match application complexity:
- **Services + Signals / `BehaviorSubject`:** Best for small-to-medium apps or feature-level state. Zero boilerplate, easy to learn, and Signal `computed()` handles derived state cleanly.
- **NgRx SignalStore (`@ngrx/signals`):** A modern, lightweight, Signal-first store for medium-to-large apps—far less boilerplate than classic Redux-style NgRx.
- **NgRx Store (Redux pattern: Actions, Reducers, Effects, Selectors):** Best for large enterprise apps with many teams needing strict unidirectional data flow, time-travel debugging (Redux DevTools), and complex cross-feature state coordination.

**Detailed Explanation:**  
Many teams over-engineer by installing full NgRx Store for simple CRUD apps, ending up with 5 files per feature just to fetch a list. Start with Signal-based services (or `@ngrx/signals`), and adopt full NgRx Store only when multiple unrelated features mutate shared state or require strict auditability.

**Practical Example:**  
Using a Signal-based `CartOrFeeStoreService` for a multi-step RSK fee submission flow, where `selectedServices` is a `signal<ServiceDto[]>([])` and `totalPayable` is `computed(...)`.

**Code Example:**  
```typescript
@Injectable({ providedIn: 'root' })
export class FeeCartService {
  private _items = signal<FeeItem[]>([]);
  readonly items = this._items.asReadonly();
  readonly total = computed(() => this._items().reduce((s, i) => s + i.amount, 0));

  addItem(item: FeeItem) {
    this._items.update(list => [...list, item]);
  }

  clear() {
    this._items.set([]);
  }
}
```

**Follow-up Questions:**  
1. *What is the difference between NgRx Store and NgRx SignalStore?*  
   NgRx Store uses RxJS + Redux (Actions/Reducers/Effects); NgRx SignalStore (`signalStore()`) uses Signals natively with `withState`, `withComputed`, and `withMethods` and minimal boilerplate.
2. *What is TanStack Query (`@tanstack/angular-query-experimental`) used for?*  
   Managing **server state** (caching, background refetching, stale-while-revalidate, pagination) so you don't have to manually store API responses in NgRx.

**Common Mistake:**  
Storing ephemeral UI state (like `isModalOpen` or form input text) in a global NgRx Store instead of keeping it local to the component.

---

### **Q20. How do you implement Global Error Handling (`ErrorHandler`) and HTTP error handling (`catchError` / `retry`) in Angular?**

**Difficulty:** Experienced (2–3 Years)  
**Priority:** Must Know  

**Interview Answer:**  
Angular provides two layers of error handling:
1. **HTTP Layer (`HttpInterceptorFn` + `catchError`):** Catches API errors (`400`, `401`, `403`, `404`, `500`), optionally retries transient `5xx` network failures with `retry({ count: 2, delay: 1000 })`, shows user-friendly toast messages, and rethrows via `throwError(() => err)`.
2. **Global Runtime Layer (`ErrorHandler`):** A custom class implementing `ErrorHandler` registered in `providers: [{ provide: ErrorHandler, useClass: GlobalErrorHandler }]` catches unhandled JavaScript/template exceptions and logs them to a monitoring service (e.g., Application Insights or Sentry).

**Detailed Explanation:**  
- Always separate **user-facing messages** (e.g., "Server is busy, please try again") from **diagnostic logging** (stack traces, correlation IDs).
- Note that `ErrorHandler.handleError()` runs inside Angular's error zone, so if you inject a `ToastService` or `Router` inside it, wrap UI updates in `NgZone.run()` (if using Zone.js) or use Signals.

**Practical Example:**  
Handling ASP.NET Core `ProblemDetails` (`400 Bad Request` validation errors) in an `errorInterceptor` and displaying field/toast errors consistently across the app.

**Code Example:**  
```typescript
// Global ErrorHandler
@Injectable()
export class GlobalErrorHandler implements ErrorHandler {
  private injector = inject(Injector);

  handleError(error: unknown): void {
    const logger = this.injector.get(LoggingService);
    logger.logClientError(error);
    console.error('Unhandled error:', error);
  }
}

// HTTP Error Interceptor
export const errorInterceptor: HttpInterceptorFn = (req, next) => {
  const toast = inject(ToastService);

  return next(req).pipe(
    catchError((err: HttpErrorResponse) => {
      if (err.status === 0) {
        toast.error('Network error. Check your internet connection.');
      } else if (err.status >= 500) {
        toast.error('Server error occurred. Please try again later.');
      }
      return throwError(() => err);
    })
  );
};
```

**Follow-up Questions:**  
1. *Why do you inject `Injector` instead of `HttpClient` directly in `GlobalErrorHandler`?*  
   `ErrorHandler` is instantiated very early during bootstrap; injecting `HttpClient` directly can cause a circular dependency (`NG0200`) with `HttpInterceptor`.
2. *Should you retry `POST` requests automatically with `retry()`?*  
   No, only retry idempotent requests (`GET`, `PUT`, `DELETE`) unless the backend supports idempotency keys, otherwise you risk duplicate records.

**Common Mistake:**  
Swallowing errors inside `catchError(() => of([]))` without logging or notifying the user, making production bugs silent and impossible to diagnose.

---

### **Q21. What are the top Performance Optimization techniques in modern Angular (`track` in `@for`, `OnPush`, lazy loading, `@defer`, `NgOptimizedImage`)?**

**Difficulty:** Experienced (2–3 Years)  
**Priority:** Must Know  

**Interview Answer:**  
Key Angular performance optimizations fall into two buckets:
- **Initial Load / Bundle Size:** Route-level lazy loading (`loadComponent`/`loadChildren`), template-level `@defer` blocks for heavy widgets, `NgOptimizedImage` (`ngSrc` with `priority` for LCP images), and tree-shakeable `providedIn: 'root'` services.
- **Runtime / Rendering:** Using `ChangeDetectionStrategy.OnPush` (and Signals/Zoneless), mandatory unique `track item.id` in `@for` loops (or `trackBy` in `*ngFor`), pure pipes instead of template method calls, and virtual scrolling (`@angular/cdk/scrolling`) for 1,000+ row lists.

**Detailed Explanation:**  
- **Bundle Analysis:** Run `ng build --stats-json` or use `source-map-explorer` / `esbuild` bundle analyzer to spot accidentally bundled heavy libraries (e.g., `moment.js` instead of `date-fns` or native `Intl`).
- **SSR / Hydration (Angular 17–19):** Server-Side Rendering with incremental hydration (`@defer (hydrate on viewport)`) improves SEO and initial paint.

**Practical Example:**  
Optimizing a 5,000-row student result table using server-side pagination from .NET 10 Web API, `OnPush`, and `@for (row of rows(); track row.id)`.

**Code Example:**  
```html
<!-- NgOptimizedImage for LCP hero image + @for with track -->
<img ngSrc="/assets/banner.webp" width="800" height="200" priority alt="Portal Banner" />

@for (row of rows(); track row.id) {
  <tr>
    <td>{{ row.rollNo }}</td>
    <td>{{ row.status | uppercase }}</td>
  </tr>
}
```

**Follow-up Questions:**  
1. *How does `track` improve `@for` performance?*  
   It lets Angular diff by unique ID and reuse existing DOM nodes when items are sorted, inserted, or deleted, rather than destroying and recreating the DOM.
2. *What does `NgOptimizedImage` do automatically?*  
   It enforces `width`/`height` to prevent CLS (Cumulative Layout Shift), lazy-loads offscreen images, and preloads `priority` LCP images.

**Common Mistake:**  
Importing `BrowserAnimationsModule` or large third-party UI libraries eagerly when only one lazy route uses them, or forgetting `track` on unique IDs.

---

### **Q22. How do you integrate Angular with an ASP.NET Core (.NET 10) Web API? Explain CORS, `proxy.conf.json`, JWT/OIDC, and DTOs.**

**Difficulty:** Experienced (2–3 Years)  
**Priority:** Must Know  

**Interview Answer:**  
When integrating Angular (typically on `http://localhost:4200`) with an ASP.NET Core Web API (`https://localhost:7001`):
- **CORS vs Dev Proxy:** In development, you either configure `app.UseCors(...)` on the .NET API allowing `http://localhost:4200`, or use Angular's `proxy.conf.json` so `/api/*` requests are proxied by the Angular dev server to the .NET backend (eliminating CORS in dev and matching same-origin production).
- **Auth (JWT / OIDC):** Angular attaches the JWT Bearer token via `HttpInterceptorFn` (or uses `angular-oauth2-oidc` for OIDC/PKCE). If using HttpOnly cookies, set `withCredentials: true` on requests and `.AllowCredentials()` in .NET CORS (never combine `AllowAnyOrigin()` with `AllowCredentials()`).
- **DTOs (Data Transfer Objects):** Define matching TypeScript `interface` models in Angular for .NET `record` / class DTOs (camelCase JSON by default in `System.Text.Json`).

**Detailed Explanation:**  
ASP.NET Core's `System.Text.Json` serializes C# PascalCase properties (`FirstName`) to camelCase (`firstName`) automatically, which matches TypeScript conventions. Using `openapi-generator` or NSwag against .NET's OpenAPI spec can even auto-generate TypeScript interfaces and Angular services so frontend and backend contracts never drift.

**Practical Example:**  
Using `proxy.conf.json` in `angular.json` during local development of RSK's Angular + .NET 10 Web API migration so all calls use relative `/api/v1/...` paths.

**Code Example:**  
```json
// proxy.conf.json
{
  "/api": {
    "target": "https://localhost:7001",
    "secure": false,
    "changeOrigin": true
  }
}
```

```csharp
// ASP.NET Core (.NET 10) Program.cs CORS setup
builder.Services.AddCors(options =>
{
    options.AddPolicy("AngularClient", policy =>
        policy.WithOrigins("http://localhost:4200", "https://portal.example.com")
              .AllowAnyHeader()
              .AllowAnyMethod()
              .AllowCredentials());
});
```

```typescript
// Matching TypeScript DTO for .NET record StudentDto(int Id, string FullName, string RollNo);
export interface StudentDto {
  id: number;
  fullName: string;
  rollNo: string;
}
```

**Follow-up Questions:**  
1. *Why does `AllowAnyOrigin().AllowCredentials()` throw a runtime error in ASP.NET Core?*  
   The CORS specification forbids `Access-Control-Allow-Origin: *` when credentials (cookies/auth headers) are allowed. You must explicitly list origins with `WithOrigins(...)`.
2. *How do you handle `DateTime` / `DateOnly` between .NET and Angular?*  
   .NET serializes them as ISO-8601 strings; Angular receives them as `string` in JSON and formats them with `DatePipe` (or parses them if date math is needed).

**Common Mistake:**  
Hardcoding `https://localhost:7001` in every Angular service instead of using `/api/...` with `proxy.conf.json` or `environment.ts`, causing CORS and deployment headaches.

---

### **Q23. How do you prevent memory leaks in Angular applications?**

**Difficulty:** Experienced (2–3 Years)  
**Priority:** Must Know  

**Interview Answer:**  
Memory leaks in Angular SPAs occur when long-lived subscriptions, timers, or DOM listeners outlive a destroyed component, keeping its reference in memory. The primary defenses are:
1. **`takeUntilDestroyed()`** (modern Angular v16+) or `ngOnDestroy` + `Subject` + `takeUntil(this.destroy$)`.
2. **`async` pipe** or **`toSignal()`**, both of which unsubscribe automatically on destroy.
3. Cleaning up manual `setInterval`, `fromEvent(window, 'resize')`, or third-party chart/map instances inside `DestroyRef.onDestroy()`.

**Detailed Explanation:**  
Note that **finite** Observables like `this.http.get(...)` emit once and complete automatically, so they don't strictly leak memory—though cancelling them with `takeUntilDestroyed()` on navigation is still good practice to avoid stale callbacks running on a destroyed component. **Infinite** Observables (`interval()`, `Router.events`, `Subject`, `fromEvent`, `valueChanges`) *will* leak if not unsubscribed.

**Practical Example:**  
A dashboard component polling live server status every 30 seconds with `interval(30000)`—if not cleaned up with `takeUntilDestroyed()`, navigating away and back spawns duplicate polling timers.

**Code Example:**  
```typescript
@Component({ ... })
export class LiveStatusComponent {
  private destroyRef = inject(DestroyRef);

  constructor() {
    // Auto-unsubscribes when component is destroyed
    interval(30_000).pipe(
      switchMap(() => this.api.getStatus()),
      takeUntilDestroyed()
    ).subscribe(status => this.status.set(status));

    // Manual cleanup via DestroyRef
    const listener = () => console.log('resized');
    window.addEventListener('resize', listener);
    this.destroyRef.onDestroy(() => window.removeEventListener('resize', listener));
  }
}
```

**Follow-up Questions:**  
1. *Do Signal `effect()` blocks need manual cleanup?*  
   No, `effect()` created in an injection context is automatically destroyed when the component/injector is destroyed. (If `effect` registers an `onCleanup` callback, that runs before each re-execution and on destroy.)
2. *How do you detect memory leaks in Angular?*  
   Using Chrome DevTools Memory tab (Heap Snapshots before/after navigating back and forth) to check for detached DOM nodes or retained component instances.

**Common Mistake:**  
Assuming `this.route.queryParams.subscribe(...)` or `form.valueChanges.subscribe(...)` completes on its own—they are infinite streams and must be unsubscribed.

---

### **Q24. How would you migrate a legacy ASP.NET Web Forms page (e.g., an RSK form with `ViewState`, `GridView`, and postbacks) to modern Angular + .NET 10 Web API?**

**Difficulty:** Experienced (2–3 Years)  
**Priority:** Frequently Asked  

**Interview Answer:**  
Migrating from Web Forms to Angular + .NET 10 Web API shifts from stateful server-side rendering (`ViewState` + full/partial postbacks) to a stateless REST API + client-side SPA:
1. **Deconstruct Web Forms code-behind (`.aspx.cs`)** into stateless .NET 10 Web API endpoints returning JSON DTOs (moving SQL/stored-proc logic into Application/Repository layers).
2. **Replace `ViewState` and `Session`** with client-side Angular state (`ReactiveFormsModule` + Signals/Services) and stateless JWT authentication.
3. **Replace `GridView` / `UpdatePanel`** with an Angular standalone component using `@for` (with `track`), server-side pagination/sorting API calls, and `OnPush`.
4. **Migrate incrementally** using a Strangler Fig pattern (e.g., reverse proxy / YARP routing new routes to Angular while legacy `.aspx` pages remain on Web Forms until retired).

**Detailed Explanation:**  
In Web Forms, validation (`RequiredFieldValidator`) ran on both client and server via postbacks, and `UpdatePanel` sent huge `ViewState` payloads over the wire. In the Angular + .NET 10 architecture:
- **Client validation** uses Angular Reactive Forms (`Validators.*`, custom `ValidatorFn`) for instant feedback.
- **Server validation** uses FluentValidation / DataAnnotations in .NET 10 returning `400 Bad Request` (`ValidationProblemDetails`), which Angular maps to form errors.
- **File uploads/downloads** move from `FileUpload` control postbacks to `FormData` + `HttpClient` (`reportProgress: true` for upload bars, `responseType: 'blob'` for PDF downloads).

**Practical Example:**  
In the RSK migration, `[Fill in: specific RSK module/page name you migrated]` moved from an `.aspx` page with `GridView` + `UpdatePanel` postbacks to a lazy-loaded Angular Standalone Component calling paginated .NET 10 REST endpoints.

**Code Example:**  
```typescript
// Downloading a PDF report from .NET 10 Web API in Angular
downloadCertificate(studentId: number) {
  this.http.get(`/api/certificates/${studentId}`, { responseType: 'blob' })
    .pipe(takeUntilDestroyed(this.destroyRef))
    .subscribe(blob => {
      const url = URL.createObjectURL(blob);
      window.open(url, '_blank');
    });
}
```

**Follow-up Questions:**  
1. *How do you share authentication between Web Forms and Angular during a phased migration?*  
   Using a shared reverse proxy (YARP/IIS) with shared authentication cookies/OIDC or issuing a JWT bridge token during transition.
2. *How do you map .NET `ModelState` / `ValidationProblemDetails` errors back to Angular `FormControl`s?*  
   Read `err.error.errors` in `catchError` and call `this.form.get(field)?.setErrors({ serverError: msg })`.

**Common Mistake:**  
Trying to replicate Web Forms `Session` state on the .NET 10 Web API instead of designing stateless REST endpoints with JWT claims and client-side state.

---

## Level 4 – Tricky and Follow-up Questions

### **Q25. Why does `ngOnChanges` not trigger when a property inside an `@Input()` object is mutated, and how do Signal `input()` and `OnPush` behave in this case?**

**Difficulty:** Tricky / Follow-up  
**Priority:** Must Know  

**Interview Answer:**  
`ngOnChanges`, Signal `input()`, and `OnPush` change detection all compare inputs by **object reference** (`Object.is` / `===`), not deep equality. If the parent mutates a nested property (`this.user.name = 'Ali'`) without creating a new object reference, the reference stays the same, so `ngOnChanges` will **not** fire, `computed()` depending on `input()` will **not** recalculate, and an `OnPush` child component will **not** re-render.

**Detailed Explanation:**  
Deep comparison on every change detection cycle would be prohibitively slow. Angular relies on **immutability**: updating state via spread syntax (`this.user = { ...this.user, name: 'Ali' }`) or `signal.update(u => ({ ...u, name: 'Ali' }))` creates a new reference, which immediately triggers `ngOnChanges`, `computed()`, and `OnPush`.

**Practical Example:**  
A parent component updates `student.marks = 95` directly and wonders why the child `ScoreCardComponent` (`OnPush`) still displays `80`.

**Code Example:**  
```typescript
// BAD: Mutates same reference — OnPush / ngOnChanges / Signal input() won't detect it
this.student.marks = 95;

// GOOD: New object reference — triggers OnPush, ngOnChanges, and Signal computed()
this.student.update(s => ({ ...s, marks: 95 }));
```

**Follow-up Questions:**  
1. *What equality function does Angular `signal()` use by default?*  
   `Object.is()`, though you can pass a custom `{ equal: (a, b) => ... }` comparator in `signal(val, { equal })`.
2. *Why did `Default` change detection hide this bug in older Angular apps?*  
   Because `Default` CD re-evaluated every template binding on every async event regardless of whether the reference changed.

**Common Mistake:**  
Mutating arrays with `.push()` / `.splice()` or objects with `obj.prop = val` when using `OnPush` or Signals.

---

### **Q26. What happens if you call `this.http.get(...)` without subscribing, or subscribe twice to the same `HttpClient` Observable?**

**Difficulty:** Tricky / Follow-up  
**Priority:** Must Know  

**Interview Answer:**  
Because `HttpClient` Observables are **cold and unicast**:
1. Calling `this.http.get(...)` **without subscribing** sends **zero** HTTP requests.
2. Subscribing **twice** to the same `obs$` (for example, using `{{ (user$ | async)?.name }}` and `{{ (user$ | async)?.email }}` in the same template) fires **two separate HTTP requests** to the backend!

To share a single HTTP response across multiple subscribers, use `shareReplay(1)` (or bind once with `@if (user$ | async; as user)` or `toSignal(user$)`).

**Detailed Explanation:**  
Each `.subscribe()` on a cold Observable invokes the producer function from scratch. Using `{{ (data$ | async) }}` multiple times in a template is one of the most common accidental N+1 API bugs in Angular.

**Practical Example:**  
Fetching user profile data once and displaying `name`, `role`, and `email` in different parts of the header without firing 3 `GET /api/me` requests.

**Code Example:**  
```typescript
// BAD: Fires 2 HTTP requests!
// <p>{{ (user$ | async)?.name }}</p>
// <p>{{ (user$ | async)?.email }}</p>

// GOOD Option 1: Single async pipe alias
// @if (user$ | async; as user) { <p>{{ user.name }} - {{ user.email }}</p> }

// GOOD Option 2: shareReplay(1) in service or toSignal()
user$ = this.http.get<UserDto>('/api/me').pipe(shareReplay(1));
```

**Follow-up Questions:**  
1. *What is the memory leak risk with `shareReplay(1)`?*  
   By default `shareReplay(1)` has `refCount: false`, meaning it keeps the cached value/subscription alive even after all subscribers unsubscribe. Use `shareReplay({ bufferSize: 1, refCount: true })` if you want it to clean up when no subscribers remain.
2. *Does `toSignal()` also avoid duplicate HTTP calls?*  
   Yes! `toSignal()` subscribes once and exposes a Signal that can be read 100 times in the template with only 1 HTTP request.

**Common Mistake:**  
Using multiple `| async` pipes on the same `HttpClient` Observable in a template without `shareReplay(1)` or `@if (... | async; as data)`.

---

### **Q27. Why does an Angular `effect()` throw `NG0203` or cause an infinite loop when writing to a signal inside it?**

**Difficulty:** Tricky / Follow-up  
**Priority:** Frequently Asked  

**Interview Answer:**  
Two classic `effect()` traps:
1. **`NG0203: effect() can only be used within an injection context`:** Calling `effect()` inside `ngOnInit()` or a click handler throws `NG0203` unless you create it in the constructor/field initializer or pass `{ injector: this.injector }`.
2. **Infinite loop / error when writing signals:** In Angular 17–18, writing to a signal inside `effect()` threw an error by default (requiring `{ allowSignalWrites: true }`). In Angular 19, signal writes in `effect()` are allowed by default, **but** if an `effect()` reads and writes the *same* signal without `untracked()`, it triggers an infinite loop. Usually, if you're updating a signal when another signal changes, you actually want **`computed()`** (or `linkedSignal()`), not `effect()`.

**Detailed Explanation:**  
`effect()` is meant for **side effects** (DOM manipulation, `localStorage.setItem`, analytics), not for deriving state. Deriving state inside `effect()` is an anti-pattern that causes extra change detection cycles.

**Practical Example:**  
Synchronizing a `theme` signal to `localStorage` inside `effect()` in the constructor, while using `computed()` for derived values like `isDarkMode`.

**Code Example:**  
```typescript
@Component({ ... })
export class SettingsComponent {
  private injector = inject(Injector);
  count = signal(0);
  doubleCount = computed(() => this.count() * 2); // Use computed(), NOT effect()!

  constructor() {
    effect(() => {
      // Safe side effect; reading count() without writing to it
      localStorage.setItem('count', String(this.count()));
    });
  }

  initLater() {
    // Pass injector if called outside constructor/field initializer
    effect(() => console.log(this.count()), { injector: this.injector });
  }
}
```

**Follow-up Questions:**  
1. *What does `untracked()` do inside `effect()` or `computed()`?*  
   `untracked(() => this.otherSignal())` reads a signal's current value without registering it as a reactive dependency.
2. *When does `effect()` actually execute?*  
   Asynchronously during change detection (or microtask in zoneless), coalescing multiple synchronous signal updates into a single `effect` run.

**Common Mistake:**  
Using `effect()` to sync two signals (e.g., `effect(() => this.fullName.set(this.first() + this.last()))`) instead of `computed()`.

---

### **Q28. What is the difference between `providedIn: 'root'`, providing a service in a component's `providers` array, and providing it in a lazy-loaded route's `providers` array?**

**Difficulty:** Tricky / Follow-up  
**Priority:** Frequently Asked  

**Interview Answer:**  
- **`providedIn: 'root'`:** Creates **one global singleton** shared across the entire application (including lazy-loaded routes).
- **Component `providers: [MyService]`:** Creates a **new instance per component instance** (and its children), destroyed when that component is destroyed.
- **Route `providers: [MyService]` (in `app.routes.ts`):** Creates **one instance scoped to that route's environment injector** and its child routes—shared across components inside that lazy route, without polluting the global root injector.

**Detailed Explanation:**  
Understanding injector scoping is critical in large apps:
- Putting a stateful service in `providedIn: 'root'` means data persists even after the user leaves a feature route (which can cause stale data bugs if not cleared).
- Putting it in the feature's `route.providers` scopes it to that feature's lifetime/route tree.
- Putting it in a component's `viewProviders` vs `providers`: `viewProviders` makes the service available only to the component's own template, hiding it from `<ng-content>` projected children.

**Practical Example:**  
Scoping a `CheckoutWizardService` to the `/checkout` route's `providers` array so all child steps share state, while keeping `AuthService` in `providedIn: 'root'`.

**Code Example:**  
```typescript
// Scoped to the /admin route and its children
export const routes: Routes = [
  {
    path: 'admin',
    providers: [AdminAuditService],
    loadChildren: () => import('./admin/admin.routes').then(m => m.ADMIN_ROUTES)
  }
];
```

**Follow-up Questions:**  
1. *In legacy `NgModule`, what happened if you provided a service in a lazy-loaded `NgModule`'s `providers` array?*  
   Angular created a child injector for that lazy module, giving it a separate instance—whereas providing it in an *eager* `NgModule` merged it into the root injector! Route-level `providers` in standalone Angular makes this behavior explicit and predictable.
2. *What is `providedIn: 'any'`?*  
   Deprecated in Angular 15; it created one instance for eager modules and separate instances per lazy module.

**Common Mistake:**  
Expecting a service in a lazy route's `providers` array to share state with a component outside that route—they will receive two completely different instances.

---

## Quick Revision Cheat Sheet

- **Modern Angular Defaults (v17–v19+):** Standalone Components (`standalone: true` implicit in v19), `bootstrapApplication()`, `inject()`, `@if`/`@for (track)`/`@switch`, `@defer`, Signals (`signal`, `computed`, `effect`, `input()`, `output()`), Functional Guards (`CanActivateFn`), Functional Interceptors (`HttpInterceptorFn`).
- **Control Flow vs Structural Directives:** Prefer `@if` / `@for (item of items(); track item.id)` over `*ngIf` / `*ngFor` (no `CommonModule` needed, mandatory `track`, `@empty` support).
- **Signals vs RxJS:** Use **Signals** for synchronous UI/derived state (`computed()`); use **RxJS** for async streams, HTTP, debouncing, and cancellation (`switchMap`). Bridge them with `toSignal()` and `toObservable()`.
- **RxJS Flattening Operators:**
  - `switchMap` = cancel previous (search/typeahead)
  - `mergeMap` = parallel (bulk delete)
  - `concatMap` = sequential queue (ordered saves)
  - `exhaustMap` = ignore new while busy (login/submit anti-double-click)
- **Subjects:** `Subject` (no initial, no replay) | `BehaviorSubject` (initial value + latest) | `ReplaySubject(n)` (replays last `n`).
- **Change Detection:** Always use `ChangeDetectionStrategy.OnPush` + immutable updates (or Signals / Zoneless).
- **Memory Leaks:** Use `takeUntilDestroyed()`, `async` pipe, or `toSignal()`. Never leave infinite streams (`interval`, `valueChanges`, `Router.events`) unsubscribed.
- **ASP.NET Core (.NET 10) Integration:** Use `proxy.conf.json` (`/api`) in dev to avoid CORS mismatches; configure `WithOrigins(...).AllowCredentials()` in `.NET` for cookies; attach JWT via `HttpInterceptorFn`; handle `401` refresh token rotation with `isRefreshing` + `BehaviorSubject`; match C# `record` DTOs to TypeScript `interface`s.
