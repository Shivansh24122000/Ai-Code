# Category 16: Software Testing and Agile

> **Target Role:** .NET Full-Stack Developer (2–3 Years Experience)  
> **Tech Baseline:** .NET 9 / .NET 10 (C# 13/14), ASP.NET Core, EF Core 9/10, xUnit, Moq / NSubstitute, Testcontainers, MS SQL Server  
> **Focus:** SDLC, STLC, Agile & Scrum, Testing Pyramid, xUnit & Mocking, Integration Testing, UAT, Bug Life Cycle, and Production Troubleshooting

---

## Level 1 – Beginner (Fundamentals, Definitions, Syntax)

### Q1. What is SDLC (Software Development Life Cycle), and how does Waterfall differ from Agile?

**Difficulty:** Beginner  
**Priority:** Must Know  

**Interview Answer:**  
SDLC (Software Development Life Cycle) is a structured process used by software teams to plan, design, build, test, deploy, and maintain software with high quality and predictable cost. The two primary models are **Waterfall** and **Agile**. Waterfall is a sequential, phase-by-phase approach where each phase (Requirements → Design → Implementation → Testing → Deployment) must be completed before the next begins, making late changes expensive. Agile, guided by the **Agile Manifesto**, is an iterative and incremental approach that delivers working software in short cycles called sprints (usually 1–4 weeks), welcoming changing requirements and continuous customer feedback.

**Detailed Explanation:**  
Every SDLC model includes core phases:
1. **Requirement Gathering & Analysis**
2. **System Design** (architecture, database schema, API contracts)
3. **Implementation / Coding**
4. **Testing / Quality Assurance (QA)**
5. **Deployment**
6. **Maintenance & Support**

**Agile Manifesto (4 Core Values):**
- **Individuals and interactions** over processes and tools
- **Working software** over comprehensive documentation
- **Customer collaboration** over contract negotiation
- **Responding to change** over following a plan

**Iterative & Incremental Delivery:** Instead of waiting 6–12 months to see the final product (Waterfall), Agile delivers a potentially shippable **Increment** every sprint. Early feedback reduces the risk of building the wrong product.

| Aspect | Waterfall | Agile |
| :--- | :--- | :--- |
| **Flow** | Linear, sequential | Iterative and incremental |
| **Flexibility to Change** | Rigid; scope locked upfront | High; embraces changing requirements |
| **Testing** | Separate phase after coding finishes | Continuous, within every sprint |
| **Customer Feedback** | At the start and at final delivery | At the end of every sprint (Sprint Review) |
| **Best Suited For** | Fixed-scope, regulatory/hardware projects | Evolving web/cloud products, business apps |

**Practical Example:**  
In a government or enterprise portal where requirements evolve based on policy updates (such as citizen service workflows), Waterfall would cause costly rework if a form rule changes mid-project. Agile allows releasing core registration in Sprint 1, payment integration in Sprint 2, and policy adjustments in Sprint 3.

**Follow-up Questions:**
- **Q: Is documentation ignored in Agile?**  
  *A: No. Agile values working software *over* comprehensive documentation, meaning we still write concise, useful docs (API specs, Architecture Decision Records) rather than 200-page specs that become outdated immediately.*
- **Q: What is a hybrid model like "Water-Scrum-Fall"?**  
  *A: An anti-pattern where development runs in Scrum sprints, but upfront requirements and final testing/deployment still follow rigid Waterfall gates, delaying real value delivery.*

**Common Mistake:**  
Saying "Agile has no planning or documentation." Agile actually involves continuous planning (Release Planning, Sprint Planning, Daily Stand-ups) rather than one giant upfront plan.

---

### Q2. What is STLC (Software Testing Life Cycle), and how does it relate to SDLC?

**Difficulty:** Beginner  
**Priority:** Must Know  

**Interview Answer:**  
STLC (Software Testing Life Cycle) is a systematic sequence of activities executed by the QA (Quality Assurance) and engineering team to ensure software meets quality standards. While **SDLC** covers the entire software creation process from idea to maintenance, **STLC** focuses specifically on the verification and validation phases within SDLC. STLC consists of six phases: Requirement Analysis, Test Planning, Test Case Development, Test Environment Setup, Test Execution, and Test Cycle Closure.

**Detailed Explanation:**  
In modern Agile teams, STLC runs in parallel with development inside every sprint rather than waiting for coding to finish:
1. **Requirement Analysis:** QA reviews User Stories and Acceptance Criteria to identify testable scenarios and gaps.
2. **Test Planning:** Defining scope, test strategy (unit, integration, UI), tools, effort estimation, and Entry/Exit criteria.
3. **Test Case Development:** Writing detailed test cases, test scripts, and preparing test data.
4. **Test Environment Setup:** Configuring staging/QA servers, databases, seed data, and API mocks.
5. **Test Execution:** Running manual and automated tests, logging defects, and retesting fixes.
6. **Test Cycle Closure:** Evaluating test metrics (pass rate, defect density), signing off, and capturing lessons learned.

Each phase has **Entry Criteria** (what must be ready before starting) and **Exit Criteria** (what must be achieved to finish).

**Practical Example:**  
Before Sprint 4 begins QA execution (Entry Criteria), the developer must merge the Pull Request (PR), deploy to the QA environment, and ensure unit tests pass. QA exits the cycle only when 100% of Critical/High bugs are closed and regression passes.

**Follow-up Questions:**
- **Q: What is the difference between Verification and Validation?**  
  *A: Verification ("Are we building the product right?") checks artifacts like code reviews and specs without executing code. Validation ("Are we building the right product?") tests the actual running software against user needs.*
- **Q: When does STLC start in Agile?**  
  *A: Right during Backlog Refinement and Sprint Planning ("Shift-Left Testing"), when QA reviews acceptance criteria before a single line of code is written.*

**Common Mistake:**  
Thinking STLC only starts after developers finish coding. In modern DevOps/Agile, QA participates from requirement analysis onward.

---

### Q3. Explain Scrum: What are the Scrum Roles, Artifacts, and Events?

**Difficulty:** Beginner  
**Priority:** Must Know  

**Interview Answer:**  
Scrum is the most widely used Agile framework for delivering complex products iteratively in fixed-length cycles called **Sprints** (typically 2 weeks). Scrum defines **3 Roles** (Product Owner, Scrum Master, Developers), **3 Artifacts** (Product Backlog, Sprint Backlog, Increment), and **5 Events** (The Sprint, Sprint Planning, Daily Scrum, Sprint Review, Sprint Retrospective).

**Detailed Explanation:**  
- **3 Scrum Roles:**
  1. **Product Owner (PO):** Owns the *what* and *why*. Maximizes product value, manages and prioritizes the Product Backlog, and clarifies business requirements.
  2. **Scrum Master (SM):** Owns the *process*. Servant-leader who coaches the team on Scrum, facilitates events, and removes organizational blockers. Not a traditional project manager or boss.
  3. **Developers (Dev Team):** Cross-functional team (backend, frontend, QA) that owns the *how*. Self-organizing and collectively accountable for delivering a Done Increment.

- **3 Scrum Artifacts (each with a Commitment):**
  1. **Product Backlog** *(Commitment: Product Goal)*: Ordered, living list of everything needed in the product (features, bugs, tech debt).
  2. **Sprint Backlog** *(Commitment: Sprint Goal)*: Subset of Product Backlog items selected for the current sprint plus the plan to deliver them.
  3. **Increment** *(Commitment: Definition of Done)*: Usable, tested, potentially shippable sum of all completed items in the sprint and previous sprints.

- **5 Scrum Events:**
  1. **The Sprint:** Container event (1–4 weeks) within which all work happens.
  2. **Sprint Planning:** Defines what can be delivered and how.
  3. **Daily Scrum (Stand-up):** 15-minute daily sync for developers.
  4. **Sprint Review:** Inspects the Increment with stakeholders and adapts the Product Backlog.
  5. **Sprint Retrospective:** Inspects how the sprint went (people, process, tools) and plans improvements.

**Practical Example:**  
In a 2-week sprint at an enterprise software company, the PO prioritizes "GST Invoice Export" at the top of the Product Backlog. During Sprint Planning, the Dev Team pulls it into the Sprint Backlog. If the QA server goes down mid-sprint, the Scrum Master escalates to DevOps to unblock the team.

**Follow-up Questions:**
- **Q: Can the Product Owner and Scrum Master be the same person?**  
  *A: It is strongly discouraged because it creates a conflict of interest: the PO pushes for maximum feature scope/value, while the SM protects the team from burnout and ensures sustainable pace.*
- **Q: Who assigns tasks to developers in Scrum?**  
  *A: Nobody assigns them top-down; the Developers self-organize and pull tasks from the Sprint Backlog.*

**Common Mistake:**  
Referring to the Scrum Master as the "team manager who assigns tasks and tracks hours." The Scrum Master is a facilitator and impediment remover, not a taskmaster.

---

### Q4. What is Unit Testing, and what are the AAA pattern and FIRST principles?

**Difficulty:** Beginner  
**Priority:** Must Know  

**Interview Answer:**  
Unit testing is the practice of writing automated tests to verify the smallest testable unit of code—typically a single method or class—in complete isolation from external dependencies like databases, file systems, or HTTP APIs. Unit tests follow the **AAA (Arrange–Act–Assert)** structure for readability and the **FIRST** principles to remain fast, reliable, and maintainable.

**Detailed Explanation:**  
**AAA Pattern:**
1. **Arrange:** Set up inputs, test data, mocks/stubs, and create the **SUT (System Under Test)**.
2. **Act:** Invoke the single method or behavior being tested.
3. **Assert:** Verify the return value, state change, or expected interaction.

**FIRST Principles:**
- **F – Fast:** Unit tests must run in milliseconds so developers run them frequently (hundreds of tests in a few seconds).
- **I – Isolated / Independent:** Tests must not depend on external systems (SQL Server, network) or on the execution order of other tests.
- **R – Repeatable:** Running a test 100 times in any environment (local laptop, CI/CD runner) must yield the exact same result.
- **S – Self-Validating:** Tests must output a clear boolean Pass/Fail automatically—no manual inspection of console logs.
- **T – Timely:** Written alongside (or before, in **TDD – Test-Driven Development**) the production code, not months later.

**Code Example:**  
```csharp
public class DiscountService
{
    public decimal CalculateDiscount(decimal totalAmount, bool isVipMember)
    {
        if (totalAmount < 0)
            throw new ArgumentOutOfRangeException(nameof(totalAmount));

        return isVipMember && totalAmount >= 1000m ? totalAmount * 0.10m : 0m;
    }
}

public class DiscountServiceTests
{
    [Fact]
    public void CalculateDiscount_VipWithEligibleAmount_ReturnsTenPercent()
    {
        // Arrange
        var sut = new DiscountService();
        decimal totalAmount = 2000m;

        // Act
        decimal discount = sut.CalculateDiscount(totalAmount, isVipMember: true);

        // Assert
        Assert.Equal(200m, discount);
    }
}
```

**Follow-up Questions:**
- **Q: What is TDD (Test-Driven Development)?**  
  *A: A discipline following the Red–Green–Refactor cycle: write a failing test first (Red), write minimal code to pass it (Green), and clean up the code while keeping tests passing (Refactor).*
- **Q: Should private methods be unit tested directly?**  
  *A: No. Test private methods indirectly through the public API of the class. Testing private methods directly couples tests to implementation details.*

**Common Mistake:**  
Putting multiple unrelated **Act** and **Assert** blocks in a single unit test, making it unclear which behavior failed when the test turns red.

---

### Q5. What are the fundamentals of xUnit (`[Fact]`, `[Theory]`, `[InlineData]`, `IClassFixture<T>`), and how does xUnit compare to NUnit and MSTest?

**Difficulty:** Beginner  
**Priority:** Must Know  

**Interview Answer:**  
**xUnit** is the default, modern unit testing framework in the .NET ecosystem (used by the .NET runtime and ASP.NET Core teams). In xUnit, `[Fact]` marks a test with no parameters that verifies a single fixed condition, while `[Theory]` marks a parameterized test that runs once per data row supplied by attributes like `[InlineData]`, `[MemberData]`, or `[ClassData]`. For sharing expensive setup (like a database or `WebApplicationFactory`) across tests in a class, xUnit uses `IClassFixture<T>`.

**Detailed Explanation:**  
Unlike legacy frameworks (MSTest v1 / NUnit) that instantiate a test class once and use `[SetUp]`/`[TearDown]`, **xUnit creates a new instance of the test class for every single test method**. This guarantees test isolation by default:
- Constructor = Setup
- `IDisposable.Dispose()` (or `IAsyncLifetime.DisposeAsync()`) = Teardown
- `IClassFixture<T>` = Shared context once per test class
- `ICollectionFixture<T>` = Shared context across multiple test classes

| Feature | xUnit | NUnit | MSTest (v2/v3) |
| :--- | :--- | :--- | :--- |
| **Single Test** | `[Fact]` | `[Test]` | `[TestMethod]` |
| **Parameterized Test** | `[Theory]` + `[InlineData]` | `[TestCase]` | `[DataTestMethod]` + `[DataRow]` |
| **Class Marker** | None required | `[TestFixture]` (optional in v3+) | `[TestClass]` (required) |
| **Setup / Teardown** | Constructor / `IDisposable` | `[SetUp]` / `[TearDown]` | `[TestInitialize]` / `[TestCleanup]` |
| **Instance Per Test** | Yes (strict isolation) | No (shared instance by default) | Yes (per test method) |
| **Ecosystem Adoption** | Standard in modern .NET Core / .NET 9+ | Very popular, rich constraints (`Assert.That`) | Built into Visual Studio templates |

**Code Example:**  
```csharp
public class TaxCalculatorTests
{
    [Fact]
    public void Calculate_ZeroIncome_ReturnsZero()
    {
        var tax = TaxCalculator.Calculate(0m);
        Assert.Equal(0m, tax);
    }

    [Theory]
    [InlineData(1000, 50)]
    [InlineData(2000, 100)]
    [InlineData(5000, 250)]
    public void Calculate_ValidIncome_ReturnsFivePercent(decimal income, decimal expected)
    {
        var tax = TaxCalculator.Calculate(income);
        Assert.Equal(expected, tax);
    }
}
```

**Follow-up Questions:**
- **Q: When would you use `[MemberData]` instead of `[InlineData]`?**  
  *A: `[InlineData]` only accepts compile-time constants (primitives, strings, enums). Use `[MemberData]` or `[ClassData]` when passing complex objects, `DateTime`, or dynamically generated test cases.*
- **Q: How do you skip a test temporarily in xUnit?**  
  *A: `[Fact(Skip = "Waiting for payment gateway sandbox fix")]`.*

**Common Mistake:**  
Expecting a field initialized in an xUnit test class to retain its modified value from `TestA` into `TestB`. Because xUnit creates a fresh class instance per test method, fields are reset every time.

---

### Q6. Explain the Bug Life Cycle and the difference between Severity and Priority.

**Difficulty:** Beginner  
**Priority:** Must Know  

**Interview Answer:**  
The **Bug Life Cycle** (Defect Life Cycle) tracks a bug from discovery to closure through well-defined states: **New → Assigned → Open → Fixed → Retest → Verified → Closed** (or **Reopened** if it still fails, or **Deferred** if postponed to a future release). **Severity** measures the *technical impact* of a bug on the system (Critical, High, Medium, Low), whereas **Priority** measures the *business urgency* of fixing it (P1/High, P2/Medium, P3/Low).

**Detailed Explanation:**  
**Standard Bug States:**
1. **New:** QA logs a defect with steps to reproduce, actual vs expected result, and screenshots/logs.
2. **Assigned:** Lead or PO assigns the bug to a developer.
3. **Open:** Developer is actively investigating/fixing it.
4. **Fixed:** Developer commits the fix and deploys to QA.
5. **Retest:** QA re-executes the failed test case on the new build.
6. **Verified:** QA confirms the fix works.
7. **Closed:** Defect is resolved and signed off.
8. **Reopened:** Fix did not work or broke something else; sent back to developer.
9. **Deferred:** Valid bug, but low impact—scheduled for a later sprint/release (also *Rejected/Duplicate/Cannot Reproduce* if invalid).

| Aspect | Severity | Priority |
| :--- | :--- | :--- |
| **Definition** | Degree of technical impact on application functionality | Order/urgency in which the bug should be fixed |
| **Decided By** | QA Engineer / Developer | Product Owner / Project Manager / Business |
| **Focus** | System stability, data loss, crashes | Business value, deadlines, customer visibility |
| **Examples** | App crash, SQL exception, memory leak | Typo on homepage, broken CEO demo flow |

**Practical Example:**  
- **High Severity, Low Priority:** A legacy admin report page crashes if a user enters a date from the year 1900—technically a crash (High Severity), but almost nobody uses it (Low Priority).
- **Low Severity, High Priority:** The company logo is misspelled on the public login page—no functional crash (Low Severity), but huge brand embarrassment (High Priority).

**Follow-up Questions:**
- **Q: What should you do if QA logs a bug as "Cannot Reproduce" on your machine?**  
  *A: Never blindly close it. Compare environment details (OS, browser, DB seed data, user role, request payload, and logs) with QA, or pair-debug on the QA environment.*

**Common Mistake:**  
Assuming High Severity always means High Priority. Business context determines Priority, while technical damage determines Severity.

---

## Level 2 – Intermediate (Internal Working, Practical Implementation, Comparisons)

### Q7. How does Sprint Planning work? Explain Story Points, Velocity, and Definition of Done (DoD).

**Difficulty:** Intermediate  
**Priority:** Must Know  

**Interview Answer:**  
**Sprint Planning** is a timeboxed Scrum event at the start of a sprint where the team aligns on *why* the sprint is valuable (Sprint Goal), *what* Product Backlog items can be completed, and *how* the work will be executed. **Story Points** estimate relative effort (complexity, uncertainty, and effort combined—usually on a Fibonacci scale like 1, 2, 3, 5, 8, 13) rather than raw hours. **Velocity** is the average number of story points a team completes per sprint, used for capacity forecasting. **Definition of Done (DoD)** is a shared checklist of quality criteria every item must meet before being called "Done."

**Detailed Explanation:**  
- **Story Points vs Hours:** Two developers take different hours for the same task, but they can agree on its relative complexity (e.g., "Adding a simple CRUD field is a 2; integrating a new payment gateway with webhooks is an 8"). Items rated 13+ are usually too large and should be split.
- **Velocity:** Calculated from *completed* stories only (partially done stories count as 0 points in that sprint). Over 3–5 sprints, if a team completes 28, 32, and 30 points, their average velocity is ~30 points.
- **Definition of Ready (DoR) vs Definition of Done (DoD):**
  - **DoR:** Entry criteria *before* pulling a story into a sprint (clear acceptance criteria, UI mockups ready, dependencies resolved).
  - **DoD:** Exit criteria *after* coding (code reviewed, unit/integration tests passing, no critical Sonar/linter issues, deployed to QA, QA verified).

**Practical Example:**  
If our 2-week sprint velocity is 30 points, and 2 developers are on leave for half the sprint, we reduce capacity (e.g., pull ~22 points) instead of overcommitting. A story isn't marked Done just because the developer pushed code—it must pass code review, automated tests, and QA verification per the DoD.

**Follow-up Questions:**
- **Q: Should you compare Velocity across two different Scrum teams?**  
  *A: No. Story points are relative to each team's baseline. Team A's "5" might be Team B's "3", so comparing velocities across teams is meaningless and leads to point inflation.*
- **Q: What happens to an incomplete story at the end of a sprint?**  
  *A: It goes back to the Product Backlog, is re-prioritized by the PO, and its remaining effort is re-estimated if pulled into the next sprint. Never claim partial story points.*

**Common Mistake:**  
Converting story points rigidly into hours (e.g., "1 point = 4 hours"). That defeats relative estimation and turns velocity into micromanagement.

---

### Q8. What is a Daily Stand-up, and how do you handle blockers effectively?

**Difficulty:** Intermediate  
**Priority:** Frequently Asked  

**Interview Answer:**  
The **Daily Stand-up** (Daily Scrum) is a 15-minute timeboxed event for Developers to inspect progress toward the Sprint Goal and adapt their daily plan. Traditionally, each member answers three questions: *What did I accomplish yesterday? What will I work on today? Are there any blockers/impediments in my way?* Blockers should be flagged immediately—not saved for the stand-up if urgent—and deep technical discussions should be taken "offline" (parked for right after the stand-up).

**Detailed Explanation:**  
**The 3 Classic Questions (or walking the Kanban/Sprint board right-to-left):**
1. What did I do yesterday that helped the team meet the Sprint Goal?
2. What will I do today to help the team meet the Sprint Goal?
3. Do I see any impediment (blocker) that prevents me or the team from meeting the Sprint Goal?

**Handling Blockers Effectively:**
- **Escalate early:** If you're blocked on an API key, DB permission, or third-party vendor response at 11 AM, ping the team/Scrum Master right away—don't wait 23 hours until the next stand-up.
- **Be specific:** Instead of saying *"I'm stuck on the payment API,"* say *"The sandbox returns 401 for our merchant ID; I've verified our payload and need DevOps/Vendor support to whitelist our IP."*
- **Parking Lot:** When two developers start debugging a SQL query during stand-up, the Scrum Master says, *"Let's park this and discuss right after stand-up"* to respect everyone's 15 minutes.

**Practical Example:**  
While building an Angular + .NET Core feature, if the backend API contract changes, you mention it in stand-up so the frontend developer knows immediately, and both sync for 10 minutes afterward to align the TypeScript interface and C# DTO (Data Transfer Object).

**Follow-up Questions:**
- **Q: Is the Daily Stand-up a status meeting for the Scrum Master or Manager?**  
  *A: No. It is a planning meeting for the Developers to coordinate with each other.*

**Common Mistake:**  
Turning the stand-up into a 45-minute debugging session or a robotic status report directed at the Scrum Master.

---

### Q9. What is the difference between a Sprint Review and a Sprint Retrospective?

**Difficulty:** Intermediate  
**Priority:** Must Know  

**Interview Answer:**  
A **Sprint Review** focuses on *the Product*—the team demonstrates the working Increment to stakeholders, gathers feedback, and adapts the Product Backlog. A **Sprint Retrospective** focuses on *the Process and People*—the Scrum team reflects privately on what went well, what didn't, and commits to concrete improvements for the next sprint.

**Detailed Explanation:**  
| Aspect | Sprint Review | Sprint Retrospective |
| :--- | :--- | :--- |
| **Primary Focus** | The **Product** (What was built) | The **Process & Team** (How we worked) |
| **Attendees** | Scrum Team + Stakeholders / Clients / Users | Scrum Team only (PO, SM, Developers) |
| **Timing** | End of Sprint (before Retrospective) | Very last event of the Sprint |
| **Key Activities** | Live demo of Done items, feedback, backlog adaptation | Root-cause reflection (Start / Stop / Continue, 4Ls) |
| **Output** | Updated Product Backlog | 1–2 actionable process improvement items for next sprint |

**Practical Example:**  
In a **Sprint Review**, the team demos the new PDF receipt generator; the client asks to add a QR code in the next sprint (added to Product Backlog). In the **Sprint Retrospective**, the team notes that QA received builds only on the last 2 days of the sprint, so they agree to enforce smaller PRs and mid-sprint QA handoffs.

**Follow-up Questions:**
- **Q: Should managers or clients attend the Sprint Retrospective?**  
  *A: No. Psychological safety is essential for honest reflection; external stakeholders can inhibit candid discussion.*

**Common Mistake:**  
Confusing the two—treating Sprint Review as a PowerPoint presentation (instead of a live working demo) or treating Retrospective as a blame game rather than a constructive improvement session.

---

### Q10. How do you write good User Stories? Explain INVEST and Acceptance Criteria.

**Difficulty:** Intermediate  
**Priority:** Frequently Asked  

**Interview Answer:**  
A **User Story** is a short, plain-language description of a feature from the end user's perspective, typically written as: *"As a [role], I want [goal], so that [business value]."* Good user stories follow the **INVEST** criteria—Independent, Negotiable, Valuable, Estimable, Small, and Testable—and include clear **Acceptance Criteria (AC)**, often in **Given–When–Then** format, to define exact pass/fail boundaries.

**Detailed Explanation:**  
**INVEST Criteria:**
- **I – Independent:** Minimal dependencies on other stories so it can be developed and released in any order.
- **N – Negotiable:** Not a rigid contract; details are refined through conversation between PO, Dev, and QA.
- **V – Valuable:** Delivers clear value to the user or business (avoid purely technical tasks disguised as user stories unless framed around value).
- **E – Estimable:** Clear enough for developers to size with story points.
- **S – Small:** Fits comfortably within a single sprint (ideally 2–4 days of work).
- **T – Testable:** Has unambiguous Acceptance Criteria that QA can verify.

**Practical Example:**  
- **User Story:** *"As a registered applicant, I want to download my payment receipt as a PDF, so that I can submit it for reimbursement."*
- **Acceptance Criteria (Given–When–Then):**
  - **Given** a payment with status `Success`, **When** the user clicks "Download Receipt", **Then** a PDF file downloads containing Transaction ID, Amount, Date, and Applicant Name.
  - **Given** a payment with status `Pending` or `Failed`, **When** the user views the transaction row, **Then** the "Download Receipt" button is disabled.

**Follow-up Questions:**
- **Q: What is an Epic vs a User Story vs a Task?**  
  *A: An Epic is a large body of work spanning multiple sprints (e.g., "Payment Module"). It breaks down into User Stories (deliverable slices of user value), which developers break into technical Tasks (e.g., "Create `PaymentReceiptController`", "Add Angular download button").*

**Common Mistake:**  
Writing technical implementation details as user stories (e.g., *"As a developer, I want to create a SQL table"*). Always tie stories to user/business value.

---

### Q11. What is the difference between Functional Testing and Regression Testing?

**Difficulty:** Intermediate  
**Priority:** Must Know  

**Interview Answer:**  
**Functional Testing** verifies that a specific feature or requirement works according to its business specification (e.g., "Does the login endpoint issue a valid JWT for correct credentials?"). **Regression Testing** re-runs existing tests after code changes, bug fixes, or dependency upgrades to ensure that previously working functionality has not been accidentally broken.

**Detailed Explanation:**  
- **Functional Testing** (Black-box): Focuses on *what* the system does—inputs, outputs, business rules, error messages, API responses, and UI workflows. Examples include Smoke Testing (quick check that critical paths work after a build) and Sanity Testing (narrow check of a specific bug fix).
- **Regression Testing**: Triggered whenever new features are added, bugs are fixed, or libraries (like .NET 9 → .NET 10 or EF Core) are upgraded. Because manual regression doesn't scale as a codebase grows, automating regression via unit, integration, and E2E (End-to-End) tests in CI/CD is critical.

**Practical Example:**  
Suppose you modify a shared `TaxHelper` class to support a new state surcharge. **Functional testing** checks that the new surcharge calculates accurately. **Regression testing** verifies that all existing state tax calculations, invoice PDFs, and checkout totals still produce the exact expected amounts.

**Follow-up Questions:**
- **Q: What is the difference between Smoke Testing and Sanity Testing?**  
  *A: Smoke testing is a wide, shallow check on a new build ("Does the app start and can users log in?"). Sanity testing is a narrow, deep check on a specific area after a bug fix or minor change.*

**Common Mistake:**  
Running regression testing only at the end of a release instead of automating it on every Pull Request in CI/CD.

---

### Q12. What is User Acceptance Testing (UAT), and what is a developer's role during UAT?

**Difficulty:** Intermediate  
**Priority:** Frequently Asked  

**Interview Answer:**  
**User Acceptance Testing (UAT)** is the final testing phase before production release, where actual business users, clients, or Product Owners validate that the system handles real-world business scenarios and meets contractual/operational requirements. As a developer, my role during UAT is to ensure environment parity, prepare realistic seed/test data, quickly triage and reproduce reported UAT defects, clarify whether an issue is a code bug or a new requirement, and deliver fast, verified fixes without breaking existing flows.

**Detailed Explanation:**  
UAT happens in a dedicated UAT/Staging environment that mirrors production as closely as possible (same SQL Server version, configuration structure, and integration endpoints/sandboxes).
- **Alpha Testing:** Conducted internally by internal staff/QA before client UAT.
- **Beta Testing:** Conducted by a limited group of real end-users in a controlled rollout.
- **Developer Responsibilities in UAT:**
  1. Ensure the UAT build is stable and config/connection strings are accurate.
  2. Assist business users with test data (e.g., dummy citizen records, test payment cards).
  3. Triage UAT feedback into: **Valid Bug**, **Data/Environment Issue**, or **Change Request (CR)**.
  4. Fix valid defects rapidly and coordinate retesting so UAT sign-off stays on schedule.

**Practical Example:**  
At **MPOnline Pvt. Ltd.**, I actively supported UAT cycles for citizen/enterprise web portals. When business stakeholders reported issues during UAT—such as validation mismatches on multi-step forms or unexpected status transitions—I reproduced the exact flow using UAT database snapshots and API logs, distinguished configuration/data issues from code defects, and deployed verified patches so the client could grant UAT sign-off smoothly.

**Follow-up Questions:**
- **Q: How do you handle a client asking for a brand-new feature during UAT?**  
  *A: Politely log it as a Change Request (CR) for the Product Owner to prioritize in a future sprint, rather than silently slipping scope into UAT and delaying the go-live date.*

**Common Mistake:**  
Testing UAT directly against a developer's local database or mixing unverified dev builds into the UAT environment.

---

### Q13. Explain Mocking in .NET (Moq / NSubstitute): What is the difference between a Mock, a Stub, and a Fake?

**Difficulty:** Intermediate  
**Priority:** Must Know  

**Interview Answer:**  
**Mocking** replaces real external dependencies (like repositories, email clients, or payment gateways) with controlled test doubles so unit tests stay fast and isolated. A **Stub** provides canned, hardcoded responses so the test can run (state verification). A **Mock** is a smart double that also records interactions so you can assert *how* it was called using `Verify` (behavior verification). A **Fake** is a working, lightweight implementation of an interface—such as an in-memory dictionary repository—that behaves like the real thing without external I/O.

**Detailed Explanation:**  
| Test Double | Purpose | Verification Style | Example |
| :--- | :--- | :--- | :--- |
| **Stub** | Returns fixed/canned data to drive the test | **State verification** (check SUT return value) | `repo.Setup(r => r.GetByIdAsync(1)).ReturnsAsync(user);` |
| **Mock** | Verifies that specific methods were called with expected args | **Behavior verification** (`Verify` call count/args) | `emailMock.Verify(e => e.SendAsync("a@b.com"), Times.Once);` |
| **Fake** | Lightweight working implementation (no mocking library needed) | State verification | `InMemoryUserRepository` backed by `Dictionary<int, User>` |

**Code Example (Moq & NSubstitute):**  
```csharp
// Using Moq
[Fact]
public async Task RegisterUser_ValidEmail_SendsWelcomeEmailOnce()
{
    // Arrange
    var emailMock = new Mock<IEmailSender>();
    var userRepoStub = new Mock<IUserRepository>();
    userRepoStub.Setup(r => r.ExistsAsync("shiv@example.com")).ReturnsAsync(false);

    var sut = new UserService(userRepoStub.Object, emailMock.Object);

    // Act
    await sut.RegisterAsync("shiv@example.com");

    // Assert (Behavior verification on Mock)
    emailMock.Verify(e => e.SendWelcomeAsync("shiv@example.com"), Times.Once);
}

// Equivalent in NSubstitute (cleaner syntax, popular in .NET 9/10)
[Fact]
public async Task RegisterUser_NSubstitute_Example()
{
    var emailMock = Substitute.For<IEmailSender>();
    var userRepoStub = Substitute.For<IUserRepository>();
    userRepoStub.ExistsAsync("shiv@example.com").Returns(false);

    var sut = new UserService(userRepoStub, emailMock);
    await sut.RegisterAsync("shiv@example.com");

    await emailMock.Received(1).SendWelcomeAsync("shiv@example.com");
}
```

**Follow-up Questions:**
- **Q: What is the difference between `MockBehavior.Loose` and `MockBehavior.Strict` in Moq?**  
  *A: `Loose` (default) returns default values (`null`, `0`, `false`) for unconfigured calls. `Strict` throws an exception if any unconfigured method is called, which often makes tests brittle.*
- **Q: Can Moq mock static methods or non-virtual methods?**  
  *A: No. Moq and NSubstitute generate dynamic proxies at runtime, so they can only mock interfaces, abstract methods, or `virtual` methods.*

**Common Mistake:**  
Overusing `Verify()` on every single dependency call (even read-only queries), which couples tests tightly to internal implementation details and breaks tests on harmless refactoring.

---

### Q14. What is Integration Testing, and how do you write Integration Tests in ASP.NET Core using `WebApplicationFactory<Program>`?

**Difficulty:** Intermediate  
**Priority:** Must Know  

**Interview Answer:**  
**Integration Testing** verifies that multiple components—such as ASP.NET Core controllers/Minimal APIs, middleware, routing, model validation, DI (Dependency Injection) container, and the database—work together properly. In ASP.NET Core, `WebApplicationFactory<Program>` (from `Microsoft.AspNetCore.Mvc.Testing`) spins up an in-memory `TestServer` hosting your actual application pipeline, allowing you to send real `HttpClient` requests without deploying to IIS or Kestrel over a network port.

**Detailed Explanation:**  
**Legacy vs Modern:** In legacy .NET Framework (Web Forms / ASP.NET MVC 5), tight coupling to `HttpContext.Current` and IIS made in-process HTTP integration testing nearly impossible. Modern ASP.NET Core (.NET 9/10) decouples the hosting layer, making `WebApplicationFactory<Program>` fast and clean.

| Aspect | Unit Testing | Integration Testing |
| :--- | :--- | :--- |
| **Scope** | Single class or method in isolation | Multiple layers (API + Middleware + DI + DB) |
| **Dependencies** | Mocked / Stubbed | Real (or containerized/in-memory DB) |
| **Speed** | Very fast (milliseconds) | Slower (seconds) |
| **Catches** | Logic bugs, edge cases, exceptions | Routing, serialization, auth, DI, SQL/EF Core bugs |
| **Tools (.NET)** | xUnit + Moq / NSubstitute | xUnit + `WebApplicationFactory<Program>` + Testcontainers |

**Code Example:**  
```csharp
// Ensure Program is accessible (either public partial class Program { } or InternalsVisibleTo)
public class OrdersApiTests : IClassFixture<WebApplicationFactory<Program>>
{
    private readonly HttpClient _client;

    public OrdersApiTests(WebApplicationFactory<Program> factory)
    {
        _client = factory.WithWebHostBuilder(builder =>
        {
            builder.ConfigureTestServices(services =>
            {
                // Swap real email/payment gateway with test fake
                services.RemoveAll<IPaymentGateway>();
                services.AddScoped<IPaymentGateway, FakePaymentGateway>();
            });
        }).CreateClient();
    }

    [Fact]
    public async Task GetOrder_NonExistentId_Returns404NotFound()
    {
        // Act
        var response = await _client.GetAsync("/api/orders/999999");

        // Assert
        Assert.Equal(HttpStatusCode.NotFound, response.StatusCode);
    }
}
```

**Follow-up Questions:**
- **Q: Why do we need `public partial class Program { }` when using .NET minimal hosting?**  
  *A: Top-level statements in `Program.cs` generate an `internal` `Program` class by default. Adding `public partial class Program { }` at the bottom of `Program.cs` (or adding `<InternalsVisibleTo>` in `.csproj`) lets the test project reference `Program`.*
- **Q: How do you test `[Authorize]` endpoints in `WebApplicationFactory`?**  
  *A: Register a fake `AuthenticationHandler<AuthenticationSchemeOptions>` in `ConfigureTestServices` that injects test `ClaimsPrincipal` claims, or generate real test JWTs.*

**Common Mistake:**  
Not using `IClassFixture<WebApplicationFactory<Program>>` and instead instantiating `new WebApplicationFactory<Program>()` inside every test method, which boots the entire ASP.NET Core host repeatedly and slows down the suite dramatically.

---

## Level 3 – Experienced (2–3 Years) (Real-World Scenarios, Debugging, Performance, Architecture)

### Q15. Why should you NOT mock `DbContext` directly in EF Core, and what are the better alternatives?

**Difficulty:** Experienced (2–3 Years)  
**Priority:** Must Know  

**Interview Answer:**  
Mocking EF Core's `DbContext` or `DbSet<T>` directly is an anti-pattern because EF Core relies on complex `IQueryable` expression-tree translation, change tracking, `Include`, `AsNoTracking`, and SQL-specific behaviors like `ExecuteUpdateAsync` or database constraints that mocks cannot replicate. Instead, Microsoft recommends using **Testcontainers** (real SQL Server in Docker) for high-fidelity integration tests, **SQLite in-memory** for lightweight relational tests, or abstracting complex queries behind a repository interface if you only need unit-level isolation.

**Detailed Explanation:**  
**Why Mocking `DbContext` Fails:**
- Mocking `DbSet<T>` requires wiring up `IAsyncEnumerable`, `IQueryProvider`, and `Expression` trees—brittle boilerplate that breaks on EF Core upgrades.
- A mocked `DbSet` executes LINQ-to-Objects in memory, which behaves differently from SQL Server (e.g., case-insensitive string comparisons, `null` handling, `GroupBy` translation, or `EF.Functions.Like`).

**Comparing Alternatives:**
1. **EF Core InMemory Provider (`UseInMemoryDatabase`):** Fast, zero setup, *but* it is NOT a relational database—it ignores foreign keys, unique constraints, transactions, and raw SQL (`FromSql`). Microsoft discourages it for new projects.
2. **SQLite In-Memory (`DataSource=:memory:`):** Supports relational constraints, transactions, and SQL translation; very fast. Limitation: lacks SQL Server–specific features (e.g., `DATETIMEOFFSET`, `MERGE`, `HierarchyId`).
3. **Testcontainers (`Testcontainers.MsSql`):** Spins up a real, disposable MS SQL Server Docker container per test run. Highest confidence—catches migration issues, stored procedures, indexes, and exact T-SQL translation bugs.

**Code Example (Testcontainers + EF Core):**  
```csharp
public class SqlServerFixture : IAsyncLifetime
{
    private readonly MsSqlContainer _container = new MsSqlBuilder()
        .WithImage("mcr.microsoft.com/mssql/server:2022-latest")
        .Build();

    public string ConnectionString => _container.GetConnectionString();

    public async Task InitializeAsync() => await _container.StartAsync();
    public async Task DisposeAsync() => await _container.DisposeAsync();
}
```

**Follow-up Questions:**
- **Q: How do you keep Testcontainers fast so tests don't take minutes?**  
  *A: Share the container across tests using `ICollectionFixture<SqlServerFixture>`, run EF migrations once at startup, and reset data between tests using **Respawn** (or transaction rollback) instead of recreating the database.*

**Common Mistake:**  
Using EF Core `InMemory` database and assuming queries will work identically in SQL Server—only to hit `InvalidOperationException: The LINQ expression could not be translated` in production.

---

### Q16. How do you troubleshoot and resolve production issues under tight SLAs (Service Level Agreements)?

**Difficulty:** Experienced (2–3 Years)  
**Priority:** Must Know  

**Interview Answer:**  
When a production issue hits, I follow a structured triage workflow: **Assess Impact → Stabilize/Mitigate → Reproduce & Diagnose → Fix/Rollback → Verify → Perform RCA (Root Cause Analysis)**. Rather than guessing in code, I inspect structured application logs (Serilog / Application Insights), Windows Event Viewer (for IIS/worker crashes), and SQL Server Profiler / Extended Events (for slow queries, deadlocks, or parameter sniffing), then apply the safest fix or rollback to restore service quickly.

**Detailed Explanation:**  
Drawing from resolving **100+ production issues with an average turnaround time under 2 hours** at **MPOnline Pvt. Ltd.**, here is the systematic playbook:
1. **Triage & Impact Assessment (First 10 mins):** How many users are affected? Is it a total outage (P1) or a specific edge case? Is data corruption happening?
2. **Evidence Collection (Logs & Telemetry):**
   - **Structured Logs / Correlation IDs:** Search Serilog / ELK / App Insights by `TraceId` or `UserId` to see the exact exception stack trace and request payload.
   - **Windows Event Viewer:** Crucial when an IIS Application Pool recycles, throws an unhandled `StackOverflowException`, or fails to start `.NET` host (`Application` & `System` logs).
   - **SQL Server Profiler / Extended Events / DMVs:** Identify blocking queries (`sys.dm_exec_requests`), deadlocks, timeouts, or missing indexes causing 504 Gateway Timeouts.
3. **Safe Reproduction:** Never experiment on production data. Reproduce locally or on staging using sanitized production payloads/DB snapshots.
4. **Mitigation (Fix vs Rollback):** Restore service first (rollback or hotfix), verify health checks and logs.
5. **Root Cause Analysis (RCA):** Document *why* it happened (e.g., 5 Whys), add a regression test so it never recurs, and share a blameless post-mortem.

**Practical Example:**  
A high-traffic citizen portal endpoint suddenly started timing out (HTTP 504) during peak hours. Checking application logs showed `SqlException: Execution Timeout Expired`. Using SQL Server Profiler / DMVs, I spotted a specific stored procedure doing a full table scan due to parameter sniffing after a data spike. Updating statistics and adding a `WITH (RECOMPILE)` / targeted index resolved the outage within SLA, followed by an RCA and permanent query optimization.

**Follow-up Questions:**
- **Q: Why should you prefer Extended Events over the legacy SQL Server Profiler in production?**  
  *A: Legacy SQL Server Profiler adds significant CPU/I/O overhead on busy production servers. Extended Events (or Query Store in SQL Server 2016+) is lightweight and built for production diagnostics.*

**Common Mistake:**  
Restarting the IIS server or database blindly as the first step—which wipes out in-memory diagnostics, active lock graphs, and temporary clues needed for Root Cause Analysis.

---

### Q17. How do you decide between a Hotfix and a Rollback in production?

**Difficulty:** Experienced (2–3 Years)  
**Priority:** Frequently Asked  

**Interview Answer:**  
A **Rollback** reverts the application to the previous known-good version and is the fastest, safest choice when a new deployment causes widespread outages, critical regressions, or data corruption—provided database changes are backward-compatible. A **Hotfix** is a targeted emergency patch applied directly on top of the current release, used when a rollback is unsafe (e.g., an irreversible schema migration already ran) or when the bug is isolated, well-understood, and trivial to fix safely.

**Detailed Explanation:**  
**Choose Rollback When:**
- The issue appeared immediately after a deployment and impacts core flows (login, payments, checkout).
- The root cause isn't obvious within 15–20 minutes.
- Database migrations followed the **Expand-and-Contract** pattern (no destructive column drops), so the old app version still works with the new schema.

**Choose Hotfix When:**
- A destructive or forward-only DB migration already ran and rolling back would break the old app binary.
- The bug is a clear, 2-line config or logic error (e.g., wrong environment flag or null check) that can be tested and deployed faster than a full rollback.
- The bug existed in previous versions too (so rolling back wouldn't fix it).

**Practical Example:**  
If a release accidentally breaks PDF generation for all users due to a missing dependency in the publish pipeline, rolling back to the previous slot (e.g., Azure App Service slot swap or IIS package revert) restores service in 2 minutes. Conversely, if a hotfix branch is needed for a single state-tax calculation edge case that existed for weeks, we branch from `main`/`release`, write a regression test, get an expedited PR review, and deploy the hotfix.

**Follow-up Questions:**
- **Q: How do Feature Flags help reduce the need for rollbacks?**  
  *A: Wrapping risky new features in a feature flag (e.g., `Microsoft.FeatureManagement`) lets you disable the broken feature instantly via config without redeploying binaries.*

**Common Mistake:**  
Deploying a rushed hotfix directly to production without running automated tests or merging the hotfix back into `main`/`develop` (causing the exact same bug to reappear in the next release).

---

### Q18. How do you test asynchronous code, exceptions, and time-dependent logic in xUnit?

**Difficulty:** Experienced (2–3 Years)  
**Priority:** Frequently Asked  

**Interview Answer:**  
In xUnit, async methods must return `async Task` (never `async void`) and use `await` when calling `Assert.ThrowsAsync<TException>` to verify exceptions. For time-dependent logic (like token expiry or SLA deadlines), instead of calling `DateTime.UtcNow` directly—which makes tests flaky—modern .NET 8/9/10 provides `TimeProvider` (and `FakeTimeProvider` in `Microsoft.Extensions.TimeProvider.Testing`) so tests can deterministically advance time.

**Detailed Explanation:**  
- **Async Tests:** `async void` methods cannot be awaited by the xUnit test runner; exceptions thrown inside them can crash the entire test host process silently. Always use `public async Task`.
- **Exception Testing:** `Assert.Throws<T>` requires an exact exception type match, whereas `Assert.ThrowsAny<T>` allows derived types.
- **Time Abstraction:** Legacy code used custom `IDateTimeProvider` interfaces; .NET 8+ standardizes this with `System.TimeProvider` and `FakeTimeProvider`.

**Code Example:**  
```csharp
public class TokenValidator(TimeProvider timeProvider)
{
    public bool IsExpired(DateTimeOffset expiresAt) =>
        timeProvider.GetUtcNow() >= expiresAt;
}

public class TokenValidatorTests
{
    [Fact]
    public void IsExpired_AfterTimeAdvances_ReturnsTrue()
    {
        // Arrange
        var fakeTime = new FakeTimeProvider(new DateTimeOffset(2026, 1, 1, 10, 0, 0, TimeSpan.Zero));
        var sut = new TokenValidator(fakeTime);
        var expiresAt = fakeTime.GetUtcNow().AddMinutes(30);

        // Act & Assert
        Assert.False(sut.IsExpired(expiresAt));
        fakeTime.Advance(TimeSpan.FromMinutes(31));
        Assert.True(sut.IsExpired(expiresAt));
    }

    [Fact]
    public async Task GetOrder_InvalidId_ThrowsKeyNotFoundException()
    {
        var sut = new OrderService();
        var ex = await Assert.ThrowsAsync<KeyNotFoundException>(() => sut.GetByIdAsync(-1));
        Assert.Contains("not found", ex.Message);
    }
}
```

**Follow-up Questions:**
- **Q: Should you unit test `ILogger<T>` calls?**  
  *A: Usually no—use `NullLogger<T>.Instance` unless logging is a strict compliance/audit requirement. Testing `ILogger` with Moq is noisy because extension methods like `LogInformation` are static and wrap `ILogger.Log<TState>`.*

**Common Mistake:**  
Using `.Result` or `.Wait()` inside an async test instead of `await`, which can cause deadlocks or wrap exceptions inside `AggregateException` instead of the expected exception type.

---

### Q19. How do you structure a `.NET` solution's test suite (Test Pyramid, Code Coverage, and Flaky Tests)?

**Difficulty:** Experienced (2–3 Years)  
**Priority:** Frequently Asked  

**Interview Answer:**  
A healthy `.NET` test suite follows the **Test Pyramid**: a large base of fast **Unit Tests** (70–80%) testing business logic, a middle layer of **Integration Tests** (15–25%) using `WebApplicationFactory<Program>` and Testcontainers, and a small top layer of **End-to-End (E2E) UI Tests** (5–10%) via Playwright/Cypress. Code coverage should guide where critical paths lack tests—not be chased as a 100% vanity metric—and flaky tests must be quarantined or fixed immediately so developers never lose trust in CI.

**Detailed Explanation:**  
- **Legacy vs Modern Testability:** Legacy ASP.NET Web Forms and MVC 5 apps often had business logic inside code-behind (`Page_Load`) or controllers calling static `ConfigurationManager` and `HttpContext.Current`, making unit testing painful. Modern ASP.NET Core enforces Constructor Injection, Clean Architecture / Vertical Slices, and Minimal APIs, making every layer testable.
- **Code Coverage Nuance:** Tools like `coverlet` (`dotnet test --collect:"XPlat Code Coverage"`) measure line/branch coverage. High coverage on getters/setters is useless; focus on domain rules, payment calculations, and authorization policies.
- **Fixing Flaky Tests:** Flakiness usually comes from `Thread.Sleep` / `Task.Delay`, shared static state, hardcoded ports, or relying on `DateTime.Now`. Fix them using `FakeTimeProvider`, isolated test fixtures, and deterministic awaits.

**Practical Example:**  
In a CI/CD pipeline (GitHub Actions / Azure DevOps), unit tests run on every commit in <15 seconds as a fast PR gate, integration tests run with Docker SQL Server before merging to `main`, and Playwright smoke tests run post-deployment on Staging.

**Follow-up Questions:**
- **Q: What is the "Testing Trophy" compared to the "Test Pyramid"?**  
  *A: Popularized by Kent C. Dodds for modern web/API apps, the Testing Trophy puts slightly more emphasis on Integration Tests (since mocking everything in unit tests can miss wiring/DB bugs).*

**Common Mistake:**  
Writing 100+ slow Selenium/Playwright E2E UI tests for every validation rule instead of testing validation rules in fast unit/integration tests.

---

### Q20. How do you handle a Sprint when scope creeps or an urgent production hotfix interrupts ongoing work?

**Difficulty:** Experienced (2–3 Years)  
**Priority:** Frequently Asked  

**Interview Answer:**  
In Scrum, the Sprint Backlog is protected once the sprint starts, so new features should not be silently added mid-sprint. If an urgent production hotfix or critical business change arises, the team transparently communicates the impact to the **Product Owner** and either **swaps out** an equivalent story-point item from the current sprint or **negotiates** the Sprint Goal—never just absorbing extra work by working overtime.

**Detailed Explanation:**  
1. **Unplanned Production Support:** If a team frequently gets hit by prod bugs, reserve a **capacity buffer** (e.g., 15–20% of sprint capacity) during Sprint Planning rather than committing to 100% feature velocity.
2. **Scope Creep Requests:** When a stakeholder asks *"Can you also add an Excel export to this page?"* mid-sprint, log it as a new Product Backlog item for the PO to prioritize in the next sprint.
3. **Emergency Hotfix:** Pause the lowest-priority sprint story, fix and deploy the hotfix, update the sprint board so unplanned work is visible, and discuss how to prevent similar interrupts in the Sprint Retrospective.

**Practical Example:**  
During a 2-week sprint, if a high-priority UAT/production issue takes 2 developer-days to resolve, we flag it in the Daily Stand-up and inform the PO that a 3-point story at the bottom of the Sprint Backlog will likely move to the next sprint.

**Follow-up Questions:**
- **Q: Who has the authority to cancel a Sprint?**  
  *A: Only the Product Owner has the authority to cancel a Sprint (e.g., if the Sprint Goal becomes obsolete due to a major business pivot), though this is very rare.*

**Common Mistake:**  
Saying "yes" to every mid-sprint request to please stakeholders, which causes burnout, skipped tests, and missed Sprint Goals.

---

## Level 4 – Tricky and Follow-up Questions (Edge Cases & Interviewer Traps)

### Q21. Tricky: "Our unit tests have 95% code coverage, yet production still has critical bugs. Why?"

**Difficulty:** Tricky / Follow-up  
**Priority:** Must Know  

**Interview Answer:**  
Code coverage only measures which lines of code were *executed* during tests—not whether the assertions were meaningful or whether integrations work. A test suite can have 95% coverage and still fail in production due to: weak or missing assertions, heavy mocking that hides real SQL/EF Core/serialization bugs, untested edge cases (nulls, concurrency, timezone boundaries), or missing integration/environment tests.

**Detailed Explanation:**  
- **Coverage ≠ Quality:** You can execute a method with zero `Assert` statements and still get 100% line coverage! (Mutation testing tools like **Stryker.NET** expose this by mutating operators like `>` to `<` and checking if any test actually fails.)
- **Mocking Blind Spots:** If your unit test mocks `IOrderRepository` to return a valid order, it will never catch a bug where the real SQL query fails due to a missing `.Include()`, a wrong column mapping, or a `DbUpdateConcurrencyException`.
- **Environment & Configuration:** Missing `appsettings.Production.json` keys, CORS headers, or IIS/Kestrel request size limits are never caught by unit tests.

**Follow-up Questions:**
- **Q: What is Mutation Testing?**  
  *A: A technique (e.g., using Stryker.NET) that intentionally introduces small bugs ("mutants") into production code and runs your test suite. If tests still pass, the mutant "survived," proving your assertions are weak.*

**Common Mistake:**  
Setting a rigid CI gate like "90% coverage required" without reviewing assertion quality—developers end up writing meaningless tests just to hit the number.

---

### Q22. Tricky: In xUnit, why does a test class constructor run before EVERY test method, and how can shared state cause subtle bugs?

**Difficulty:** Tricky / Follow-up  
**Priority:** Frequently Asked  

**Interview Answer:**  
xUnit intentionally creates a **new instance of the test class for every `[Fact]` or `[Theory]` row** to enforce strict test isolation—so one test cannot accidentally mutate an instance field and corrupt the next test. However, if a test class mutates **static state** (like a `static` dictionary, `CultureInfo.CurrentCulture`, or an external shared database) without synchronization, tests within different classes—which xUnit runs **in parallel by default**—can still interfere with each other and cause flaky failures.

**Detailed Explanation:**  
- **xUnit Parallelism:** By default, each test class is its own **Test Collection**. Tests *within* the same class run sequentially, while tests in *different* classes run in parallel on separate threads.
- **When to use `IClassFixture<T>` vs `ICollectionFixture<T>`:**
  - `IClassFixture<T>`: Shared once across all tests in **one** test class (constructor/Dispose runs once per class).
  - `ICollectionFixture<T>`: Shared across **multiple** test classes marked with `[Collection("Database")]`, which also tells xUnit not to run those classes in parallel against the same shared DB.

**Code Example:**  
```csharp
[CollectionDefinition("Database")]
public class DatabaseCollection : ICollectionFixture<SqlServerFixture> { }

[Collection("Database")]
public class OrderTests(SqlServerFixture db)
{
    [Fact]
    public void Test1() { /* uses shared db safely without parallel class collision */ }
}
```

**Follow-up Questions:**
- **Q: What happens if you put `async` cleanup in `IDisposable.Dispose()`?**  
  *A: You'd have to block with `.GetAwaiter().GetResult()`, risking deadlocks. Instead, implement `IAsyncLifetime` (`InitializeAsync()` and `DisposeAsync()`).*

**Common Mistake:**  
Using `IClassFixture<WebApplicationFactory<Program>>` across 5 different test classes when all 5 mutate the same shared database in parallel—causing random race-condition failures. Use `ICollectionFixture<T>` or isolated databases/transactions.

---

### Q23. Tricky: "Can a Bug be High Severity and Low Priority, or Low Severity and High Priority?" Give concrete examples.

**Difficulty:** Tricky / Follow-up  
**Priority:** Must Know  

**Interview Answer:**  
Yes, absolutely—because **Severity** is technical impact while **Priority** is business urgency. A **High Severity / Low Priority** bug is an unhandled crash in a rarely used admin screen (e.g., an annual archive tool used only by internal IT with a known workaround). A **Low Severity / High Priority** bug is a cosmetic mistake on a high-visibility public page (e.g., a broken CSS alignment or typo in the company name on the homepage right before a major launch).

**Detailed Explanation:**  
Interviewers ask this to verify you don't treat Severity and Priority as synonyms:
- **High Severity + High Priority:** Payment gateway charges users twice or login fails for all users.
- **High Severity + Low Priority:** App crashes if a user uploads a 500 MB BMP image to an obscure legacy profile page.
- **Low Severity + High Priority:** Misspelled brand name or wrong helpline phone number on the checkout header.
- **Low Severity + Low Priority:** Slight 2px padding misalignment in a rarely visited terms-and-conditions footer.

**Follow-up Questions:**
- **Q: Who can change a bug's Priority vs Severity?**  
  *A: Usually the Product Owner / Business Lead can adjust Priority based on release deadlines, while QA/Engineering sets Severity based on actual technical impact (though both collaborate during bug triage).*

**Common Mistake:**  
Saying "No, High Severity always means High Priority."

---

### Q24. Tricky: If a developer mocks everything in a service test (including `IMapper`, `ILogger`, `IOptions<T>`, and repositories), what is the test actually testing?

**Difficulty:** Tricky / Follow-up  
**Priority:** Frequently Asked  

**Interview Answer:**  
When everything is mocked, the test is often just **testing the mock setup itself**—a tautological test that gives false confidence while breaking on any minor refactor. Best practice is to **mock only true external/I/O boundaries** (databases, HTTP clients, email/SMS gateways) and use **real lightweight instances** for in-memory helpers like `Options.Create(...)`, `NullLogger<T>.Instance`, or your actual mapper/domain objects.

**Detailed Explanation:**  
If your test sets up `mapperMock.Setup(m => m.Map<OrderDto>(order)).Returns(expectedDto)` and then asserts `Assert.Equal(expectedDto, result)`, you haven't tested mapping at all! If someone forgets to map a new `Discount` property in the real AutoMapper profile or manual mapper, the unit test still passes.

**Code Example:**  
```csharp
// GOOD: Real Options + NullLogger, only external I/O (repository) is mocked
var options = Options.Create(new TaxSettings { Rate = 0.18m });
var logger = NullLogger<InvoiceService>.Instance;
var repoMock = new Mock<IInvoiceRepository>();

var sut = new InvoiceService(repoMock.Object, options, logger);
```

**Follow-up Questions:**
- **Q: What is the difference between a "Sociable" and a "Solitary" unit test?**  
  *A: Solitary unit tests mock all collaborators of the SUT. Sociable unit tests use real collaborator instances for pure in-memory domain/helper classes and only mock external I/O boundaries.*

**Common Mistake:**  
Mocking simple value objects, `IOptions<T>`, `ILogger<T>`, or pure mapping/validation classes just because they are injected via constructor.

---

## Quick Revision Cheat Sheet

- **SDLC vs STLC:** SDLC builds the entire software (Requirements → Maintenance); STLC runs the testing lifecycle (Requirement Analysis → Test Closure) inside SDLC with Entry/Exit criteria.
- **Agile Manifesto:** Individuals > Processes, Working Software > Docs, Collaboration > Contracts, Responding to Change > Following a Plan.
- **Scrum 3-3-5:**
  - *Roles:* Product Owner (Value/Backlog), Scrum Master (Process/Blockers), Developers (Delivery/How).
  - *Artifacts:* Product Backlog (Product Goal), Sprint Backlog (Sprint Goal), Increment (Definition of Done).
  - *Events:* Sprint, Sprint Planning, Daily Stand-up (15 min, 3 questions), Sprint Review (Product Demo), Sprint Retrospective (Process Improvement).
- **User Stories:** *As a [role], I want [goal], so that [value].* **INVEST:** Independent, Negotiable, Valuable, Estimable, Small, Testable. **AC:** Given–When–Then.
- **Unit Testing:** **AAA** (Arrange–Act–Assert) + **FIRST** (Fast, Isolated, Repeatable, Self-Validating, Timely).
- **xUnit Essentials:** `[Fact]` (single test), `[Theory]` + `[InlineData]` (parameterized), fresh class instance per test, `IClassFixture<T>` (shared per class), `ICollectionFixture<T>` (shared across classes), `IAsyncLifetime` (async setup/teardown).
- **Test Doubles:** **Stub** = canned data (state); **Mock** = verify calls via `Verify`/`Received` (behavior); **Fake** = working in-memory implementation.
- **Integration Testing:** `WebApplicationFactory<Program>` + `HttpClient` + `ConfigureTestServices`; avoid mocking `DbContext`—prefer **Testcontainers (SQL Server)** or **SQLite in-memory** over EF InMemory.
- **Bug Life Cycle:** New → Assigned → Open → Fixed → Retest → Verified → Closed (or Reopened / Deferred). **Severity** = technical impact; **Priority** = business urgency.
- **Production Troubleshooting:** Assess impact → Check structured logs (TraceId), Event Viewer, SQL Profiler / Extended Events → Reproduce safely → Rollback (if fast & DB-compatible) vs Hotfix (if isolated / forward-only DB) → RCA + regression test.
