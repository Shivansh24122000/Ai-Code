# Category 3: ASP.NET Web Forms — Interview Preparation Guide

> **Target Profile:** 2–3 Years Experience .NET Full-Stack Developer (maintaining legacy ASP.NET Web Forms + ADO.NET systems like **RSK** and migrating to **Angular + .NET 10 Web API + EF Core**).  
> **Baseline:** Contrasts legacy **.NET Framework 4.x / ASP.NET Web Forms** against modern **.NET 9 / .NET 10, ASP.NET Core, EF Core 9/10, and Angular/React**.

---

## Table of Contents
- [Level 1 – Beginner (Q1–Q6)](#level-1--beginner)
- [Level 2 – Intermediate (Q7–Q12)](#level-2--intermediate)
- [Level 3 – Experienced (2–3 Years) (Q13–Q19)](#level-3--experienced-23-years)
- [Level 4 – Tricky and Follow-up Questions (Q20–Q24)](#level-4--tricky-and-follow-up-questions)
- [Quick Revision Cheat Sheet](#quick-revision-cheat-sheet)

---

## Level 1 – Beginner

### Q1. What is ASP.NET Web Forms, and how does it simulate an event-driven model over stateless HTTP?
**Difficulty:** Beginner  
**Priority:** Must Know  

**Interview Answer:**  
ASP.NET Web Forms is a legacy server-side web framework on the .NET Framework designed to let desktop (WinForms) developers build web applications using a drag-and-drop, event-driven programming model. Because HTTP (Hypertext Transfer Protocol) is inherently stateless, Web Forms simulates state and desktop-like events (such as `Button_Click` or `SelectedIndexChanged`) using **PostBacks**, hidden form fields (`__VIEWSTATE`, `__EVENTTARGET`, `__EVENTARGUMENT`), and a server-side **Page Life Cycle** that reconstructs the page object on every request, executes the event handler, and sends back rendered HTML.

**Detailed Explanation:**  
In a stateless HTTP request/response cycle, the web server forgets everything about a page once it finishes sending the HTML response. Web Forms bridges this gap using three mechanisms:
1. **Code-Behind Separation:** Each `.aspx` markup file is paired with a `.aspx.cs` class inheriting from `System.Web.UI.Page`.
2. **PostBack Mechanism:** User actions submit the entire `<form runat="server">` back to the same URL via HTTP `POST`. JavaScript helper `__doPostBack(eventTarget, eventArgument)` records which control triggered the action.
3. **ViewState:** A Base64-encoded hidden field (`__VIEWSTATE`) stores control property values across requests so the server can restore the page state before firing your C# event handler.

**Modern Contrast:** Modern **ASP.NET Core** (Web API + Angular/React SPA) embraces HTTP's statelessness. Instead of sending full HTML and ViewState on every click, Angular/React handles UI events in the browser and calls lightweight RESTful JSON endpoints on a .NET 10 Web API.

**Practical Example:**  
In a legacy RSK portal page, clicking an `<asp:Button ID="btnSubmit" OnClick="btnSubmit_Click" />` submits the HTML form to the server. ASP.NET instantiates the page class, restores dropdown selections from `Request.Form` and `__VIEWSTATE`, invokes `btnSubmit_Click` in C#, and returns a brand-new HTML document.

**Code Example:**
```aspx
<%-- Register.aspx --%>
<asp:TextBox ID="txtName" runat="server" />
<asp:Button ID="btnSave" runat="server" Text="Save" OnClick="btnSave_Click" />
<asp:Label ID="lblStatus" runat="server" />
```
```csharp
// Register.aspx.cs
protected void btnSave_Click(object sender, EventArgs e)
{
    lblStatus.Text = $"Saved: {txtName.Text}";
}
```

**Follow-up Questions:**
- *Q: Can a Web Forms page have multiple `<form runat="server">` tags?*  
  **A:** No, a single `.aspx` page can have only one `<form runat="server">` because ViewState and PostBack routing rely on one unified form submission.
- *Q: What is the difference between `.aspx` and `.aspx.cs`?*  
  **A:** `.aspx` holds declarative HTML/server-control markup; `.aspx.cs` holds the C# code-behind logic. At runtime, ASP.NET compiles the `.aspx` into a class that inherits from the `.aspx.cs` partial class.

**Common Mistake:**  
Thinking the `Page` object stays alive in server memory between user clicks like a WinForms window. In reality, the `Page` instance is created and garbage-collected on **every single HTTP request**.

---

### Q2. What is PostBack, and why is `IsPostBack` critical in `Page_Load`?
**Difficulty:** Beginner  
**Priority:** Must Know  

**Interview Answer:**  
A **PostBack** occurs when an ASP.NET Web Forms page submits its form data back to the same page on the server for processing—for example, when clicking a button or changing a dropdown with `AutoPostBack="true"`. `Page.IsPostBack` is a boolean property that returns `false` on the initial `GET` request and `true` on subsequent `POST` form submissions. Checking `if (!IsPostBack)` in `Page_Load` is critical so you only bind initial data (like dropdowns or grids) once, preventing you from overwriting user selections or wasting database calls on every button click.

**Detailed Explanation:**  
Because `Page_Load` runs **before** control event handlers (like `btnSave_Click`), if you populate a `DropDownList` unconditionally in `Page_Load`, ASP.NET will re-bind the dropdown from the database on every PostBack, resetting `SelectedIndex` to `0` right before your `btnSave_Click` handler reads `ddlDistrict.SelectedValue`.

**Practical Example:**  
In an RSK student registration form, you load the list of districts from SQL Server when the page first opens (`!IsPostBack`). When the user selects a district and clicks "Submit", `IsPostBack` is `true`, so the page skips re-fetching districts and preserves the user's chosen district ID.

**Code Example:**
```csharp
protected void Page_Load(object sender, EventArgs e)
{
    if (!IsPostBack)
    {
        // Runs ONLY on initial GET request
        BindDistrictDropdown();
        BindStudentGrid();
    }
}
```

**Follow-up Questions:**
- *Q: How does ASP.NET know a request is a PostBack?*  
  **A:** It checks whether `Request.Form` (or `Request.QueryString` if form method is GET) contains `__VIEWSTATE` or `__EVENTTARGET` (or matches the page's form submission).
- *Q: What is a Cross-Page PostBack?*  
  **A:** Setting `PostBackUrl="~/Target.aspx"` on a Button posts form data to a different page, accessible via `Page.PreviousPage` (where `PreviousPage.IsCrossPagePostBack` is `true`).

**Common Mistake:**  
Forgetting `if (!IsPostBack)` around `GridView.DataBind()` or `DropDownList.DataBind()`, causing selected values, checkbox states, or edited grid textboxes to reset on every click.

---

### Q3. What is the difference between HTML Controls, HTML Server Controls, and Web Server Controls, and how does `AutoPostBack` work?
**Difficulty:** Beginner  
**Priority:** Must Know  

**Interview Answer:**  
Standard **HTML Controls** (e.g., `<input type="text">`) exist only on the client and are invisible to C# code-behind. Adding `runat="server"` turns them into **HTML Server Controls** (`HtmlInputText`), giving them server-side access and state while keeping 1-to-1 HTML tag mapping. **Web Server Controls** (`<asp:TextBox>`, `<asp:GridView>`) belong to `System.Web.UI.WebControls`, provide rich properties, ViewState, validation, and abstraction over HTML. `AutoPostBack="true"` on controls like `DropDownList` or `CheckBox` injects an `onchange`/`onclick` JavaScript call to `__doPostBack()` so changing the value immediately posts back to the server.

**Detailed Explanation:**  
| Feature | HTML Control | HTML Server Control (`runat="server"`) | Web Server Control (`<asp:...>`) |
| :--- | :--- | :--- | :--- |
| **Namespace** | None (pure client HTML) | `System.Web.UI.HtmlControls` | `System.Web.UI.WebControls` |
| **Server-side Access** | No (only via `Request.Form`) | Yes | Yes |
| **ViewState Support** | No | Yes (basic) | Yes (full) |
| **AutoPostBack** | Manual JS required | Manual JS required | Built-in (`AutoPostBack="true"`) |
| **Use Case** | Static markup / JS-heavy UI | Migrating static HTML to Web Forms | Rich data binding, grids, validation |

**Practical Example:**  
A cascading dropdown (State → District) uses `<asp:DropDownList ID="ddlState" runat="server" AutoPostBack="true" OnSelectedIndexChanged="ddlState_SelectedIndexChanged" />`. Selecting a state triggers `__doPostBack('ddlState', '')`, which runs `ddlState_SelectedIndexChanged` on the server to populate `ddlDistrict`.

**Code Example:**
```aspx
<asp:DropDownList ID="ddlState" runat="server" 
    AutoPostBack="true" 
    OnSelectedIndexChanged="ddlState_SelectedIndexChanged" />
```
```html
<!-- Rendered HTML in Browser -->
<select name="ddlState" id="ddlState" onchange="javascript:setTimeout('__doPostBack(\'ddlState\',\'\')', 0)">
```

**Follow-up Questions:**
- *Q: Why do `Button` controls not have an `AutoPostBack` property?*  
  **A:** Because a `<asp:Button>` renders as `<input type="submit">`, which natively submits the form on click.
- *Q: Why are Web Server Controls heavier than HTML controls?*  
  **A:** They participate in ViewState serialization, generate verbose `ctl00$ContentPlaceHolder1$...` IDs, and emit extra JavaScript/table markup.

**Common Mistake:**  
Expecting `SelectedIndexChanged` on a `DropDownList` to fire immediately when the user picks an item without setting `AutoPostBack="true"`. Without it, the event is queued and only fires on the *next* button PostBack.

---

### Q4. What is ViewState in ASP.NET Web Forms, and how does it work under the hood?
**Difficulty:** Beginner  
**Priority:** Must Know  

**Interview Answer:**  
**ViewState** is a client-side state management mechanism used by ASP.NET Web Forms to preserve page and control values across PostBacks for the same page. Before rendering the HTML, ASP.NET serializes the `StateBag` of all controls into a **Base64-encoded** string and places it inside a hidden `<input type="hidden" name="__VIEWSTATE">` field. On the next PostBack, ASP.NET decodes this string, verifies its **MAC (Message Authentication Code)** signature to detect tampering, and restores control properties.

**Detailed Explanation:**  
1. **Serialization (`SaveViewState`):** Uses `LosFormatter` (Limited Object Serialization) to serialize primitive types, arrays, and `StateBag` entries into a compact binary format, then Base64-encodes it.
2. **Security (MAC Validation):** By default (`EnableViewStateMac="true"`, enforced permanently since .NET 4.5.2), ASP.NET appends an HMAC-SHA256 hash using the server's `<machineKey>` so users cannot tamper with `__VIEWSTATE` in browser DevTools. (Note: Base64 is **encoding, not encryption**—anyone can decode it unless `ViewStateEncryptionMode="Always"` is set.)
3. **Bloat Issues:** Large controls like `GridView` store all bound rows in ViewState by default. A 500-row GridView can generate hundreds of kilobytes of `__VIEWSTATE`, slowing down every single request/response (especially on mobile or slow networks).

**Code Example:**
```csharp
// Storing a custom value in ViewState (must be [Serializable])
ViewState["CurrentPageIndex"] = 3;

// Reading it back safely on PostBack
int pageIndex = ViewState["CurrentPageIndex"] != null 
    ? (int)ViewState["CurrentPageIndex"] 
    : 0;
```

**Follow-up Questions:**
- *Q: Is ViewState encrypted by default?*  
  **A:** No! It is Base64-encoded and MAC-signed (tamper-proof, not confidential). Sensitive data like passwords or connection strings should **never** be placed in ViewState unless encryption is enabled, and ideally should stay on the server.
- *Q: Can ViewState be shared across different `.aspx` pages?*  
  **A:** No, ViewState is strictly scoped to a single page across its own PostBacks.

**Common Mistake:**  
Storing large `DataTable` or `List<T>` objects in `ViewState["MyData"]`—this doubles network payload on every click and degrades TTFB (Time to First Byte).

---

### Q5. What are Master Pages in ASP.NET Web Forms, and how do `ContentPlaceHolder` and `FindControl` work?
**Difficulty:** Beginner  
**Priority:** Frequently Asked  

**Interview Answer:**  
**Master Pages** (`.master`) provide a consistent layout template—such as header, navigation bar, and footer—shared across multiple content pages (`.aspx`), similar to `_Layout.cshtml` in MVC/Razor or a root Shell Component in Angular. A Master Page defines `<asp:ContentPlaceHolder>` regions where child pages inject their markup using `<asp:Content ContentPlaceHolderID="...">`. Because a Master Page acts as a **NamingContainer**, accessing a control inside it from a content page requires `Master.FindControl("ControlID")`, or exposing a public property on the Master Page.

**Detailed Explanation:**  
At runtime, the Master Page is actually instantiated as a child control inside the Content Page's control tree, and its `ContentPlaceHolder` controls are merged with the Content Page's `Content` controls. Because `INamingContainer` prefixes child control IDs (e.g., `ctl00$ContentPlaceHolder1$txtName`), calling `this.FindControl("txtName")` at the page root returns `null` unless you search inside the specific `ContentPlaceHolder`.

**Practical Example:**  
In an RSK admin portal, `Site.Master` displays the logged-in user's name in `<asp:Label ID="lblUserName" runat="server" />`. A child page updates or reads it via a strongly-typed Master property (`<%@ MasterType VirtualPath="~/Site.Master" %>`) instead of fragile `FindControl` casting.

**Code Example:**
```aspx
<%-- ChildPage.aspx --%>
<%@ Page Title="Dashboard" MasterPageFile="~/Site.Master" Language="C#" AutoEventWireup="true" CodeBehind="Dashboard.aspx.cs" Inherits="App.Dashboard" %>
<%@ MasterType VirtualPath="~/Site.Master" %>

<asp:Content ID="Content1" ContentPlaceHolderID="MainContent" runat="server">
    <h2>Dashboard</h2>
</asp:Content>
```
```csharp
// Option 1: Using FindControl (weakly typed)
Label lbl = Master.FindControl("lblUserName") as Label;
if (lbl != null) lbl.Text = "Shivansh";

// Option 2: Strongly-typed via <%@ MasterType %> (Best Practice)
Master.UserNameText = "Shivansh";
```

**Follow-up Questions:**
- *Q: In what order do `Page_Load` events fire between a Master Page and a Content Page?*  
  **A:** `ContentPage.Page_Init` → `MasterPage.Page_Init` (Init goes bottom-up: Master `Init` runs *before* Content `Init`!) → `ContentPage.Page_Load` → `MasterPage.Page_Load` (`Load` goes top-down: Content `Load` runs *before* Master `Load`).
- *Q: Can Master Pages be nested?*  
  **A:** Yes, a `.master` file can specify its own `MasterPageFile` attribute to create nested layouts.

**Common Mistake:**  
Calling `FindControl("txtEmail")` directly on `Page` when `txtEmail` is inside a `ContentPlaceHolder` or `GridView` row—`FindControl` is **not recursive** and only searches immediate children of the container.

---

### Q6. What are the Validation Controls in ASP.NET Web Forms, and how do `ValidationGroup` and Client vs Server validation work?
**Difficulty:** Beginner  
**Priority:** Frequently Asked  

**Interview Answer:**  
ASP.NET Web Forms provides built-in validator controls that perform both **client-side JavaScript validation** (instant feedback without PostBack) and **server-side validation** (secure fallback if JS is disabled or bypassed). The six validators are `RequiredFieldValidator`, `RegularExpressionValidator`, `CompareValidator`, `RangeValidator`, `CustomValidator`, and `ValidationSummary`. When a single page has multiple forms (like Login and Register), `ValidationGroup` isolates validation so clicking "Login" only validates Login fields.

**Detailed Explanation:**  
- **RequiredFieldValidator:** Ensures a field is not empty (or changed from `InitialValue`).
- **RegularExpressionValidator:** Matches input against a regex (e.g., email, phone, Aadhaar/PAN format).
- **CompareValidator:** Compares two controls (e.g., Password vs Confirm Password) or checks data type (`Operator="DataTypeCheck"`).
- **RangeValidator:** Checks if a value falls between `MinimumValue` and `MaximumValue` (numbers, dates, strings).
- **CustomValidator:** Runs custom JS (`ClientValidationFunction`) and/or C# (`OnServerValidate`).
- **ValidationSummary:** Displays all error messages in one place or as a JS alert.

**Always check `if (Page.IsValid)` on the server**, because an attacker can bypass client-side JS validation using Postman or browser DevTools.

**Code Example:**
```aspx
<asp:TextBox ID="txtEmail" runat="server" />
<asp:RequiredFieldValidator ID="rfvEmail" runat="server"
    ControlToValidate="txtEmail" ErrorMessage="Email is required"
    ValidationGroup="LoginGroup" Display="Dynamic" />

<asp:Button ID="btnLogin" runat="server" Text="Login"
    ValidationGroup="LoginGroup" OnClick="btnLogin_Click" />
```
```csharp
protected void btnLogin_Click(object sender, EventArgs e)
{
    if (!Page.IsValid) return; // Critical server-side guard
    // Proceed with login
}
```

**Follow-up Questions:**
- *Q: How do you make a "Cancel" button skip validation?*  
  **A:** Set `CausesValidation="false"` on the Cancel button.
- *Q: Why might `UnobtrusiveValidationMode` throw a jQuery error in .NET 4.5+ Web Forms?*  
  **A:** .NET 4.5 enabled `UnobtrusiveValidationMode` by default, which requires registering jQuery in `ScriptManager.ScriptResourceMapping` (or setting `ValidationSettings:UnobtrusiveValidationMode` to `None` in `Web.config`).

**Common Mistake:**  
Assuming client-side validation is enough and omitting `if (Page.IsValid)` in the server-side click handler.

---

## Level 2 – Intermediate

### Q7. Explain the ASP.NET Web Forms Page Life Cycle in exact order and what happens in each stage.
**Difficulty:** Intermediate  
**Priority:** Must Know  

**Interview Answer:**  
The ASP.NET Web Forms Page Life Cycle executes in a strict sequence on every request: **PreInit → Init → InitComplete → PreLoad → Load → Control/PostBack Event Handling → LoadComplete → PreRender → PreRenderComplete → SaveStateComplete → Render → Unload**. Understanding this order is essential because ViewState and PostBack form values are only loaded between `InitComplete` and `Load`, while control click events run *after* `Load` and *before* `PreRender`.

**Detailed Explanation:**  
| Stage | Event / Method | What Happens & What You Should Do Here |
| :--- | :--- | :--- |
| **1. PreInit** | `Page_PreInit` | First event. MasterPage and Theme are not applied yet. **Use for:** Dynamically setting `MasterPageFile`, `Theme`, or creating dynamic controls. |
| **2. Init** | `Page_Init` | All controls are initialized with their declarative properties. **Use for:** Reading/initializing control properties; recreating dynamic controls before ViewState loads. |
| **3. InitComplete** | `Page_InitComplete` | Initialization finishes; ViewState tracking begins. |
| *(Internal)* | `LoadViewState` & `LoadPostData` | *(PostBack only)* Restores `__VIEWSTATE` and applies `Request.Form` values to controls. |
| **4. PreLoad** | `Page_PreLoad` | Runs right after ViewState & PostData are loaded, before `Page_Load`. |
| **5. Load** | `Page_Load` | Page and child controls' `Load` events fire. **Use for:** Initial data binding inside `if (!IsPostBack)` and checking user state. |
| **6. Event Handling** | `btn_Click`, `SelectedIndexChanged` | *(PostBack only)* Fires `RaisePostDataChangedEvent` and `RaisePostBackEvent` (your button/dropdown handlers). |
| **7. LoadComplete** | `Page_LoadComplete` | Runs after all PostBack events finish. |
| **8. PreRender** | `Page_PreRender` | Final chance to modify control UI/properties before HTML generation and ViewState saving. |
| **9. SaveStateComplete** | `Page_SaveStateComplete` | `SaveViewState` has finished; `__VIEWSTATE` is finalized. UI changes after this are not saved in ViewState. |
| **10. Render** | `Render(HtmlTextWriter)` | Not an event—a method that writes HTML output to the response stream. |
| **11. Unload** | `Page_Unload` | Page is fully rendered. **Use for:** Closing files/DB connections/logging. Never modify UI or `Response` here! |

**Mnemonic:** **SILVER** (Start, Init, Load, Validation/Events, Render, Unload) — or *"Please Initial Load Events PreRender Save Render Unload"*.

**Follow-up Questions:**
- *Q: In `Init` vs `Load`, which order do Page and Child Controls fire?*  
  **A:** `Init` fires **bottom-up** (child controls first, then Page). `Load` and `PreRender` fire **top-down** (Page first, then child controls).
- *Q: Can you access `txtName.Text` inside `Page_Init` on a PostBack?*  
  **A:** No, `txtName.Text` will still have its default value because `LoadPostData` and `LoadViewState` haven't run yet.

**Common Mistake:**  
Trying to read `TextBox.Text` in `Page_Init` or trying to modify `MasterPageFile` in `Page_Load` (throws `InvalidOperationException` because `MasterPageFile` can only be set in `PreInit`).

---

### Q8. Compare Client-Side vs Server-Side State Management in ASP.NET Web Forms.
**Difficulty:** Intermediate  
**Priority:** Must Know  

**Interview Answer:**  
Web Forms splits state management into **Client-Side** (stored in the browser/HTML: `ViewState`, `HiddenField`, `Cookies`, `QueryString`, `ControlState`) and **Server-Side** (stored on the server: `Session`, `Application`, `Cache`). Client-side options save server memory but increase network payload and can be inspected/tampered with if unprotected. Server-side options keep sensitive data off the client and support rich objects, but consume server RAM or external storage (SQL/Redis) and require careful expiration/concurrency handling.

**Detailed Explanation:**  
- **Client-Side:**
  - **ViewState:** Page-scoped, Base64 + MAC-signed, automatic for server controls.
  - **ControlState:** Critical control state (like `GridView` page index) that persists even if `EnableViewState="false"`.
  - **HiddenField:** `<asp:HiddenField>` — easy to read/write from both client JS and server C#, not MAC-protected!
  - **Cookies:** Small key-value pairs (max ~4 KB) sent on every HTTP request; use `HttpOnly` and `Secure` flags.
  - **QueryString:** URL parameters (`?id=101`); bookmarkable, max ~2048 chars, visible to users.
- **Server-Side:**
  - **Session:** Per-user dictionary (`Session["UserId"]`), expires after inactivity (default 20 min).
  - **Application:** Global dictionary shared across **all** users for the app's lifetime.
  - **Cache (`System.Web.Caching.Cache`):** Global shared memory with expiration policies (sliding/absolute) and cache dependencies.

#### Comparison Table: ViewState vs Session
| Feature | ViewState | Session |
| :--- | :--- | :--- |
| **Storage Location** | Client (`__VIEWSTATE` hidden field) | Server memory (`InProc`) or StateServer/SQL |
| **Scope** | Single `.aspx` page (across PostBacks) | Entire user session across all pages |
| **Bandwidth Impact** | High (sent back & forth on every PostBack) | Zero network payload (only a small SessionID cookie) |
| **Security** | Visible if Base64-decoded (unless encrypted); MAC-checked | Secure (never leaves the server) |
| **Lifetime** | Until user navigates away or closes page | Until `Session.Abandon()` or timeout (default 20 min) |
| **Best Used For** | UI control state, sort direction, page index | Logged-in user ID, roles, shopping cart |

**Follow-up Questions:**
- *Q: What is the difference between `Application` state and `Cache`?*  
  **A:** Both are global and server-side, but `Cache` supports automatic expiration (absolute/sliding), memory pressure eviction, and file/SQL dependencies, whereas `Application` stays in memory until explicitly removed or the app restarts.
- *Q: What is Cookieless Session?*  
  **A:** Configuring `cookieless="UseUri"` embeds the Session ID in the URL (`/(S(xyz123))/Home.aspx`), though this is discouraged due to session fixation security risks.

**Common Mistake:**  
Storing user authentication flags or role IDs in a `HiddenField` or `QueryString` without server-side validation—users can edit them in seconds.

---

### Q9. Explain Session State modes (`InProc`, `StateServer`, `SQLServer`, `Custom`) and Application State thread-safety.
**Difficulty:** Intermediate  
**Priority:** Must Know  

**Interview Answer:**  
ASP.NET Web Forms supports four Session State modes: **InProc** (default, fast, stored in IIS worker process `w3wp.exe` memory, lost on recycle), **StateServer** (out-of-process Windows service `aspnet_state.exe`, survives IIS recycles), **SQLServer** (persisted in SQL Server `ASPState` database, survives server reboots and works in web farms), and **Custom** (e.g., Redis). For **Application State**, because it is shared across all concurrent user threads, you must wrap writes in `Application.Lock()` and `Application.UnLock()` (inside `try/finally`) to prevent race conditions.

**Detailed Explanation:**  
1. **InProc:** Fastest, no serialization required, and the *only* mode where `Session_End` fires in `Global.asax`. Fails in web farms (unless sticky sessions are used) and loses all sessions when IIS recycles.
2. **StateServer & SQLServer:** Require all objects stored in `Session` to be marked `[Serializable]`. They survive IIS app pool recycles and support multi-server load balancing.
3. **Application State Concurrency:** Multiple users hitting `Application["VisitorCount"] = (int)Application["VisitorCount"] + 1;` simultaneously will cause lost updates without locking.

**Code Example:**
```xml
<!-- Web.config: Switching to SQLServer Session Mode -->
<sessionState mode="SQLServer" 
              sqlConnectionString="data source=DBServer;Integrated Security=SSPI;" 
              timeout="30" />
```
```csharp
// Thread-safe Application State update (e.g., in Global.asax)
Application.Lock();
try
{
    int count = (int)(Application["ActiveUsers"] ?? 0);
    Application["ActiveUsers"] = count + 1;
}
finally
{
    Application.UnLock(); // Always unlock in finally!
}
```

**Follow-up Questions:**
- *Q: Are Session objects thread-safe across simultaneous AJAX requests from the same user?*  
  **A:** ASP.NET acquires an exclusive reader/writer lock on the Session per request, so two simultaneous AJAX requests from the *same* user that both use writable Session will execute **sequentially** (blocking each other), unless the page sets `EnableSessionState="ReadOnly"`.
- *Q: How does modern ASP.NET Core handle Session differently?*  
  **A:** ASP.NET Core uses `IDistributedCache` (Memory/Redis/SQL) with explicit `ISession` (`SetString`/`GetInt32`) and does **not** lock requests sequentially.

**Common Mistake:**  
Forgetting `[Serializable]` on a custom `UserSession` class when migrating from `InProc` to `StateServer` or `SQLServer`, causing a runtime `SerializationException`.

---

### Q10. Compare `DataGrid`, `GridView`, and `Repeater` controls, and explain `RowDataBound`, paging, and sorting.
**Difficulty:** Intermediate  
**Priority:** Must Know  

**Interview Answer:**  
`DataGrid` was the .NET 1.x tabular control, replaced in .NET 2.0+ by **`GridView`**, which adds automatic paging, sorting, editing, `DataKeyNames`, and `EmptyDataTemplate` out of the box—at the cost of heavy HTML `<table>` markup and large ViewState. **`Repeater`** is a lightweight, template-driven control that emits zero default HTML, giving developers complete control over markup (e.g., Bootstrap cards or `<ul>/<li>`), though it lacks built-in paging or sorting. `RowDataBound` fires once per row during `DataBind()`, allowing conditional formatting or child control lookups.

#### Comparison Table: GridView vs Repeater
| Feature | GridView | Repeater |
| :--- | :--- | :--- |
| **Rendered HTML** | Always renders an HTML `<table>` | Zero default HTML; 100% custom templates |
| **Built-in Paging & Sorting** | Yes (`AllowPaging`, `AllowSorting`) | No (must implement manually) |
| **Built-in Edit / Delete** | Yes (`CommandField`, `RowEditing`) | Manual via `ItemCommand` |
| **ViewState Footprint** | Heavy (stores row data + control state) | Very light (especially with `EnableViewState="false"`) |
| **Row Binding Event** | `OnRowDataBound` (`GridViewRowEventArgs`) | `OnItemDataBound` (`RepeaterItemEventArgs`) |
| **Best Use Case** | Internal admin/CRUD data tables | Public-facing UI, cards, custom lists |

**Practical Example:**  
In an RSK dashboard, `GridView` displays student applications. In `RowDataBound`, if `Status == "Rejected"`, you highlight the row in red. Always check `if (e.Row.RowType == DataControlRowType.DataRow)` to skip header/footer rows.

**Code Example:**
```csharp
protected void gvStudents_RowDataBound(object sender, GridViewRowEventArgs e)
{
    if (e.Row.RowType == DataControlRowType.DataRow)
    {
        string status = DataBinder.Eval(e.Row.DataItem, "Status")?.ToString();
        if (status == "Rejected")
        {
            e.Row.CssClass = "table-danger";
        }
    }
}

protected void gvStudents_PageIndexChanging(object sender, GridViewPageEventArgs e)
{
    gvStudents.PageIndex = e.NewPageIndex;
    BindStudentGrid(); // Must re-bind after changing PageIndex
}
```

**Follow-up Questions:**
- *Q: What is the difference between `GridView` default paging and custom paging?*  
  **A:** Default paging fetches **all** rows from SQL Server into memory and discards everything except the current page—terrible for 100k+ rows. Custom paging (`AllowCustomPaging="true"` + `VirtualItemCount`) fetches only the requested 10–20 rows using SQL `OFFSET/FETCH`.
- *Q: What happens if you don't handle `PageIndexChanging` when `AllowPaging="true"`?*  
  **A:** Clicking page 2 throws an unhandled `HttpException`: *"The GridView fired event PageIndexChanging which wasn't handled."*

**Common Mistake:**  
Not checking `e.Row.RowType == DataControlRowType.DataRow` inside `RowDataBound`, causing `NullReferenceException` when `RowDataBound` runs for the `Header` or `Pager` row.

---

### Q11. What is the difference between User Controls (`.ascx`) and Custom Server Controls?
**Difficulty:** Intermediate  
**Priority:** Good to Know  

**Interview Answer:**  
A **User Control (`.ascx`)** is a composite UI fragment built declaratively with markup and code-behind—very similar to a miniature `.aspx` page (or an Angular component). It is quick to create for project-specific reuse (like a shared Address block or Header), but cannot be compiled into a standalone DLL for Visual Studio Toolbox drag-and-drop across different solutions. A **Custom Server Control** is a pure C# class (inheriting from `WebControl` or `CompositeControl`) compiled into an assembly (`.dll`), ideal for redistributable UI libraries across multiple applications.

**Detailed Explanation:**  
- **User Control (`.ascx`):**
  - Registered on a page using `<%@ Register Src="~/Controls/Address.ascx" TagPrefix="uc" TagName="Address" %>`.
  - Cannot be loaded directly in a browser URL.
  - Shares the host page's Life Cycle (`Page_Init` / `Page_Load`).
- **Custom Server Control (`.cs`):**
  - Overrides `RenderContents(HtmlTextWriter writer)` or `CreateChildControls()`.
  - Can be installed in the GAC (Global Assembly Cache) or distributed via NuGet/DLL.

**Code Example:**
```aspx
<%-- Using a User Control inside an .aspx page --%>
<%@ Register Src="~/Controls/PagingBar.ascx" TagPrefix="uc" TagName="PagingBar" %>
<uc:PagingBar ID="ucPager" runat="server" PageSize="20" OnPageChanged="ucPager_PageChanged" />
```

**Follow-up Questions:**
- *Q: How does a User Control communicate with its parent `.aspx` page?*  
  **A:** By exposing a public `event EventHandler` in the `.ascx.cs` that the parent page subscribes to—avoiding tight coupling like `this.Parent.Page`.
- *Q: Can you output-cache a User Control independently of the main page?*  
  **A:** Yes! Partial Page Caching allows adding `<%@ OutputCache Duration="60" VaryByParam="None" %>` on a `.ascx` while keeping the rest of the page dynamic.

**Common Mistake:**  
Hardcoding references to parent page controls inside a `.ascx` file, which destroys reusability.

---

### Q12. How does Forms Authentication and `Web.config` authorization (`<location>`, `<authorization>`) work in ASP.NET Web Forms?
**Difficulty:** Intermediate  
**Priority:** Frequently Asked  

**Interview Answer:**  
**Forms Authentication** uses an encrypted HTTP cookie (`.ASPXAUTH`) to identify logged-in users. In `Web.config`, `<authentication mode="Forms">` defines the `loginUrl` and `timeout`, while `<authorization>` rules (`<deny users="?" />` to block anonymous users) restrict access to folders or pages. When an unauthenticated user requests a protected `.aspx` page, ASP.NET automatically redirects them to `loginUrl` with a `ReturnUrl` query string. On successful login, `FormsAuthentication.RedirectFromLoginPage` issues the auth cookie and redirects back.

**Detailed Explanation:**  
- **Wildcards in `<authorization>`:** `?` means anonymous (unauthenticated) users; `*` means all users.
- **`<location path="...">`:** Allows overriding authorization rules for specific pages (e.g., `ForgotPassword.aspx`) or admin folders (`Admin/`).
- **Modern Contrast:** Modern **.NET 10 Web API + Angular** uses stateless **JWT (JSON Web Token) Bearer** authentication or **ASP.NET Core Identity** with `[Authorize(Roles = "Admin")]` attributes instead of `Web.config` XML rules.

**Code Example:**
```xml
<!-- Web.config -->
<system.web>
  <authentication mode="Forms">
    <forms loginUrl="~/Login.aspx" timeout="30" slidingExpiration="true" />
  </authentication>
  <authorization>
    <deny users="?" /> <!-- Block all anonymous users by default -->
  </authorization>
</system.web>

<!-- Allow anonymous access to Register.aspx -->
<location path="Register.aspx">
  <system.web>
    <authorization>
      <allow users="*" />
    </authorization>
  </system.web>
</location>
```
```csharp
// Login.aspx.cs
if (ValidateUserInDb(txtUser.Text, txtPass.Text))
{
    FormsAuthentication.RedirectFromLoginPage(txtUser.Text, chkRememberMe.Checked);
}
```

**Follow-up Questions:**
- *Q: What is the difference between `Session.Abandon()` and `FormsAuthentication.SignOut()`?*  
  **A:** `FormsAuthentication.SignOut()` removes the `.ASPXAUTH` authentication cookie (logging the user out), whereas `Session.Abandon()` destroys the server-side `Session` dictionary. In a proper Logout button, you should call **both**.
- *Q: Why is `Static` content (CSS/JS) sometimes blocked when `<deny users="?" />` is set?*  
  **A:** If IIS Integrated Pipeline runs managed modules for all requests, you must add `<location>` allow rules for `Content/`, `Scripts/`, or `Styles/` folders so the Login page renders properly.

**Common Mistake:**  
Clearing only `Session.Clear()` on Logout without calling `FormsAuthentication.SignOut()`, leaving the user still authenticated via their `.ASPXAUTH` cookie.

---

## Level 3 – Experienced (2–3 Years)

### Q13. How do you optimize performance in an ASP.NET Web Forms application?
**Difficulty:** Experienced (2–3 Years)  
**Priority:** Must Know  

**Interview Answer:**  
Optimizing a Web Forms app focuses on four main areas: (1) **Reducing ViewState bloat** by setting `EnableViewState="false"` on read-only controls/grids (or `ViewStateMode="Disabled"` at the page level and enabling it only where needed); (2) **Database & Paging optimization** by implementing custom server-side paging (`OFFSET/FETCH`) instead of loading thousands of rows into `GridView`; (3) **Caching** using `@OutputCache` for static/semi-static pages and `MemoryCache` for master data; and (4) **Network & Build hygiene** using `compilation debug="false"` in `Web.config`, bundling/minification, and gzip compression.

**Detailed Explanation:**  
1. **Granular ViewState (`ViewStateMode` in .NET 4.0+):** Set `ViewStateMode="Disabled"` on the `<%@ Page %>` directive and `ViewStateMode="Enabled"` only on the few controls that genuinely need it.
2. **Output Caching:** `<%@ OutputCache Duration="300" VaryByParam="DistrictId" %>` caches the entire rendered HTML in server/kernel memory so subsequent requests skip the Page Life Cycle and DB completely.
3. **Async Page Execution:** For I/O-heavy pages, set `Async="true"` in `<%@ Page %>` and use `RegisterAsyncTask(new PageAsyncTask(LoadDataAsync))` so IIS worker threads aren't blocked waiting on SQL Server or external APIs.
4. **`debug="false"`:** Running `debug="true"` in production disables batch compilation, disables script caching, and prevents memory optimizations.

**Code Example:**
```aspx
<%@ Page Language="C#" Async="true" ViewStateMode="Disabled" ... %>
<%@ OutputCache Duration="120" VaryByParam="CategoryId" %>

<%-- Only this Label needs ViewState --%>
<asp:Label ID="lblSelectedId" runat="server" ViewStateMode="Enabled" />
```

**Follow-up Questions:**
- *Q: What happens if you set `EnableViewState="false"` on a `GridView` that has a "Delete" button?*  
  **A:** If `EnableViewState="false"` is set on the `GridView`, `RowCommand` / `RowDeleting` won't fire on PostBack unless you re-bind the `GridView` in `Page_Init` or `Page_Load` before event handling.
- *Q: Why does `Server.Transfer` perform better than `Response.Redirect`?*  
  **A:** `Response.Redirect` sends an HTTP 302 back to the browser, causing a second round-trip. `Server.Transfer` transfers execution internally on the server, saving a network round-trip (though the browser URL doesn't update).

**Common Mistake:**  
Leaving `<compilation debug="true" />` in production `Web.config`, which severely degrades throughput and memory usage.

---

### Q14. Explain common `UpdatePanel` pitfalls and how `ScriptManager` / partial postbacks actually work under the hood.
**Difficulty:** Experienced (2–3 Years)  
**Priority:** Must Know  

**Interview Answer:**  
Many developers assume an `UpdatePanel` works like a lightweight Angular/React AJAX JSON call—it does **not**. Under the hood, `ScriptManager` intercepts the form submit, sends an asynchronous `XMLHttpRequest` carrying the **entire form payload and full `__VIEWSTATE`**, executes the **complete Page Life Cycle** (`PreInit`, `Init`, `Load`, `Event`, `PreRender`, `Render`) on the server, and returns the re-rendered HTML for that `UpdatePanel` plus a refreshed `__VIEWSTATE`.

**Detailed Explanation:**  
**Common Pitfalls:**
1. **Hidden Performance Bottleneck:** Because the full Page Life Cycle and ViewState still run, wrapping a huge page in one `UpdatePanel` gives zero server-side performance gain—it only removes the browser flicker.
2. **Simultaneous Clicks Drop Requests:** By default, `PageRequestManager` aborts an in-flight async postback if the user clicks another button before the first finishes.
3. **FileUpload Fails:** `<asp:FileUpload>` cannot upload files inside an async `UpdatePanel` unless the upload button is registered as a `<asp:PostBackTrigger>` (forcing a full postback).
4. **jQuery/JS Plugins Break:** After a partial postback replaces DOM elements inside the `UpdatePanel`, previously attached jQuery event handlers (like Datepickers or Select2) stop working unless re-bound in `Sys.WebForms.PageRequestManager.getInstance().add_endRequest(...)`.

**Code Example:**
```aspx
<asp:ScriptManager ID="sm1" runat="server" />
<asp:UpdatePanel ID="upPanel" runat="server" UpdateMode="Conditional">
    <ContentTemplate>
        <asp:Label ID="lblTime" runat="server" />
        <asp:Button ID="btnRefresh" runat="server" Text="Refresh" OnClick="btnRefresh_Click" />
        <asp:FileUpload ID="fuDoc" runat="server" />
        <asp:Button ID="btnUpload" runat="server" Text="Upload" OnClick="btnUpload_Click" />
    </ContentTemplate>
    <Triggers>
        <%-- Required so FileUpload performs a full PostBack --%>
        <asp:PostBackTrigger ControlID="btnUpload" />
    </Triggers>
</asp:UpdatePanel>
```

**Follow-up Questions:**
- *Q: What does `UpdateMode="Conditional"` do?*  
  **A:** By default (`Always`), *every* `UpdatePanel` on the page refreshes on any async postback. Setting `UpdateMode="Conditional"` ensures the panel only refreshes if a control inside it triggered the postback, a registered `AsyncPostBackTrigger` fired, or you explicitly call `upPanel.Update()` in C#.
- *Q: What is the modern replacement for `UpdatePanel`?*  
  **A:** Calling a `.NET Web API` JSON endpoint using Angular `HttpClient` / React `fetch` (or TanStack Query) and updating only the affected state in the client DOM.

**Common Mistake:**  
Putting multiple `UpdatePanel` controls on a page with the default `UpdateMode="Always"`, causing all of them to re-render on every single click.

---

### Q15. How do you troubleshoot and fix the "Validation of viewstate MAC failed" error in production?
**Difficulty:** Experienced (2–3 Years)  
**Priority:** Must Know  

**Interview Answer:**  
The *"Validation of viewstate MAC failed"* (`HttpException`) error means the server could not verify the HMAC signature on `__VIEWSTATE` when a PostBack arrived. In production, the #1 cause is an **auto-generated `<machineKey>`** combined with either a **web farm** (Page loaded on Server A, PostBack routed to Server B with a different key) or an **IIS App Pool recycle** between page load and form submission. The permanent fix is configuring a **static, explicit `<machineKey>`** in `Web.config` across all servers.

**Detailed Explanation:**  
Other causes include:
- **Proxy / Firewall / Slow Network Truncation:** A user clicks Submit before a huge `__VIEWSTATE` finishes downloading, or a proxy truncates the POST body.
- **`Cross-Page PostBack` misconfiguration:** Posting a form to another `.aspx` without `PostBackUrl` (e.g., plain HTML `<form action="Other.aspx">`).
- **Idle Timeout:** User leaves the page open for hours, IIS recycles the worker process, generating a new in-memory encryption/validation key.

**Code Example:**
```xml
<!-- Web.config: Explicit static machineKey (never auto-generate in web farms) -->
<system.web>
  <machineKey 
    validationKey="C50B3C89CB21F4F1422FF158A5B42D0E8DB8CB5CDA1742572A487D9401E3400267682B202B746511891C1BAF47F8D25C07F6C39A104696DB51F17C529AD3CABE" 
    decryptionKey="8A9BE8FD67AF6979E7D20198CFEA50DD3D3799C77AF2B72F" 
    validation="HMACSHA256" 
    decryption="AES" />
</system.web>
```

**Follow-up Questions:**
- *Q: Should you fix this by setting `EnableViewStateMac="false"`?*  
  **A:** **Never!** Since .NET 4.5.2, Microsoft ignores `EnableViewStateMac="false"` via security patches because disabling MAC validation opens a critical **Remote Code Execution (RCE)** / deserialization vulnerability.
- *Q: How do you generate a secure `<machineKey>`?*  
  **A:** Using IIS Manager's **Machine Key** feature or a PowerShell cryptographic RNG script—never copy keys from blog posts.

**Common Mistake:**  
Deploying a Web Forms app to a load-balanced environment (2+ servers) without a shared `<machineKey>` in `Web.config`.

---

### Q16. Why does Session data get lost unexpectedly in production (IIS App Pool Recycle / InProc), and how do you handle Session timeouts gracefully?
**Difficulty:** Experienced (2–3 Years)  
**Priority:** Must Know  

**Interview Answer:**  
When using the default **`InProc`** Session mode, Session data lives inside the IIS worker process (`w3wp.exe`). Any event that recycles or restarts the App Pool—such as IIS's default 20-minute idle timeout, reaching memory limits, antivirus scanning `bin/`, or editing `Web.config`—instantly wipes all active user sessions. To prevent this in production, move Session to **`StateServer`**, **`SQLServer`**, or **Redis**, and handle timeouts gracefully by checking for `null` session values or detecting expired sessions in `Page_Init` / `BasePage` and redirecting cleanly to `Login.aspx`.

**Detailed Explanation:**  
- **Why InProc fails:** Even if `sessionState timeout="60"`, IIS's default App Pool **Idle Time-out** is 20 minutes—so if no one hits the site for 20 minutes, IIS kills `w3wp.exe` and wipes all sessions!
- **Graceful Timeout Handling:**
  1. Never cast `Session["UserId"]` directly without null-checking (`(int)Session["UserId"]` throws `NullReferenceException`).
  2. Create a `BasePage : System.Web.UI.Page` that overrides `OnInit` to verify `Session["UserId"] != null` (when `Context.Session.IsNewSession` is true and a session cookie existed, you know the session timed out).
  3. Use a client-side JS warning modal 2 minutes before timeout with a "Keep Alive" ping to a lightweight `.ashx` handler.

**Code Example:**
```csharp
// BasePage.cs — Centralized Session Timeout Guard
public class BasePage : System.Web.UI.Page
{
    protected override void OnInit(EventArgs e)
    {
        base.OnInit(e);
        if (Context.Session != null && Context.Session.IsNewSession)
        {
            string cookieHeader = Request.Headers["Cookie"];
            if (!string.IsNullOrEmpty(cookieHeader) && cookieHeader.Contains("ASP.NET_SessionId"))
            {
                FormsAuthentication.SignOut();
                Response.Redirect("~/Login.aspx?timeout=1", false);
                Context.ApplicationInstance.CompleteRequest();
            }
        }
    }
}
```

**Follow-up Questions:**
- *Q: Why do `InProc` sessions sometimes vanish right after uploading a PDF or creating a folder inside the app directory?*  
  **A:** Modifying files/folders inside the application root (like deleting subdirectories or editing `Web.config`/`Global.asax`) triggers an AppDomain restart in ASP.NET, wiping `InProc` Session and Cache. Store uploads outside the app root!
- *Q: Does `FormsAuthentication` timeout always match `Session` timeout?*  
  **A:** No, they are independent. A user's `Session` can expire while their `.ASPXAUTH` cookie is still valid, causing `User.Identity.IsAuthenticated == true` but `Session["UserId"] == null`.

**Common Mistake:**  
Assuming `Session["UserId"]` is always non-null on pages protected by Forms Authentication, leading to `NullReferenceException` when `InProc` recycles.

---

### Q17. What causes `Invalid postback or callback argument` (Event Validation) errors, and how should you resolve them securely?
**Difficulty:** Experienced (2–3 Years)  
**Priority:** Frequently Asked  

**Interview Answer:**  
`Invalid postback or callback argument` occurs when **`EnableEventValidation="true"`** (enabled by default) detects that a submitted form value was not originally rendered by the server. The most common real-world cause is **client-side JavaScript or jQuery dynamically adding `<option>` items to a `<asp:DropDownList>`** (e.g., via an AJAX call) and then posting the page back—the server rejects the unknown value as a potential spoofing attack. The secure fix is to either replace the `<asp:DropDownList>` with a standard HTML `<select>` (and read `Request.Form`) or register valid values via `ClientScript.RegisterForEventValidation`—**never** disable `EnableEventValidation` globally.

**Detailed Explanation:**  
ASP.NET writes a hidden `__EVENTVALIDATION` field containing hashes of every valid postback argument/value rendered by server controls. If a user (or your own JS) submits an unlisted value, `ClientScriptManager.ValidateEvent` throws an `ArgumentException`.

**Code Example:**
```csharp
// Option 1 (Best): Use standard HTML <select id="ddlCity" name="ddlCity"> for JS-populated dropdowns
string selectedCity = Request.Form["ddlCity"];

// Option 2: Register known values during Render if using <asp:DropDownList>
protected override void Render(HtmlTextWriter writer)
{
    foreach (string cityId in GetValidCityIds())
    {
        ClientScript.RegisterForEventValidation(ddlCity.UniqueID, cityId);
    }
    base.Render(writer);
}
```

**Follow-up Questions:**
- *Q: Can a double-click on a slow page trigger Event Validation errors?*  
  **A:** Yes, if a user clicks a button before the page finishes rendering `__EVENTVALIDATION` at the bottom of the `<form>`, or if nested `<form>` tags accidentally exist in the HTML.
- *Q: Why is setting `EnableEventValidation="false"` dangerous?*  
  **A:** It allows malicious users to submit arbitrary values to controls (such as disabled buttons or unauthorized dropdown IDs), opening **IDOR (Insecure Direct Object Reference)** and privilege escalation risks.

**Common Mistake:**  
Slapping `EnableEventValidation="false"` in `Web.config` or `<%@ Page %>` instead of using a plain HTML `<select>` for AJAX-populated dropdowns.

---

### Q18. How do you migrate a legacy ASP.NET Web Forms + ADO.NET application (like RSK) to Angular + .NET 10 Web API + EF Core without a risky big-bang rewrite?
**Difficulty:** Experienced (2–3 Years)  
**Priority:** Must Know  

**Interview Answer:**  
The industry-standard approach is the **Strangler Fig Pattern** combined with **YARP (Yet Another Reverse Proxy)**. Instead of rewriting the entire app at once, you place YARP in front of the legacy Web Forms app, route all existing URLs to Web Forms initially, and incrementally migrate module-by-module to **Angular + .NET 10 Web API + EF Core**. Each migrated module is routed by YARP to the new Angular/.NET 10 stack while sharing the same SQL Server database and authentication boundary until 100% of the legacy app is retired.

**Detailed Explanation:**  
Step-by-step migration strategy (e.g., for **RSK**):
1. **Deploy YARP Reverse Proxy (.NET 10):** All traffic hits YARP first. Unmigrated `.aspx` routes proxy seamlessly to the existing IIS Web Forms app.
2. **Bridge Authentication & Session:** Use **System.Web Adapters** (`Microsoft.AspNetCore.SystemWebAdapters`) or shared auth cookies/tokens so a user logging into Web Forms doesn't have to log in again when visiting a newly migrated Angular route.
3. **Database & Data Access Modernization:** Keep the existing SQL Server schema intact initially. Gradually replace `SqlConnection`/`SqlDataAdapter`/`DataTable` code with **EF Core 9/10** (via `Scaffold-DbContext` for existing tables) for CRUD, and **Dapper** or `SqlQuery<T>` for complex legacy stored procedures.
4. **Module-by-Module UI Cutover:** Migrate high-value or high-pain modules (e.g., reporting dashboards or complex multi-step forms) into Angular Standalone Components with Signals, calling RESTful .NET 10 Web APIs.

```
[Browser] ---> [YARP Reverse Proxy (.NET 10)]
                  |---> /api/* & /v2/* ---> [.NET 10 Web API + Angular SPA]
                  |---> /*.aspx        ---> [Legacy Web Forms + ADO.NET (IIS)]
```

**Follow-up Questions:**
- *Q: Why avoid a "Big Bang" rewrite?*  
  **A:** Big-bang rewrites freeze new business features for 12–24 months, risk missing undocumented edge cases buried in legacy code-behind/stored procedures, and frequently fail or overrun budgets.
- *Q: How do you handle shared business logic between Web Forms and .NET 10 during migration?*  
  **A:** Extract pure C# business logic into **.NET Standard 2.0** class libraries (which both .NET Framework 4.8 and .NET 10 can reference), or expose it via the new .NET 10 Web API and call it from Web Forms via `HttpClient`.

**Common Mistake:**  
Trying to rewrite the SQL Server database schema *at the same time* as migrating the UI and backend—keep the DB schema stable during the Strangler Fig migration, and refactor schema later.

---

### Q19. What are the architectural limitations of ASP.NET Web Forms compared to ASP.NET Core + Angular/React?
**Difficulty:** Experienced (2–3 Years)  
**Priority:** Must Know  

**Interview Answer:**  
ASP.NET Web Forms has five major architectural limitations: (1) **Tight coupling to `System.Web` and Windows/IIS** (cannot run cross-platform on Linux/Docker); (2) **Poor unit testability** because business logic often mixes with `Page`, `HttpContext.Current`, and `Session`; (3) **Heavy network payloads** from ViewState and full-page PostBacks; (4) **Weak HTML/CSS control** due to auto-generated `ctl00$...` IDs and table-based server controls; and (5) **No native Dependency Injection** in `.aspx.cs` code-behind without workarounds. ASP.NET Core + Angular/React solves all five with clean separation of concerns, lightweight JSON APIs, and cross-platform cloud readiness.

#### Comparison Table: ASP.NET Web Forms vs ASP.NET Core (+ Angular/React)
| Dimension | ASP.NET Web Forms (.NET Framework) | ASP.NET Core (.NET 9/10) + Angular/React |
| :--- | :--- | :--- |
| **Platform & Hosting** | Windows / IIS only (`System.Web.dll`) | Cross-platform (Linux, Docker, Kubernetes, Kestrel) |
| **Architecture** | Event-driven, stateful abstraction over HTTP | Stateless REST/Minimal API + client-side SPA |
| **Payload & Performance** | Heavy (`__VIEWSTATE`, full HTML PostBacks) | Lightweight JSON payloads, high throughput |
| **Dependency Injection** | Not built-in for Pages | First-class built-in DI container |
| **Unit Testability** | Poor (`HttpContext.Current` tight coupling) | High (interfaces, controllers, services easily mocked) |
| **HTML/Frontend Control** | Low (mangled IDs, `<table>` bloat) | 100% control (modern responsive SPA, Signals/Hooks) |
| **Support Status** | Maintenance mode (.NET Framework 4.8.1) | Active LTS/STS innovation (.NET 10) |

**Follow-up Questions:**
- *Q: Is ASP.NET Web Forms completely unsupported?*  
  **A:** .NET Framework 4.8.1 receives security patches as part of Windows, but Web Forms receives **zero new features** and is not part of modern .NET (Core/.NET 5–10).
- *Q: If a team loves component-based C# web development without JavaScript, what is the modern .NET replacement for Web Forms?*  
  **A:** **Blazor** (Server / WebAssembly / Static SSR in .NET 9/10), which offers a modern component/event model without ViewState or `System.Web`.

**Common Mistake:**  
Claiming Web Forms is "dead" without understanding *why* enterprises still run it (decades of stable business logic) and *how* to bridge it cleanly with modern .NET.

---

## Level 4 – Tricky and Follow-up Questions

### Q20. If you dynamically create controls in `Page_Load`, why do they disappear on PostBack or fail to fire click events?
**Difficulty:** Tricky / Follow-up  
**Priority:** Frequently Asked  

**Interview Answer:**  
Dynamic controls added programmatically (`Panel1.Controls.Add(new Button())`) are **not** stored in ViewState—only their *properties* are. On a PostBack, ASP.NET runs `LoadViewState` and `LoadPostData` **between `InitComplete` and `Load`**. If you create the dynamic control in `Page_Load`, it is created *too late* for ASP.NET to restore its ViewState or match its `UniqueID` to the PostBack event, so the click event never fires. You must recreate dynamic controls in **`Page_PreInit` or `Page_Init`** with the exact same `ID`.

**Code Example:**
```csharp
// CORRECT: Recreate dynamic controls in Page_Init on EVERY request
protected void Page_Init(object sender, EventArgs e)
{
    Button btnDynamic = new Button();
    btnDynamic.ID = "btnDynamicSubmit"; // Must be deterministic!
    btnDynamic.Text = "Dynamic Click";
    btnDynamic.Click += BtnDynamic_Click;
    phDynamic.Controls.Add(btnDynamic);
}

protected void BtnDynamic_Click(object sender, EventArgs e)
{
    // Now fires reliably on PostBack!
}
```

**Follow-up Questions:**
- *Q: What if the number of dynamic controls depends on a user's dropdown selection?*  
  **A:** Store the count or metadata in `Session` (or read `Request.Form[ddlCount.UniqueID]` inside `Page_Init`), because `ViewState` isn't loaded yet during `Page_Init`.

**Common Mistake:**  
Wrapping dynamic control creation in `if (!IsPostBack)` inside `Page_Load`—on the very first PostBack, the controls vanish completely from the control tree.

---

### Q21. If `EnableViewState="false"` is set on a TextBox, why does its text STILL persist across PostBacks?
**Difficulty:** Tricky / Follow-up  
**Priority:** Must Know  

**Interview Answer:**  
This is a classic Web Forms interview trap! A `TextBox`'s `Text` property persists across PostBacks even with `EnableViewState="false"` because it implements **`IPostBackDataHandler`**. On every PostBack, ASP.NET automatically reads the user's submitted value directly from **`Request.Form`** during the `LoadPostData` stage—it does not need ViewState for user-editable form inputs (`TextBox`, `CheckBox`, `DropDownList` selected value). ViewState is only needed for *non-form* properties (like `Label.Text`, `BackColor`, `Visible`, or `DropDownList.Items`).

**Practical Example:**  
If you set `txtName.EnableViewState = false;` and `txtName.BackColor = Color.Yellow;` in `!IsPostBack`, on the next PostBack the user's typed text in `txtName.Text` **will** remain, while `BackColor` **will** revert to white.

**Code Example:**
```aspx
<asp:TextBox ID="txtName" runat="server" EnableViewState="false" />
<asp:Label ID="lblResult" runat="server" EnableViewState="false" />
<asp:Button ID="btnPost" runat="server" Text="Submit" />
```
```csharp
protected void Page_Load(object sender, EventArgs e)
{
    if (!IsPostBack)
    {
        txtName.BackColor = System.Drawing.Color.LightYellow; // Lost on PostBack!
        lblResult.Text = "Initial"; // Lost on PostBack!
    }
    // txtName.Text STILL persists on PostBack via Request.Form!
}
```

**Follow-up Questions:**
- *Q: What if the `TextBox` has `ReadOnly="true"` or `Enabled="false"`?*  
  **A:** Browsers do not submit `disabled` inputs in `Request.Form`, and ASP.NET ignores `Request.Form` updates for `ReadOnly="true"` TextBoxes by default—so those *do* rely on ViewState!

**Common Mistake:**  
Assuming `EnableViewState="false"` clears `TextBox.Text` on PostBack—it only stops tracking programmatic property changes, not `Request.Form` input values.

---

### Q22. What happens if you call `Response.Redirect("Page.aspx")` without passing `false` inside a `try-catch` block?
**Difficulty:** Tricky / Follow-up  
**Priority:** Frequently Asked  

**Interview Answer:**  
By default, `Response.Redirect(url)` calls `Response.Redirect(url, endResponse: true)`, which internally invokes `Response.End()` and throws a **`ThreadAbortException`** to immediately halt page execution. If that call is inside a `try { ... } catch (Exception ex)` block, your `catch` block will catch the `ThreadAbortException` and log a false error (and `.NET` automatically re-throws it at the end of the `catch` block). The fix is to call `Response.Redirect(url, false)` followed by `Context.ApplicationInstance.CompleteRequest()`.

**Code Example:**
```csharp
try
{
    SaveRecord();
    // BAD: Throws ThreadAbortException caught by catch(Exception)
    // Response.Redirect("~/Success.aspx");

    // GOOD: Cleanly finishes request without ThreadAbortException
    Response.Redirect("~/Success.aspx", false);
    Context.ApplicationInstance.CompleteRequest();
    return;
}
catch (Exception ex)
{
    LogError(ex);
}
```

**Follow-up Questions:**
- *Q: What happens if you use `Response.Redirect(url, false)` without `return`?*  
  **A:** The remaining code in your method (and subsequent Page Life Cycle events) will still execute before the redirect response is sent, which can cause unintended side effects.

**Common Mistake:**  
Logging thousands of fake `ThreadAbortException: Thread was being aborted` errors in production logs because `Response.Redirect("~/Home.aspx")` was placed inside `try-catch`.

---

### Q23. Why does `Page_PreRender` run *after* Button `Click` events, and what happens if you bind a `GridView` in `PreRender` vs `Load`?
**Difficulty:** Tricky / Follow-up  
**Priority:** Good to Know  

**Interview Answer:**  
`Page_PreRender` runs **after** PostBack event handlers (`btnSave_Click`, `gv_RowDeleting`) so that any data modifications made by those click handlers are reflected in the UI right before HTML rendering and `SaveViewState`. If you bind a `GridView` in `Page_PreRender`, it will automatically show updated records after a Delete/Save click without needing to call `BindGrid()` inside every button handler. However, you cannot read `GridView` rows during `Page_Load` or `btn_Click` if binding only happens in `PreRender`.

**Code Example:**
```csharp
protected void btnDelete_Click(object sender, EventArgs e)
{
    DeleteFromDb(selectedId); // Only modifies DB; no need to call BindGrid() here
}

protected void Page_PreRender(object sender, EventArgs e)
{
    // Always binds the latest state after all click events finish
    BindGrid();
}
```

**Follow-up Questions:**
- *Q: What is the downside of calling `BindGrid()` unconditionally in `Page_PreRender`?*  
  **A:** It queries the database on *every* PostBack (even if an unrelated button was clicked), so you should track a `bool _needsRebind` flag and only bind when needed.

**Common Mistake:**  
Trying to modify ViewState-persisted properties in `Page_SaveStateComplete` or `Render`—by then, `__VIEWSTATE` has already been serialized.

---

### Q24. Why is `GridView` with `DataKeyNames` safer than storing record IDs in a `HiddenField` or `CommandArgument`?
**Difficulty:** Tricky / Follow-up  
**Priority:** Frequently Asked  

**Interview Answer:**  
`GridView.DataKeyNames` stores primary key values (e.g., `StudentId`) inside **ControlState/ViewState**, which is protected by **HMAC validation** on the server. By contrast, a `<asp:HiddenField>` or `<asp:Button CommandArgument='<%# Eval("Id") %>'>` renders the raw ID into plain HTML in the browser. A malicious user can open Chrome DevTools, change `HiddenField.value` from `105` to `106`, and delete or edit another user's record (**IDOR vulnerability**).

**Code Example:**
```aspx
<asp:GridView ID="gvOrders" runat="server" DataKeyNames="OrderId" OnRowDeleting="gvOrders_RowDeleting">
    <Columns>
        <asp:CommandField ShowDeleteButton="true" />
    </Columns>
</asp:GridView>
```
```csharp
protected void gvOrders_RowDeleting(object sender, GridViewDeleteEventArgs e)
{
    // Tamper-proof: retrieved from MAC-validated DataKeys collection
    int orderId = Convert.ToInt32(gvOrders.DataKeys[e.RowIndex].Value);
    DeleteOrder(orderId, CurrentUserId); // Always still verify ownership in DB!
}
```

**Follow-up Questions:**
- *Q: Can `DataKeyNames` hold composite primary keys?*  
  **A:** Yes! `DataKeyNames="OrderId,TenantId"`, accessed via `gvOrders.DataKeys[rowIndex]["TenantId"]`.

**Common Mistake:**  
Relying solely on `HiddenField` for primary keys in edit/delete grids without MAC protection or server-side ownership checks.

---

## Quick Revision Cheat Sheet

1. **Page Life Cycle Order:** `PreInit` → `Init` → `InitComplete` → *(LoadViewState / LoadPostData)* → `PreLoad` → `Load` → `Event Handling (Click/Changed)` → `LoadComplete` → `PreRender` → `SaveStateComplete` → `Render` → `Unload`.
   - Set `MasterPageFile` / `Theme`: **`PreInit`**.
   - Recreate dynamic controls: **`PreInit` / `Init`**.
   - Initial data binding (`if (!IsPostBack)`): **`Load`**.
   - Final UI tweaks before HTML/ViewState freeze: **`PreRender`**.
   - Cleanup connections/files: **`Unload`**.
2. **`IsPostBack`:** `false` on first `GET`, `true` on `POST` PostBacks. Always wrap initial `DataBind()` in `if (!IsPostBack)`.
3. **ViewState:** Base64-encoded (NOT encrypted by default) + HMAC-signed in `__VIEWSTATE`. Disable on read-only grids (`ViewStateMode="Disabled"`).
4. **`TextBox` vs `Label` with `EnableViewState="false"`:** `TextBox.Text` still persists via `Request.Form` (`IPostBackDataHandler`); `Label.Text` does not.
5. **Session Modes:** `InProc` (fast, lost on IIS recycle, supports `Session_End`), `StateServer` / `SQLServer` (requires `[Serializable]`, survives recycles & web farms).
6. **Application State:** Global across all users; always wrap writes in `Application.Lock()` / `Application.UnLock()`.
7. **GridView vs Repeater:** `GridView` = built-in paging/sorting/DataKeyNames + heavy `<table>`/ViewState; `Repeater` = zero default HTML, lightweight, manual paging.
8. **Common Production Errors:**
   - *ViewState MAC failed* → Add static `<machineKey>` in `Web.config`.
   - *Session lost randomly* → Switch from `InProc` to `SQLServer`/`StateServer`/Redis; don't write uploads inside app root.
   - *Invalid postback/callback argument* → Use plain HTML `<select>` for JS-populated dropdowns or `RegisterForEventValidation`.
   - *`ThreadAbortException` on Redirect* → Use `Response.Redirect(url, false); Context.ApplicationInstance.CompleteRequest();`.
9. **Migration (RSK → Angular + .NET 10):** Use **Strangler Fig + YARP Reverse Proxy**, bridge auth via System.Web Adapters/cookies, keep SQL schema stable, and replace ADO.NET incrementally with EF Core 9/10 + Dapper.
