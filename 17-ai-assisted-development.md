# Category 17: AI-Assisted Software Development (Plus Certifications: Claude Code in Action, Databricks Fundamentals, TCS YUVA AI for All)

> **Target Profile:** Shivansh Singh Kushwah — 2+ Years .NET Full-Stack Developer (MPOnline Pvt. Ltd.: Trainee Software Developer Jun 2024–May 2025, Assistant System Engineer – Full Stack Jun 2025–Present) | Built **PACE** using AI-assisted "vibe coding" with **Google Antigravity** | Certifications: **Claude Code in Action**, **Databricks Fundamentals**, **TCS YUVA AI for All**.  
> **Tech Baseline:** .NET 9 / .NET 10 (C# 13/14), Entity Framework Core (EF Core) 9/10, Angular (Standalone / Signals), React 18/19, MS SQL Server, compared against legacy (.NET Framework, Web Forms, MVC 5, ADO.NET).

---

## Table of Contents

- [Level 1 – Beginner (Q1–Q6)](#level-1--beginner)
- [Level 2 – Intermediate (Q7–Q14)](#level-2--intermediate)
- [Level 3 – Experienced (2–3 Years) (Q15–Q20)](#level-3--experienced-23-years)
- [Level 4 – Tricky and Follow-up Questions (Including Interviewer Verification) (Q21–Q26)](#level-4--tricky-and-follow-up-questions)
- [Quick Revision Cheat Sheet](#quick-revision-cheat-sheet)

---

## Level 1 – Beginner

### **Q1. What is AI-Assisted Software Development, and how does it change the Software Development Life Cycle (SDLC)?**
**Difficulty:** Beginner  
**Priority:** Must Know  

**Interview Answer:**  
AI-Assisted Software Development is the practice of using Large Language Models (LLMs) and agentic coding tools—such as GitHub Copilot, Claude Code, and Google Antigravity—across the Software Development Life Cycle (SDLC) to accelerate requirements analysis, boilerplate generation, refactoring, testing, and documentation. Rather than replacing software engineers, it shifts the developer's role from typing repetitive syntax to system design, prompt specification, architectural governance, and rigorous code review. In enterprise .NET 9/10 projects, AI speeds up velocity, but engineering rigor—security, performance, and maintainability—remains 100% the developer's responsibility.

**Detailed Explanation:**  
Historically, developers spent significant time writing repetitive CRUD (Create, Read, Update, Delete) endpoints, Data Transfer Objects (DTOs), AutoMapper/Mapster profiles, and unit test scaffolding. AI-assisted development compresses the "typing" phase of the SDLC:
- **Planning & Design:** Summarizing business requirements, generating database schemas, and drafting OpenAPI/Swagger contracts.
- **Implementation:** Generating .NET Minimal APIs or Controllers, EF Core LINQ queries, Angular Standalone components, and React hooks.
- **Testing & QA:** Generating xUnit/NUnit test cases, edge-case inputs, and Playwright/Cypress end-to-end tests.
- **Maintenance & Legacy Migration:** Explaining undocumented legacy .NET Framework 4.8 / Web Forms / ADO.NET code and assisting migration to .NET 9/10 and EF Core.

The critical trade-off is **Productivity vs. Engineering Rigor**: generating code takes seconds, which means bad architectural patterns or subtle security flaws can also be generated at 10x speed if human review is skipped.

**Practical Example:**  
At MPOnline or while building **PACE**, instead of manually writing 15 DTOs, FluentValidation rules, and EF Core entity configurations from scratch, an AI assistant scaffolds them in seconds. The developer then spends saved time verifying index coverage in MS SQL Server, checking `[Authorize]` policies, and reviewing business logic.

**Follow-up Questions:**  
1. *Does AI-assisted development eliminate the need for unit tests?*  
   **Answer:** No—it makes unit and integration tests even more critical because AI can introduce subtle logic regressions that only automated tests catch.
2. *Which SDLC phase still requires the most human judgment?*  
   **Answer:** Requirements clarification, domain modeling, security boundary design, and production incident root-cause analysis.

**Common Mistake:**  
Treating AI-generated code as "already tested and production-ready" just because it compiles cleanly on the first try.

---

### **Q2. What is "Vibe Coding", and how does it differ from Traditional Coding and AI-Assisted Engineering?**
**Difficulty:** Beginner  
**Priority:** Must Know  

**Interview Answer:**  
"Vibe coding"—a term popularized by Andrej Karpathy—is a workflow where a developer describes what they want in natural language, lets an AI agent write and run the code, and iterates based on observed output ("vibes") rather than reading every line of code. It works brilliantly for rapid prototypes, hackathons, and proof-of-concepts. However, for production enterprise applications like **PACE**, pure vibe coding breaks down because production systems require strict security boundaries, predictable performance, Clean Architecture, and maintainable codebases—which demand disciplined AI-assisted engineering and line-by-line review.

**Detailed Explanation:**  
There are three distinct paradigms in modern software development:

| Dimension | Traditional Coding | AI-Assisted Engineering | Vibe Coding |
| :--- | :--- | :--- | :--- |
| **Primary Author** | Human writes 90%+ of code manually | Human designs architecture; AI drafts code | AI writes 95%+ of code from high-level prompts |
| **Code Review** | Peer review on every PR | Human reviews every AI diff before accepting | Minimal or skipped; relies on "does it run?" |
| **Architecture** | Explicitly planned upfront | Enforced via rules (`CLAUDE.md`, prompts) | Emergent; often tightly coupled |
| **Best Use Case** | Mission-critical core algorithms | Enterprise .NET/Angular/React production apps | MVPs, UI prototypes, internal scripts |
| **Risk Profile** | Slower delivery, high predictability | Fast delivery + controlled quality | Fast prototypes, high technical debt & security risk |

When building **PACE** with **Google Antigravity**, vibe coding accelerated initial UI and feature scaffolding, but transitioning to a reliable, interview-worthy system required switching to **AI-Assisted Engineering**—enforcing Clean Architecture, CQRS (Command Query Responsibility Segregation), OIDC (OpenID Connect) security, and manual diff inspection.

**Practical Example:**  
Using vibe coding to spin up an Angular dashboard prototype in 20 minutes is ideal for stakeholder feedback. Deploying a vibe-coded payment or authentication module directly to production without auditing SQL queries, JWT (JSON Web Token) validation, and role checks is reckless.

**Follow-up Questions:**  
1. *When would you intentionally use vibe coding at work?*  
   **Answer:** For throwaway spikes, internal CLI utilities, data-seeding scripts, or validating a UI layout before formal sprint implementation.
2. *What is the biggest hidden cost of vibe coding?*  
   **Answer:** "Comprehension debt"—when a bug happens in production, nobody on the team understands the codebase well enough to fix it quickly.

**Common Mistake:**  
Confusing "I built this with AI" with "I didn't need to understand how it works." Interviewers specifically probe vibe-coded projects to test whether you own the architecture.

---

### **Q3. What are Large Language Models (LLMs), Tokens, and Embeddings?**
**Difficulty:** Beginner  
**Priority:** Must Know  

**Interview Answer:**  
A **Large Language Model (LLM)** is a deep-learning neural network (typically based on the Transformer architecture) trained on massive text and code corpora to predict the next token given a context window. **Tokens** are the sub-word chunks that LLMs actually read and generate—roughly 3–4 characters or ~0.75 words in English. **Embeddings** are dense numerical vectors (arrays of floating-point numbers) that represent the semantic meaning of text so that conceptually similar sentences sit close together in vector space, powering semantic search and RAG (Retrieval-Augmented Generation).

**Detailed Explanation:**  
- **LLMs (e.g., Claude, GPT, Gemini):** They do not "think" or execute code natively unless connected to tools; they perform probabilistic next-token prediction over a fixed **context window** (e.g., 128K–1M tokens).
- **Tokens:** Code is tokenized differently than prose. Whitespace, symbols, and long variable names consume tokens. Understanding tokens matters for **API cost**, **latency**, and **context-window limits** (e.g., why pasting an entire `.sln` fails or degrades attention).
- **Embeddings:** An embedding model converts `"Order failed due to timeout"` into a vector like `[0.021, -0.441, 0.892, ...]`. Using Cosine Similarity, a vector database (like Azure AI Search, pgvector, or Qdrant) finds relevant docs even if the exact keywords don't match.

**Practical Example:**  
In a .NET support portal, if a user searches `"login token expired"`, keyword search (`LIKE '%login token expired%'`) misses a doc titled `"OIDC Refresh Token Lifetimes"`. Embeddings match both because their semantic vectors are close.

**Follow-up Questions:**  
1. *Why do LLMs sometimes "forget" instructions in the middle of a huge prompt?*  
   **Answer:** The "lost in the middle" phenomenon—attention mechanisms tend to weigh the beginning (system prompt) and end (most recent user message) more heavily than the middle of a massive context.
2. *What is temperature in an LLM?*  
   **Answer:** A parameter (typically 0.0 to 1.0+) controlling randomness. For deterministic code generation and SQL queries, low temperature (`0.0–0.2`) is preferred.

**Common Mistake:**  
Assuming 1 token equals 1 word, or assuming embeddings generate text (embeddings only convert text to vectors; LLMs generate text).

---

### **Q4. What is the difference between Supervised, Unsupervised, and Reinforcement Learning?**
**Difficulty:** Beginner  
**Priority:** Frequently Asked  

**Interview Answer:**  
These are the three core paradigms of Machine Learning (ML), covered in **TCS YUVA AI for All**:
- **Supervised Learning** trains a model on **labeled data** (input–output pairs) to predict outcomes—such as classification (spam vs. not spam) or regression (house price prediction).
- **Unsupervised Learning** finds hidden patterns in **unlabeled data**—such as customer segmentation (clustering) or anomaly detection.
- **Reinforcement Learning (RL)** trains an agent to make sequential decisions in an environment by maximizing cumulative **rewards** and minimizing penalties—used in robotics, game AI, and **RLHF (Reinforcement Learning from Human Feedback)** to align LLMs.

**Detailed Explanation:**  
- **Supervised Learning:** You have historical truth. Example: `TransactionAmount, Location, Time -> IsFraud (0 or 1)`. Algorithms: Linear/Logistic Regression, Decision Trees, Random Forests, XGBoost.
- **Unsupervised Learning:** No labels exist. Example: Grouping 100,000 MPOnline portal users into behavioral clusters using K-Means, or compressing features with PCA (Principal Component Analysis).
- **Reinforcement Learning:** An agent takes action $A$ in state $S$, receives reward $R$, and updates its policy. Modern coding assistants like Claude and GPT undergo **RLHF**, where human reviewers rank better, safer code responses higher.

**Practical Example:**  
In an e-commerce or citizen-service portal: Supervised Learning predicts if a payment will fail; Unsupervised Learning detects unusual traffic spikes (anomaly detection); Reinforcement Learning optimizes dynamic cache eviction or recommendation ranking based on user clicks.

**Follow-up Questions:**  
1. *How does RLHF relate to coding LLMs?*  
   **Answer:** Pre-training teaches the LLM syntax via next-token prediction; RLHF aligns it to follow instructions, refuse insecure/harmful requests, and format code cleanly.
2. *Which ML type is best for predicting a continuous number like server CPU load?*  
   **Answer:** Supervised Learning (specifically Regression).

**Common Mistake:**  
Saying LLMs are purely Unsupervised Learning—pre-training is self-supervised, followed by Supervised Fine-Tuning (SFT) and Reinforcement Learning (RLHF).

---

### **Q5. What is GitHub Copilot, and how does Inline Autocomplete differ from Chat and Agent Mode?**
**Difficulty:** Beginner  
**Priority:** Frequently Asked  

**Interview Answer:**  
GitHub Copilot is an AI coding assistant integrated into IDEs like Visual Studio and VS Code. Its **Inline Autocomplete** predicts the next few lines of code in real time based on open tabs and cursor context—ideal for boilerplate and repetitive patterns. **Copilot Chat** provides a conversational sidebar for explaining legacy code, generating unit tests, or refactoring a selected method. **Agent Mode** goes further by autonomously planning multi-file edits, running terminal commands (like `dotnet test`), reading build errors, and iterating until tests pass—with the developer approving changes.

**Detailed Explanation:**  
- **Inline Autocomplete (Ghost Text):** Low-latency, single-file focus. Great for writing C# `record` types, EF Core `IEntityTypeConfiguration<T>`, or Angular `@for` templates.
- **Chat Mode (`@workspace` / Edit):** Context-aware Q&A and targeted multi-line edits. Useful for asking *"Why is this .NET 8/9 LINQ query throwing a client-evaluation exception?"*
- **Agent Mode:** Operates in an agentic loop (Plan → Edit multiple files → Run `dotnet build` / `dotnet test` → Fix errors → Present diff).

**Practical Example:**  
When migrating a legacy .NET Framework `SqlDataAdapter` method to EF Core 9/10, Inline Autocomplete helps write the new repository line-by-line, Chat explains what the old stored-procedure mapping did, and Agent Mode can scaffold the entity, `DbContext` registration, and xUnit test across three files.

**Code Example:**  
```csharp
// Typing the signature often triggers Copilot Inline Autocomplete for the guard & query:
public async Task<OrderDto?> GetOrderByIdAsync(Guid orderId, CancellationToken ct)
{
    return await _dbContext.Orders
        .AsNoTracking()
        .Where(o => o.Id == orderId)
        .Select(o => new OrderDto(o.Id, o.TotalAmount, o.Status))
        .FirstOrDefaultAsync(ct);
}
```

**Follow-up Questions:**  
1. *How do you give GitHub Copilot project-wide coding standards?*  
   **Answer:** By adding a `.github/copilot-instructions.md` file in the repository root specifying .NET version, architecture rules, and naming conventions.
2. *When should you NOT accept inline autocomplete?*  
   **Answer:** When it hallucinates a NuGet API, omits `CancellationToken`, or suggests `AsNoTracking()` on an entity you intend to update.

**Common Mistake:**  
Relying solely on inline autocomplete for architectural decisions; inline completion optimizes for local syntax, not system-wide architecture.

---

### **Q6. What is Databricks, and what is the Lakehouse Architecture?**
**Difficulty:** Beginner  
**Priority:** Must Know (Certification: Databricks Fundamentals)  

**Interview Answer:**  
Databricks is a unified cloud data and AI platform built on Apache Spark and Delta Lake. Its core innovation is the **Lakehouse architecture**, which combines the low-cost, flexible storage of a **Data Lake** (storing structured, semi-structured, and unstructured data like JSON, Parquet, and images) with the ACID (Atomicity, Consistency, Isolation, Durability) transactions, schema enforcement, and fast BI (Business Intelligence) performance of a **Data Warehouse**—eliminating the need to duplicate data across two separate systems.

**Detailed Explanation:**  
From a .NET / MS SQL Server developer's perspective:
- **Data Warehouse (e.g., MS SQL Server, Snowflake, Azure Synapse):** Great for structured relational tables, ACID transactions, and Power BI dashboards, but expensive and rigid for raw logs, JSON, or ML workloads.
- **Data Lake (e.g., Azure Data Lake Storage / AWS S3):** Cheap object storage for any file format, great for ML, but lacks ACID transactions—leading to corrupt "data swamps" when concurrent jobs write to the same folder.
- **Data Lakehouse (Databricks + Delta Lake):** Sits directly on cloud object storage (ADLS/S3) and adds a transactional metadata layer (Delta Lake) so both BI analysts (SQL) and Data/ML engineers (Python/Spark) query the exact same single source of truth.

| Feature | Data Warehouse | Data Lake | Data Lakehouse (Databricks) |
| :--- | :--- | :--- | :--- |
| **Data Types** | Structured only | Structured, semi-structured, unstructured | All types (Structured + Semi + Unstructured) |
| **ACID Transactions** | Yes | No (historically) | Yes (via Delta Lake) |
| **Storage Cost** | High (proprietary storage) | Low (cloud object storage) | Low (cloud object storage) |
| **ML & AI Support** | Limited | Strong | Native (Spark ML, MLflow, Vector Search) |
| **BI Performance** | High | Low | High (Photon engine, Z-Ordering / Liquid Clustering) |

**Practical Example:**  
An enterprise using .NET microservices logs millions of daily API events as JSON into Azure Data Lake. Instead of building fragile ETL pipelines to copy everything into MS SQL Server for reporting, Databricks Lakehouse reads the raw JSON directly into Delta tables for both Power BI dashboards and ML fraud models.

**Follow-up Questions:**  
1. *What is the Photon engine in Databricks?*  
   **Answer:** A C++-written vectorized query engine that dramatically accelerates Spark SQL and DataFrame workloads.
2. *What is Unity Catalog?*  
   **Answer:** Databricks' unified governance solution providing centralized access control, auditing, and data lineage across files, tables, and ML models.

**Common Mistake:**  
Thinking Databricks replaces transactional OLTP databases like MS SQL Server. Databricks is an **OLAP (Online Analytical Processing)** and AI platform, not an OLTP database for serving 5ms API user logins.

---

## Level 2 – Intermediate

### **Q7. What is Prompt Engineering, and how do you write effective prompts for .NET/Full-Stack development?**
**Difficulty:** Intermediate  
**Priority:** Must Know  

**Interview Answer:**  
Prompt engineering is the practice of structuring inputs to an LLM with explicit **role, context, constraints, and examples (few-shot)** to produce accurate, deterministic, and secure code. For .NET 9/10 and Angular/React development, an effective prompt never says *"Write a login API"*; instead, it specifies the exact framework version, architectural pattern (Clean Architecture / CQRS), security rules (OIDC/JWT, `[Authorize]`, parameterized EF Core queries), error-handling standard (`ProblemDetails`), and output format.

**Detailed Explanation:**  
Key prompt engineering techniques for developers:
1. **System/Role + Tech Stack Constraints:** Pin exact versions (`.NET 9`, `EF Core 9`, `Angular 19 Standalone with Signals`) so the AI doesn't generate legacy .NET Framework or `NgModule` code.
2. **Architectural & Security Guardrails:** Explicitly forbid anti-patterns (`No hardcoded secrets`, `Always pass CancellationToken`, `Use AsNoTracking() for read queries`, `Return TypedResults / ProblemDetails`).
3. **Few-Shot Prompting:** Provide 1–2 examples of your existing repository or CQRS handler so the AI matches your team's naming, folder structure, and conventions.
4. **Chain-of-Thought / Plan-First:** Ask the model to *"Outline the plan and edge cases first before writing code."*

**Practical Example:**  
When generating a new CQRS query handler in **PACE**, providing an existing `GetUserByIdQueryHandler.cs` as a few-shot reference ensures the AI uses MediatR (or custom mediator), FluentValidation, and `Result<T>` consistently instead of inventing a new pattern.

**Code Example:**  
```markdown
Role: Senior .NET 9 Backend Architect.
Context: Clean Architecture + CQRS (MediatR) + EF Core 9 + MS SQL Server.
Task: Create GetOrderSummaryQuery and Handler.
Constraints:
- Use C# 13 primary constructors and record types.
- Use AsNoTracking() and projection (.Select) directly to OrderSummaryDto.
- Pass CancellationToken to all async calls.
- Never return entities directly; return Result<OrderSummaryDto>.
- Include xUnit unit test using NSubstitute.
```

**Follow-up Questions:**  
1. *What is the difference between Zero-Shot and Few-Shot prompting?*  
   **Answer:** Zero-shot gives no examples (relies purely on training data); Few-shot includes 1–5 input/output examples to lock in formatting and conventions.
2. *Why should you specify negative constraints ("Do NOT use...")?*  
   **Answer:** LLMs default to common StackOverflow patterns (like `.Result` or `AddNewtonsoftJson`); negative constraints steer them toward modern .NET 9/10 standards.

**Common Mistake:**  
Writing vague one-line prompts and then spending 30 minutes fixing mismatched namespaces, legacy APIs, and missing validation.

---

### **Q8. What is Retrieval-Augmented Generation (RAG), and how does it compare to Prompting and Fine-Tuning?**
**Difficulty:** Intermediate  
**Priority:** Must Know  

**Interview Answer:**  
**Retrieval-Augmented Generation (RAG)** is an architecture that enhances an LLM's response by dynamically retrieving relevant, up-to-date documents from an external knowledge base (typically via vector embeddings + hybrid search) and injecting them into the prompt context before generation. Unlike **Prompting** (limited by static context window) or **Fine-Tuning** (baking static knowledge/style into model weights), RAG grounds answers in live enterprise data with citations and drastically reduces hallucinations.

**Detailed Explanation:**  
How a RAG pipeline works:
1. **Ingestion:** Split internal docs/code/PDFs into chunks → convert to **Embeddings** → store in a Vector Database (e.g., pgvector, Azure AI Search, Databricks Vector Search).
2. **Retrieval:** User query is embedded → top-$K$ semantically similar chunks are retrieved (often combined with BM25 keyword search + reranking).
3. **Generation:** Retrieved chunks + user question are sent to the LLM with instructions: *"Answer ONLY using the provided context."*

| Dimension | Prompt Engineering | RAG (Retrieval-Augmented Generation) | Fine-Tuning |
| :--- | :--- | :--- | :--- |
| **What it changes** | Input instructions & examples | External dynamic context at runtime | Model weights (permanent training) |
| **Freshness of Data** | Manual copy-paste | Real-time / near real-time | Static (until re-trained) |
| **Cost & Complexity** | Lowest (minutes) | Medium (vector DB + chunking pipeline) | Highest (GPU compute, curated datasets) |
| **Hallucination Control** | Moderate | High (grounded in retrieved sources) | Low–Moderate (still hallucinates facts) |
| **Best Use Case** | Formatting, coding rules, tone | Enterprise Q&A, internal docs, .NET API lookup | Teaching specific domain style or compact models |

**Practical Example:**  
If MPOnline wants an internal chatbot for citizen-service SOPs (Standard Operating Procedures) that change every month, **RAG** is the right choice—updating a PDF re-indexes its vectors in seconds, whereas fine-tuning would require retraining the model every time a rule changes.

**Follow-up Questions:**  
1. *Can you combine Prompting, RAG, and Fine-Tuning?*  
   **Answer:** Yes—production systems often use a fine-tuned or frontier LLM, grounded via RAG for live facts, steered by strict system prompts.
2. *What is "chunking" in RAG, and why does chunk size matter?*  
   **Answer:** Splitting documents into smaller pieces. Too small loses context; too large dilutes embedding precision and wastes tokens.

**Common Mistake:**  
Trying to use **Fine-Tuning** to teach an LLM new facts or company documents—Fine-Tuning is for teaching *form/behavior*, while **RAG** is for injecting *knowledge/facts*.

---

### **Q9. How do AI Coding Agents work (Tool Calling, Planning, and Human-in-the-Loop)?**
**Difficulty:** Intermediate  
**Priority:** Must Know  

**Interview Answer:**  
An **AI Coding Agent** is an LLM wrapped in an execution loop that can **plan** multi-step tasks, invoke external **tools** (reading files, searching codebases, editing files, running `dotnet test`), observe the tool outputs, and self-correct until a goal is achieved. **Human-in-the-Loop (HITL)** is the safety mechanism where the agent pauses before destructive or high-impact actions—such as deleting files, running database migrations, or pushing code—requiring explicit developer approval.

**Detailed Explanation:**  
Unlike a stateless chatbot (Prompt → Text), an agent uses the **ReAct (Reason + Act)** pattern:
1. **Plan:** Break *"Add rate limiting to .NET 9 API"* into steps (inspect `Program.cs`, check `.csproj`, add `AddRateLimiter`, write integration test).
2. **Tool Calling (Function Calling):** The LLM emits structured JSON requesting a tool (e.g., `read_file("Program.cs")`, `run_command("dotnet test")`). The host runtime executes it and feeds stdout/stderr back to the LLM.
3. **Verification:** If `dotnet build` fails with `CS0246`, the agent reads the compiler error and fixes the missing `using` statement.
4. **Human-in-the-Loop (HITL):** Critical checkpoints (approving an implementation plan, reviewing file diffs, or confirming shell commands) keep the developer in control.

**Practical Example:**  
When an agent adds a new EF Core migration (`dotnet ef migrations add AddAuditLog`), HITL ensures a human inspects the generated migration before `dotnet ef database update` runs against a shared database.

**Code Example:**  
```json
// Conceptual Tool Call emitted by an Agentic LLM:
{
  "tool": "run_command",
  "arguments": {
    "command": "dotnet test ./tests/PACE.UnitTests --filter FullyQualifiedName~OrderHandler"
  }
}
```

**Follow-up Questions:**  
1. *What is MCP (Model Context Protocol)?*  
   **Answer:** An open standard (introduced by Anthropic) that lets AI agents connect uniformly to external tools and data sources (GitHub, Postgres, Slack, local files) via standardized servers.
2. *Why is an infinite loop a risk in autonomous agents?*  
   **Answer:** If an agent repeatedly tries the same failing fix, it burns tokens and time; production agents enforce max-iteration limits and HITL escalation.

**Common Mistake:**  
Giving an AI agent unrestricted auto-approve permissions on terminal commands—one hallucinated `rm -rf` or `DROP TABLE` can wipe local state.

---

### **Q10. How does Google Antigravity work as an agentic IDE/assistant, and how did you use it to build PACE?**
**Difficulty:** Intermediate  
**Priority:** Must Know (Project-Specific: PACE)  

**Interview Answer:**  
**Google Antigravity** is an agentic development environment where an AI agent collaborates across the editor, terminal, and browser—capable of multi-step planning, reading/editing multiple files, running build/test commands, and verifying UI behavior. When building **PACE**, I used Antigravity's structured workflow: starting with an implementation plan for Clean Architecture and CQRS, letting the agent scaffold backend endpoints and frontend components, running verification commands (`dotnet build`, `dotnet test`), and manually reviewing every diff and security boundary before finalizing.

**Detailed Explanation:**  
An effective Antigravity workflow follows three phases:
1. **Planning & Artifacts:** Before touching code, the agent produces a structured implementation plan (architecture, file changes, verification steps) for human review.
2. **Agentic Execution (Tool Use):** Antigravity uses file-search, file-edit, and terminal tools to implement features across `.NET` backend and frontend layers, fixing compiler/linter errors iteratively.
3. **Verification:** Running builds, unit tests, and browser/API checks to prove the change actually works—not just assuming generated code is valid.

> **Personalization Note for PACE:** *[Fill in: 2–3 concrete modules you built in PACE with Antigravity—e.g., OIDC/PKCE authentication flow, CQRS handlers, or Angular/React dashboard—and how you structured the prompts/plans.]*

**Practical Example:**  
In **PACE**, when adding a new feature spanning a MediatR command, EF Core entity configuration, and frontend form, Antigravity planned the cross-layer edits, updated the files, ran `dotnet build` to verify zero warnings/errors, and presented the diff for review.

**Follow-up Questions:**  
1. *How do you prevent an agentic IDE from making sweeping unintended changes?*  
   **Answer:** Review the implementation plan first, scope prompts to specific folders/modules, and commit frequently to Git so `git diff` stays small and auditable.
2. *What happens if the agent's verification step only checks `dotnet build`?*  
   **Answer:** Compilation does not prove business logic or security; you must enforce unit/integration tests and manual API/UI verification.

**Common Mistake:**  
Letting the agent edit 25 files in one shot without Git checkpoints—making it nearly impossible to isolate which change broke the app.

---

### **Q11. What is Claude Code, and how do `CLAUDE.md` and diff review improve AI-assisted workflows?**
**Difficulty:** Intermediate  
**Priority:** Must Know (Certification: Claude Code in Action)  

**Interview Answer:**  
**Claude Code** is Anthropic's agentic CLI (Command-Line Interface) coding assistant that operates directly in your terminal, understanding your entire repository, executing shell commands, editing files, and managing Git workflows. As covered in **Claude Code in Action**, **`CLAUDE.md`** is a persistent project-memory file in the repo root that tells Claude your exact tech stack, build/test commands, architectural rules, and forbidden patterns—so you don't repeat context every session. Combined with strict **diff review**, it turns Claude Code into a disciplined pair programmer.

**Detailed Explanation:**  
Key practices from **Claude Code in Action**:
- **`CLAUDE.md` (Context Management):** Automatically loaded at session start. Should stay concise and actionable (e.g., `.NET 9`, `dotnet test` command, Clean Architecture boundaries, no `.Result` blocking calls).
- **Context Hygiene (`/clear`, `/compact`):** Long sessions accumulate stale tool outputs that degrade reasoning; clearing or compacting context between unrelated tasks keeps accuracy high.
- **Plan Mode & Diff Review:** Asking Claude Code to plan before editing, inspecting every unified diff (`+`/`-` lines), and running tests before committing.

**Practical Example:**  
In a .NET + Angular monorepo, placing a `CLAUDE.md` at the root ensures Claude Code always runs `dotnet test` for backend changes and `ng test` / `npm run lint` for frontend changes, and never introduces legacy `Newtonsoft.Json` when `System.Text.Json` is standard.

**Code Example:**  
```markdown
# CLAUDE.md
## Tech Stack
- Backend: .NET 9, C# 13, EF Core 9, MS SQL Server, Clean Architecture + CQRS
- Frontend: Angular 19 (Standalone Components, Signals)

## Commands
- Build: `dotnet build`
- Test: `dotnet test`

## Strict Rules
- Always use `AsNoTracking()` for read-only EF Core queries.
- Never hardcode secrets, connection strings, or JWT keys.
- All endpoints must have `[Authorize]` unless explicitly marked `[AllowAnonymous]`.
```

**Follow-up Questions:**  
1. *What happens if `CLAUDE.md` is 1,000 lines long?*  
   **Answer:** It wastes context tokens on every turn and dilutes attention; keep `CLAUDE.md` crisp and link to specialized docs only when needed.
2. *Why use a CLI agent like Claude Code alongside an IDE?*  
   **Answer:** Terminal-native agents excel at cross-repo refactoring, Git bisect/PR workflows, log analysis, and chaining CLI tools (`dotnet`, `docker`, `az`, `git`).

**Common Mistake:**  
Never clearing context across 5 different bug fixes, causing the model to confuse requirements from an earlier task with the current one.

---

### **Q12. Explain Apache Spark basics, Notebooks, and Clusters in Databricks from a .NET developer's perspective.**
**Difficulty:** Intermediate  
**Priority:** Frequently Asked (Certification: Databricks Fundamentals)  

**Interview Answer:**  
**Apache Spark** is a distributed data-processing engine that splits large datasets across multiple machines to process them in parallel—think of it as **LINQ/PLINQ scaled across a cluster of servers**. In Databricks, **Clusters** are groups of cloud VMs (one **Driver** node coordinating tasks + multiple **Worker** nodes executing them), and **Notebooks** are interactive web documents (supporting Python/PySpark, SQL, Scala, R) where you write, run, and visualize Spark code against those clusters.

**Detailed Explanation:**  
Bridging Databricks concepts to a .NET developer's mental model:
- **Driver vs. Workers:** Similar to a coordinator API fanning out work to background workers. The Driver holds the `SparkSession` and builds a **DAG (Directed Acyclic Graph)** of transformations; Workers execute tasks on data partitions.
- **Lazy Evaluation:** Just like `IQueryable<T>` in EF Core doesn't hit SQL Server until `.ToListAsync()` is called, Spark **Transformations** (`filter`, `select`, `groupBy`) are lazy—nothing executes until an **Action** (`count()`, `write()`, `show()`, `collect()`) is triggered.
- **Cluster Types:**
  - *All-Purpose Clusters:* Interactive development with Notebooks (auto-terminate when idle to save cost).
  - *Job Clusters:* Ephemeral clusters spun up automatically for scheduled production pipelines and terminated immediately after—much cheaper.

**Practical Example:**  
A .NET team exports 500 GB of historical transaction logs to Azure Data Lake. A Databricks Job Cluster spins up, runs a PySpark/SQL Notebook to aggregate daily totals in 4 minutes using 8 Worker nodes, writes the summary to a Delta table, and shuts down automatically.

**Code Example:**  
```python
# PySpark (Lazy Transformation + Action — analogous to EF Core IQueryable)
df = spark.read.table("bronze.orders")
high_value = df.filter(df.total_amount > 1000).select("order_id", "customer_id", "total_amount")
# Nothing has executed yet! Execution starts on the Action below:
high_value.write.mode("overwrite").saveAsTable("silver.high_value_orders")
```

**Follow-up Questions:**  
1. *What is Serverless Compute in Databricks?*  
   **Answer:** Managed compute that starts in seconds without manual VM sizing or cluster configuration, billing only for active query/job execution.
2. *Why is `df.collect()` dangerous on big data?*  
   **Answer:** It pulls all distributed partitions back into the single Driver node's memory, often causing an `OutOfMemoryError`.

**Common Mistake:**  
Leaving an All-Purpose Cluster running 24/7 with auto-termination disabled—burning cloud budget even when nobody is running notebooks.

---

### **Q13. What is Delta Lake, and how does the Bronze / Silver / Gold Medallion Architecture work in Databricks?**
**Difficulty:** Intermediate  
**Priority:** Must Know (Certification: Databricks Fundamentals)  

**Interview Answer:**  
**Delta Lake** is an open-source storage layer built on Apache Parquet that brings **ACID transactions, schema enforcement, and Time Travel (versioned history)** to cloud Data Lakes via a transaction log (`_delta_log`). The **Medallion Architecture** organizes data in Delta Lake into three progressive quality layers: **Bronze** (raw, unaltered ingested data), **Silver** (cleaned, deduplicated, schema-enforced data), and **Gold** (business-level aggregations ready for Power BI dashboards and ML models).

**Detailed Explanation:**  
- **Why Delta Lake matters:** Plain Parquet files cannot handle concurrent updates/deletes cleanly. Delta Lake's `_delta_log` (JSON commit files) guarantees **Serializable ACID isolation**, supports `MERGE INTO` (Upsert), and lets you query historical snapshots (`VERSION AS OF 5`).
- **Medallion Architecture:**
  - **Bronze (Raw Zone):** Append-only copy of source data (JSON, CSV, Kafka, SQL CDC) with ingestion timestamps. Enables full replay if downstream logic has a bug.
  - **Silver (Cleansed/Conformed Zone):** Nulls handled, duplicates removed, data types cast, PII masked, and joined into clean enterprise entities (like `silver.customers`).
  - **Gold (Curated/Business Zone):** Star-schema dimensions/facts and pre-aggregated KPIs (like `gold.daily_revenue_by_state`) optimized for BI tools.

**Practical Example:**  
If MPOnline ingests raw citizen-application events into **Bronze**, a Silver pipeline deduplicates retries and validates schema, and a **Gold** table powers management dashboards showing daily district-wise application counts.

**Code Example:**  
```sql
-- Delta Lake Time Travel & Upsert (MERGE) in Databricks SQL
SELECT * FROM silver.orders VERSION AS OF 3;

MERGE INTO silver.orders AS target
USING bronze.orders_staging AS src
ON target.order_id = src.order_id
WHEN MATCHED THEN UPDATE SET target.status = src.status
WHEN NOT MATCHED THEN INSERT *;
```

**Follow-up Questions:**  
1. *What does `OPTIMIZE` and `VACUUM` do in Delta Lake?*  
   **Answer:** `OPTIMIZE` compacts many small Parquet files into larger ones for faster reads; `VACUUM` deletes old unreferenced data files past the retention period (default 7 days) to save storage.
2. *Is Bronze data ever deleted or overwritten?*  
   **Answer:** Usually no—Bronze is kept as an immutable audit/replay log.

**Common Mistake:**  
Serving raw Bronze tables directly to Power BI users—exposing dirty duplicates, schema drift, and poor query performance.

---

### **Q14. How do you systematically review AI-generated .NET and EF Core code before merging?**
**Difficulty:** Intermediate  
**Priority:** Must Know  

**Interview Answer:**  
Reviewing AI-generated code requires a structured checklist rather than skimming for syntax. In .NET 9/10 and EF Core 9/10, I specifically audit for five high-frequency AI mistakes: **(1) N+1 queries** or client-side evaluation in LINQ, **(2) missing `[Authorize]` attributes** or broken ownership checks (IDOR), **(3) hardcoded secrets** or connection strings, **(4) deprecated APIs** (e.g., `BinaryFormatter`, `WebClient`, legacy `.NET Framework` patterns), and **(5) missing `CancellationToken`, `AsNoTracking()`, or proper `async/await` error handling**.

**Detailed Explanation:**  
AI models are trained on millions of public GitHub repos, including bad tutorials and legacy code. A disciplined .NET reviewer checks:
- **EF Core Performance:** Did AI put a `DbContext` call inside a `foreach` loop (N+1)? Did it fetch entire entities instead of `.Select(...)` projections?
- **Security Boundaries:** Does every new controller/Minimal API endpoint enforce `[Authorize(Roles = ...)]` or policy-based auth, and verify `userId` from `ClaimsPrincipal` rather than trusting a `userId` in the request body?
- **Modern .NET Standards:** Is it using `IHttpClientFactory` instead of `new HttpClient()` (which causes socket exhaustion)? Is it using `System.Text.Json` instead of legacy `Newtonsoft.Json` unless required?

**Practical Example:**  
An AI assistant generates an endpoint returning user orders. It compiles and works in local testing—but during review, you spot that it accepts `GET /api/orders?userId=123` without checking if the logged-in user's JWT `sub` claim matches `123` (an IDOR vulnerability).

**Code Example:**  
```csharp
// BAD (AI-generated N+1 + Missing Auth + No AsNoTracking):
[HttpGet("users")]
public async Task<IActionResult> GetUsers()
{
    var users = await _db.Users.ToListAsync();
    foreach (var u in users)
        u.OrderCount = await _db.Orders.CountAsync(o => o.UserId == u.Id); // N+1!
    return Ok(users);
}

// GOOD (Reviewed & Fixed for .NET 9 / EF Core 9):
[Authorize(Roles = "Admin")]
[HttpGet("users")]
public async Task<IActionResult> GetUsers(CancellationToken ct)
{
    var users = await _db.Users
        .AsNoTracking()
        .Select(u => new UserSummaryDto(u.Id, u.Email, u.Orders.Count))
        .ToListAsync(ct);
    return Ok(users);
}
```

**Follow-up Questions:**  
1. *Why do linters and analyzers (like Roslyn Analyzers / SonarQube) pair well with AI coding?*  
   **Answer:** Static analyzers automatically catch `CA` security/performance warnings, unused variables, and missing `ConfigureAwait`/disposals that human eyes might miss in large AI diffs.
2. *Should you review AI-generated unit tests as strictly as production code?*  
   **Answer:** Yes—AI often writes tests that assert `Assert.True(true)` or mock the exact method under test, giving false confidence.

**Common Mistake:**  
Only checking if the code compiles and the happy-path Postman request returns `200 OK`.

---

## Level 3 – Experienced (2–3 Years)

### **Q15. What are the top security risks of AI-generated code (SQLi, XSS, Slopsquatting, PII/Secret Leakage)?**
**Difficulty:** Experienced (2–3 Years)  
**Priority:** Must Know  

**Interview Answer:**  
AI-generated code introduces four major security risks in enterprise .NET/Full-Stack apps: **(1) Injection flaws** like SQL Injection (string-interpolated `FromSqlRaw($"...")`) and XSS (`dangerouslySetInnerHTML` in React / `[innerHTML]` in Angular); **(2) Slopsquatting**, where attackers register fake NuGet/npm package names that LLMs frequently hallucinate, tricking developers into installing malware; **(3) Missing Auth/IDOR**, where AI forgets `[Authorize]` or tenant checks; and **(4) Data/Secret Leakage**, where developers paste production connection strings, JWT secrets, or customer PII into public AI prompts.

**Detailed Explanation:**  
- **SQL Injection (SQLi) in EF Core:** AI sometimes uses `FromSqlRaw($"SELECT * FROM Users WHERE Email = '{email}'")` instead of `FromSqlInterpolated($"... {email}")` (which parameterizes!) or standard LINQ.
- **Cross-Site Scripting (XSS):** AI solving a rich-text UI bug in React/Angular may suggest bypassing sanitization (`bypassSecurityTrustHtml` or `dangerouslySetInnerHTML`) without DOMPurify.
- **Slopsquatting (Supply-Chain Attack):** If an LLM repeatedly hallucinates a plausible-sounding package like `EntityFrameworkCore.BulkHelpers.Extensions`, an attacker registers that exact name on NuGet/npm with malicious `install` scripts. Always verify package downloads, author, and GitHub repo!
- **Prompt Leakage:** Pasting database credentials, API keys, or citizen/customer PII into non-enterprise LLM chats violates data privacy (GDPR / India's DPDP Act) and company security policies.

**Code Example:**  
```csharp
// VULNERABLE (AI string interpolation with FromSqlRaw -> SQLi!):
var users = await _db.Users
    .FromSqlRaw($"SELECT * FROM Users WHERE Name = '{searchTerm}'")
    .ToListAsync();

// SAFE (Parameterized via FromSqlInterpolated or LINQ):
var users = await _db.Users
    .FromSqlInterpolated($"SELECT * FROM Users WHERE Name = {searchTerm}")
    .ToListAsync();
```

**Follow-up Questions:**  
1. *How do you prevent Slopsquatting in CI/CD?*  
   **Answer:** Use private NuGet/npm registries (Azure Artifacts / Nexus), lockfiles (`packages.lock.json` / `package-lock.json`), and manual verification of any newly added dependency.
2. *What is the difference between `FromSqlRaw` and `FromSqlInterpolated` in EF Core?*  
   **Answer:** `FromSqlRaw` takes a raw string (unsafe if interpolated with `$""` before passing), while `FromSqlInterpolated` converts `FormattableString` arguments into safe SQL parameters (`@p0`).

**Common Mistake:**  
Assuming `FromSqlRaw($"...")` is safe because it's inside Entity Framework Core—C# evaluates the `$""` string *before* EF Core ever sees it!

---

### **Q16. What are AI hallucinations in .NET/Angular/React development, and how do you catch and prevent them?**
**Difficulty:** Experienced (2–3 Years)  
**Priority:** Must Know  

**Interview Answer:**  
AI hallucinations occur when an LLM confidently invents things that don't exist—such as non-existent NuGet/npm packages, fabricated C# method overloads, deprecated EF Core 6 APIs mixed into .NET 9, or subtle business-logic bugs that look plausible. I catch them by never trusting memory: running `dotnet build` and `dotnet test`, inspecting official Microsoft/Angular docs via Context7/search, verifying package authenticity on NuGet.org/npmjs.com, and pinning exact framework versions in `CLAUDE.md` or prompts.

**Detailed Explanation:**  
Common hallucinations in .NET Full-Stack development:
1. **Invented APIs / Overloads:** Claiming `services.AddJwtBearerWithRefresh(...)` exists, or mixing `System.Web` (.NET Framework) classes into ASP.NET Core 9.
2. **Version Drift:** Generating Angular 14 `NgModule` boilerplate when the project uses Angular 19 Standalone + Signals, or React class-component patterns in React 19.
3. **Subtle Logic Hallucinations:** Writing a pagination helper that calculates `Skip((page - 1) * pageSize)` but forgets `OrderBy()`—causing random/duplicate rows in MS SQL Server!

**Practical Example:**  
When an AI suggests a new NuGet package for PDF generation or rate-limiting in .NET 9, first check if .NET 9 already has it built-in (like `System.Threading.RateLimiting`) before installing a third-party or hallucinated package.

**Follow-up Questions:**  
1. *Why do LLMs hallucinate confidently instead of saying "I don't know"?*  
   **Answer:** They are trained to predict plausible-looking continuations; without RAG or tool verification, they optimize for fluency rather than factual truth.
2. *How do you reduce hallucinations when working with brand-new releases like .NET 10 or Angular 19?*  
   **Answer:** Provide official release notes/docs in context (or via MCP/RAG) and verify every new API against the compiler and unit tests.

**Common Mistake:**  
Trying to "fix" a hallucinated method overload by asking the AI again without checking the actual library source or IntelliSense—often leading to a rabbit hole of worse workarounds.

---

### **Q17. How do you debug AI-generated code when it compiles cleanly but fails at runtime or under load?**
**Difficulty:** Experienced (2–3 Years)  
**Priority:** Frequently Asked  

**Interview Answer:**  
When AI-generated code compiles but fails at runtime or under load, I treat it like any unfamiliar third-party code: isolate the failure with logs and reproduction tests rather than blindly re-prompting "fix this." In .NET/EF Core, I check structured logs (Serilog/OpenTelemetry), inspect generated SQL via EF Core logging or SQL Server Profiler, look for `DbContext` concurrency issues (`Task.WhenAll` sharing one scoped `DbContext`), and check React/Angular network/state lifecycles (e.g., infinite `useEffect` loops or unsubscribed RxJS observables).

**Detailed Explanation:**  
Step-by-step debugging strategy for AI code:
1. **Reproduce with a Failing Test:** Write an xUnit integration test or minimal curl/Postman request that triggers the bug.
2. **Inspect the Boundary:**
   - *Database:* Enable `.LogTo(Console.WriteLine)` in dev to see if AI generated 500 queries or a Cartesian explosion (`.Include()` across multiple collections without `.AsSplitQuery()`).
   - *Concurrency:* Check if AI used `async void`, `.Result` (deadlocks), or parallel `Task.WhenAll` on a single non-thread-safe `DbContext`.
   - *Frontend:* Check for missing dependency arrays in React `useEffect` or mutating state directly without Redux Toolkit's Immer/Signals.
3. **Feed Real Evidence Back to AI (Optional):** Only after capturing the exact stack trace, SQL query, and state do you use AI to help reason about the fix.

**Practical Example:**  
An AI-generated dashboard endpoint works for 1 user locally but throws `InvalidOperationException: A second operation was started on this context instance` under load because the AI used `Task.WhenAll(GetStatsAsync(), GetOrdersAsync())` sharing the same injected `DbContext`. Fixing it means awaiting sequentially or using `IDbContextFactory<T>`.

**Follow-up Questions:**  
1. *Why is "paste the whole file and say fix it" a bad debugging strategy?*  
   **Answer:** Without the exact error, stack trace, and runtime state, the AI guesses and often rewrites working code while missing the root cause.
2. *What is a Cartesian explosion in EF Core that AI often causes?*  
   **Answer:** Chaining multiple `.Include()` calls on collection navigations (`Order -> Items` and `Order -> Payments`), multiplying returned rows; solved with `.AsSplitQuery()` or projection `.Select()`.

**Common Mistake:**  
Accepting a second AI "fix" that wraps the bug in a `try { ... } catch { return null; }` block—silencing the exception instead of fixing the root cause.

---

### **Q18. Why do production enterprise apps (like PACE) still require strict architecture, testing, and code review even when built with vibe coding?**
**Difficulty:** Experienced (2–3 Years)  
**Priority:** Must Know (Project-Specific: PACE)  

**Interview Answer:**  
Vibe coding optimizes for **time-to-first-demo**, not **cost-of-change over 3 years**. In an enterprise application like **PACE**, features must evolve safely across sprints, onboard new developers, handle concurrent users, and pass security audits. Without Clean Architecture, CQRS boundaries, automated tests, and human code review, AI-generated code quickly degrades into a "Big Ball of Mud" with duplicated business logic, tight coupling to EF Core in controllers, and regressions whenever a new feature is prompted.

**Detailed Explanation:**  
- **Architectural Drift:** Without human enforcement, an AI solving a quick bug in a controller will inject `AppDbContext` directly into the presentation layer, bypassing your MediatR/CQRS pipeline and FluentValidation rules.
- **Maintainability:** Enterprise apps spend 80% of their lifecycle in maintenance, not initial creation. Clean boundaries ensure you can swap an email provider or payment gateway without rewriting 40 files.
- **Verification:** Automated unit/integration tests act as a safety net so future AI-assisted edits don't silently break existing invariants.

**Practical Example:**  
In **PACE**, keeping Domain entities, Application CQRS handlers, and Infrastructure (EF Core / OIDC) strictly separated meant that when an AI agent helped add a new feature, it couldn't accidentally leak database entities to the API response or bypass domain validation.

**Follow-up Questions:**  
1. *How do you enforce Clean Architecture automatically in .NET?*  
   **Answer:** Using project references (Domain has zero dependencies) and architecture tests (e.g., `NetArchTest.Rules`) in CI/CD.
2. *What is "Technical Debt at AI Speed"?*  
   **Answer:** Generating 5,000 lines of unreviewed, duplicated code in an afternoon that takes months to untangle later.

**Common Mistake:**  
Thinking Clean Architecture is "too much boilerplate" now that AI exists—AI actually makes Clean Architecture *cheaper* to write, removing the old excuse for skipping it.

---

### **Q19. What does "Responsible Use of AI" in enterprise software development mean?**
**Difficulty:** Experienced (2–3 Years)  
**Priority:** Frequently Asked  

**Interview Answer:**  
Responsible Use of AI in software engineering means **human accountability, data privacy, IP/licensing compliance, and security verification**. Specifically: never inputting proprietary source code, secrets, or customer PII into unauthorized public LLMs; respecting open-source licenses (avoiding copyleft/GPL contamination); checking for bias in ML/AI features; and remembering that **the engineer who merges the PR—not the AI—is 100% accountable** for production outages, security breaches, and code quality.

**Detailed Explanation:**  
Key pillars of Responsible AI in an enterprise (e.g., MPOnline / MNCs):
1. **Data Privacy & Governance:** Only use enterprise-approved AI tools with zero-data-retention agreements (e.g., GitHub Copilot Enterprise, Azure OpenAI, Claude Enterprise).
2. **Intellectual Property (IP) & Licensing:** Ensure generated snippets don't copy GPL-licensed code verbatim into proprietary commercial software.
3. **Transparency & Accountability:** Never claim you understand code you haven't read; document AI-assisted architectural decisions clearly.
4. **Fairness & Safety (TCS YUVA AI for All):** When building AI features for citizens/users, test for demographic bias, accessibility, and graceful fallbacks when AI confidence is low.

**Practical Example:**  
When debugging a production error from an MPOnline service log, you redact all citizen names, Aadhaar/phone numbers, and internal URLs before asking an approved AI assistant to help analyze the stack trace.

**Follow-up Questions:**  
1. *What is "Shadow AI" in an organization?*  
   **Answer:** Employees using unapproved personal ChatGPT/AI accounts with company data, bypassing enterprise DLP (Data Loss Prevention) and security controls.
2. *If AI-generated code causes a production outage, who is responsible?*  
   **Answer:** The developer who committed/merged it and the team's review process.

**Common Mistake:**  
Assuming that because an AI tool is "free and online," company NDA and data-classification policies don't apply to what you paste into it.

---

### **Q20. How can a .NET Full-Stack developer integrate Databricks or AI/RAG capabilities into an enterprise .NET 9/10 application?**
**Difficulty:** Experienced (2–3 Years)  
**Priority:** Frequently Asked  

**Interview Answer:**  
A .NET 9/10 application typically integrates with Databricks and AI/RAG via clean APIs rather than running heavy Spark workloads inside ASP.NET Core. For analytics, the .NET backend queries **Databricks SQL Warehouses** over REST (Databricks SQL Statement Execution API) or ODBC/ADBC, or reads pre-aggregated **Gold Delta tables** synced to MS SQL/Azure SQL. For AI/RAG, .NET 9/10 uses **Microsoft.Extensions.AI** or **Semantic Kernel** to call LLMs and vector stores (like pgvector, Qdrant, or Databricks Vector Search) behind a clean Application-layer service interface.

**Detailed Explanation:**  
- **OLTP vs. OLAP Split:** Keep ASP.NET Core + MS SQL Server for fast user transactions (orders, auth, citizen forms). Offload heavy analytics/ML to Databricks Medallion pipelines.
- **.NET AI Abstractions:** `Microsoft.Extensions.AI` (`IChatClient`, `IEmbeddingGenerator`) provides a vendor-agnostic C# interface (swap OpenAI, Claude, or Azure OpenAI without rewriting business logic).
- **Resilience:** Wrap external LLM/Databricks HTTP calls in `Microsoft.Extensions.Http.Resilience` (Polly retries, circuit breakers, timeouts) and stream responses to Angular/React via **Server-Sent Events (SSE)** or **SignalR**.

**Code Example:**  
```csharp
// Using Microsoft.Extensions.AI abstraction in .NET 9/10
public class SupportAssistantService(IChatClient chatClient)
{
    public async Task<string> AskAsync(string retrievedContext, string userQuestion, CancellationToken ct)
    {
        var messages = new List<ChatMessage>
        {
            new(ChatRole.System, "Answer ONLY using the provided context. If unsure, say 'I don't know'."),
            new(ChatRole.User, $"Context:\n{retrievedContext}\n\nQuestion: {userQuestion}")
        };

        var response = await chatClient.GetResponseAsync(messages, cancellationToken: ct);
        return response.Text ?? "No response generated.";
    }
}
```

**Follow-up Questions:**  
1. *Why use `IChatClient` (Microsoft.Extensions.AI) instead of calling a specific vendor SDK directly in your handlers?*  
   **Answer:** Dependency Inversion—you can switch LLM providers or mock `IChatClient` in xUnit tests without touching Clean Architecture core logic.
2. *How do you handle slow LLM responses in an Angular/React UI?*  
   **Answer:** Stream tokens via SSE (`IAsyncEnumerable<string>`) or SignalR instead of blocking an HTTP request for 20 seconds.

**Common Mistake:**  
Trying to run heavy ETL aggregations directly against the production OLTP MS SQL Server during peak hours instead of offloading to Databricks/read replicas.

---

## Level 4 – Tricky and Follow-up Questions

> **Note for Shivansh:** Questions **Q21–Q26** are **Interviewer Verification & Trap Questions**. Interviewers ask these specifically to test whether you truly understand the code AI generated in **PACE** and whether your certifications (**Claude Code in Action**, **Databricks Fundamentals**, **TCS YUVA AI for All**) translate into real engineering depth.

### **Q21. [Interviewer Verification] "You built PACE using Google Antigravity and vibe coding. If Antigravity wrote your Clean Architecture + CQRS + OIDC code, walk me through how Authorization Code Flow with PKCE works without looking at the code."**
**Difficulty:** Tricky / Follow-up  
**Priority:** Must Know  

**Interview Answer:**  
Authorization Code Flow with **PKCE (Proof Key for Code Exchange)** prevents authorization code interception attacks in public clients like Angular or React SPAs. First, the frontend generates a random secret called the `code_verifier` and hashes it (SHA-256) into a `code_challenge`. It redirects the user to the Identity Provider (IdP) with the `code_challenge`. After the user logs in, the IdP redirects back with a short-lived `authorization_code`. Finally, the client exchanges that `authorization_code` **plus the original `code_verifier`** at the `/token` endpoint; the IdP hashes `code_verifier`, confirms it matches `code_challenge`, and issues the ID/Access tokens.

**Detailed Explanation:**  
Why interviewers ask this: AI can scaffold OIDC/PKCE configuration in 10 seconds, but a developer who doesn't understand it will make fatal security mistakes (like putting `client_secret` in Angular, using deprecated Implicit Flow, or storing tokens insecurely in `localStorage` without understanding XSS).
- **Step 1:** SPA creates `code_verifier` (high-entropy random string) and `code_challenge = Base64UrlEncode(SHA256(code_verifier))`.
- **Step 2:** Redirect to `/authorize?response_type=code&code_challenge=...&code_challenge_method=S256`.
- **Step 3:** User authenticates; IdP returns `?code=abc123&state=xyz` (`state` prevents CSRF!).
- **Step 4:** Client POSTs `code=abc123` + `code_verifier` to `/token`. Even if an attacker intercepts `abc123`, they cannot redeem it without `code_verifier`.

**Follow-up Questions:**  
1. *Why was the old Implicit Flow (`response_type=token`) deprecated?*  
   **Answer:** It returned access tokens directly in the URL fragment (`#access_token=...`), exposing them in browser history, referrer headers, and logs.
2. *What is the `state` parameter for, and what is `nonce` for?*  
   **Answer:** `state` prevents CSRF (Cross-Site Request Forgery) on the callback; `nonce` binds the ID Token to the client session to prevent replay attacks.

**Common Mistake:**  
Confusing `code_verifier` with `client_secret`—SPAs cannot keep a `client_secret` confidential, which is the exact reason PKCE exists.

---

### **Q22. [Interviewer Verification] "Tell me about a real bug AI introduced in PACE (or an enterprise feature)—how did you catch it, diagnose it, and fix it?"**
**Difficulty:** Tricky / Follow-up  
**Priority:** Must Know  

**Interview Answer:**  
*[Use this structured STAR template and fill in your exact PACE bug]*:  
"While building **PACE** with Google Antigravity, the AI generated a feature that compiled and passed basic smoke tests, but failed during edge-case verification. Specifically, **[Fill in: e.g., an EF Core query caused an N+1 / tracking conflict / OIDC redirect loop / React-Angular state stale closure]**. I caught it by **[Fill in: e.g., inspecting SQL logs / browser Network tab / running integration tests]**, diagnosed the root cause as **[Fill in: e.g., AI forgetting `.AsNoTracking()` or misconfiguring CORS/cookie SameSite]**, and fixed it manually while adding a regression test so it couldn't recur."

**Detailed Explanation:**  
Interviewers don't expect zero bugs—they expect proof that you **debugged and owned** the AI-generated code. A strong story always has 4 parts:
1. **What AI generated** (and why it looked plausible at first glance).
2. **How you caught it** (logs, profiler, DevTools, failing test—not luck).
3. **Root cause** (specific technical reason in .NET/EF Core/SQL/Frontend).
4. **Fix + Prevention** (the exact code fix + how you updated your prompt/`CLAUDE.md`/tests).

> **Action Item for Shivansh:** `[Fill in: Pick 1 real bug from PACE (e.g., an auth claim mismatch, EF Core tracking exception, or frontend state bug) and rehearse the 45-second STAR explanation.]`

**Follow-up Questions:**  
1. *Why didn't you just ask Antigravity to fix it blindly?*  
   **Answer:** Without diagnosing the root cause first, AI often applies band-aids (like swallowing exceptions or disabling validation) that mask the real issue.
2. *What did you change in your workflow afterward?*  
   **Answer:** Added explicit constraints to the project instructions and wrote an automated test covering that edge case.

**Common Mistake:**  
Saying *"AI didn't introduce any bugs in my project"*—interviewers immediately view that as a red flag that you didn't review or test the code deeply.

---

### **Q23. [Interviewer Verification] "If AI generated an EF Core 9/10 repository method with `AsNoTracking()`, `Include()`, and `Task.Run()`, how do you verify it won't cause N+1 queries, memory leaks, or `DbContext` concurrency exceptions?"**
**Difficulty:** Tricky / Follow-up  
**Priority:** Must Know  

**Interview Answer:**  
First, **`Task.Run()` inside ASP.NET Core request handlers is an immediate red flag**—it steals ThreadPool threads for no reason and, if two `Task.Run` blocks touch the same scoped `DbContext`, it will throw a `DbContext` concurrency exception because `DbContext` is **not thread-safe**. Second, `AsNoTracking()` prevents change-tracker memory bloat on reads, and `Include()` avoids N+1 queries—**unless** multiple collection `Include()`s trigger a Cartesian explosion, in which case I switch to `.AsSplitQuery()` or a `.Select()` DTO projection.

**Detailed Explanation:**  
How to audit this exact pattern:
1. **`Task.Run()` in ASP.NET Core:** ASP.NET Core is already asynchronous. Offloading I/O (`await _db...`) to `Task.Run` adds thread-switching overhead and risks accessing a disposed scoped `DbContext` if not awaited properly.
2. **Thread Safety:** One HTTP request = one `DbContext` instance (Scoped lifetime). Running parallel queries on it with `Task.WhenAll` fails. Use `IDbContextFactory<AppDbContext>` if true parallelism is ever needed.
3. **`Include()` vs. `.Select()`:** `Include()` loads entire entity columns (including large text/unused fields). Projection with `.Select()` translates to an exact SQL `SELECT` with `JOIN`s, eliminating both N+1 and over-fetching.

**Code Example:**  
```csharp
// AI TRAP: Task.Run + parallel DbContext access = Concurrency Exception!
var t1 = Task.Run(() => _db.Orders.AsNoTracking().ToListAsync(ct));
var t2 = Task.Run(() => _db.Customers.AsNoTracking().ToListAsync(ct));
await Task.WhenAll(t1, t2); // FAILS at runtime!

// CORRECT: Sequential await (or IDbContextFactory if truly parallel)
var orders = await _db.Orders.AsNoTracking().ToListAsync(ct);
var customers = await _db.Customers.AsNoTracking().ToListAsync(ct);
```

**Follow-up Questions:**  
1. *Does `AsNoTracking()` prevent EF Core from fixing up navigation properties?*  
   **Answer:** With `AsNoTracking()`, identical entities appearing multiple times in results aren't de-duplicated in memory unless you use `AsNoTrackingWithIdentityResolution()`.
2. *How do you verify the exact SQL generated?*  
   **Answer:** Enable EF Core sensitive/SQL logging in Development or inspect `ToQueryString()` in unit/integration tests.

**Common Mistake:**  
Thinking `Task.Run()` makes database queries "faster" in ASP.NET Core—database queries are I/O-bound, not CPU-bound.

---

### **Q24. [Interviewer Verification] "You have the Databricks Fundamentals certification—if an AI assistant suggests using `SELECT *` in Spark SQL on a 10 TB Delta table or `collect()` on a DataFrame, what breaks in production?"**
**Difficulty:** Tricky / Follow-up  
**Priority:** Frequently Asked  

**Interview Answer:**  
Both are classic production killers in Spark/Databricks. First, Delta Lake stores data in **columnar Parquet format**—`SELECT *` forces Spark to read *every* column from cloud storage instead of leveraging **column pruning**, wasting massive network I/O and memory. Second, `df.collect()` pulls all distributed rows from every Worker node back onto the single **Driver** node's RAM; on a 10 TB table, that immediately crashes the cluster with a `Driver OutOfMemoryError`.

**Detailed Explanation:**  
- **Column Pruning (`SELECT col1, col2` vs `SELECT *`):** Because Parquet is columnar, reading 3 columns out of 100 can be 30x faster and cheaper.
- **Partition Pruning / Data Skipping:** Delta Lake maintains min/max statistics per file in `_delta_log` (and supports Z-Ordering / Liquid Clustering). Filtering on clustered/partitioned columns skips irrelevant files.
- **Safe Alternatives to `collect()`:** Use `.limit(20).show()`, `.take(10)`, or write the aggregated result directly to a Delta table (`df.write.saveAsTable(...)`) so Workers write in parallel without bottlenecking the Driver.

**Follow-up Questions:**  
1. *What is the difference between `display(df)` in a Databricks Notebook and `df.collect()`?*  
   **Answer:** `display(df)` automatically limits rows sent to the browser/Driver (typically 1,000 rows), whereas `df.collect()` attempts to pull the entire dataset.
2. *What is Liquid Clustering in Delta Lake?*  
   **Answer:** A modern replacement for rigid Hive-style partitioning and `ZORDER`, automatically optimizing data layout as query patterns evolve.

**Common Mistake:**  
Treating a Spark DataFrame like an in-memory C# `List<T>` and calling `.collect()` just to loop over rows in Python.

---

### **Q25. [Interviewer Verification] "If AI can write 80% of CRUD code and unit tests, why should we hire a 2–3 year .NET developer instead of just giving Copilot/Claude Code to a senior engineer?"**
**Difficulty:** Tricky / Follow-up  
**Priority:** Must Know  

**Interview Answer:**  
AI makes typing code cheap, which increases the **volume of code that must be architected, reviewed, integrated, debugged, and owned**. A senior engineer cannot review 10x more PRs, debug production incidents, coordinate with QA/product, and maintain system boundaries alone. A 2–3 year .NET Full-Stack developer who uses AI responsibly acts as a **force multiplier**: delivering features faster while still having the foundational knowledge of EF Core, SQL Server indexing, OIDC security, and Angular/React state to catch AI mistakes before they hit production.

**Detailed Explanation:**  
What companies actually pay a 2–3 year developer for in the AI era:
1. **Domain Translation:** Turning messy, ambiguous business requirements from MPOnline/enterprise stakeholders into clean technical specs.
2. **Quality Gatekeeping:** Spotting N+1 queries, missing `[Authorize]`, race conditions, and hallucinated packages in AI-generated diffs.
3. **System Integration & Debugging:** Connecting .NET APIs, MS SQL Server, auth providers, and frontends—and diagnosing why something fails in staging/production.

**Follow-up Questions:**  
1. *How has AI changed what you focus on learning as a 2–3 year developer?*  
   **Answer:** Less memorizing syntax, and much deeper focus on system design, database internals, security, distributed debugging, and testing.

**Common Mistake:**  
Answering defensively or claiming *"AI can't write good code"*—top candidates embrace AI's speed while proving they bring engineering judgment.

---

### **Q26. [Tricky / Edge Case] "Why can't you just paste your entire enterprise codebase or production SQL connection strings into a public LLM chat to 'fix a bug faster', and what happens if an AI-generated test passes only because the AI mocked the wrong thing?"**
**Difficulty:** Tricky / Follow-up  
**Priority:** Must Know  

**Interview Answer:**  
First, pasting proprietary code or production SQL connection strings into a public LLM chat causes **immediate credential exposure and IP/data leakage**—many public tiers log prompts or use them for training, violating NDAs and data-protection laws. Second, AI-generated unit tests frequently suffer from **"tautological mocking"**: the AI mocks the repository *and* asserts against the exact mock return value it just hardcoded, or mocks `DbContext` behavior that behaves differently from real MS SQL Server—so the test passes 100% while the real app crashes in production.

**Detailed Explanation:**  
- **Security Leak:** Even if a prompt isn't used for training, pasting a live connection string into an unapproved third-party web app violates secret-management hygiene (secrets belong in Azure Key Vault / User Secrets / environment variables).
- **The Mock Trap in .NET:** EF Core LINQ expressions (e.g., `EF.Functions.Like`, `AsNoTracking()`, `ExecuteUpdateAsync`) behave differently on in-memory mocks vs. real SQL Server. Real verification requires **Testcontainers (SQL Server in Docker)** or an integration test against a real database, not just mocked repositories.

**Code Example:**  
```csharp
// USELESS AI TEST (Tests the mock, not the real logic):
_repoMock.Setup(r => r.GetTotalAsync(1)).ReturnsAsync(500m);
var result = await _repoMock.Object.GetTotalAsync(1);
Assert.Equal(500m, result); // Always passes, tests nothing!
```

**Follow-up Questions:**  
1. *Why is EF Core's `UseInMemoryDatabase` discouraged for testing production SQL queries?*  
   **Answer:** It doesn't enforce foreign keys, unique constraints, or real SQL translation—queries that pass in-memory can throw `InvalidOperationException` on MS SQL Server. Use **Testcontainers** or SQLite/SQL Server test instances instead.

**Common Mistake:**  
Measuring code quality by "80% test coverage" when those tests were auto-generated with shallow mocks and zero meaningful assertions.

---

## Quick Revision Cheat Sheet

### 1. Core AI & ML Concepts (TCS YUVA AI for All)
- **LLM:** Transformer-based model predicting next **tokens** (~0.75 words / 3–4 chars) within a **context window**.
- **Embeddings:** Numerical vectors capturing semantic meaning; power vector search & **RAG**.
- **Supervised Learning:** Labeled data (Classification, Regression).
- **Unsupervised Learning:** Unlabeled data (Clustering, Anomaly Detection).
- **Reinforcement Learning:** Agent + Environment + Rewards (used in **RLHF** to align LLMs).
- **Prompting vs. RAG vs. Fine-Tuning:**
  - *Prompting* = instructions/few-shot examples.
  - *RAG* = live external knowledge retrieval (reduces hallucinations, keeps facts fresh).
  - *Fine-Tuning* = updating model weights for style/domain behavior (expensive, static facts).

### 2. AI-Assisted Development Tools & Workflows
- **Vibe Coding:** Prompt-and-run iteration; great for prototypes, dangerous for production without architecture & review.
- **Google Antigravity (Used for PACE):** Agentic IDE workflow (Plan → Multi-file tool use → Build/Test Verification → Human review).
- **Claude Code (Cert: Claude Code in Action):** Terminal-native agentic assistant; uses **`CLAUDE.md`** for persistent rules, `/clear` for context hygiene, and strict diff review.
- **GitHub Copilot:** Inline Autocomplete (fast boilerplate) vs. Chat (explain/refactor) vs. Agent Mode (multi-file + terminal loop).
- **AI Agents:** ReAct loop (Plan → Tool Calling → Observe → Iterate) + **Human-in-the-Loop (HITL)** + **MCP (Model Context Protocol)**.

### 3. Reviewing, Debugging & Securing AI Code in .NET 9/10
- **Review Checklist:** N+1 queries (`foreach` + `DbContext`), Cartesian explosions (`.AsSplitQuery()`), missing `[Authorize]` / IDOR, `AsNoTracking()` on reads, `CancellationToken` propagation, `IHttpClientFactory` vs `new HttpClient()`.
- **Security Risks:**
  - *SQLi:* Never use `FromSqlRaw($"...")`; use `FromSqlInterpolated($"...")` or LINQ.
  - *Slopsquatting:* Verify every AI-suggested NuGet/npm package exists and is legitimate before installing.
  - *Prompt Leakage:* Never paste secrets, connection strings, or PII into public LLMs.
- **Testing Trap:** Beware tautological mocks and `UseInMemoryDatabase`; verify real SQL behavior with **Testcontainers**.

### 4. Databricks Fundamentals (Cert: Databricks Fundamentals)
- **Lakehouse = Data Lake + Data Warehouse:** Cloud object storage + ACID transactions + BI + ML on one copy of data.
- **Apache Spark:** Distributed compute (**Driver** coordinates DAG; **Workers** execute partitions). Lazy **Transformations** vs. eager **Actions** (`collect()` crashes Driver on big data!).
- **Delta Lake:** Parquet + `_delta_log` (ACID, `MERGE INTO` upserts, **Time Travel** `VERSION AS OF`, `OPTIMIZE`, `VACUUM`).
- **Medallion Architecture:** **Bronze** (raw) → **Silver** (cleaned/deduplicated) → **Gold** (aggregated BI/ML tables).
