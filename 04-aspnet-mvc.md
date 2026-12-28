# Category 4: ASP.NET MVC — Interview Preparation Guide

> **Target Profile:** .NET Full-Stack Developer (2–3 Years Experience)  
> **Version Baseline:** ASP.NET Core MVC (.NET 9 / .NET 10, C# 13/14) contrasted with legacy ASP.NET MVC 5 (.NET Framework 4.x) and ASP.NET Web Forms.  
> **Focus:** Architecture, Request Life Cycle, Routing, Razor, Model Binding & Validation, Filters, State Management, Security, and Real-World Debugging.

---

## Level 1 – Beginner

---

**Q1. What is the MVC architecture, and how does it achieve Separation of Concerns (SoC) and testability?**

**Difficulty:** Beginner  
**Priority:** Must Know  

**Interview Answer:**  
MVC stands for **Model–View–Controller**, an architectural pattern that divides a web application into three interconnected components: the **Model** (data and business logic), the **View** (UI presentation), and the **Controller** (request handling and flow coordination). By isolating these responsibilities—known as **Separation of Concerns (SoC)**—changes to the UI don't break business logic, and Controllers can be unit-tested independently using mocked services without spinning up a browser or HTTP (Hypertext Transfer Protocol) server.

**Detailed Explanation:**  
In older architectures like ASP.NET Web Forms, UI markup (`.aspx`) and code-behind (`.aspx.cs`) were tightly coupled, making automated unit testing nearly impossible without a live `HttpContext`. MVC solves this by enforcing strict boundaries:
1. **Model:** Represents application state, domain entities, validation rules, and business logic. It knows nothing about how it is rendered.
2. **View:** Renders HTML (HyperText Markup Language) using Razor templates (`.cshtml`). It contains minimal display logic and never queries the database directly.
3. **Controller:** Receives incoming HTTP requests, invokes services/models, selects the appropriate View (or returns JSON/file/redirect), and passes data via strongly typed models.

Because Controllers in ASP.NET Core MVC are plain C# classes with **Dependency Injection (DI)** via constructors, you can instantiate a Controller in xUnit/NUnit, pass a mocked repository (using Moq or NSubstitute), call an action method, and assert the returned `IActionResult` and model.

**Practical Example:**  
In an e-commerce checkout feature, the `OrderController` validates the request and calls `IOrderService.PlaceOrderAsync()`. The `OrderService` (Model/Business layer) calculates taxes and persists to SQL Server via EF Core (Entity Framework Core). Finally, the `OrderConfirmation.cshtml` (View) displays the receipt. A frontend designer can redesign `OrderConfirmation.cshtml` without touching C# business logic.

**Code Example:**  
```csharp
// Controller (Testable via constructor DI)
public class OrdersController(IOrderService orderService) : Controller
{
    [HttpGet]
    public async Task<IActionResult> Details(int id)
    {
        var order = await orderService.GetOrderByIdAsync(id);
        if (order is null) return NotFound();
        return View(order);
    }
}

// Unit Test (xUnit + Moq) — no browser or database required
[Fact]
public async Task Details_ReturnsNotFound_WhenOrderDoesNotExist()
{
    var mockService = new Mock<IOrderService>();
    mockService.Setup(s => s.GetOrderByIdAsync(99)).ReturnsAsync((OrderDto?)null);
    var controller = new OrdersController(mockService.Object);

    var result = await controller.Details(99);

    Assert.IsType<NotFoundResult>(result);
}
```

**Follow-up Questions:**  
1. *Does MVC violate Separation of Concerns if you put EF Core `DbContext` directly in the Controller?*  
   Yes. Injecting `DbContext` directly into Controllers couples web concerns to data access; use a Service/Repository or MediatR/CQRS handler for non-trivial apps.  
2. *How does ASP.NET Core MVC improve testability over MVC 5?*  
   MVC 5 relied on static `HttpContext.Current`, which was hard to mock. ASP.NET Core abstracts `HttpContext` and enforces built-in DI everywhere.  
3. *Can MVC be used for REST APIs as well as server-rendered HTML?*  
   Yes. In ASP.NET Core, MVC and Web API were unified into a single framework (`ControllerBase` for APIs, `Controller` for Views + APIs).

**Common Mistake:**  
Putting business rules, SQL queries, or heavy `if-else` branching inside Razor Views (`.cshtml`) or Controller actions instead of keeping them in the Model/Service layer.

---

**Q2. What are Model, View, and Controller in ASP.NET MVC? Explain their responsibilities.**

**Difficulty:** Beginner  
**Priority:** Must Know  

**Interview Answer:**  
The **Model** holds the data, validation attributes, and business rules; the **View** is the Razor template responsible purely for rendering the UI; and the **Controller** acts as the traffic coordinator that processes user input, interacts with the Model/Services, and returns an `ActionResult` (or `IActionResult` in Core) such as a View or JSON response.

**Detailed Explanation:**  
- **Model:** Includes Domain Entities (mapped to database tables), Data Transfer Objects (DTOs), and ViewModels (tailored for specific Views).
- **View:** Located in `Views/{ControllerName}/{ActionName}.cshtml` or `Views/Shared/`. Razor syntax (`@`) embeds C# expressions into HTML. Views should only contain presentation logic (loops, formatting, conditional visibility).
- **Controller:** Classes inheriting from `Controller` (in `Microsoft.AspNetCore.Mvc` for Core, or `System.Web.Mvc` for MVC 5). Public methods on a Controller are **Action Methods** mapped to URLs via Routing.

**Practical Example:**  
In a user profile page, `ProfileViewModel` (Model) holds `FullName` and `Email`; `ProfileController.Edit()` (Controller) fetches the user and handles form submission; `Edit.cshtml` (View) renders the HTML form bound to `ProfileViewModel`.

**Code Example:**  
```csharp
// Model (ViewModel)
public class ProfileViewModel
{
    [Required, StringLength(100)]
    public string FullName { get; set; } = string.Empty;

    [Required, EmailAddress]
    public string Email { get; set; } = string.Empty;
}

// Controller
public class ProfileController(IUserService userService) : Controller
{
    [HttpGet]
    public async Task<IActionResult> Edit()
    {
        var model = await userService.GetCurrentProfileAsync();
        return View(model); // Renders Views/Profile/Edit.cshtml
    }
}
```

**Follow-up Questions:**  
1. *What is the difference between `Controller` and `ControllerBase` in ASP.NET Core?*  
   `ControllerBase` provides core API features (`Ok()`, `NotFound()`, `BadRequest()`) without View support; `Controller` inherits from `ControllerBase` and adds `View()`, `PartialView()`, `ViewBag`, and `ViewData`.  
2. *Where does ASP.NET MVC search for a View if you call `return View();` without a name?*  
   First in `Views/{Controller}/{Action}.cshtml`, then in `Views/Shared/{Action}.cshtml` (and `Pages/Shared/` in Core).

**Common Mistake:**  
Assuming "Model" in MVC means only EF Core database entities. In practice, Models include ViewModels, DTOs, and domain services.

---

**Q3. What are the key differences between ASP.NET Web Forms and ASP.NET MVC?**

**Difficulty:** Beginner  
**Priority:** Must Know  

**Interview Answer:**  
ASP.NET Web Forms is an older, event-driven, stateful framework (.NET Framework only) that mimics desktop WinForms development using `ViewState` and server controls, which generates heavy HTML and obscures HTTP. ASP.NET MVC is a stateless, pattern-based framework that gives full control over HTML/CSS/JS, supports clean URLs, and enables easy unit testing.

**Detailed Explanation:**  
Web Forms was designed in 2002 to help desktop developers build web apps quickly with drag-and-drop server controls (`<asp:GridView>`), postbacks, and `ViewState` (a hidden base64 field storing control state). However, `ViewState` bloats page size, server controls generate unpredictable client IDs, and the complex Page Life Cycle makes unit testing nearly impossible.

ASP.NET MVC embraces the stateless nature of HTTP:
- **No ViewState:** Smaller payloads and faster page loads.
- **Full HTML Control:** Ideal for modern CSS frameworks (Bootstrap, Tailwind) and JavaScript/AJAX.
- **Clean SEO-friendly URLs:** `/Products/Details/5` instead of `/ProductDetails.aspx?id=5`.

| Feature | ASP.NET Web Forms (Legacy) | ASP.NET MVC (5 / Core) |
| :--- | :--- | :--- |
| **Architecture** | Event-driven, Page Controller (`.aspx` + `.aspx.cs`) | Model–View–Controller (Front Controller via Routing) |
| **State Management** | Heavy `ViewState` hidden field sent on every postback | Stateless; uses HTTP verbs, cookies, or explicit state |
| **HTML & CSS Control** | Low; server controls generate complex, nested HTML & IDs | 100% control over markup; ideal for jQuery/Bootstrap/SPA |
| **Testability** | Very poor (tight coupling to `Page` & `HttpContext.Current`) | High (Controllers are plain classes; DI-friendly) |
| **Routing / URLs** | File-based by default (`.aspx` physical paths) | Route-based (`/Controller/Action/Id`), SEO-friendly |
| **Cross-Platform** | Windows / IIS only (.NET Framework) | Cross-platform on .NET 9/10 (ASP.NET Core MVC) |

**Follow-up Questions:**  
1. *Can a single .NET Framework project host both Web Forms and MVC?*  
   Yes, hybrid ASP.NET applications on .NET Framework 4.x can run Web Forms and MVC side-by-side during legacy migrations.  
2. *What replaced Web Forms for component-based server UI in modern .NET?*  
   **Razor Pages** (for page-focused MVC scenarios) and **Blazor** (for interactive component-based web UI in .NET 8/9/10).

**Common Mistake:**  
Saying "Web Forms is faster because of ViewState." In reality, `ViewState` increases request/response payload size and serialization overhead.

---

**Q4. How does ASP.NET MVC 5 (.NET Framework) differ from ASP.NET Core MVC (.NET 9 / .NET 10)?**

**Difficulty:** Beginner  
**Priority:** Must Know  

**Interview Answer:**  
ASP.NET MVC 5 runs exclusively on Windows/.NET Framework, depends on `System.Web.dll` and IIS (Internet Information Services), and uses `Global.asax` and `Web.config`. ASP.NET Core MVC is a complete cross-platform rewrite running on Kestrel, with built-in Dependency Injection, a unified MVC/Web API pipeline, `Program.cs` middleware configuration, and significantly higher performance.

**Detailed Explanation:**  
In MVC 5, MVC (`System.Web.Mvc`) and Web API (`System.Web.Http`) were two separate frameworks with different base classes (`Controller` vs `ApiController`), different filter interfaces, and different routing tables. Configuration lived in XML (`Web.config`), and DI required third-party packages like Autofac or Unity.

In **ASP.NET Core MVC (.NET 9/10)**:
- **Unified Framework:** `Controller` and `ControllerBase` handle both Views and REST APIs.
- **Built-in DI:** `IServiceCollection` is native; no third-party container needed.
- **Middleware Pipeline:** Replaces `HttpModules` and `HttpHandlers` (`Global.asax`) with lightweight `app.Use...()` delegates in `Program.cs`.
- **Tag Helpers & View Components:** Replace legacy HTML Helpers and `@Html.Action` child actions.
- **Configuration:** JSON-based (`appsettings.json`), environment variables, and User Secrets replace `Web.config`.

| Feature | ASP.NET MVC 5 (.NET Framework 4.x) | ASP.NET Core MVC (.NET 9 / .NET 10) |
| :--- | :--- | :--- |
| **OS & Hosting** | Windows only; tightly coupled to IIS (`System.Web`) | Cross-platform (Windows, Linux, macOS, Docker); Kestrel |
| **Startup & Config** | `Global.asax` + `Web.config` (XML) | `Program.cs` + `appsettings.json` (JSON/Env vars) |
| **Dependency Injection** | Not built-in (needs Autofac/Ninject/Unity) | Built-in (`IServiceCollection` / `IServiceProvider`) |
| **MVC + Web API** | Separate (`Controller` vs `ApiController`) | Unified (`Controller` / `ControllerBase`) |
| **View Enhancements** | HTML Helpers (`@Html.TextBoxFor`) & Child Actions | Tag Helpers (`asp-for`) & View Components |
| **Performance** | Higher memory footprint per request (`System.Web`) | High throughput, low allocation, Native AOT/minimal overhead |

**Follow-up Questions:**  
1. *Where did `BundleConfig.cs` and `FilterConfig.cs` go in ASP.NET Core MVC?*  
   `FilterConfig` is replaced by `builder.Services.AddControllersWithViews(options => options.Filters.Add(...))` in `Program.cs`. Bundling/minification is handled by build tools (Vite/Webpack) or `WebOptimizer`.  
2. *Is `HttpContext.Current` available in ASP.NET Core?*  
   No. You inject `IHttpContextAccessor` (only when truly needed outside Controllers) or access `HttpContext` directly on the `Controller`.

**Common Mistake:**  
Using MVC 5 namespaces (`System.Web.Mvc`) or `JsonRequestBehavior.AllowGet` in ASP.NET Core interviews—Core uses `Microsoft.AspNetCore.Mvc` and does not require `AllowGet`.

---

**Q5. What is Razor syntax in ASP.NET MVC? Explain `@`, `@{}`, and `@model`.**

**Difficulty:** Beginner  
**Priority:** Must Know  

**Interview Answer:**  
Razor is ASP.NET's server-side markup syntax (`.cshtml` files) that lets you embed C# code cleanly inside HTML using the `@` symbol. `@` outputs a C# expression (and automatically HTML-encodes it to prevent XSS), `@{ ... }` defines a multi-line C# code block, and `@model` declares the strongly typed model passed from the Controller to the View.

**Detailed Explanation:**  
- **`@expression`:** Evaluates a C# variable or expression and renders it as HTML-encoded text (e.g., `@Model.Title` safely encodes `<script>` tags into `&lt;script&gt;`). Use `@(...)` for explicit expressions like `@(Model.Price * 1.18m)`.
- **`@{ ... }`:** Executes C# statements (local variables, loops) without directly writing output.
- **`@model TypeName`:** (lowercase `m`) Declares the View's model type at the top of the `.cshtml` file so `@Model` (uppercase `M`) has full IntelliSense and compile-time type checking.
- **`@Html.Raw(...)`:** Renders unencoded HTML—use only for trusted/sanitized content to avoid Cross-Site Scripting (XSS) vulnerabilities.

**Code Example:**  
```cshtml
@model OrderViewModel

@{
    ViewData["Title"] = "Order Summary";
    var tax = Model.Subtotal * 0.18m;
}

<h2>Order #@Model.OrderId</h2>
<p>Customer: @Model.CustomerName</p>
<p>Total (incl. 18% GST): @(Model.Subtotal + tax)</p>

@if (Model.Items.Any())
{
    <ul>
        @foreach (var item in Model.Items)
        {
            <li>@item.ProductName - ₹@item.Price</li>
        }
    </ul>
}
```

**Follow-up Questions:**  
1. *How do you write a literal `@` symbol (like an email address or Twitter handle) in Razor?*  
   Razor automatically detects emails like `user@example.com`, or you can escape `@` with `@@` (e.g., `@@username`).  
2. *What is the difference between `@model` and `@Model`?*  
   `@model` (directive) declares the type of the model; `@Model` (property) accesses the actual model instance passed to the View.

**Common Mistake:**  
Confusing `@model` and `@Model`, or using `@Html.Raw()` on user-submitted strings, which opens an XSS vulnerability.

---

**Q6. What are Action Methods and `ActionResult` in ASP.NET MVC? Explain `ViewResult`, `JsonResult`, `RedirectToAction`, `ContentResult`, and `FileResult`.**

**Difficulty:** Beginner  
**Priority:** Must Know  

**Interview Answer:**  
Action Methods are public non-static methods in a Controller that handle incoming HTTP requests and return an `ActionResult` (or `IActionResult` in ASP.NET Core). `ActionResult` is an abstraction representing what the server sends back—such as an HTML View (`ViewResult`), JSON data (`JsonResult`), a redirect (`RedirectToRouteResult` via `RedirectToAction`), plain text (`ContentResult`), or a downloadable file (`FileResult`).

**Detailed Explanation:**  
Returning `IActionResult` (Core) or `ActionResult` (MVC 5) allows a single action method to return different response types depending on runtime conditions (e.g., returning `View(model)` when validation fails, or `RedirectToAction("Index")` when it succeeds).

Common result types and their helper methods on `Controller`:
1. **`ViewResult` (`return View(...)`):** Renders a `.cshtml` Razor View into HTML (HTTP 200).
2. **`JsonResult` (`return Json(data)`):** Serializes an object to JSON with `application/json` content type (HTTP 200).
3. **`RedirectToRouteResult` (`return RedirectToAction("Index", "Home")`):** Returns HTTP 302 (Found) redirecting the browser to another controller/action.
4. **`ContentResult` (`return Content("OK", "text/plain")`):** Returns raw string content with a specified MIME type.
5. **`FileResult` (`return File(bytes, "application/pdf", "invoice.pdf")`):** Streams binary data, a `Stream`, or a virtual file to the client for download/inline display.

**Code Example:**  
```csharp
public class InvoiceController(IInvoiceService invoiceService) : Controller
{
    public IActionResult Index() => View(); // ViewResult

    public async Task<IActionResult> GetSummary(int id)
    {
        var dto = await invoiceService.GetSummaryAsync(id);
        return dto is null ? NotFound() : Json(dto); // NotFoundResult or JsonResult
    }

    public async Task<IActionResult> DownloadPdf(int id)
    {
        byte[] pdfBytes = await invoiceService.GeneratePdfAsync(id);
        return File(pdfBytes, "application/pdf", $"Invoice_{id}.pdf"); // FileContentResult
    }

    [HttpPost]
    public IActionResult Create(CreateInvoiceVm model)
    {
        if (!ModelState.IsValid) return View(model);
        // Save invoice...
        return RedirectToAction(nameof(Index)); // 302 Redirect
    }
}
```

**Follow-up Questions:**  
1. *How do you prevent a public helper method in a Controller from being exposed as an HTTP endpoint?*  
   Decorate it with `[NonAction]`, or better yet, make it `private` or move it to a service class.  
2. *What is the difference between `RedirectToAction` and `RedirectToActionPermanent`?*  
   `RedirectToAction` returns HTTP `302 Found` (temporary); `RedirectToActionPermanent` returns HTTP `301 Moved Permanently` (cached by browsers/search engines).

**Common Mistake:**  
Returning `View()` directly on a successful `[HttpPost]` form submission instead of `RedirectToAction()`, which causes duplicate form submissions if the user refreshes the browser (violating the **Post-Redirect-Get (PRG)** pattern).

---

## Level 2 – Intermediate

---

**Q7. What is the difference between a Domain Model and a ViewModel? Why shouldn't you pass Domain Models directly to Views?**

**Difficulty:** Intermediate  
**Priority:** Must Know  

**Interview Answer:**  
A **Domain Model** represents core business entities and database schema (often EF Core entities), whereas a **ViewModel** is a purpose-built class tailored for a specific View's UI needs. Passing Domain Models directly to Views causes tight coupling between UI and database schema, exposes sensitive fields (like `PasswordHash` or `IsAdmin`) to **overposting attacks**, and makes it awkward to combine data from multiple entities.

**Detailed Explanation:**  
Real-world Views rarely map 1-to-1 to a single database table. For example, a Registration or Order Checkout page may need fields from `User`, `Address`, and `SelectList` dropdowns—plus UI-specific properties like `ConfirmPassword` or `AcceptTerms` that don't belong in the database.

Using ViewModels provides:
1. **Security:** Only properties explicitly present on the ViewModel can be bound by the Model Binder.
2. **Decoupling:** Renaming a database column or splitting a table doesn't break Razor Views.
3. **Clean Validation:** UI-specific validation rules (like `[Compare("Password")]`) stay out of your domain entities.

**Code Example:**  
```csharp
// Domain Entity (Database)
public class Employee
{
    public int Id { get; set; }
    public string FullName { get; set; } = string.Empty;
    public decimal Salary { get; set; }          // Sensitive!
    public bool IsAdmin { get; set; }            // Security-critical!
    public string PasswordHash { get; set; } = string.Empty;
}

// ViewModel (Tailored for Public Profile Edit View)
public class EditEmployeeProfileVm
{
    public int Id { get; set; }
    [Required, StringLength(80)]
    public string FullName { get; set; } = string.Empty;
    public List<SelectListItem> Departments { get; set; } = [];
}
```

**Follow-up Questions:**  
1. *How do you map between Domain Models and ViewModels cleanly?*  
   Manual mapping extensions (`entity.ToViewModel()`), Mapster, or AutoMapper (though explicit mapping methods are increasingly preferred in .NET 9/10 for AOT friendliness and compile-time safety).  
2. *Is it okay to use a ViewModel for `[HttpGet]` and a separate InputModel/Command for `[HttpPost]`?*  
   Yes—this is a great practice (often called the CQRS-lite or InputModel pattern) so POST actions only accept the exact fields the user submits.

**Common Mistake:**  
Binding an EF Core entity directly in `[HttpPost] public IActionResult Edit(Employee emp)` and calling `_db.Update(emp)`, which allows attackers to overwrite `Salary` or `IsAdmin`.

---

**Q8. Compare HTML Helpers (`@Html.TextBoxFor`, `@Html.BeginForm`) in MVC 5 vs Tag Helpers (`asp-for`, `asp-action`) in ASP.NET Core MVC.**

**Difficulty:** Intermediate  
**Priority:** Must Know  

**Interview Answer:**  
**HTML Helpers** (used in MVC 5 and supported in Core) are C# extension methods like `@Html.TextBoxFor(m => m.Email)` that generate HTML strings. **Tag Helpers** (introduced in ASP.NET Core) attach server-side attributes like `asp-for="Email"` directly to standard HTML tags (`<input asp-for="Email" class="form-control" />`), making Razor markup cleaner, HTML-friendly for frontend designers, and easier to style with CSS attributes.

**Detailed Explanation:**  
With HTML Helpers, passing HTML attributes like `class` or `data-*` requires anonymous C# objects (`new { @class = "form-control", data_val = "true" }`), which feels clunky and loses HTML IntelliSense. Tag Helpers solve this by augmenting standard HTML elements on the server before sending HTML to the browser:
- `<form asp-controller="Account" asp-action="Login" method="post">` automatically generates the `action` URL from routing AND injects a hidden `__RequestVerificationToken` for CSRF (Cross-Site Request Forgery) protection.
- `<input asp-for="Email" />` infers `type="email"`, `id="Email"`, `name="Email"`, current value, and `data-val-*` client validation attributes from Data Annotations.
- `<span asp-validation-for="Email" class="text-danger"></span>` renders validation error messages.

**Code Example:**  
```cshtml
@* Legacy MVC 5 HTML Helper *@
@using (Html.BeginForm("Login", "Account", FormMethod.Post))
{
    @Html.AntiForgeryToken()
    @Html.LabelFor(m => m.Email)
    @Html.TextBoxFor(m => m.Email, new { @class = "form-control", placeholder = "Enter email" })
    @Html.ValidationMessageFor(m => m.Email, "", new { @class = "text-danger" })
}

@* Modern ASP.NET Core Tag Helper *@
<form asp-controller="Account" asp-action="Login" method="post">
    <label asp-for="Email"></label>
    <input asp-for="Email" class="form-control" placeholder="Enter email" />
    <span asp-validation-for="Email" class="text-danger"></span>
</form>
```

**Follow-up Questions:**  
1. *Are Tag Helpers rendered on the client or server?*  
   Strictly on the **server** by the Razor View Engine; the browser only receives standard HTML5.  
2. *How are Tag Helpers enabled in ASP.NET Core?*  
   Via `@addTagHelper *, Microsoft.AspNetCore.Mvc.TagHelpers` inside `Views/_ViewImports.cshtml`.

**Common Mistake:**  
Forgetting `@addTagHelper` in `_ViewImports.cshtml`—causing `asp-for` and `asp-action` to be sent literally as unknown HTML attributes to the browser without generating `name` or `href`.

---

**Q9. Explain the ASP.NET MVC Request Life Cycle from incoming HTTP request to rendered HTML response.**

**Difficulty:** Intermediate  
**Priority:** Must Know  

**Interview Answer:**  
When an HTTP request hits ASP.NET MVC, it first passes through the **Routing** engine (Endpoint Routing in Core) to match a URL to a Controller and Action. Next, the **Controller Factory / Activator** instantiates the Controller (injecting dependencies via DI). Then **Model Binding** and **Model Validation** populate action parameters, **Filters** (Authorization, Resource, Action) wrap **Action Execution**, and finally **Result Execution** invokes the **Razor View Engine** (for `ViewResult`) to render HTML back through the response pipeline.

**Detailed Explanation:**  
Understanding the exact flow helps you debug where a request fails (404 vs 401 vs 400 vs 500):

```text
HTTP Request
  │
  ▼
1. Middleware Pipeline (ASP.NET Core: Exception, HTTPS, StaticFiles, Auth)
  │
  ▼
2. Routing (Matches URL + HTTP Verb -> Controller & Action / RouteData)
  │
  ▼
3. Authorization Filters (Checks [Authorize] / Policies; can short-circuit 401/403)
  │
  ▼
4. Resource Filters (OnResourceExecuting — e.g., response caching)
  │
  ▼
5. Controller Activator / Factory (Creates Controller instance via DI)
  │
  ▼
6. Model Binding & Validation (Binds Form/Route/Query -> sets ModelState.IsValid)
  │
  ▼
7. Action Filters (OnActionExecuting -> Action Method -> OnActionExecuted)
  │
  ▼
8. Exception Filters (Only if an unhandled exception occurs in action/binding)
  │
  ▼
9. Result Filters & Result Execution (ViewResult -> Razor View Engine compiles/renders HTML)
  │
  ▼
HTTP Response
```

*(Note: In legacy MVC 5, `UrlRoutingModule` in IIS intercepted the request, `MvcHandler` invoked `IControllerFactory`, and filters ran inside `ControllerActionInvoker`.)*

**Follow-up Questions:**  
1. *In ASP.NET Core, does Model Binding happen before or after Authorization Filters?*  
   **After** Authorization Filters and Resource Filters (`OnResourceExecuting`), which prevents unauthenticated users from triggering expensive model binding.  
2. *What is the difference between `IControllerFactory` and `IControllerActivator` in ASP.NET Core?*  
   `DefaultControllerFactory` delegates object creation to `IControllerActivator` (which resolves dependencies from the DI container).

**Common Mistake:**  
Thinking Routing creates the Controller instance. Routing only selects the *endpoint/route metadata*; the Controller is instantiated later after Authorization and Resource filters pass.

---

**Q10. Explain Routing in ASP.NET MVC. Compare Convention-based Routing vs Attribute Routing, and explain Route Constraints.**

**Difficulty:** Intermediate  
**Priority:** Must Know  

**Interview Answer:**  
Routing maps incoming URLs and HTTP methods to Controller actions. **Convention-based routing** defines centralized URL templates (like `{controller=Home}/{action=Index}/{id?}`) in `Program.cs` (or `RouteConfig.cs` in MVC 5), ideal for standard MVC pages. **Attribute routing** places `[Route("...")]` or `[HttpGet("...")]` directly on controllers/actions, ideal for REST APIs and custom SEO URLs. **Route constraints** restrict parameter formats (like `{id:int}`) so non-matching URLs don't hit the wrong action.

**Detailed Explanation:**  
- **Convention-based Routing:** Uses `app.MapControllerRoute(...)` in ASP.NET Core. One rule can serve hundreds of actions. Order matters: specific routes must be registered before the generic `{controller}/{action}/{id?}` catch-all.
- **Attribute Routing:** Gives explicit control over URLs right above the action method. In ASP.NET Core, `[HttpGet("products/{id:int}")]` combines HTTP verb matching and routing.
- **Route Constraints:** Validate route segments before the action runs (e.g., `:int`, `:guid`, `:min(1)`, `:alpha`, `:regex(...)`). If a constraint fails, routing continues searching for another matching route or returns `404 Not Found` (rather than throwing a `400` model binding error).

**Code Example:**  
```csharp
// 1. Convention-based Routing in Program.cs (ASP.NET Core)
app.MapControllerRoute(
    name: "default",
    pattern: "{controller=Home}/{action=Index}/{id:int?}");

// 2. Attribute Routing with Route Constraints on Controller
[Route("catalog")]
public class ProductsController : Controller
{
    [HttpGet("item/{id:int:min(1)}")]
    public IActionResult Details(int id) => View(id);

    [HttpGet("item/{slug:alpha}")]
    public IActionResult DetailsBySlug(string slug) => Content($"Slug: {slug}");
}
```

**Follow-up Questions:**  
1. *Can you mix Convention-based and Attribute routing in the same app?*  
   Yes. Standard MVC apps commonly use convention-based routing for UI pages and attribute routing for API controllers (`[ApiController]`).  
2. *What does `{id?}` mean in a route template?*  
   The `?` marks `id` as an **optional** route parameter.

**Common Mistake:**  
Using route constraints for business validation (like checking if a product ID exists in the database). Route constraints are only for URL disambiguation; use Model Validation or action logic for business checks.

---

**Q11. Compare `ViewBag`, `ViewData`, and `TempData`. How is `TempData` backed in MVC 5 vs ASP.NET Core?**

**Difficulty:** Intermediate  
**Priority:** Must Know  

**Interview Answer:**  
`ViewData` and `ViewBag` both pass small amounts of data from a Controller to its View within a **single HTTP request** (`ViewData` is a `ViewDataDictionary`, while `ViewBag` is a `dynamic` wrapper around `ViewData`). `TempData` persists data across **two consecutive requests** (primarily for redirects in the Post-Redirect-Get pattern) and is cleared once read. In MVC 5, `TempData` is backed by **Session** by default; in ASP.NET Core, it is backed by **encrypted Cookies** by default (`CookieTempDataProvider`).

**Detailed Explanation:**  
Because `ViewBag` and `ViewData` share the same underlying dictionary, setting `ViewData["Msg"] = "Hi"` makes `@ViewBag.Msg` return `"Hi"`. However, neither survives a `RedirectToAction()` because a redirect triggers a brand-new HTTP request.

`TempData` bridges that gap (e.g., showing a `"Record saved successfully!"` toast after redirecting to `Index`).
- **MVC 5:** Uses `SessionStateTempDataProvider` (requires Session state enabled on the server).
- **ASP.NET Core:** Uses `CookieTempDataProvider` by default (data is serialized, protected with Data Protection APIs, and stored in a `.AspNetCore.Mvc.CookieTempDataProvider` cookie—stateless and cloud/load-balancer friendly). You can switch Core to Session-backed `TempData` via `.AddSessionStateTempDataProvider()`.

| Feature | `ViewData` | `ViewBag` | `TempData` |
| :--- | :--- | :--- | :--- |
| **Type** | `ViewDataDictionary` (`string`, `object?`) | `dynamic` wrapper over `ViewData` | `ITempDataDictionary` |
| **Lifespan** | Current request only (Controller → View) | Current request only (Controller → View) | Current + next request (survives Redirect) |
| **Type Casting** | Required for complex types (e.g., `(List<string>)ViewData["Items"]`) | Not required (`dynamic` resolved at runtime) | Required when reading |
| **Compile-time Safety** | No (string keys) | No (`dynamic` errors happen at runtime) | No (string keys) |
| **Backing Store** | In-memory per request | In-memory per request (same dictionary) | MVC 5: Session / Core: Cookie (default) or Session |

**Code Example:**  
```csharp
[HttpPost]
public IActionResult Save(ProductVm model)
{
    if (!ModelState.IsValid)
    {
        ViewBag.Error = "Please fix validation errors."; // Same request -> View
        return View(model);
    }

    TempData["SuccessMessage"] = "Product saved!"; // Survives RedirectToAction
    return RedirectToAction(nameof(Index));
}
```

**Follow-up Questions:**  
1. *Why should you prefer strongly typed ViewModels over `ViewBag` and `ViewData`?*  
   ViewModels give compile-time type checking, IntelliSense, and refactoring safety; `ViewBag` typos fail silently or crash at runtime.  
2. *What happens if you store a large object in `TempData` in ASP.NET Core with the default Cookie provider?*  
   Browsers limit cookies to ~4 KB; exceeding it can silently drop the cookie or cause HTTP 400 header-too-large errors.

**Common Mistake:**  
Expecting `ViewBag` or `ViewData` to persist after `return RedirectToAction(...)`—they are always `null` on the redirected request.

---

**Q12. What are Partial Views? Compare `@Html.Partial`, `@Html.RenderPartial`, and `@Html.PartialAsync` / `<partial>` Tag Helper.**

**Difficulty:** Intermediate  
**Priority:** Frequently Asked  

**Interview Answer:**  
A **Partial View** is a reusable `.cshtml` snippet (without a `_Layout.cshtml`) rendered inside another View, such as a navbar, product card, or modal form. In MVC 5, `@Html.Partial` returns an HTML string (buffered in memory), whereas `@Html.RenderPartial` writes directly to the HTTP response stream (slightly faster for large partials). In ASP.NET Core, both synchronous helpers risk thread starvation/deadlocks, so you should use `@await Html.PartialAsync("_Name")` or the `<partial name="_Name" />` Tag Helper.

**Detailed Explanation:**  
- **`@Html.Partial("_Card", model)`:** Returns `MvcHtmlString` / `IHtmlContent`. Useful when you want to assign the HTML to a variable, though it allocates extra memory.
- **`@Html.RenderPartial("_Card", model)`:** Returns `void`, so it must be wrapped in a code block `@{ Html.RenderPartial("_Card", model); }`. Writes directly to `ViewContext.Writer`.
- **ASP.NET Core (`<partial>` & `PartialAsync`):** ASP.NET Core uses asynchronous I/O for View rendering. Calling synchronous `Html.Partial` blocks the thread. `<partial name="_Card" model="Model.Card" />` is async under the hood and cleaner in Razor.

**Code Example:**  
```cshtml
@* ASP.NET Core (Recommended) *@
<partial name="_ProductCard" model="Model.FeaturedProduct" />

@* ASP.NET Core Async Helper *@
@await Html.PartialAsync("_ProductCard", Model.FeaturedProduct)

@* Legacy MVC 5 *@
@{ Html.RenderPartial("_ProductCard", Model.FeaturedProduct); }
```

**Follow-up Questions:**  
1. *Does a Partial View execute `_ViewStart.cshtml`?*  
   No. `_ViewStart.cshtml` runs only for full Views, not Partial Views.  
2. *When should you return `PartialView("_Name", model)` from a Controller?*  
   When an AJAX / HTMX / fetch call requests just a fragment of the page (e.g., refreshing a table or modal body) instead of the full layout.

**Common Mistake:**  
Using `@Html.RenderPartial(...)` without `@{ ... }` braces—since it returns `void`, Razor throws a compilation error.

---

**Q13. How does Model Binding work in ASP.NET MVC? What is the order of Value Providers?**

**Difficulty:** Intermediate  
**Priority:** Must Know  

**Interview Answer:**  
**Model Binding** automatically maps incoming HTTP request data (form fields, route parameters, query strings, JSON body) into C# action method parameters and complex objects, performing type conversion along the way. By default, ASP.NET MVC checks **Value Providers** in a specific priority order: **1. Form values** (`Request.Form`), **2. Route data** (`RouteData.Values`), and **3. Query string** (`Request.Query`). (For JSON APIs with `[FromBody]`, the JSON input formatter reads the request body directly.)

**Detailed Explanation:**  
Without Model Binding, you would manually write `int.Parse(Request.Form["id"])` and `Request.Query["search"]` in every action. The Model Binder inspects each parameter's name and properties, queries registered `IValueProvider` implementations in order, and stops at the first match:
1. **Form Values** (HTTP POST body `application/x-www-form-urlencoded` or `multipart/form-data`) — *Highest priority*.
2. **Route Values** (e.g., `{id}` from `/Products/Edit/5`).
3. **Query String Values** (e.g., `?id=5&page=2`) — *Lowest priority*.

In ASP.NET Core, you can override this default order explicitly using binding source attributes: `[FromForm]`, `[FromRoute]`, `[FromQuery]`, `[FromHeader]`, and `[FromBody]`.

**Code Example:**  
```csharp
// Request: POST /Orders/Update/10?id=99  with Form body: id=42&Status=Shipped
[HttpPost("Orders/Update/{id}")]
public IActionResult Update(int id, string status, [FromQuery] int? page)
{
    // id == 42 (Form value wins over Route 10 and Query 99!)
    // status == "Shipped" (from Form)
    // page == null or query value (forced from QueryString)
    return Ok(new { id, status, page });
}
```

**Follow-up Questions:**  
1. *What happens if a form field cannot be converted to the target C# type (e.g., `"abc"` for an `int`)?*  
   Model Binding doesn't throw an exception; it leaves the property at its default value (`0`) and adds a binding error to `ModelState`, making `ModelState.IsValid == false`.  
2. *Can `[FromBody]` be used twice on the same action method?*  
   No, because the HTTP request body stream can only be read once by an input formatter.

**Common Mistake:**  
Assuming Query String overrides Route Data or Form Data—in reality, Form Data has the highest priority and Query String has the lowest.

---

**Q14. What is the difference between `Redirect`, `RedirectToAction`, `RedirectToRoute`, and `View`? Also explain `IActionResult` vs `ActionResult<T>` in Core.**

**Difficulty:** Intermediate  
**Priority:** Frequently Asked  

**Interview Answer:**  
`View()` renders a `.cshtml` template in the **same** HTTP request (HTTP 200), keeping the current URL. `Redirect()`, `RedirectToAction()`, and `RedirectToRoute()` all return HTTP **302** telling the browser to make a **new GET request** to a different URL (`Redirect` takes a raw URL string, `RedirectToAction` builds a URL from controller/action names, and `RedirectToRoute` uses a named route). In ASP.NET Core APIs, `ActionResult<T>` wraps either an `IActionResult` (like `NotFound()`) or a strongly typed `T` return value, improving OpenAPI/Swagger metadata.

**Detailed Explanation:**  
- **`View()`:** No second round-trip; `ViewBag`, `ViewData`, and `ModelState` remain intact.
- **`Redirect(url)`:** Best for external URLs (e.g., redirecting to a payment gateway).
- **`RedirectToAction(action, controller, routeValues)`:** Refactor-safe because it resolves URLs via the routing table (e.g., `RedirectToAction(nameof(Details), new { id = 5 })`).
- **`RedirectToRoute(routeName, routeValues)`:** Targets a specific named route from `MapControllerRoute`.
- **`IActionResult` vs `ActionResult<T>`:** In ASP.NET Core Web APIs/MVC JSON endpoints, `ActionResult<OrderDto>` lets you `return NotFound();` OR `return orderDto;` directly without wrapping in `Ok(orderDto)`, while telling Swagger the 200 response schema is `OrderDto`.

**Code Example:**  
```csharp
// ActionResult<T> in ASP.NET Core
[HttpGet("api/orders/{id}")]
public async Task<ActionResult<OrderDto>> GetOrder(int id)
{
    var order = await _service.GetAsync(id);
    if (order is null) return NotFound(); // Implicitly converts to ActionResult<OrderDto>
    return order;                          // Implicitly converts to 200 OK with OrderDto
}
```

**Follow-up Questions:**  
1. *What is the difference between `RedirectToAction` (302) and `Server.Transfer` (legacy Web Forms)?*  
   `RedirectToAction` sends a 302 to the browser so the browser updates its address bar and issues a new request; `Server.Transfer` silently switched execution on the server without changing the URL (not supported in ASP.NET Core).  
2. *When would you use `LocalRedirect(returnUrl)` instead of `Redirect(returnUrl)`?*  
   Always use `LocalRedirect` for login `returnUrl` parameters to prevent **Open Redirect** phishing attacks.

**Common Mistake:**  
Using `Redirect(returnUrl)` directly from a query string without checking `Url.IsLocalUrl(returnUrl)` or using `LocalRedirect()`, creating an Open Redirect security vulnerability.

---

## Level 3 – Experienced (2–3 Years)

---

**Q15. How do you handle complex routing scenarios, Areas, and route ambiguity in production ASP.NET MVC applications?**

**Difficulty:** Experienced (2–3 Years)  
**Priority:** Frequently Asked  

**Interview Answer:**  
For large enterprise apps (such as Admin, Billing, and Customer Portals), **Areas** organize Controllers, Models, and Views into isolated subfolders (`Areas/Admin/Controllers/...`) using `[Area("Admin")]` and `MapAreaControllerRoute`. Route ambiguity (`AmbiguousMatchException` in Core) happens when two endpoints match the same URL and HTTP verb; you resolve it using distinct route templates, HTTP verb attributes (`[HttpGet]` vs `[HttpPost]`), route constraints, or `Order` properties on `[Route]`.

**Detailed Explanation:**  
In production, routing issues usually surface as:
1. **Areas:** Keep large codebases modular. In ASP.NET Core, `MapAreaControllerRoute` must be registered **before** the default `MapControllerRoute`.
2. **Ambiguous Actions:** Having `Get(int id)` and `Get(string name)` both at `[HttpGet("users/{val}")]` without constraints throws `AmbiguousMatchException` at runtime. Adding `:int` and `:alpha` constraints or distinct prefixes (`/users/id/{id}` vs `/users/name/{name}`) resolves it cleanly.
3. **Fallback / Catch-all Routes:** Useful for SPAs (Angular/React) hosted inside MVC (`app.MapFallbackToController("Index", "Spa")`) or dynamic CMS slugs (`{*slug}`).

**Code Example:**  
```csharp
// Program.cs: Area route MUST come before default route
app.MapAreaControllerRoute(
    name: "admin_area",
    areaName: "Admin",
    pattern: "Admin/{controller=Dashboard}/{action=Index}/{id?}");

app.MapControllerRoute(
    name: "default",
    pattern: "{controller=Home}/{action=Index}/{id?}");

// Controller inside Areas/Admin/Controllers/UsersController.cs
[Area("Admin")]
public class UsersController : Controller
{
    public IActionResult Index() => View(); // Looks in Areas/Admin/Views/Users/Index.cshtml
}
```

**Follow-up Questions:**  
1. *What happens if you link from inside an Area to a non-Area controller using `asp-action` without specifying `asp-area=""`?*  
   Razor preserves the current ambient `area` route value! You must explicitly write `asp-area=""` to link back to the root Controllers.  
2. *How can you inspect all registered routes in an ASP.NET Core app for debugging?*  
   Inject `IEnumerable<EndpointDataSource>` in a dev-only diagnostic endpoint or use Visual Studio's Endpoints Explorer.

**Common Mistake:**  
Forgetting `asp-area=""` in `_Layout.cshtml` navigation links, causing links inside `/Admin/...` to incorrectly resolve to `/Admin/Home/Index` instead of `/Home/Index`.

---

**Q16. How do `@Html.Action` / `@Html.RenderAction` (Child Actions in MVC 5) compare to View Components in ASP.NET Core MVC?**

**Difficulty:** Experienced (2–3 Years)  
**Priority:** Must Know  

**Interview Answer:**  
In MVC 5, `@Html.Action` and `@Html.RenderAction` invoked a `[ChildActionOnly]` controller action to render a reusable widget that needed its own database call (like a shopping cart badge or dynamic menu). ASP.NET Core **removed Child Actions** and replaced them with **View Components**, which are independent, DI-enabled, asynchronous classes (`InvokeAsync`) that don't participate in the full Controller/Model-Binding pipeline and are much cleaner and faster.

**Detailed Explanation:**  
Why did Microsoft replace Child Actions with View Components?
- Child Actions in MVC 5 went through the Controller action invoker, filters, and model binding overhead even though they were just rendering a UI widget, and they couldn't be truly `async` inside Razor Views.
- **View Components** in ASP.NET Core:
  1. Inherit from `ViewComponent` (or use `[ViewComponent]` attribute).
  2. Support constructor **Dependency Injection** directly.
  3. Implement `public async Task<IViewComponentResult> InvokeAsync(...)`—fully async.
  4. Render their own view from `Views/Shared/Components/{ComponentName}/Default.cshtml`.
  5. Can be invoked via `@await Component.InvokeAsync("CartSummary")` or Tag Helper `<vc:cart-summary />`.

**Code Example:**  
```csharp
// View Component (ASP.NET Core)
public class CartSummaryViewComponent(ICartService cartService) : ViewComponent
{
    public async Task<IViewComponentResult> InvokeAsync(string userId)
    {
        var count = await cartService.GetItemCountAsync(userId);
        return View(count); // Views/Shared/Components/CartSummary/Default.cshtml
    }
}
```
```cshtml
@* Invoking in _Layout.cshtml *@
@await Component.InvokeAsync("CartSummary", new { userId = User.Identity?.Name })
```

**Follow-up Questions:**  
1. *When should you use a Partial View vs a View Component?*  
   Use a **Partial View** when the parent View already has the data to pass down. Use a **View Component** when the widget needs its own DI services / async database query (e.g., notifications bell, sidebar menu).  
2. *Can a View Component be accessed directly via a URL?*  
   No, unless you explicitly expose a Controller action that returns `ViewComponent("CartSummary")`.

**Common Mistake:**  
Injecting services directly into a Razor View using `@inject` for complex widgets instead of encapsulating that logic cleanly inside a View Component.

---

**Q17. What is an Overposting (Mass Assignment) Attack, and how do you prevent it using `[Bind]`, `[NeverValidate]`, or ViewModels?**

**Difficulty:** Experienced (2–3 Years)  
**Priority:** Must Know  

**Interview Answer:**  
An **Overposting (Mass Assignment) Attack** occurs when an attacker intercepts an HTTP POST request (using browser DevTools or Postman) and adds extra form fields—such as `IsAdmin=true` or `Balance=100000`—that weren't in the HTML form. If your Controller binds directly to a Domain Entity, the Model Binder populates those hidden properties. The best defense is using **dedicated ViewModels/InputModels** containing only editable fields; alternatively, you can use `[Bind(Include = "...")]` or `[BindNever]`.

**Detailed Explanation:**  
Suppose your `User` entity has `Id`, `Email`, `Role`, and `IsActive`. Your profile edit form only renders `<input asp-for="Email" />`. If your action accepts `(User user)`, an attacker can POST `Email=a@b.com&Role=Admin` and escalate their privileges!

Prevention strategies (in order of preference):
1. **Dedicated ViewModel / DTO (Best Practice):** Only expose `Email` on `EditProfileVm`, then manually map `entity.Email = vm.Email`. Extra fields in the POST payload are completely ignored.
2. **`[Bind(nameof(User.Email))]` (Whitelist):** Tells Model Binder to bind *only* listed properties. (Avoid `[Bind(Exclude = ...)]` blacklists because new properties added later are vulnerable by default.)
3. **`[BindNever]`:** Placed on sensitive properties like `IsAdmin` on a model so the Model Binder never sets them.
4. **Explicit `TryUpdateModelAsync<T>`:** Whitelists properties when updating an existing entity.

**Code Example:**  
```csharp
// Vulnerable: Accepts Domain Entity directly
[HttpPost]
public IActionResult EditBad(User user) { /* Attacker can send Role=Admin */ return Ok(); }

// Safe Option 1: Dedicated Input ViewModel (Recommended)
public class EditProfileVm
{
    [Required, EmailAddress]
    public string Email { get; set; } = string.Empty;
}

[HttpPost]
[ValidateAntiForgeryToken]
public async Task<IActionResult> Edit(EditProfileVm vm)
{
    if (!ModelState.IsValid) return View(vm);
    await _userService.UpdateEmailAsync(User.GetUserId(), vm.Email);
    return RedirectToAction("Index");
}

// Safe Option 2: [Bind] whitelist
[HttpPost]
public IActionResult EditWithBind([Bind(nameof(User.Email))] User user) => Ok();
```

**Follow-up Questions:**  
1. *Does ASP.NET Core's `[ValidateAntiForgeryToken]` prevent Overposting?*  
   No! `[ValidateAntiForgeryToken]` prevents **CSRF** (requests forged from another site), whereas Overposting is done by an authenticated user tampering with their own legitimate POST request.  
2. *What is `[BindNever]` vs `[Editable(false)]`?*  
   `[BindNever]` (in Core) prevents Model Binding; `[Editable(false)]` is only a UI scaffolding hint and does **not** stop Model Binding.

**Common Mistake:**  
Relying on `disabled` or `hidden` HTML inputs (`<input type="hidden" asp-for="Price" />`) for security—attackers can trivially edit hidden fields in the browser before submitting.

---

**Q18. Explain Model Validation in ASP.NET MVC: Data Annotations, `ModelState.IsValid`, custom `ValidationAttribute`, and Unobtrusive jQuery Validation.**

**Difficulty:** Experienced (2–3 Years)  
**Priority:** Must Know  

**Interview Answer:**  
Model Validation verifies incoming data against rules defined via **Data Annotations** (`[Required]`, `[StringLength]`, `[Range]`, `[RegularExpression]`) or custom `ValidationAttribute` / `IValidatableObject` implementations. After Model Binding, ASP.NET MVC populates `ModelState`; checking `ModelState.IsValid` confirms all rules passed. For instant UI feedback, **Unobtrusive jQuery Validation** (`jquery.validate.unobtrusive.js`) reads `data-val-*` attributes emitted by Razor Tag Helpers/HTML Helpers to validate on the client before submitting—while server-side `ModelState.IsValid` remains mandatory for security.

**Detailed Explanation:**  
- **Server-Side Validation:** Always runs during Model Binding. Never trust client-side validation alone because attackers can bypass JavaScript using `curl` or Postman.
- **Custom `ValidationAttribute`:** Inherit from `ValidationAttribute` and override `IsValid(object? value, ValidationContext context)`. For cross-property validation (e.g., `EndDate > StartDate`), implement `IValidatableObject` on the ViewModel.
- **Unobtrusive Validation:** Razor emits `data-val="true"` and `data-val-required="Email is required"` attributes on `<input>` tags. `jquery.validate.unobtrusive.js` hooks into these attributes without writing inline JavaScript. (To support unobtrusive validation on a custom attribute, implement `IClientModelValidator` in Core or `IClientValidatable` in MVC 5.)

**Code Example:**  
```csharp
// Custom ValidationAttribute
public class FutureDateAttribute : ValidationAttribute
{
    protected override ValidationResult? IsValid(object? value, ValidationContext context)
    {
        if (value is DateTime date && date <= DateTime.Today)
            return new ValidationResult(ErrorMessage ?? "Date must be in the future.");

        return ValidationResult.Success;
    }
}

// ViewModel using Data Annotations + Custom Attribute
public class EventVm
{
    [Required, StringLength(100)]
    public string Title { get; set; } = string.Empty;

    [FutureDate(ErrorMessage = "Event date must be after today.")]
    public DateTime EventDate { get; set; }
}
```

**Follow-up Questions:**  
1. *What is `[Remote]` validation attribute?*  
   `[Remote("CheckEmail", "Account")]` triggers an AJAX call to a server action (e.g., checking if an email/username already exists in the DB) during client-side validation.  
2. *In ASP.NET Core with C# nullable reference types enabled, why do non-nullable `string` properties act as `[Required]` automatically?*  
   ASP.NET Core treats non-nullable reference types (`string Name { get; set; }`) as implicitly required unless marked `string?` or configured with `SuppressImplicitRequiredAttributeForNonNullableReferenceTypes = true`.

**Common Mistake:**  
Skipping `if (!ModelState.IsValid)` in the Controller because "jQuery validation already checks it on the frontend."

---

**Q19. Explain Filters in ASP.NET MVC (Authorization, Resource, Action, Exception, Result) and their exact execution order.**

**Difficulty:** Experienced (2–3 Years)  
**Priority:** Must Know  

**Interview Answer:**  
Filters allow you to run cross-cutting logic (authentication, caching, logging, error handling) before or after specific stages of the MVC action pipeline without duplicating code in every Controller. In ASP.NET Core MVC, the 5 filter types execute in this exact order: **1. Authorization Filters**, **2. Resource Filters**, **3. Action Filters**, **4. Exception Filters**, and **5. Result Filters** (with `After` / `Executed` methods unwinding in reverse order like an onion).

**Detailed Explanation:**  
Each filter type has a specific responsibility:
1. **Authorization Filters (`IAuthorizationFilter` / `IAsyncAuthorizationFilter`):** Run first (`[Authorize]`). Short-circuit immediately with 401/403 if unauthorized.
2. **Resource Filters (`IResourceFilter`):** Run right after Authorization and wrap the rest of the pipeline (including Model Binding). Ideal for short-circuiting with cached responses.
3. **Action Filters (`IActionFilter`):** Run immediately before (`OnActionExecuting`) and after (`OnActionExecuted`) the Action Method, *after* Model Binding. Ideal for logging, validating `ModelState`, or modifying action arguments.
4. **Exception Filters (`IExceptionFilter`):** Handle unhandled exceptions thrown during controller creation, model binding, action filters, or action execution.
5. **Result Filters (`IResultFilter`):** Run before and after `IActionResult` execution (e.g., adding response headers before a View renders).

*(Note: MVC 5 had 4 filter types—Authentication, Authorization, Action, Result, and Exception—where Resource Filters didn't exist yet.)*

**Code Example:**  
```csharp
// Custom Action Filter in ASP.NET Core for timing/logging
public class LogExecutionTimeFilter(ILogger<LogExecutionTimeFilter> logger) : IAsyncActionFilter
{
    public async Task OnActionExecutionAsync(ActionExecutingContext context, ActionExecutionDelegate next)
    {
        var sw = Stopwatch.StartNew();
        ActionExecutedContext executedContext = await next(); // Runs Action Method
        sw.Stop();

        logger.LogInformation("{Action} took {ElapsedMs}ms",
            context.ActionDescriptor.DisplayName, sw.ElapsedMilliseconds);
    }
}
```

**Follow-up Questions:**  
1. *What are the 3 scopes at which you can register a Filter?*  
   **Global** (`options.Filters.Add<T>()`), **Controller-level** (`[ServiceFilter(typeof(T))]` on class), and **Action-level** (attribute on method).  
2. *What is the difference between `[ServiceFilter]` and `[TypeFilter]` in ASP.NET Core?*  
   `[ServiceFilter]` resolves the filter from DI (so it must be registered in `Program.cs`); `[TypeFilter]` creates it via `ObjectFactory`, resolving DI parameters without needing explicit registration of the filter class itself.

**Common Mistake:**  
Trying to inject a scoped service (like `DbContext`) into a standard `[Attribute]` filter constructor—attributes can only take compile-time constants. Use `IFilterFactory`, `[ServiceFilter]`, or `[TypeFilter]` instead.

---

**Q20. How do you implement global exception handling and cross-cutting concerns (logging, caching, custom auth) using Filters vs Middleware in ASP.NET MVC?**

**Difficulty:** Experienced (2–3 Years)  
**Priority:** Must Know  

**Interview Answer:**  
In ASP.NET Core, **Middleware** handles app-wide HTTP concerns (global exception handling via `UseExceptionHandler` or `IExceptionHandler` in .NET 8/9/10, CORS, compression, static files) before requests even reach MVC. **Filters** handle MVC-specific cross-cutting concerns that need `ActionContext`, `ModelState`, or `ActionArguments` (like auto-validating `ModelState`, per-action audit logging, or MVC-specific exception formatting).

**Detailed Explanation:**  
A common senior-level interview question is: *"Should I use Middleware or an Exception Filter for global error handling?"*
- **Middleware (`IExceptionHandler` in .NET 8+ / `app.UseExceptionHandler("/Home/Error")`):** Catches exceptions from **anywhere**—including routing, static files, and other middleware—making it the best choice for true global exception handling.
- **Exception Filters (`IExceptionFilter`):** Only catch exceptions inside the MVC action pipeline (not middleware or Result execution). Use them only when you need MVC-specific context (e.g., returning a specific `ViewResult` with `ModelState` context).
- **MVC 5:** Had no middleware pipeline, so `[HandleError]` / global `IExceptionFilter` or `Application_Error` in `Global.asax` was used.

**Code Example:**  
```csharp
// Modern .NET 9/10 Global Exception Handling via IExceptionHandler (Middleware)
public class GlobalExceptionHandler(ILogger<GlobalExceptionHandler> logger) : IExceptionHandler
{
    public async ValueTask<bool> TryHandleAsync(
        HttpContext httpContext, Exception exception, CancellationToken ct)
    {
        logger.LogError(exception, "Unhandled exception for {Path}", httpContext.Request.Path);
        httpContext.Response.StatusCode = StatusCodes.Status500InternalServerError;
        await httpContext.Response.WriteAsJsonAsync(new { Error = "An unexpected error occurred." }, ct);
        return true;
    }
}

// Program.cs
builder.Services.AddExceptionHandler<GlobalExceptionHandler>();
builder.Services.AddProblemDetails();
// ...
app.UseExceptionHandler();
```

**Follow-up Questions:**  
1. *What is `UseDeveloperExceptionPage()` and should it ever run in Production?*  
   It renders detailed stack traces and request headers; it must **only** run in `app.Environment.IsDevelopment()` to avoid leaking sensitive internals.  
2. *How do you handle 404 Not Found status codes cleanly in MVC?*  
   Use `app.UseStatusCodePagesWithReExecute("/Home/Error/{0}")` so non-exception status codes (404, 403) render a friendly custom View.

**Common Mistake:**  
Relying solely on an MVC `IExceptionFilter` for "global" error handling, which misses exceptions thrown in Middleware, Routing, or Razor View rendering (`Result` execution).

---

## Level 4 – Tricky and Follow-up Questions

---

**Q21. How do `TempData.Keep()` and `TempData.Peek()` work internally, and what happens if `TempData` exceeds cookie size limits in ASP.NET Core?**

**Difficulty:** Tricky / Follow-up  
**Priority:** Frequently Asked  

**Interview Answer:**  
Internally, `TempData` marks every key for deletion as soon as it is read via the indexer (`TempData["Msg"]`). Calling `TempData.Peek("Msg")` reads the value **without** marking it for deletion, whereas `TempData.Keep("Msg")` (or `Keep()` for all keys) unmarks an already-read key so it survives into one more request. In ASP.NET Core, because `TempData` defaults to `CookieTempDataProvider`, storing large objects (like a 50-item list) can exceed the ~4 KB browser cookie limit, causing the cookie to be truncated/dropped or triggering an HTTP 400 error.

**Detailed Explanation:**  
- **`var msg = TempData["Msg"];`** → Marks `"Msg"` for deletion at the end of the current request.
- **`var msg = TempData.Peek("Msg");`** → Reads `"Msg"` and keeps it marked as retained.
- **`TempData.Keep("Msg");`** → Call this after reading `TempData["Msg"]` if you decide you still need it on the *next* request.
- **Cookie Size Trap:** In Core, `CookieTempDataProvider` serializes `TempData` (using JSON in Core 3+/9/10), encrypts/signs it with Data Protection, and sends it in `Set-Cookie`. If you store complex ViewModels in `TempData`, switch to `AddSessionStateTempDataProvider()` or store only an ID in `TempData` and fetch the object from DB/Cache.

**Code Example:**  
```csharp
public IActionResult Step1()
{
    TempData["WizardStep1"] = "Completed";
    return RedirectToAction(nameof(Step2));
}

public IActionResult Step2()
{
    // Peek reads without deleting, so Step3 can also read it
    var status = TempData.Peek("WizardStep1")?.ToString();
    return View();
}
```

**Follow-up Questions:**  
1. *What happens if you set `TempData["Key"] = complexObject` in ASP.NET Core?*  
   The default `CookieTempDataProvider` uses `System.Text.Json`—if your object isn't JSON-serializable (e.g., has circular references or unsupported types), `SaveTempData` throws `InvalidOperationException`.  
2. *If a user opens two tabs simultaneously, is Cookie-backed `TempData` safe?*  
   Since both tabs share the same browser cookie jar, concurrent `TempData` writes in two tabs can overwrite each other.

**Common Mistake:**  
Reading `TempData["Error"]` inside a View or Controller for logging, and then wondering why it's `null` when the View tries to display it—because the first read marked it for deletion (should have used `Peek`).

---

**Q22. If you modify a bound model property inside a POST controller action, why does `@Html.TextBoxFor` / `asp-for` still render the old submitted value?**

**Difficulty:** Tricky / Follow-up  
**Priority:** Frequently Asked  

**Interview Answer:**  
Because HTML Helpers and Tag Helpers read values from **`ModelState` first**, and only fall back to the `Model` property if `ModelState` has no entry for that key. When a POST request arrives, Model Binding stores the raw submitted form values in `ModelState`. Even if you mutate `model.Count = 0;` in your Controller and return `View(model)`, Razor renders the old value from `ModelState` unless you call `ModelState.Remove("Count")` or `ModelState.Clear()`.

**Detailed Explanation:**  
This is a classic ASP.NET MVC "gotcha" that trips up developers during debugging. Why does MVC design it this way? Because if a user types `"abc"` into an `int Age` field and validation fails, `model.Age` is `0`, but `ModelState["Age"].AttemptedValue` holds `"abc"` so the form can re-display the user's invalid input next to the error message.

However, if you intentionally reset or recalculate a field in the Controller (e.g., clearing a CAPTCHA or resetting `model.Discount = 0`), `ModelState` still holds the old POSTed value!

**Code Example:**  
```csharp
[HttpPost]
public IActionResult ApplyCoupon(CheckoutVm model)
{
    if (!IsValidCoupon(model.CouponCode))
    {
        ModelState.AddModelError(nameof(model.CouponCode), "Invalid coupon.");
        model.CouponCode = string.Empty; // Won't clear the <input> by itself!
        ModelState.Remove(nameof(model.CouponCode)); // Forces Razor to use model.CouponCode
        return View(model);
    }
    return RedirectToAction("Success");
}
```

**Follow-up Questions:**  
1. *If you call `ModelState.Clear()`, what happens to validation errors?*  
   `ModelState.Clear()` removes **all** values AND **all** validation error messages, so use `ModelState.Remove("PropertyName")` when you only want to reset one field while keeping errors.  
2. *Does `@Model.CouponCode` (plain Razor expression) read from `ModelState`?*  
   No! `@Model.CouponCode` reads directly from the C# `Model` object; only form input Helpers/Tag Helpers (`asp-for`, `Html.TextBoxFor`) prioritize `ModelState`.

**Common Mistake:**  
Calling `ModelState.Clear()` to fix one reset field, accidentally wiping out all validation errors and causing `ModelState.IsValid` to become `true`.

---

**Q23. What happens to Filter execution order when an Exception occurs or an Action Filter short-circuits the pipeline?**

**Difficulty:** Tricky / Follow-up  
**Priority:** Good to Know  

**Interview Answer:**  
If an **Authorization Filter** or **Resource Filter** short-circuits (by setting `context.Result`), downstream filters and the Action Method never execute—only the `Executed` methods of outer filters that already ran will unwind. If an **Action Filter** short-circuits in `OnActionExecuting`, the Action Method is skipped, and `OnActionExecuted` of outer action filters still runs. If an **unhandled exception** occurs in the Action Method, `OnActionExecuted` receives `context.Exception` (which can be marked `ExceptionHandled = true`); otherwise it bubbles up to **Exception Filters**, and if handled there, **Result Filters** execute the new error result.

**Detailed Explanation:**  
Understanding filter short-circuiting is essential when writing custom auth, caching, or error filters:
- **Short-circuiting in `IActionFilter`:** Setting `context.Result = new BadRequestObjectResult(ModelState);` inside `OnActionExecuting` stops the action from running, *does not* trigger `OnActionExecuted` on the *same* filter (in `IActionFilter`), but *does* trigger `OnActionExecuted` on any outer filters that wrapped it.
- **Exception Handling:** If an `IExceptionFilter` sets `context.ExceptionHandled = true` and assigns `context.Result = View("Error")`, the pipeline recovers and proceeds to Result Filters. If `ExceptionHandled` remains `false`, Result Filters are skipped and the exception bubbles up to ASP.NET Core Middleware (`UseExceptionHandler`).

**Code Example:**  
```csharp
// Short-circuiting validation filter (skips Action Method if ModelState is invalid)
public class ValidateModelAttribute : ActionFilterAttribute
{
    public override void OnActionExecuting(ActionExecutingContext context)
    {
        if (!context.ModelState.IsValid)
        {
            context.Result = new BadRequestObjectResult(context.ModelState); // Short-circuits!
        }
    }
}
```

**Follow-up Questions:**  
1. *How do you control the execution order between two Action Filters?*  
   Implement `IOrderedFilter` (or set `Order = 1` on `ActionFilterAttribute`). Lower `Order` numbers run first on `Executing` and last on `Executed` (default `Order` is `0`).  
2. *Do Exception Filters catch exceptions thrown inside Result Filters or Razor Views?*  
   No! Once Result Execution starts, Exception Filters are already out of scope. Use ASP.NET Core Exception Middleware (`UseExceptionHandler`).

**Common Mistake:**  
Assuming an `IExceptionFilter` will catch a `NullReferenceException` thrown inside a `.cshtml` Razor View—it won't, because Views execute during **Result Execution**, after Exception Filters have exited.

---

**Q24. Why does `[HttpPost]` / `[HttpGet]` with `JsonResult` in MVC 5 throw a 500 error on `GET` requests (`JsonRequestBehavior.DenyGet`), and how does ASP.NET Core handle JSON serialization and CSRF differently?**

**Difficulty:** Tricky / Follow-up  
**Priority:** Frequently Asked  

**Interview Answer:**  
In legacy ASP.NET MVC 5, returning `Json(data)` on an HTTP `GET` request throws an `InvalidOperationException` (HTTP 500) unless you explicitly pass `JsonRequestBehavior.AllowGet`. Microsoft added this safeguard to prevent **JSON Hijacking**, where a malicious site could use `<script src="https://bank.com/api/balances">` to steal top-level JSON arrays in older browsers. Modern browsers fixed that vulnerability, so **ASP.NET Core MVC removed `JsonRequestBehavior`** (GET JSON is allowed by default) and uses `System.Text.Json` (camelCase by default) instead of `JavaScriptSerializer`. For CSRF, Core still uses `[ValidateAntiForgeryToken]` (or `[AutoValidateAntiforgeryToken]` globally for unsafe HTTP verbs).

**Detailed Explanation:**  
- **MVC 5:** Used `JavaScriptSerializer` (PascalCase property names by default, slow reflection, `MaxJsonLength` limits) and required `return Json(data, JsonRequestBehavior.AllowGet);` for GET requests.
- **ASP.NET Core MVC (.NET 9/10):**
  - Uses `System.Text.Json` (high-performance, UTF-8 native, **camelCase** by default).
  - `Json(data)` works on GET and POST with no `AllowGet` parameter.
  - For APIs, `[AutoValidateAntiforgeryToken]` can be applied globally to MVC Controllers so every `POST`/`PUT`/`DELETE` automatically validates CSRF tokens while `GET`/`HEAD`/`OPTIONS` are skipped. (For JWT Bearer-authenticated APIs, CSRF tokens aren't needed because tokens are sent in the `Authorization` header, not cookies.)

**Code Example:**  
```csharp
// Legacy MVC 5
public ActionResult GetItems()
{
    var items = new[] { "A", "B" };
    return Json(items, JsonRequestBehavior.AllowGet); // Required in MVC 5!
}

// Modern ASP.NET Core (.NET 9/10)
[HttpGet]
public IActionResult GetItems()
{
    var items = new[] { "A", "B" };
    return Json(items); // Allowed by default; uses System.Text.Json
}
```

**Follow-up Questions:**  
1. *How do you switch ASP.NET Core's JSON serializer from camelCase back to PascalCase if a legacy frontend expects it?*  
   In `Program.cs`: `builder.Services.AddControllersWithViews().AddJsonOptions(o => o.JsonSerializerOptions.PropertyNamingPolicy = null);`.  
2. *Why is `[ValidateAntiForgeryToken]` unnecessary when using JWT in `Authorization: Bearer ...` headers?*  
   Because browsers never automatically attach `Authorization` headers on cross-site requests the way they attach Cookies.

**Common Mistake:**  
Writing `Json(data, JsonRequestBehavior.AllowGet)` in an ASP.NET Core interview—`JsonRequestBehavior` does not exist in ASP.NET Core.

---

## Quick Revision Cheat Sheet

- **MVC Roles:** **Model** (Data + Business Logic + ViewModels), **View** (Razor `.cshtml` UI only), **Controller** (Request handling + DI + `IActionResult`).
- **MVC vs Web Forms:** MVC = Stateless, no `ViewState`, full HTML control, testable, clean URLs. Web Forms = Stateful `ViewState`, event-driven, Windows/IIS only.
- **MVC 5 vs Core MVC:** MVC 5 = Windows/`System.Web`/IIS/`Global.asax`/`Web.config`/separate Web API. Core MVC (.NET 9/10) = Cross-platform/Kestrel/`Program.cs`/`appsettings.json`/built-in DI/unified `Controller` + `ControllerBase`/Tag Helpers/View Components.
- **Request Life Cycle:** Middleware → Routing → Authorization Filters → Resource Filters → Controller Factory/DI → Model Binding & Validation → Action Filters → Action Method → (Exception Filters if error) → Result Filters → Razor View Engine → Response.
- **Value Provider Priority:** `1. Form` → `2. Route` → `3. QueryString` (override with `[FromForm]`, `[FromRoute]`, `[FromQuery]`, `[FromBody]`).
- **Overposting Prevention:** Use dedicated **ViewModels/InputModels** (best), or `[Bind(nameof(...))]` / `[BindNever]`.
- **State Passing:**
  - `ViewData` / `ViewBag`: Current request only (`ViewBag` is `dynamic` over `ViewData`).
  - `TempData`: Survives 1 redirect (PRG pattern); MVC 5 = Session-backed, Core = Encrypted Cookie-backed (`Keep()` / `Peek()`).
- **Partials & Widgets:**
  - Partial Views: `@await Html.PartialAsync("_Name")` or `<partial name="_Name" />` (avoid sync `Html.Partial` in Core).
  - Child Actions (`@Html.Action` in MVC 5) → replaced by **View Components** (`InvokeAsync`) in Core.
- **Filter Execution Order:** `Authorization` → `Resource` → `Action` → `Exception` → `Result` (unwinds in reverse).
- **ModelState Gotcha:** Input Tag Helpers/HTML Helpers read from `ModelState` before `Model`; call `ModelState.Remove("Prop")` to display modified values on POST return.
- **Security Essentials:** Always use `ModelState.IsValid` server-side, `[ValidateAntiForgeryToken]` on cookie-auth POSTs, `LocalRedirect()` for `returnUrl`, and avoid `@Html.Raw()` on untrusted input.
