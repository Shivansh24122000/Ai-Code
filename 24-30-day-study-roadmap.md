# 30-Day .NET Full-Stack Interview Preparation Roadmap

**Tailored for:** Shivansh Singh Kushwah  
**Experience Profile:** 2+ Years (MPOnline Pvt. Ltd. — Trainee Software Developer `Jun 2024 – May 2025`, Assistant System Engineer – Full Stack `Jun 2025 – Present`)  
**Target Roles:** .NET Developer · ASP.NET Core Developer · Backend Developer · .NET Full-Stack Developer  
**Target Companies:** Indian IT Service MNCs, Product-Based Companies, and Full-Stack Startups  

---

## 1. Realistic Daily Time Commitment (Working Full-Time Schedule)

Preparing alongside a full-time engineering job requires **consistency over marathon cramming**. This roadmap is designed around **~18–21 hours per week** without burning out.

| Day Type | Daily Target | Recommended Split |
|---|---|---|
| **Weekdays (Mon–Fri)** | **2 – 3 hours/day** | **Block A (60–75 min):** Theory & spoken 30–60 sec answers (read out loud)<br>**Block B (60–75 min):** Practical coding (C# / SQL / JS) or Project storytelling<br>**Micro-Review (15–30 min):** Lunch/commute review of Quick Revision Cheat Sheets |
| **Weekends (Sat–Sun)** | **4 – 5 hours/day** | **Morning Block (2 – 2.5 hrs):** Deep-dive topics, architecture, or full mock interviews<br>**Afternoon/Evening Block (2 – 2.5 hrs):** Timed coding sets, `[Fill in]` project polish, and weekly self-assessment |

### Weekday Time-Blocking Template (Pick Option A or B)
- **Option A (Morning-Heavy — Best for Focus):**
  - `06:45 – 08:00` (75 min): Core reading + speaking Interview Answers out loud
  - `13:15 – 13:35` (20 min): Review yesterday's Cheat Sheet / Follow-up questions
  - `20:30 – 21:45` (75 min): Hands-on C# / SQL / JS coding or project `[Fill in]` work
- **Option B (Evening-Heavy):**
  - `07:30 – 08:00` (30 min): Flashcard / Cheat Sheet warm-up
  - `19:30 – 21:30` (120 min): Theory (60 min) + Practical Coding / Scenarios (60 min)

> **Golden Rule:** Never just *read* an answer silently. Speak the **Interview Answer** section out loud in 30–60 seconds as if an interviewer is on the call. If you stumble, repeat it once before moving on.

---

## 2. Roadmap Overview (4 Phases Across 30 Days)

| Phase | Days | Focus Area | Primary Handbook Files |
|---|---|---|---|
| **Phase 1: Core .NET & Data** | Days 1–8 | C#, .NET 9/10, OOP/SOLID, ASP.NET Core, EF Core, ADO.NET, SQL Server | `01`, `02`, `05`, `06`, `07`, `18` |
| **Phase 2: Legacy, Architecture & Security** | Days 9–14 | Web Forms/MVC migration, Clean Architecture, CQRS, BFF/Gateway, OIDC/PKCE, OWASP | `03`, `04`, `13`, `14`, `19`, `20` |
| **Phase 3: Frontend, Mobile, DevOps & AI** | Days 15–21 | JS, TS, Angular (Signals), React, Flutter, Git/TFS/IIS, Testing/Agile, AI SDLC | `08`, `09`, `10`, `11`, `12`, `15`, `16`, `17` |
| **Phase 4: Execution & Mock Interviews** | Days 22–30 | Timed Coding, Scenarios, 6 Projects (`[Fill in]` verified), HR/STAR, Top 100, Mocks | `18`, `19`, `20`, `21`, `22`, `23`, `24` |

---

## 3. Week-by-Week & Day-by-Day Study Plan

### Week 1 (Days 1–7): Core .NET, OOP, ASP.NET Core & Data Access Foundation

#### Day 1 (Weekday · 2.5 hrs) — C# & .NET Internals (Part 1)
- **Theory (75 min):** [01-csharp-and-dotnet-fundamentals.md](./01-csharp-and-dotnet-fundamentals.md) — Level 1 & Level 2 (CLR/JIT, Value vs Reference types, Stack vs Heap, Boxing/Unboxing, `string` vs `StringBuilder`, LINQ deferred vs immediate execution, `IEnumerable` vs `IQueryable`).
- **Practical Coding (60 min):** [18-practical-coding-questions.md](./18-practical-coding-questions.md) — Solve 2 C# string/array/dictionary problems without IDE autocomplete first, then verify in VS/VS Code.
- **Micro-Review (15 min):** Speak the `IEnumerable` vs `IQueryable` and `string` immutability answers out loud.

#### Day 2 (Weekday · 2.5 hrs) — C# Async, Memory & Modern .NET 9/10 (Part 2)
- **Theory (75 min):** [01-csharp-and-dotnet-fundamentals.md](./01-csharp-and-dotnet-fundamentals.md) — Level 3 & Level 4 (`async`/`await` state machine, `Task` vs `ValueTask`, `ConfigureAwait`, `CancellationToken`, Garbage Collector generations, `IDisposable` vs `IAsyncDisposable`, `Span<T>`, `record` types, C# 13/14 features).
- **Practical Coding (60 min):** [18-practical-coding-questions.md](./18-practical-coding-questions.md) — Write a LINQ group-by/aggregation query and an async method with proper `CancellationToken` propagation.
- **Micro-Review (15 min):** Review the Quick Revision Cheat Sheet at the end of `01`.

#### Day 3 (Weekday · 2.5 hrs) — OOP, SOLID & Project Checkpoint #1
- **Theory (75 min):** [02-oop-and-software-principles.md](./02-oop-and-software-principles.md) — All 4 levels (OOP pillars, Abstract Class vs Interface with default methods, SOLID principles with real .NET examples, Composition vs Inheritance, Repository, Unit of Work, Factory, Strategy, Singleton pitfalls).
- **Project Storytelling (60 min):** [20-resume-and-project-questions.md](./20-resume-and-project-questions.md) — **Checkpoint #1:** Fill in `[Fill in]` placeholders for your MPOnline Pvt. Ltd. role progression (Trainee → ASE Full Stack), team size, and core metrics (`3 lac+ users`, `100+ prod issues < 2 hrs`).
- **Micro-Review (15 min):** Explain Dependency Inversion (DIP) vs Dependency Injection (DI) in 45 seconds.

#### Day 4 (Weekday · 2.5 hrs) — ASP.NET Core & Web API Internals (Part 1)
- **Theory (90 min):** [05-aspnet-core-and-web-api.md](./05-aspnet-core-and-web-api.md) — Level 1 & Level 2 (Program.cs hosting, Kestrel vs IIS, Middleware pipeline & `Use`/`Run`/`Map`, DI Lifetimes: Transient vs Scoped vs Singleton + Captive Dependency trap, Controllers vs Minimal APIs).
- **Practical Coding (45 min):** Sketch a custom exception-handling middleware (`IMiddleware` or `RequestDelegate`) and `ProblemDetails` response from memory.
- **Micro-Review (15 min):** Drill the 3 DI lifetimes + Captive Dependency example.

#### Day 5 (Weekday · 2.5 hrs) — ASP.NET Core Production Patterns (Part 2)
- **Theory (75 min):** [05-aspnet-core-and-web-api.md](./05-aspnet-core-and-web-api.md) — Level 3 & Level 4 (Filters vs Middleware, Model Binding & Validation, API Versioning, Rate Limiting, `IHttpClientFactory` & Polly resilience, Response Caching vs Output Caching).
- **Practical Coding (60 min):** [18-practical-coding-questions.md](./18-practical-coding-questions.md) — Design a RESTful CRUD controller/Minimal API endpoint with `CancellationToken`, DTO mapping, and proper HTTP status codes (`200`, `201`, `204`, `400`, `404`, `409`).
- **Micro-Review (15 min):** Review `05` Quick Revision Cheat Sheet.

#### Day 6 (Weekend · 4.5 hrs) — ADO.NET, EF Core & Project Checkpoint #2
- **Block 1 — Theory (120 min):** [06-adonet-and-ef-core.md](./06-adonet-and-ef-core.md) — All 4 levels (ADO.NET `SqlConnection`/`SqlCommand`/`SqlDataReader` vs EF Core 9/10, Change Tracker, `AsNoTracking()`, Lazy vs Eager vs Explicit loading, N+1 query problem, Split Queries, Compiled Queries, `ExecuteUpdateAsync`/`ExecuteDeleteAsync`, Migrations & Concurrency tokens).
- **Block 2 — Project Storytelling (90 min):** [20-resume-and-project-questions.md](./20-resume-and-project-questions.md) — **Checkpoint #2:** Complete `[Fill in]` details for **RSK (Admission Management System)** — specifically how you migrated legacy ADO.NET stored procedures to EF Core + .NET 10 Web API without breaking merit/counselling logic.
- **Block 3 — Coding (60 min):** Write an EF Core query that avoids N+1, uses projection (`.Select()`), `AsNoTracking()`, and pagination.

#### Day 7 (Weekend · 4.5 hrs) — MS SQL Server & Week 1 Self-Assessment
- **Block 1 — Theory (120 min):** [07-ms-sql-server-and-tsql.md](./07-ms-sql-server-and-tsql.md) — Level 1 & Level 2 (Clustered vs Non-Clustered Indexes, Covering Index / `INCLUDE`, `WHERE` vs `HAVING`, `JOIN` types, `UNION` vs `UNION ALL`, Temp Tables vs Table Variables vs CTEs, Window Functions: `ROW_NUMBER`, `RANK`, `DENSE_RANK`, `LAG`/`LEAD`).
- **Block 2 — Practical SQL (90 min):** [18-practical-coding-questions.md](./18-practical-coding-questions.md) — Write 5 T-SQL queries (Nth highest salary, duplicate removal, running total, department-wise top 2).
- **Block 3 — Assessment (60 min):** Complete the **Week 1 Self-Assessment Checklist** below.

#### Week 1 Self-Assessment Checklist
- [ ] Can I explain Stack vs Heap, Boxing, `IEnumerable` vs `IQueryable`, and `async`/`await` without looking at notes?
- [ ] Can I draw the ASP.NET Core Middleware pipeline and explain Captive Dependency in DI?
- [ ] Can I explain 3 ways to fix an N+1 query in EF Core and when ADO.NET still beats EF Core?
- [ ] Did I write at least 5 C# and 5 SQL queries cleanly?
- [ ] Are `[Fill in]` checkpoints #1 and #2 completed in `20-resume-and-project-questions.md`?

---

### Week 2 (Days 8–14): SQL Tuning, Legacy Migration, Architecture & Security

#### Day 8 (Weekday · 2.5 hrs) — SQL Performance Tuning & Transactions
- **Theory (75 min):** [07-ms-sql-server-and-tsql.md](./07-ms-sql-server-and-tsql.md) — Level 3 & Level 4 (Execution Plans: Seek vs Scan, Key Lookup, Parameter Sniffing, Isolation Levels & Dirty/Phantom reads, Deadlocks & prevention, Query optimization).
- **Project Connection (45 min):** Connect SQL tuning directly to your **20% page load improvement** metric on MPOnline portals — practice explaining *before vs after* execution plans.
- **Practical SQL (30 min):** [18-practical-coding-questions.md](./18-practical-coding-questions.md) — Solve 2 tricky SQL edge-case queries (handling `NULL` in `NOT IN`, gaps-and-islands or pagination with `OFFSET/FETCH`).

#### Day 9 (Weekday · 2.5 hrs) — ASP.NET Web Forms (Legacy & Migration)
- **Theory (75 min):** [03-aspnet-web-forms.md](./03-aspnet-web-forms.md) — All 4 levels (Page Life Cycle, `IsPostBack`, ViewState vs Session vs Application state, Master Pages, User Controls, why Web Forms doesn't scale well for modern SPAs, Strangler Fig migration to .NET Core + Angular).
- **Project Storytelling (60 min):** [20-resume-and-project-questions.md](./20-resume-and-project-questions.md) — **Checkpoint #3:** Complete `[Fill in]` details for **RSK** (legacy Web Forms part) and **WCDR** (Women & Child Development Recruitment — Anganwadi registration, document verification, merit lists).
- **Micro-Review (15 min):** Review `03` Quick Revision Cheat Sheet.

#### Day 10 (Weekday · 2.5 hrs) — ASP.NET MVC & Framework Evolution
- **Theory (90 min):** [04-aspnet-mvc.md](./04-aspnet-mvc.md) — All 4 levels (MVC Request Life Cycle, Routing, `ViewData`/`ViewBag`/`TempData`, Action Filters, Razor Views, Anti-Forgery Tokens, MVC 5 vs ASP.NET Core MVC).
- **Comparison Drill (45 min):** Practice a 60-second comparison: *Web Forms vs ASP.NET MVC 5 vs ASP.NET Core Web API* — why MPOnline/enterprise systems modernize from Web Forms to Core API + SPA.
- **Micro-Review (15 min):** Review `04` Quick Revision Cheat Sheet.

#### Day 11 (Weekday · 2.5 hrs) — Software Architecture (Part 1) & Project Checkpoint #4
- **Theory (75 min):** [13-software-architecture.md](./13-software-architecture.md) — Level 1 & Level 2 (Monolith vs Modular Monolith vs Microservices, Layered/N-Tier vs Clean Architecture, Dependency Rule, Domain vs Application vs Infrastructure layers).
- **Project Storytelling (60 min):** [20-resume-and-project-questions.md](./20-resume-and-project-questions.md) — **Checkpoint #4:** Complete `[Fill in]` details for **PACE** (Appraisal Platform) — draw the Clean Architecture + `SPA → BFF → Gateway → API` flow on paper and practice explaining every hop.
- **Micro-Review (15 min):** Explain why Application layer defines interfaces (`IAppraisalRepository`) and Infrastructure implements them.

#### Day 12 (Weekday · 2.5 hrs) — Software Architecture (Part 2: CQRS, BFF & Gateway)
- **Theory (90 min):** [13-software-architecture.md](./13-software-architecture.md) — Level 3 & Level 4 (CQRS with MediatR, Pipeline Behaviors for Validation/Logging, Backend-for-Frontend [BFF] pattern, API Gateway responsibilities, Distributed Caching with Redis vs `IMemoryCache`, Outbox Pattern basics).
- **Scenario Practice (45 min):** [19-scenario-based-questions.md](./19-scenario-based-questions.md) — Read 3 architecture/scalability scenarios (e.g., handling 3 lac+ concurrent government portal users during result/counselling day).
- **Micro-Review (15 min):** Review `13` Quick Revision Cheat Sheet.

#### Day 13 (Weekend · 4.5 hrs) — Authentication, Authorization & Security
- **Block 1 — Theory (150 min):** [14-auth-and-security.md](./14-auth-and-security.md) — All 4 levels (Authentication vs Authorization, OAuth 2.0 vs OIDC, Authorization Code Flow + PKCE, JWT structure & validation, Refresh Token rotation, BFF token-handling security, RBAC vs Policy/Claims-based auth, CORS, CSRF, SQL Injection, XSS, OWASP Top 10, VAPT remediation).
- **Block 2 — Scenario Practice (90 min):** [19-scenario-based-questions.md](./19-scenario-based-questions.md) — Practice security & VAPT scenarios (how you secure tokens in PACE using OIDC/PKCE + BFF instead of `localStorage`).
- **Block 3 — Cheat Sheet (30 min):** Review `14` Quick Revision Cheat Sheet.

#### Day 14 (Weekend · 4.5 hrs) — Week 2 Consolidation & Timed Coding
- **Block 1 — Timed Coding (90 min):** [18-practical-coding-questions.md](./18-practical-coding-questions.md) — Complete a 90-min mixed set: 2 C# algorithm/LINQ problems + 3 T-SQL queries + 1 API/Clean Architecture design question.
- **Block 2 — Scenario Drill (90 min):** [19-scenario-based-questions.md](./19-scenario-based-questions.md) — Practice 5 backend/DB production debugging scenarios out loud.
- **Block 3 — Assessment (90 min):** Complete the **Week 2 Self-Assessment Checklist** and revise any weak topic from Days 1–13.

#### Week 2 Self-Assessment Checklist
- [ ] Can I explain SQL Clustered vs Non-Clustered indexes, Execution Plans, and how I achieved a 20% page load improvement?
- [ ] Can I clearly articulate why and how we migrate from Web Forms / ADO.NET to .NET Core Web API + EF Core?
- [ ] Can I draw and defend PACE's `React SPA → BFF → API Gateway → .NET 9 Clean Architecture + CQRS` setup?
- [ ] Can I explain OIDC + PKCE, JWT validation, and 3 OWASP Top 10 / VAPT fixes from memory?
- [ ] Are `[Fill in]` checkpoints #3 and #4 completed?

---

### Week 3 (Days 15–21): Frontend, Mobile, DevOps, Testing & AI-Assisted Dev

#### Day 15 (Weekday · 2.5 hrs) — JavaScript Internals & Output Questions
- **Theory (75 min):** [08-javascript.md](./08-javascript.md) — All 4 levels (Execution Context, Hoisting, TDZ, Closures, `this` binding, Prototypes, Event Loop: Call Stack, Microtasks vs Macrotasks, Promises vs `async`/`await`, Debouncing & Throttling).
- **Practical Coding (60 min):** [08-javascript.md](./08-javascript.md) + [18-practical-coding-questions.md](./18-practical-coding-questions.md) — Solve 10 JS output-prediction questions and implement `debounce` and deep-clone in JS.
- **Micro-Review (15 min):** Review `08` Quick Revision Cheat Sheet.

#### Day 16 (Weekday · 2.5 hrs) — TypeScript Mastery
- **Theory (75 min):** [09-typescript.md](./09-typescript.md) — All 4 levels (`interface` vs `type`, Union/Intersection types, Type Narrowing & Guards, `any` vs `unknown` vs `never`, Generics & constraints, Utility Types: `Partial`, `Pick`, `Omit`, `Record`, `ReturnType`, `tsconfig` strictness).
- **Practical Coding (60 min):** [18-practical-coding-questions.md](./18-practical-coding-questions.md) — Type a generic API response wrapper `ApiResponse<T>` and a form-state utility type in TypeScript.
- **Micro-Review (15 min):** Review `09` Quick Revision Cheat Sheet.

#### Day 17 (Weekday · 2.5 hrs) — Angular (Traditional + Modern Signals)
- **Theory (90 min):** [10-angular.md](./10-angular.md) — All 4 levels (Standalone Components vs NgModules, Signals [`signal`, `computed`, `effect`] vs RxJS [`Subject`, `BehaviorSubject`, `switchMap` vs `mergeMap` vs `exhaustMap`], Change Detection `Default` vs `OnPush`, Functional Route Guards & HTTP Interceptors, Reactive Forms).
- **Project Connection (45 min):** Connect Angular concepts directly to **RSK** (multi-step admission counselling forms, HTTP interceptor for auth/errors, `OnPush`/Signals performance).
- **Micro-Review (15 min):** Review `10` Quick Revision Cheat Sheet.

#### Day 18 (Weekday · 2.5 hrs) — React & Frontend Ecosystem
- **Theory (90 min):** [11-react-and-frontend-ecosystem.md](./11-react-and-frontend-ecosystem.md) — All 4 levels (Virtual DOM & Reconciliation, `useState`, `useEffect` cleanup/dependencies, `useMemo`/`useCallback`/`React.memo`, Context API vs Redux Toolkit vs TanStack Query, React 18/19 concurrent features & Actions, BFF cookie-based auth in React).
- **Project Connection (45 min):** Connect React + TypeScript + RTK/TanStack Query directly to **PACE** (goals, ratings, promotion workflows, optimistic/cached server state).
- **Micro-Review (15 min):** Review `11` Quick Revision Cheat Sheet.

#### Day 19 (Weekday · 2.5 hrs) — Dart, Flutter & Project Checkpoint #5
- **Theory (75 min):** [12-dart-and-flutter.md](./12-dart-and-flutter.md) — All 4 levels (Dart null safety, `Future` vs `Stream`, Isolates, Widget Tree/Element Tree/Render Tree, `StatelessWidget` vs `StatefulWidget`, State Management [Provider/Riverpod/Bloc], REST API integration & Push Notifications).
- **Project Storytelling (60 min):** [20-resume-and-project-questions.md](./20-resume-and-project-questions.md) — **Checkpoint #5:** Complete `[Fill in]` details for **OSMS & MPSS** (Flutter school management & survey apps) and **MPBA** (MP Badminton Association — registration, tournaments, Print & Excel export).
- **Micro-Review (15 min):** Review `12` Quick Revision Cheat Sheet.

#### Day 20 (Weekend · 4.5 hrs) — Git, TFS, IIS, CI/CD, Testing & Agile
- **Block 1 — Git, TFS & DevOps (120 min):** [15-git-tfs-and-dev-tools.md](./15-git-tfs-and-dev-tools.md) — Git (`merge` vs `rebase`, `cherry-pick`, `reset` vs `revert`, conflict resolution), TFS/TFVC vs Git (relevant to MPOnline legacy vs modern repos), IIS App Pools, `web.config`, Publishing .NET apps, CI/CD pipeline basics.
- **Block 2 — Testing & Agile (120 min):** [16-software-testing-and-agile.md](./16-software-testing-and-agile.md) — Unit vs Integration testing, xUnit/NUnit, Moq (`Setup`/`Verify`), `WebApplicationFactory`, AAA pattern, Code Coverage, Scrum ceremonies, Story Points, Handling urgent production bugs in a sprint.
- **Block 3 — Cheat Sheets (30 min):** Review `15` and `16` Quick Revision Cheat Sheets.

#### Day 21 (Weekend · 4.5 hrs) — AI-Assisted Development, Certs & Week 3 Self-Assessment
- **Block 1 — AI-Assisted SDLC (120 min):** [17-ai-assisted-development.md](./17-ai-assisted-development.md) — How you used **Google Antigravity** and **Claude Code** to build PACE faster without sacrificing code quality (prompting, architecture-first context, AI code review, security/hallucination guardrails), plus how to pitch your certifications (*Claude Code in Action*, *Databricks Fundamentals*, *TCS YUVA AI for All*).
- **Block 2 — Mixed Frontend/Backend Coding (90 min):** [18-practical-coding-questions.md](./18-practical-coding-questions.md) — 2 JS/TS problems + 2 C# problems.
- **Block 3 — Assessment (60 min):** Complete the **Week 3 Self-Assessment Checklist** below.

#### Week 3 Self-Assessment Checklist
- [ ] Can I predict JS Event Loop outputs (sync, `Promise.then`, `setTimeout`) with 90%+ accuracy?
- [ ] Can I contrast Angular Signals/RxJS (`switchMap` vs `exhaustMap`) with React Hooks/TanStack Query?
- [ ] Can I explain `git rebase` vs `merge`, IIS App Pool recycling, and how to write a unit test with xUnit + Moq?
- [ ] Can I articulate how I used AI-assisted development responsibly on PACE without sounding like I blindly copy-pasted code?
- [ ] Are ALL `[Fill in]` checkpoints (#1 through #5) across all 6 projects completed?

---

### Week 4 (Days 22–28): Coding Sprints, Scenarios, HR/STAR & Mock Interviews

#### Day 22 (Weekday · 2.5 hrs) — Full Practical Coding Sprint
- **Timed Coding (120 min):** [18-practical-coding-questions.md](./18-practical-coding-questions.md) — Run a strict 2-hour simulated coding round:
  - 45 min: 2 C# data-structure/LINQ problems
  - 45 min: 3 MS SQL Server T-SQL queries
  - 30 min: 2 JS/TS problems (1 output + 1 implementation)
- **Review (30 min):** Analyze edge cases you missed (nulls, empty collections, `GROUP BY` errors, off-by-one).

#### Day 23 (Weekday · 2.5 hrs) — Production & Architecture Scenario Sprint
- **Scenario Drill (120 min):** [19-scenario-based-questions.md](./19-scenario-based-questions.md) — Practice 8 high-frequency scenarios out loud:
  - API suddenly slows down in production (how you diagnose in < 2 hrs)
  - SQL deadlock / timeout during peak counselling
  - Memory leak / high CPU in .NET Core API
  - Handling duplicate payment/form submissions (idempotency)
  - Securing an API after VAPT findings
- **Review (30 min):** Note down 3 diagnostic tools/commands you will mention (`EXPLAIN`/Execution Plan, `dotnet-counters`, Serilog/App Insights, Network tab).

#### Day 24 (Weekday · 2.5 hrs) — Resume & 6-Project Storytelling Lock-In
- **Deep Audit (120 min):** [20-resume-and-project-questions.md](./20-resume-and-project-questions.md) — Zero `[Fill in]` blanks allowed after today! Practice a crisp **2-minute pitch** and **3 deep-dive technical challenges** for each of your 6 projects:
  1. **PACE** (React/TS + .NET 9, BFF/Gateway, OIDC/PKCE, Clean Arch + CQRS, AI-assisted)
  2. **RSK** (Web Forms/ADO.NET → Angular + .NET 10 Web API + EF Core migration)
  3. **WCDR** (Anganwadi recruitment, verification, merit lists)
  4. **OSMS & MPSS** (Flutter mobile apps, dashboards, notifications, REST APIs)
  5. **MPBA** (Sports registration, tournaments, Print & Excel export)
- **Review (30 min):** Record yourself on your phone explaining PACE and RSK; listen back for filler words.

#### Day 25 (Weekday · 2.5 hrs) — HR, Behavioral & Salary Negotiation
- **Behavioral Prep (120 min):** [21-hr-and-behavioral-questions.md](./21-hr-and-behavioral-questions.md) — Finalize:
  - Your **90-second "Tell me about yourself"** opener
  - 5 **STAR** (Situation, Task, Action, Result) stories (production outage < 2 hrs, 20% SQL optimization, learning React/Flutter on the job, handling tight government deadlines, disagreement with a teammate/lead)
  - "Why are you leaving MPOnline after 2+ years?" (frame positively around growth, product/architecture scale)
  - Notice period, CTC expectations, and counter-questions to ask the interviewer
- **Review (30 min):** Practice your 90-second intro 3 times with a timer.

#### Day 26 (Weekday · 2.5 hrs) — Top 100 Must-Know Rapid-Fire Drill (Part 1)
- **Rapid-Fire (120 min):** [22-top-100-must-know-questions.md](./22-top-100-must-know-questions.md) — Answer **Questions 1–50** out loud using a 45-second timer per question. Mark any question where you hesitate > 5 seconds.
- **Patch-Up (30 min):** Re-read the Detailed Explanation for the questions you marked.

#### Day 27 (Weekend · 5 hrs) — Top 100 (Part 2) + Mock Interviews 1 & 2
- **Block 1 — Rapid-Fire (120 min):** [22-top-100-must-know-questions.md](./22-top-100-must-know-questions.md) — Answer **Questions 51–100** out loud and patch weak spots.
- **Block 2 — Mock Interview 1 (90 min):** [23-mock-interviews.md](./23-mock-interviews.md) — Run **Mock 1 (Service-Based / MNC .NET Full-Stack Round)** under strict timed conditions.
- **Block 3 — Mock Interview 2 (90 min):** [23-mock-interviews.md](./23-mock-interviews.md) — Run **Mock 2 (Product-Based / Backend .NET + SQL + Architecture Round)**. Score yourself honestly using the rubric in `23`.

#### Day 28 (Weekend · 4.5 hrs) — Mock Interview 3 + Weak-Area Patch-Up
- **Block 1 — Mock Interview 3 (120 min):** [23-mock-interviews.md](./23-mock-interviews.md) — Run **Mock 3 (Full-Stack Startup / Modern .NET + React/Angular + System Design Round)** + debrief.
- **Block 2 — Targeted Patch-Up (90 min):** Revisit the exact category files (`01`–`17`) where you scored lowest across Mocks 1–3.
- **Block 3 — Assessment (60 min):** Complete the **Week 4 Self-Assessment Checklist** below.

#### Week 4 Self-Assessment Checklist
- [ ] Can I solve medium C# + SQL + JS coding problems within 20–25 minutes each without syntax panic?
- [ ] Can I deliver my 90-second intro and PACE/RSK project walkthroughs smoothly without reading notes?
- [ ] Did I score ≥ 75% on all 3 mock interviews in `23-mock-interviews.md`?
- [ ] Do I have 2–3 thoughtful questions ready to ask the interviewer at the end of every round?

---

### Final Sprint (Days 29–30): Cheat Sheets, Final Polish & Rest

#### Day 29 (2 – 2.5 hrs) — Quick Revision Cheat Sheets Only
- **Cheat Sheet Sweep (90 min):** Read **only the Quick Revision Cheat Sheet** at the bottom of files `01` through `17`. Do **not** start learning brand-new deep topics today.
- **Light Warm-Up (30 min):** Solve 1 easy C# LINQ problem and 1 SQL `JOIN` + `GROUP BY` query just to keep your hands warm.
- **Logistics (30 min):** Verify your resume PDF matches your `20-resume-and-project-questions.md` numbers (`3 lac+ users`, `20% page load improvement`, `100+ issues < 2 hrs`), test your IDE/SQL environment, and update LinkedIn/Naukri/resume links.

#### Day 30 (1 – 1.5 hrs) — Confidence Lock & Rest
- **Project & HR Skim (45 min):** Skim your 6 project pitches in [20-resume-and-project-questions.md](./20-resume-and-project-questions.md) and your STAR stories in [21-hr-and-behavioral-questions.md](./21-hr-and-behavioral-questions.md).
- **Stop Early:** Close the handbook by evening. Get 7–8 hours of sleep.

---

## 4. Calibrating Days 22–28 by Target Company Type

| Target Company Type | What They Weight Heavily | What to Emphasize in Days 22–28 |
|---|---|---|
| **Indian IT Service MNCs** (TCS, Infosys, Cognizant, Accenture, Capgemini, HCL) | Core C#, OOP/SOLID, ASP.NET Core vs MVC 5/Web Forms, EF Core, SQL joins/stored procs, Angular/React basics | `01`, `02`, `03`, `04`, `05`, `06`, `07`, `10`, `22` (Top 100) + Mock 1 |
| **Product-Based Companies** | Clean C# coding, Async/Memory internals, SQL query tuning, Clean Architecture/CQRS, System Design, Security | `01`, `05`, `06`, `07`, `13`, `14`, `18`, `19` + Mock 2 |
| **Full-Stack Startups** | End-to-end delivery, React/Angular + .NET Web API, EF Core, Git/CI-CD, AI-assisted speed, ownership | `05`, `08`–`11`, `13`, `17`, `18`, `20` (PACE & RSK) + Mock 3 |

---

## 5. Last 48-Hour & Interview-Day Checklist

### 48 Hours Before the Interview
- [ ] **Company & JD Alignment:** Re-read the Job Description (JD) and map 3 of your projects (e.g., PACE for React+.NET 9, RSK for Angular+.NET 10/Migration, OSMS/MPSS for Flutter) to the JD's stack.
- [ ] **Cheat Sheet Pass:** Review the Quick Revision Cheat Sheets for the top 5 technologies listed in the JD.
- [ ] **Coding Environment Ready:** Have Visual Studio / VS Code + `.NET SDK` + a SQL scratchpad (or browser sandbox) open and tested in case of live screen-share coding.
- [ ] **Resume Sync:** Keep a clean PDF of your resume open on a second monitor/window (or printed beside you) so every date and metric matches what you say.

### Interview-Day Morning (60 Minutes Before)
- [ ] **Tech & Room Check:** Test camera, microphone, stable internet (+ mobile hotspot backup), quiet room, good lighting, and close Slack/Teams/personal notifications.
- [ ] **Warm-Up (15 min):** Speak your 90-second *"Tell me about yourself"* and your PACE architecture pitch once out loud to warm up your voice.
- [ ] **Keep Nearby:** A glass of water, a pen and blank paper (for drawing `SPA → BFF → Gateway → API` or tracing SQL/JS outputs), and 3 smart questions to ask the interviewer.

### During the Interview (Golden Habits)
- **Structure First:** Start with a 2-sentence summary (*"At a high level..."*), then go deep if the interviewer asks.
- **Think Out Loud in Coding:** Never sit in silence for 3 minutes. State brute-force → edge cases (`null`, empty, duplicates) → optimized approach.
- **Own What You Don't Know:** If you don't know a niche API, say: *"I haven't used that exact feature in production, but based on how [related concept] works, I'd expect..."* — never bluff.

---

## Quick Revision Cheat Sheet (Your 30-Day Anchor)

- **Daily Rhythm:** 2–3 hrs/weekday (Theory spoken aloud + Coding) | 4–5 hrs/weekend (Deep dives + Mocks).
- **4 Weekly Milestones:**
  - *Week 1:* C#/.NET + OOP/SOLID + ASP.NET Core + EF Core/ADO.NET + SQL basics (`01`, `02`, `05`, `06`, `07`).
  - *Week 2:* SQL tuning + Web Forms/MVC migration + Clean Arch/CQRS/BFF + OIDC/PKCE/OWASP (`03`, `04`, `13`, `14`).
  - *Week 3:* JS/TS + Angular Signals + React + Flutter + Git/IIS/Testing/AI (`08`–`12`, `15`–`17`).
  - *Week 4:* Coding sprints + Production scenarios + 6 Projects (`[Fill in]` zeroed) + HR/STAR + Top 100 + 3 Mocks (`18`–`23`).
- **Your 3 Headline Metrics to Never Forget:** `3 lac+ users` · `20% page load improvement via MSSQL tuning` · `100+ production issues resolved averaging < 2 hours`.
