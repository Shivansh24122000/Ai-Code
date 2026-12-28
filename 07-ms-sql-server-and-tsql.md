# Category 7: MS SQL Server and T-SQL — Interview Preparation Guide

> **Target Profile:** .NET Full-Stack Developer (2–3 Years Experience)  
> **Tech Baseline:** MS SQL Server 2019 / 2022 / 2025, T-SQL (Transact-SQL), .NET 9 / .NET 10, Entity Framework Core (EF Core) 9/10, Dapper, contrasted with legacy ADO.NET / Stored-Procedure-only architectures.

---

## Table of Contents

1. [Level 1 – Beginner (Q1–Q7)](#level-1--beginner)
2. [Level 2 – Intermediate (Q8–Q15)](#level-2--intermediate)
3. [Level 3 – Experienced (2–3 Years) (Q16–Q23)](#level-3--experienced-23-years)
4. [Level 4 – Tricky and Follow-up Questions (Q24–Q28)](#level-4--tricky-and-follow-up-questions)
5. [Frequently Asked Practical SQL Interview Questions (7 Problems)](#frequently-asked-practical-sql-interview-questions)
6. [Quick Revision Cheat Sheet](#quick-revision-cheat-sheet)

---

## Level 1 – Beginner

**Q1. What is the difference between DBMS and RDBMS, and what are the core database fundamentals?**  
**Difficulty:** Beginner  
**Priority:** Must Know  

**Interview Answer:**  
A **DBMS** (Database Management System) stores data as files or hierarchical/network structures without enforcing relationships between data sets, whereas an **RDBMS** (Relational Database Management System), such as MS SQL Server, stores data in structured tables (relations) made of rows (tuples) and columns (attributes) and enforces integrity through keys and relationships. An RDBMS also supports **ACID** (Atomicity, Consistency, Isolation, Durability) transactions, normalization, and **SQL** (Structured Query Language) for querying.

**Detailed Explanation:**  
In a traditional DBMS (like early file-based systems or XML stores), data redundancy is high and there is no built-in mechanism to enforce referential integrity across entities.  
In an **RDBMS** (MS SQL Server, PostgreSQL, Oracle, MySQL):
- **Table (Relation):** Collection of related data organized in rows and columns.
- **Schema:** Logical container/namespace for database objects (e.g., `dbo.Users`, `billing.Invoices`).
- **Tuple (Row / Record):** A single entity instance in a table.
- **Attribute (Column / Field):** A specific property of an entity with a strict data type (`INT`, `NVARCHAR(100)`, `DATETIME2`).
- **Relationships:** One-to-One, One-to-Many, and Many-to-Many (via a junction/bridge table), enforced via Primary and Foreign Keys.

| Feature | DBMS | RDBMS (e.g., MS SQL Server) |
| :--- | :--- | :--- |
| **Data Storage** | Files, hierarchical, or network format | Tabular format (rows & columns) |
| **Relationships** | No enforced relationships between files | Enforced via Primary & Foreign Keys |
| **Data Redundancy** | High (duplication is common) | Minimized via Normalization |
| **Integrity Constraints** | Minimal or application-managed | Built-in (`PK`, `FK`, `UNIQUE`, `CHECK`) |
| **Concurrency & ACID** | Limited or single-user oriented | Full multi-user locking & ACID support |
| **Examples** | File System, MS Access (basic), XML DB | MS SQL Server, PostgreSQL, Oracle |

**Practical Example:**  
In an e-governance portal at MPOnline, storing citizen applications in flat JSON/XML files (DBMS style) makes it hard to prevent orphan payments when an application is deleted. In MS SQL Server (RDBMS), `Applications` and `Payments` tables are linked via a Foreign Key, guaranteeing every payment belongs to a valid application.

**Follow-up Questions:**  
1. *What is the difference between a Database and a Schema in SQL Server?*  
   A Database is the top-level physical/logical boundary (with its own `.mdf`/`.ldf` files), while a Schema (e.g., `dbo`, `sales`) is a logical namespace inside a database used for grouping objects and managing permissions.
2. *What is `NULL` in an RDBMS?*  
   `NULL` represents a missing or unknown value—it is **not** equal to `0`, an empty string `''`, or another `NULL`.
3. *What is T-SQL?*  
   T-SQL (Transact-SQL) is Microsoft's proprietary extension to ANSI SQL that adds procedural programming constructs (`IF/ELSE`, `WHILE`, `TRY/CATCH`, local variables, built-in functions, and error handling).

**Common Mistake:**  
Saying "DBMS is only for small data and RDBMS is for big data." The actual distinction is the **relational model, integrity constraints, and ACID compliance**, not data size.

---

**Q2. Explain SQL command categories: DDL, DML, DQL, DCL, and TCL with examples.**  
**Difficulty:** Beginner  
**Priority:** Must Know  

**Interview Answer:**  
SQL commands are grouped into five categories based on their purpose: **DDL** (Data Definition Language) defines structure (`CREATE`, `ALTER`, `DROP`, `TRUNCATE`); **DML** (Data Manipulation Language) modifies data (`INSERT`, `UPDATE`, `DELETE`, `MERGE`); **DQL** (Data Query Language) retrieves data (`SELECT`); **DCL** (Data Control Language) manages permissions (`GRANT`, `REVOKE`, `DENY`); and **TCL** (Transaction Control Language) manages transactions (`BEGIN TRANSACTION`, `COMMIT`, `ROLLBACK`, `SAVE TRANSACTION`).

**Detailed Explanation:**  
Understanding these categories is critical because they behave differently with transactions, logging, and permissions:
- **DDL:** Auto-commits in many DBs, though in SQL Server DDL statements *can* be rolled back inside an explicit transaction. `TRUNCATE` is DDL because it deallocates data pages rather than logging individual row deletions.
- **DML:** Fully logged row-by-row in the transaction log, triggers `AFTER`/`INSTEAD OF` triggers, and respects `WHERE` clauses.
- **DQL:** Read-only querying (`SELECT`).
- **DCL:** Controls security at server/database/object level (`DENY` overrides `GRANT` in SQL Server).
- **TCL:** Groups DML/DDL operations into atomic units of work.

| Command | Category | Logged | Triggers Fired? | Rollback Possible? | Resets `IDENTITY`? |
| :--- | :--- | :--- | :--- | :--- | :--- |
| `DELETE` | DML | Row-by-row (Full) | Yes | Yes | No |
| `TRUNCATE` | DDL | Page deallocations (Minimal) | No | Yes (inside explicit `BEGIN TRAN` in SQL Server) | Yes (resets to seed) |
| `DROP` | DDL | Metadata & allocation | No | Yes (inside explicit `BEGIN TRAN` in SQL Server) | Removes table completely |

**Code Example:**
```sql
-- DDL: Define structure
CREATE TABLE dbo.AuditLog (
    Id INT IDENTITY(1,1) PRIMARY KEY,
    ActionName NVARCHAR(100) NOT NULL,
    CreatedAt DATETIME2 DEFAULT SYSUTCDATETIME()
);

-- TCL + DML: Modify data safely
BEGIN TRANSACTION;
    INSERT INTO dbo.AuditLog (ActionName) VALUES (N'UserLogin');
    UPDATE dbo.AuditLog SET ActionName = N'UserLoginSuccess' WHERE Id = 1;
COMMIT TRANSACTION;

-- DQL: Query data
SELECT Id, ActionName, CreatedAt FROM dbo.AuditLog;

-- DCL: Permissions
GRANT SELECT ON dbo.AuditLog TO [AppReadOnlyRole];
```

**Follow-up Questions:**  
1. *Can `TRUNCATE TABLE` be rolled back in SQL Server?*  
   Yes! Unlike Oracle, SQL Server logs page deallocations, so if `TRUNCATE TABLE` is executed inside an explicit `BEGIN TRANSACTION`, a `ROLLBACK` will restore the table and its rows.
2. *Why can't you `TRUNCATE` a table referenced by a Foreign Key?*  
   Because `TRUNCATE` does not scan or validate rows individually, SQL Server blocks it if an active Foreign Key references the table (even if the child table is empty).
3. *What does `DENY` do compared to `REVOKE`?*  
   `REVOKE` removes a previously granted or denied permission, whereas `DENY` explicitly blocks a permission and overrides any `GRANT` inherited from roles.

**Common Mistake:**  
Claiming "`TRUNCATE` is unlogged and cannot be rolled back." In SQL Server, `TRUNCATE` is **minimally logged** (page deallocations are logged) and **can** be rolled back inside an explicit transaction.

---

**Q3. What are Keys and Constraints in SQL Server? Explain Primary, Foreign, Unique, Check, Default, Composite, and Surrogate vs Natural keys.**  
**Difficulty:** Beginner  
**Priority:** Must Know  

**Interview Answer:**  
Keys and constraints enforce data integrity directly at the database layer. A **Primary Key (PK)** uniquely identifies each row and disallows `NULL`s; a **Foreign Key (FK)** enforces referential integrity between two tables; a **Unique Constraint** ensures no duplicate values (allowing one `NULL` in SQL Server); a **Check Constraint** validates a boolean rule; and a **Default Constraint** supplies a fallback value when none is provided. A **Composite Key** combines two or more columns for uniqueness, while **Surrogate Keys** (like `INT IDENTITY` or `UNIQUEIDENTIFIER`) are system-generated vs **Natural Keys** (like PAN or Email) that carry business meaning.

**Detailed Explanation:**  
- **Primary Key:** By default in SQL Server, creating a PK creates a **Clustered Index** (unless one already exists or `NONCLUSTERED` is specified). Only one PK per table.
- **Unique Key:** Creates a **Non-Clustered Index** by default. In SQL Server, a standard `UNIQUE` constraint allows **at most one `NULL`** value (because SQL Server treats two `NULL`s as equal for uniqueness). To allow multiple `NULL`s while enforcing uniqueness on non-null values, use a **filtered unique index** (`WHERE Col IS NOT NULL`).
- **Foreign Key:** Can optionally specify `ON DELETE CASCADE / SET NULL / NO ACTION` and `ON UPDATE`.
- **Surrogate vs Natural Key:** In .NET / EF Core applications, Surrogate Keys (`INT`/`BIGINT IDENTITY` or sequential GUID `NEWSEQUENTIALID()`) are preferred because business values like Email or Aadhaar/SSN can change or have privacy concerns.

| Feature | Primary Key | Unique Key |
| :--- | :--- | :--- |
| **Allows `NULL`?** | No (`NOT NULL` required) | Yes (only **one** `NULL` in SQL Server) |
| **Count per Table** | Maximum 1 | Multiple allowed |
| **Default Index Type** | Clustered Index (if none exists) | Non-Clustered Index |
| **Referenced by FK?** | Yes | Yes (a FK can reference a Unique Key!) |

**Code Example:**
```sql
CREATE TABLE dbo.Users (
    UserId INT IDENTITY(1,1) CONSTRAINT PK_Users PRIMARY KEY, -- Surrogate PK
    Email NVARCHAR(255) NOT NULL CONSTRAINT UQ_Users_Email UNIQUE, -- Natural Unique
    Age INT NOT NULL CONSTRAINT CK_Users_Age CHECK (Age >= 18), -- Check Constraint
    IsActive BIT NOT NULL CONSTRAINT DF_Users_IsActive DEFAULT (1) -- Default
);

CREATE TABLE dbo.UserRoles (
    UserId INT NOT NULL,
    RoleId INT NOT NULL,
    CONSTRAINT PK_UserRoles PRIMARY KEY (UserId, RoleId), -- Composite Key
    CONSTRAINT FK_UserRoles_Users FOREIGN KEY (UserId) REFERENCES dbo.Users(UserId)
);
```

**Follow-up Questions:**  
1. *Can a Foreign Key reference a column that is not a Primary Key?*  
   Yes, it can reference any column (or set of columns) that has a `UNIQUE` constraint or unique index.
2. *How do you allow multiple `NULL`s in a unique column in SQL Server?*  
   Use a filtered unique index: `CREATE UNIQUE NONCLUSTERED INDEX UX_Email ON dbo.Users(Email) WHERE Email IS NOT NULL;`.
3. *Why is `NEWID()` bad as a Clustered Primary Key compared to `IDENTITY` or `NEWSEQUENTIALID()`?*  
   `NEWID()` generates random GUIDs, causing severe B-Tree page splits and index fragmentation on inserts.

**Common Mistake:**  
Thinking a `UNIQUE` constraint allows unlimited `NULL`s in SQL Server (that's PostgreSQL/ANSI SQL behavior; SQL Server allows only **one** `NULL` in a `UNIQUE` constraint).

---

**Q4. Explain all types of JOINs in SQL Server (INNER, LEFT, RIGHT, FULL OUTER, CROSS, SELF JOIN).**  
**Difficulty:** Beginner  
**Priority:** Must Know  

**Interview Answer:**  
Joins combine rows from two or more tables based on a related column. **`INNER JOIN`** returns only matching rows from both tables. **`LEFT JOIN`** returns all rows from the left table and matched rows from the right (or `NULL` if unmatched). **`RIGHT JOIN`** is the mirror of `LEFT JOIN`. **`FULL OUTER JOIN`** returns all rows from both tables with `NULL`s where no match exists. **`CROSS JOIN`** produces a Cartesian product (every row of A paired with every row of B), and **`SELF JOIN`** joins a table to itself (e.g., Employee-Manager hierarchy).

**Detailed Explanation:**  
- **INNER JOIN:** Most common; filters out rows without a match in both tables.
- **LEFT (OUTER) JOIN:** Essential when you want all parent records even if child records don't exist (e.g., Customers with zero Orders).
- **RIGHT (OUTER) JOIN:** Rarely used in practice because developers rewrite it as a `LEFT JOIN` for readability.
- **FULL OUTER JOIN:** Useful for data reconciliation/auditing between two tables.
- **CROSS JOIN:** Produces $M \times N$ rows. No `ON` clause. Useful for generating combinations (e.g., every Store × every Product).
- **SELF JOIN:** Uses table aliases (`e` and `m`) to join a table to itself.

| Join Type | Matching Rows | Unmatched Left | Unmatched Right | Common Use Case |
| :--- | :--- | :--- | :--- | :--- |
| `INNER JOIN` | Included | Excluded | Excluded | Orders with valid Customer |
| `LEFT JOIN` | Included | Included (`NULL` right) | Excluded | All Customers + any Orders |
| `RIGHT JOIN` | Included | Excluded | Included (`NULL` left) | Mirror of `LEFT JOIN` |
| `FULL OUTER JOIN` | Included | Included (`NULL` right) | Included (`NULL` left) | Comparing two datasets |
| `CROSS JOIN` | N/A (All pairs) | N/A | N/A | Generating date/size matrices |
| `SELF JOIN` | Included | Depends (`INNER`/`LEFT`) | Depends | Employee → Manager |

**Code Example:**
```sql
-- LEFT JOIN: Find customers who have NEVER placed an order
SELECT c.CustomerId, c.FullName
FROM dbo.Customers c
LEFT JOIN dbo.Orders o ON c.CustomerId = o.CustomerId
WHERE o.OrderId IS NULL;

-- SELF JOIN: Employee with their Manager's name
SELECT e.EmpName AS Employee, m.EmpName AS Manager
FROM dbo.Employees e
LEFT JOIN dbo.Employees m ON e.ManagerId = m.EmpId;
```

**Follow-up Questions:**  
1. *What happens if you put a filter on the right table in the `WHERE` clause of a `LEFT JOIN` instead of the `ON` clause?*  
   Putting `WHERE o.Status = 'Paid'` turns the `LEFT JOIN` into an `INNER JOIN` because unmatched rows have `o.Status = NULL`, which fails the `WHERE` filter. Put it in `ON ... AND o.Status = 'Paid'` to preserve unmatched left rows.
2. *How many rows does a `CROSS JOIN` of a 5-row table and a 0-row table return?*  
   `0` rows ($5 \times 0 = 0$).
3. *How do `NULL`s behave in a `JOIN ON a.Col = b.Col`?*  
   `NULL` never equals `NULL` in `=`, so rows with `NULL` in the join key do not match in an `INNER JOIN`.

**Common Mistake:**  
Filtering the right-hand table of a `LEFT JOIN` inside the `WHERE` clause, accidentally converting it into an `INNER JOIN`.

---

**Q5. What is Normalization (1NF, 2NF, 3NF, BCNF) and when should you Denormalize?**  
**Difficulty:** Beginner  
**Priority:** Must Know  

**Interview Answer:**  
**Normalization** is the process of organizing tables and columns to minimize data redundancy and eliminate insertion, update, and deletion anomalies. **1NF** ensures atomic values and no repeating groups; **2NF** removes partial dependencies (non-key columns must depend on the entire composite PK); **3NF** removes transitive dependencies (non-key columns must depend *only* on the PK, not on another non-key column); and **BCNF** (Boyce-Codd Normal Form) ensures every determinant is a candidate key. **Denormalization** intentionally introduces controlled redundancy to optimize read-heavy reporting or avoid expensive multi-table joins.

**Detailed Explanation:**  
- **1NF (First Normal Form):** No comma-separated lists in a column (e.g., `'C#,SQL'` in a `Skills` column violates 1NF), every row uniquely identifiable.
- **2NF (Second Normal Form):** Must be in 1NF + no partial dependency. Only applies when the Primary Key is composite (e.g., in `(OrderId, ProductId)`, `ProductName` depends only on `ProductId`, not the full PK).
- **3NF (Third Normal Form):** Must be in 2NF + no transitive dependency (`A -> B -> C`). E.g., `ZipCode -> City` in an `Employees` table means `City` depends on `ZipCode`, not directly on `EmpId`.
- **BCNF:** Stricter 3NF; handles edge cases where a table has multiple overlapping candidate keys.
- **When to Denormalize:** In OLAP (Online Analytical Processing) / reporting tables, read-heavy dashboards, or caching pre-computed aggregates (e.g., storing `OrderTotal` on `Orders` instead of summing `OrderItems` on every page load).

| Normal Form | Rule | Violation Example | Fix |
| :--- | :--- | :--- | :--- |
| **1NF** | Atomic values, no repeating groups | `PhoneNumbers = '981..., 982...'` | Separate `UserPhones` table |
| **2NF** | 1NF + No partial dependency | `(OrderId, ProductId) -> ProductName` | Move `ProductName` to `Products` |
| **3NF** | 2NF + No transitive dependency | `EmpId -> DeptId -> DeptName` | Move `DeptName` to `Departments` |
| **BCNF** | 3NF + Every determinant is a candidate key | Overlapping candidate keys | Decompose into separate tables |

**Practical Example:**  
In an OLTP (Online Transaction Processing) e-commerce system, `Orders` and `OrderItems` are normalized to 3NF so product price updates don't corrupt historical orders. However, storing `TotalAmount` on the `Orders` header table is a controlled denormalization so the "My Orders" list page loads without joining and summing `OrderItems` for every row.

**Follow-up Questions:**  
1. *What are the three data anomalies that normalization prevents?*  
   Insertion anomaly (can't insert X without Y), Update anomaly (updating X requires updating 100 rows), and Deletion anomaly (deleting X accidentally loses Y).
2. *Does 3NF always mean better performance?*  
   No. 3NF optimizes **writes** and data integrity, but excessive normalization can require 8–10 joins for reads, hurting query latency.

**Common Mistake:**  
Thinking normalization is always good and denormalization is bad practice. In real-world systems, **OLTP favors 3NF**, while **OLAP/reporting favors controlled denormalization**.

---

**Q6. What are Transactions and ACID properties in SQL Server?**  
**Difficulty:** Beginner  
**Priority:** Must Know  

**Interview Answer:**  
A **Transaction** is a single logical unit of work that either succeeds completely or fails completely. SQL Server guarantees **ACID** properties: **Atomicity** (all-or-nothing), **Consistency** (database moves from one valid state to another, respecting all constraints), **Isolation** (concurrent transactions do not corrupt each other's intermediate state), and **Durability** (once committed, changes survive crashes via the Write-Ahead Log).

**Detailed Explanation:**  
- **Atomicity:** Implemented via the Transaction Log (`.ldf`). If an error occurs midway, SQL Server rolls back all changes.
- **Consistency:** Enforced by PK, FK, CHECK constraints, and triggers.
- **Isolation:** Controlled via Locking and Isolation Levels (`READ COMMITTED`, `SNAPSHOT`, etc.).
- **Durability:** SQL Server uses **WAL (Write-Ahead Logging)**—changes are written to the transaction log on disk *before* data pages are flushed to the `.mdf` file.

**Code Example:**
```sql
BEGIN TRY
    BEGIN TRANSACTION;
        UPDATE dbo.Accounts SET Balance = Balance - 500 WHERE AccountId = 1;
        UPDATE dbo.Accounts SET Balance = Balance + 500 WHERE AccountId = 2;
    COMMIT TRANSACTION;
END TRY
BEGIN CATCH
    IF @@TRANCOUNT > 0
        ROLLBACK TRANSACTION;
    THROW;
END CATCH;
```

**Follow-up Questions:**  
1. *What is Implicit vs Explicit Transaction in SQL Server?*  
   By default, SQL Server runs in **Autocommit** mode (each statement is its own transaction). Explicit transactions use `BEGIN TRANSACTION ... COMMIT/ROLLBACK`. Implicit transactions (`SET IMPLICIT_TRANSACTIONS ON`) automatically start a transaction on DML/DDL until `COMMIT` is called.
2. *What is Write-Ahead Logging (WAL)?*  
   Every modification is recorded in the `.ldf` log file first; this ensures fast sequential writes and crash recovery.

**Common Mistake:**  
Using `BEGIN TRANSACTION` without `TRY...CATCH` and `XACT_ABORT ON`, leaving transactions open and holding locks when a runtime error occurs.

---

**Q7. What is the difference between Views (Standard Views) and Indexed (Materialized) Views in SQL Server?**  
**Difficulty:** Beginner  
**Priority:** Frequently Asked  

**Interview Answer:**  
A **Standard View** is a virtual table—it stores only the `SELECT` query definition, not the data itself, and executes the underlying query every time it is accessed. An **Indexed View** (SQL Server's equivalent of a Materialized View) has a unique clustered index created on it, which physically materializes and stores the result set on disk and automatically keeps it synchronized when base tables change.

**Detailed Explanation:**  
- **Standard View:** Great for security (hiding sensitive columns), simplifying complex joins, and backward compatibility. It does **not** improve query performance by itself.
- **Indexed View:** Requires `WITH SCHEMABINDING`, two-part naming (`dbo.Table`), deterministic expressions, and `COUNT_BIG(*)` if `GROUP BY` is used. On SQL Server Standard/Developer edition, queries must use `WITH (NOEXPAND)` to force the optimizer to use the view's index; Enterprise edition can match it automatically.

| Feature | Standard View | Indexed (Materialized) View |
| :--- | :--- | :--- |
| **Data Storage** | Virtual (query definition only) | Physically stored on disk |
| **Read Performance** | Same as underlying query | Very fast (pre-computed) |
| **Write Overhead** | None | High (base table `INSERT`/`UPDATE`/`DELETE` updates the view) |
| **`WITH SCHEMABINDING`** | Optional | Mandatory |
| **Best For** | Security, abstraction | Read-heavy aggregations on infrequently updated tables |

**Code Example:**
```sql
CREATE VIEW dbo.vw_DailyOrderSummary
WITH SCHEMABINDING
AS
SELECT 
    OrderDate,
    COUNT_BIG(*) AS TotalOrders,
    SUM(ISNULL(TotalAmount, 0)) AS TotalRevenue
FROM dbo.Orders
GROUP BY OrderDate;
GO

CREATE UNIQUE CLUSTERED INDEX IX_vw_DailyOrderSummary
ON dbo.vw_DailyOrderSummary (OrderDate);
```

**Follow-up Questions:**  
1. *What does `WITH SCHEMABINDING` do?*  
   It binds the view to the schema of the underlying tables, preventing `ALTER` or `DROP` of referenced columns/tables while the view exists.
2. *Can you insert/update data through a Standard View?*  
   Yes, if the view references a single base table (or updates columns belonging to only one base table) and doesn't use `GROUP BY`, `DISTINCT`, or aggregates—or via an `INSTEAD OF` trigger.

**Common Mistake:**  
Believing that creating a Standard View caches data or speeds up queries. Only an **Indexed View** stores data physically.

---

## Level 2 – Intermediate

**Q8. Explain Subqueries: Correlated vs Non-correlated, and `EXISTS` vs `IN` (including `NOT IN` with `NULL` trap).**  
**Difficulty:** Intermediate  
**Priority:** Must Know  

**Interview Answer:**  
A **Non-correlated subquery** runs independently of the outer query—it executes once and passes its result to the outer query. A **Correlated subquery** references a column from the outer query and logically evaluates once per outer row. For checking existence, **`EXISTS`** is generally safer and often faster than **`IN`** because `EXISTS` short-circuits on the first match and handles `NULL`s cleanly, whereas `NOT IN` returns **zero rows** if the subquery contains even a single `NULL`.

**Detailed Explanation:**  
- **Non-correlated:** `SELECT * FROM Employees WHERE DeptId IN (SELECT DeptId FROM Departments WHERE Location = 'Bhopal');`
- **Correlated:** `SELECT e.Name FROM Employees e WHERE e.Salary > (SELECT AVG(Salary) FROM Employees e2 WHERE e2.DeptId = e.DeptId);`
- **`EXISTS` vs `IN`:**
  - `EXISTS` checks for row presence (returns `TRUE`/`FALSE`) and stops scanning as soon as one matching row is found (often compiled into a **Left Semi Join**).
  - `NOT IN` expands to `x <> val1 AND x <> val2 AND x <> NULL`. Since `x <> NULL` evaluates to `UNKNOWN`, the entire `WHERE` clause becomes `UNKNOWN`, returning **0 rows**. `NOT EXISTS` does not suffer from this trap.

**Code Example:**
```sql
-- SAFE: NOT EXISTS handles NULLs properly and short-circuits
SELECT c.CustomerId, c.FullName
FROM dbo.Customers c
WHERE NOT EXISTS (
    SELECT 1 FROM dbo.Orders o WHERE o.CustomerId = c.CustomerId
);

-- DANGEROUS: If any o.CustomerId is NULL, this returns 0 rows!
SELECT c.CustomerId, c.FullName
FROM dbo.Customers c
WHERE c.CustomerId NOT IN (SELECT o.CustomerId FROM dbo.Orders o);
```

**Follow-up Questions:**  
1. *Does `SELECT 1` vs `SELECT *` inside `EXISTS (...)` make a performance difference?*  
   No. SQL Server's optimizer ignores the select list inside `EXISTS` and only checks row existence.
2. *When is `IN` fine to use?*  
   With small static lists (`WHERE StatusId IN (1, 2, 3)`) or non-nullable indexed columns.

**Common Mistake:**  
Using `NOT IN (SELECT NullableCol FROM ...)` without `WHERE NullableCol IS NOT NULL`, which silently returns an empty result set in production when a `NULL` appears.

---

**Q9. What are Common Table Expressions (CTEs) and Recursive CTEs? How do they work internally?**  
**Difficulty:** Intermediate  
**Priority:** Must Know  

**Interview Answer:**  
A **CTE (Common Table Expression)** is a temporary, named result set defined using `WITH` that exists only for the duration of a single `SELECT`, `INSERT`, `UPDATE`, `DELETE`, or `MERGE` statement. Internally, SQL Server does **not** materialize a CTE into TempDB; it inlines the CTE query into the main execution plan like a view. A **Recursive CTE** references itself and consists of an **Anchor Member** (base case) combined via `UNION ALL` with a **Recursive Member** to traverse hierarchical data like org charts or category trees.

**Detailed Explanation:**  
- **Readability & Modularity:** CTEs replace deeply nested derived tables.
- **No Materialization:** If you reference the same CTE 3 times in the main query, SQL Server executes the CTE logic 3 times! If the CTE is expensive and referenced multiple times, use a `#TempTable` instead.
- **Recursive CTE Guardrail:** SQL Server enforces a default `MAXRECURSION` limit of **100** to prevent infinite loops (override with `OPTION (MAXRECURSION 0)` for unlimited, or `OPTION (MAXRECURSION 500)`).

**Code Example:**
```sql
WITH OrgHierarchy AS (
    -- Anchor member (Top-level CEO)
    SELECT EmpId, EmpName, ManagerId, 0 AS Level
    FROM dbo.Employees
    WHERE ManagerId IS NULL

    UNION ALL

    -- Recursive member
    SELECT e.EmpId, e.EmpName, e.ManagerId, h.Level + 1
    FROM dbo.Employees e
    INNER JOIN OrgHierarchy h ON e.ManagerId = h.EmpId
)
SELECT EmpId, EmpName, ManagerId, Level
FROM OrgHierarchy
OPTION (MAXRECURSION 100);
```

**Follow-up Questions:**  
1. *Why do we often put a semicolon (`;WITH`) before a CTE?*  
   Because `WITH` is used in other contexts (e.g., table hints), SQL Server requires the preceding statement to be terminated with `;`.
2. *Can you use `ORDER BY` inside a non-recursive CTE?*  
   Only if paired with `TOP`, `OFFSET/FETCH`, or `FOR XML`.

**Common Mistake:**  
Assuming a CTE caches its result in memory/TempDB and speeds up queries when referenced multiple times. It doesn't—it's just syntactic sugar that gets expanded inline.

---

**Q10. Compare Temporary Tables (`#local`, `##global`), Table Variables (`@table`), and CTEs.**  
**Difficulty:** Intermediate  
**Priority:** Must Know  

**Interview Answer:**  
**Local Temp Tables (`#Temp`)** live in `tempdb`, are scoped to the current session/SP, support full statistics and non-clustered indexes, and participate in transactions. **Global Temp Tables (`##Temp`)** are visible across all sessions until the creator session ends and all referencing queries finish. **Table Variables (`@Table`)** are scoped to the current batch/SP, are **not** rolled back by transactions, and historically had poor cardinality estimates (fixed row estimate of 1 prior to SQL Server 2019 deferred compilation). **CTEs** are not tables at all—they are inline query expressions scoped to a single statement.

**Detailed Explanation:**  

| Feature | Local Temp Table (`#Temp`) | Global Temp Table (`##Temp`) | Table Variable (`@Table`) | CTE (`WITH ...`) |
| :--- | :--- | :--- | :--- | :--- |
| **Storage** | `tempdb` | `tempdb` | `tempdb` (despite name!) | Not stored (inline query) |
| **Scope** | Current session & nested SPs | All sessions | Current batch / SP only | Single SQL statement |
| **Statistics** | Yes (auto-created) | Yes | No (SQL 2019+ uses deferred compilation for initial row count) | N/A (uses base table stats) |
| **Indexes** | PK, Unique, Non-Clustered | PK, Unique, Non-Clustered | Inline PK / Unique / `INDEX` only | N/A |
| **Transactions** | Participates in `ROLLBACK` | Participates in `ROLLBACK` | **Ignores `ROLLBACK`** | N/A |
| **Recompilations** | Can cause SP recompiles | Can cause SP recompiles | Minimal recompiles | N/A |
| **Best For** | >100 rows, complex joins | Cross-session sharing (rare) | Small datasets (<100 rows), TVPs | Readability, recursive trees |

**Code Example:**
```sql
-- Temp Table: Best for larger intermediate datasets needing indexes
CREATE TABLE #ActiveOrders (OrderId INT PRIMARY KEY, CustomerId INT);
INSERT INTO #ActiveOrders SELECT OrderId, CustomerId FROM dbo.Orders WHERE Status = 'Active';

-- Table Variable: Best for small lists or Table-Valued Parameters (TVPs)
DECLARE @Ids TABLE (Id INT PRIMARY KEY);
INSERT INTO @Ids VALUES (1), (2), (3);
```

**Follow-up Questions:**  
1. *Where are Table Variables stored—in memory or on disk?*  
   They are backed by **`tempdb`**, just like `#Temp` tables, though pages may stay in the buffer pool in RAM if small.
2. *What changed for Table Variables in SQL Server 2019?*  
   **Table Variable Deferred Compilation** was introduced, allowing the optimizer to see the actual row count of `@Table` at first execution instead of guessing `1` row.

**Common Mistake:**  
Thinking `@Table` variables live purely in RAM and are always faster than `#Temp` tables. For >100–1,000 rows, `#Temp` tables with statistics and indexes almost always outperform `@Table` variables.

---

**Q11. Explain Stored Procedures in SQL Server: Input/Output parameters, `TRY...CATCH` error handling, `THROW` vs `RAISERROR`, and `SET NOCOUNT ON`.**  
**Difficulty:** Intermediate  
**Priority:** Must Know  

**Interview Answer:**  
A **Stored Procedure (SP)** is a precompiled group of T-SQL statements stored in the database that accepts `INPUT` and `OUTPUT` parameters, supports transactions and DML, and returns result sets or status codes. **`SET NOCOUNT ON`** suppresses the `"X rows affected"` network messages (`DONE_IN_PROC`), reducing network traffic and preventing issues in legacy ADO.NET/EF calls. For error handling, **`TRY...CATCH`** is used, and modern T-SQL prefers **`THROW`** over legacy `RAISERROR` because `THROW` preserves the original error number, line number, and respects `XACT_ABORT`.

**Detailed Explanation:**  
- **Why `SET NOCOUNT ON`?** Without it, every `INSERT`/`UPDATE`/`SELECT` inside an SP sends a `DONE_IN_PROC` packet back to the client, adding latency and occasionally confusing data readers.
- **`SET XACT_ABORT ON`:** Ensures that if *any* runtime error occurs, SQL Server automatically rolls back the entire transaction instead of leaving it in a partially committed state.
- **`THROW` vs `RAISERROR`:**
  - `RAISERROR` is legacy (pre-SQL 2012), requires `ERROR_MESSAGE()`/`ERROR_SEVERITY()` extraction to re-throw, and resets the line number.
  - `THROW;` (with no arguments inside `CATCH`) re-throws the exact original exception cleanly.

**Code Example:**
```sql
CREATE OR ALTER PROCEDURE dbo.usp_CreateOrder
    @CustomerId INT,
    @Amount DECIMAL(18,2),
    @NewOrderId INT OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    BEGIN TRY
        BEGIN TRANSACTION;
            INSERT INTO dbo.Orders (CustomerId, TotalAmount)
            VALUES (@CustomerId, @Amount);

            SET @NewOrderId = SCOPE_IDENTITY();
        COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
        THROW; -- Re-throws original error with exact line number
    END CATCH
END;
```

**Follow-up Questions:**  
1. *Why use `SCOPE_IDENTITY()` instead of `@@IDENTITY`?*  
   `@@IDENTITY` returns the last identity generated in the *entire session* (including triggers on other tables), whereas `SCOPE_IDENTITY()` returns the last identity generated in the *current scope* (your SP/batch).
2. *What is the difference between `RETURN` and `OUTPUT` parameters?*  
   `RETURN` only returns a single `INT` status code (0 = success), while `OUTPUT` parameters can return any data type (including multiple values).

**Common Mistake:**  
Using `@@IDENTITY` instead of `SCOPE_IDENTITY()`, which breaks silently if an `AFTER INSERT` trigger inserts a row into an audit table with an `IDENTITY` column.

---

**Q12. Explain User-Defined Functions (Scalar UDF, Inline TVF, Multi-statement TVF) and compare Stored Procedures vs Functions.**  
**Difficulty:** Intermediate  
**Priority:** Must Know  

**Interview Answer:**  
SQL Server has three main User-Defined Functions (UDFs): **Scalar UDFs** (return a single value), **Inline Table-Valued Functions (iTVFs)** (return a table from a single `SELECT` statement, acting like a parameterized view), and **Multi-statement TVFs (mTVFs)** (use `@Table` variable and multiple statements). **iTVFs** are the fastest because the optimizer inlines them into the calling query. Unlike Stored Procedures, Functions **cannot** perform DML (`INSERT`/`UPDATE`/`DELETE`) on permanent tables, cannot use `TRY...CATCH`, and can be called directly inside `SELECT` and `WHERE` clauses.

**Detailed Explanation:**  
- **Scalar UDF Performance Trap:** Historically, Scalar UDFs executed row-by-row (RBAR — Row-By-Agonizing-Row) and disabled parallelism. SQL Server 2019 introduced **Scalar UDF Inlining** (Froid), which converts eligible scalar UDFs into relational expressions—but complex UDFs with loops or `GETDATE()` still fall back to row-by-row execution.
- **iTVF vs mTVF:** Always prefer **iTVF** when possible; mTVFs suffer from poor cardinality estimates (though SQL 2017+ introduced Interleaved Execution for mTVFs).

| Feature | Stored Procedure (SP) | Function (UDF) |
| :--- | :--- | :--- |
| **Return Value** | Optional (`INT` status, `OUTPUT`, result sets) | Mandatory (Scalar or Table) |
| **Call in `SELECT`/`WHERE`?** | No | Yes |
| **DML on Permanent Tables** | Yes | No (side-effect free) |
| **`TRY...CATCH` Error Handling** | Yes | No |
| **Dynamic SQL (`sp_executesql`)** | Yes | No |
| **Transactions (`BEGIN TRAN`)** | Yes | No |

**Code Example:**
```sql
-- Inline Table-Valued Function (Fastest - Optimizer inlines it)
CREATE OR ALTER FUNCTION dbo.fn_GetCustomerOrders (@CustomerId INT)
RETURNS TABLE
AS
RETURN (
    SELECT OrderId, OrderDate, TotalAmount
    FROM dbo.Orders
    WHERE CustomerId = @CustomerId
);
GO

-- Usage with CROSS APPLY
SELECT c.FullName, o.OrderId, o.TotalAmount
FROM dbo.Customers c
CROSS APPLY dbo.fn_GetCustomerOrders(c.CustomerId) o;
```

**Follow-up Questions:**  
1. *What is `CROSS APPLY` vs `OUTER APPLY`?*  
   `CROSS APPLY` invokes a table-valued function per row of the left table and keeps only rows that return results (like `INNER JOIN`). `OUTER APPLY` keeps all left rows even if the TVF returns empty (like `LEFT JOIN`).
2. *Why can't you call `NEWID()` or `RAND()` inside a UDF?*  
   UDFs must be deterministic/side-effect free; non-deterministic system functions that alter state are blocked.

**Common Mistake:**  
Wrapping business logic in a Scalar UDF and calling it in a `WHERE` clause on a 1-million-row table, causing a full table scan and row-by-row execution.

---

**Q13. What are Triggers in SQL Server (`AFTER` vs `INSTEAD OF`), `inserted`/`deleted` magic tables, and why are triggers often avoided in modern architectures?**  
**Difficulty:** Intermediate  
**Priority:** Frequently Asked  

**Interview Answer:**  
A **Trigger** is a special stored procedure that fires automatically in response to DML (`INSERT`, `UPDATE`, `DELETE`) or DDL events. **`AFTER` triggers** run *after* the DML statement succeeds and constraints are checked; **`INSTEAD OF` triggers** replace the DML statement entirely (commonly used to make multi-table views updatable). Inside triggers, SQL Server provides two memory-resident virtual tables—**`inserted`** (new rows) and **`deleted`** (old rows). Modern .NET architectures often avoid triggers because they hide business logic, complicate debugging, and degrade bulk-insert performance.

**Detailed Explanation:**  
- **Magic Tables:**
  - `INSERT`: `inserted` has new rows; `deleted` is empty.
  - `DELETE`: `deleted` has removed rows; `inserted` is empty.
  - `UPDATE`: `deleted` has old values; `inserted` has new values.
- **Critical Pitfall:** Triggers fire **once per statement**, NOT once per row! If an `UPDATE` modifies 500 rows, `inserted` contains 500 rows. Writing `SELECT @Id = Id FROM inserted` is a classic bug that only processes 1 row.

**Code Example:**
```sql
CREATE OR ALTER TRIGGER dbo.trg_Orders_AuditUpdate
ON dbo.Orders
AFTER UPDATE
AS
BEGIN
    SET NOCOUNT ON;
    -- Set-based handling (NEVER assume only 1 row in inserted/deleted!)
    INSERT INTO dbo.OrderAudit (OrderId, OldStatus, NewStatus, ChangedAt)
    SELECT i.OrderId, d.Status, i.Status, SYSUTCDATETIME()
    FROM inserted i
    INNER JOIN deleted d ON i.OrderId = d.OrderId
    WHERE i.Status <> d.Status;
END;
```

**Follow-up Questions:**  
1. *Can EF Core have issues with triggers on tables?*  
   Yes! In EF Core 7/8/9+, using `OUTPUT` clause optimization fails if a table has triggers unless you configure `.UseSqlOutputClause(false)` or `HasTrigger(...)` in `OnModelCreating`.
2. *What is the difference between `AFTER` and `INSTEAD OF` triggers?*  
   `AFTER` runs after constraints pass and can only be on tables; `INSTEAD OF` runs *instead of* the DML and can be placed on Views too.

**Common Mistake:**  
Assigning `inserted` columns to scalar variables (`SELECT @id = Id FROM inserted`), which silently drops 999 rows during a 1,000-row bulk update.

---

**Q14. Explain Window Functions (`OVER`, `PARTITION BY`, `ORDER BY`, `LAG`/`LEAD`, `SUM`/`COUNT OVER`) and `ROWS` vs `RANGE` frame clauses.**  
**Difficulty:** Intermediate  
**Priority:** Must Know  

**Interview Answer:**  
**Window Functions** perform calculations across a set of rows related to the current row **without collapsing rows** like `GROUP BY` does. Using `OVER (PARTITION BY ... ORDER BY ...)`, you can compute running totals (`SUM() OVER`), moving averages, or access previous/next rows (`LAG()` and `LEAD()`). When using `ORDER BY` inside `OVER`, the default frame is `RANGE BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW`, which groups tied values together and can be slower than `ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW`.

**Detailed Explanation:**  
- **`PARTITION BY`:** Divides the result set into groups (like `GROUP BY`, but keeps all detail rows).
- **`ORDER BY` inside `OVER`:** Defines the logical order for ranking or running calculations.
- **`LAG(col, offset, default)` / `LEAD(col, offset, default)`:** Accesses a previous or subsequent row without needing a `SELF JOIN`.
- **`ROWS` vs `RANGE`:**
  - `ROWS`: Physical row count (e.g., `ROWS BETWEEN 2 PRECEDING AND CURRENT ROW` for a 3-day moving average). Always faster (uses in-memory spool).
  - `RANGE`: Logical value range (includes all ties with the same `ORDER BY` value; uses on-disk `tempdb` spool by default).

**Code Example:**
```sql
SELECT 
    CustomerId,
    OrderDate,
    Amount,
    -- Running total per customer (using fast ROWS frame)
    SUM(Amount) OVER (
        PARTITION BY CustomerId 
        ORDER BY OrderDate 
        ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
    ) AS RunningTotal,
    -- Previous order amount
    LAG(Amount, 1, 0) OVER (PARTITION BY CustomerId ORDER BY OrderDate) AS PrevOrderAmount
FROM dbo.Orders;
```

**Follow-up Questions:**  
1. *Can you use a Window Function in the `WHERE` clause?*  
   No, because `WHERE` is evaluated before `SELECT`. Wrap the query in a CTE or subquery first.
2. *What is the difference between `FIRST_VALUE()` and `LAST_VALUE()`?*  
   `LAST_VALUE()` requires `ROWS BETWEEN UNBOUNDED PRECEDING AND UNBOUNDED FOLLOWING`—otherwise, with the default frame ending at `CURRENT ROW`, `LAST_VALUE()` just returns the current row!

**Common Mistake:**  
Using `LAST_VALUE()` without specifying `UNBOUNDED FOLLOWING`, resulting in `LAST_VALUE()` returning the current row's value instead of the partition's last value.

---

**Q15. Compare `ROW_NUMBER()`, `RANK()`, and `DENSE_RANK()` with examples and tie-breaking behavior.**  
**Difficulty:** Intermediate  
**Priority:** Must Know  

**Interview Answer:**  
All three are ranking window functions used with `OVER (ORDER BY ...)`, differing only in how they handle ties (duplicate values): **`ROW_NUMBER()`** assigns a unique sequential integer (1, 2, 3, 4) even for ties; **`RANK()`** assigns the same rank to ties and leaves gaps in the sequence (1, 2, 2, 4); and **`DENSE_RANK()`** assigns the same rank to ties with **no gaps** (1, 2, 2, 3).

**Detailed Explanation:**  
- **Use `ROW_NUMBER()`** for pagination (`OFFSET`/`FETCH` alternative) or deduplicating rows (where you only want 1 row per group).
- **Use `DENSE_RANK()`** for "Nth Highest Salary" or "Top N per Department" when ties should share the same rank without skipping numbers.
- **Use `RANK()`** for competition-style rankings (e.g., two 2nd-place winners mean the next person is 4th).

| Salary | `ROW_NUMBER()` | `RANK()` | `DENSE_RANK()` |
| :--- | :--- | :--- | :--- |
| 90,000 | 1 | 1 | 1 |
| 80,000 | 2 | 2 | 2 |
| 80,000 | 3 | 2 | 2 |
| 70,000 | 4 | 4 | 3 |

**Code Example:**
```sql
SELECT 
    EmpName,
    DepartmentId,
    Salary,
    ROW_NUMBER() OVER (PARTITION BY DepartmentId ORDER BY Salary DESC) AS RowNum,
    RANK()       OVER (PARTITION BY DepartmentId ORDER BY Salary DESC) AS RankVal,
    DENSE_RANK() OVER (PARTITION BY DepartmentId ORDER BY Salary DESC) AS DenseRankVal
FROM dbo.Employees;
```

**Follow-up Questions:**  
1. *How does `NTILE(4)` work?*  
   It divides an ordered partition into 4 roughly equal buckets (quartiles).
2. *Is `ROW_NUMBER()` deterministic when there are ties?*  
   No—unless you add a unique tie-breaker column (like `ORDER BY Salary DESC, EmpId ASC`).

**Common Mistake:**  
Using `ROW_NUMBER()` to find the "2nd highest salary" when two employees tie for the 1st highest salary—`ROW_NUMBER()` will return the tied 1st-highest employee as #2! Always use `DENSE_RANK()`.

---

## Level 3 – Experienced (2–3 Years)

**Q16. Explain Clustered vs Non-Clustered Indexes, B-Tree internals, Covering Indexes (`INCLUDE`), Filtered Indexes, and Index Fragmentation (`REORGANIZE` vs `REBUILD`).**  
**Difficulty:** Experienced (2–3 Years)  
**Priority:** Must Know  

**Interview Answer:**  
SQL Server indexes use a balanced **B-Tree** structure (Root → Intermediate pages → Leaf pages). A **Clustered Index** determines the physical sort order of the actual data pages—its leaf nodes *are* the data rows, so a table can have only **one** clustered index. A **Non-Clustered Index** has a separate B-Tree whose leaf nodes store the index key plus a row locator (the Clustered Key, or a RID if the table is a Heap). A **Covering Index** adds non-key columns via `INCLUDE` to the leaf level so queries don't need a **Key Lookup**. **Filtered Indexes** (`WHERE ...`) index a subset of rows to stay small and fast. Over time, DML causes **Index Fragmentation**, fixed via `REORGANIZE` (5–30%, online) or `REBUILD` (>30%).

**Detailed Explanation:**  
- **Heap vs Clustered Table:** A table without a clustered index is a **Heap** (unordered pages). Every table in OLTP should generally have a narrow, static, ever-increasing Clustered Index (e.g., `INT IDENTITY`).
- **Covering Index (`INCLUDE`):** Keeps the B-Tree key narrow (fast traversal) while storing extra `SELECT` columns at the leaf level to satisfy the entire query from the index alone.
- **Fragmentation:**
  - **External (Logical) Fragmentation:** Page order in the B-Tree doesn't match physical disk order.
  - **Internal Fragmentation:** Pages have lots of empty space (low page fullness) after `DELETE`s or page splits.
  - **Threshold Rule of Thumb:** `< 5%`: Do nothing. `5% – 30%`: `ALTER INDEX ... REORGANIZE` (online, minimal locks). `> 30%`: `ALTER INDEX ... REBUILD` (creates fresh B-Tree, updates statistics, use `ONLINE = ON` in Enterprise).

| Feature | Clustered Index | Non-Clustered Index |
| :--- | :--- | :--- |
| **Count per Table** | Maximum 1 | Up to 999 |
| **Leaf Level Contains** | Actual data rows | Index keys + Row Locator (Clustered Key or RID) |
| **Physical Order** | Sorts table data physically | Separate structure; doesn't sort table |
| **Extra Disk Space** | None (it *is* the table) | Requires additional disk & memory |
| **Write Impact** | Moderate | High (every `INSERT`/`UPDATE`/`DELETE` updates each NCI) |

**Code Example:**
```sql
-- Covering + Filtered Non-Clustered Index
CREATE NONCLUSTERED INDEX IX_Orders_Customer_Active
ON dbo.Orders (CustomerId, OrderDate DESC)
INCLUDE (TotalAmount, Status)
WHERE IsDeleted = 0;

-- Check fragmentation
SELECT OBJECT_NAME(ips.object_id) AS TableName, i.name, ips.avg_fragmentation_in_percent
FROM sys.dm_db_index_physical_stats(DB_ID(), NULL, NULL, NULL, 'LIMITED') ips
JOIN sys.indexes i ON ips.object_id = i.object_id AND ips.index_id = i.index_id
WHERE ips.avg_fragmentation_in_percent > 10;
```

**Follow-up Questions:**  
1. *Why shouldn't you put 15 non-clustered indexes on a write-heavy table?*  
   Every `INSERT`/`DELETE` must update all 15 B-Trees, slowing writes and increasing lock contention and `tempdb`/log usage.
2. *What is `FILLFACTOR`?*  
   The percentage of space on each leaf page to fill when creating/rebuilding an index (e.g., `FILLFACTOR = 80` leaves 20% free space to reduce page splits on random inserts like GUIDs).

**Common Mistake:**  
Rebuilding all indexes every night regardless of fragmentation percentage, or putting `INCLUDE` columns into the key columns list (which bloats the B-Tree intermediate pages).

---

**Q17. Explain Transaction Isolation Levels in SQL Server (Read Uncommitted, Read Committed, Repeatable Read, Serializable, Snapshot / RCSI) and concurrency phenomena.**  
**Difficulty:** Experienced (2–3 Years)  
**Priority:** Must Know  

**Interview Answer:**  
Isolation levels control the trade-off between **data consistency** and **concurrency**. SQL Server's default is **Read Committed**, which prevents Dirty Reads. **Read Uncommitted** (`NOLOCK`) allows Dirty Reads. **Repeatable Read** holds shared locks until transaction end to prevent Non-Repeatable Reads. **Serializable** uses range locks to also prevent Phantom Reads. To avoid readers blocking writers (and vice versa), SQL Server offers **RCSI (Read Committed Snapshot Isolation)** and **Snapshot Isolation**, which use **row versioning in `tempdb`** instead of shared locks.

**Detailed Explanation:**  
Three concurrency anomalies:
1. **Dirty Read:** Reading uncommitted data that might be rolled back.
2. **Non-Repeatable Read:** Reading the same row twice in one transaction and getting different values because another transaction updated/deleted it.
3. **Phantom Read:** Running the same range query twice and seeing new rows appear because another transaction inserted a matching row.

| Isolation Level | Dirty Read | Non-Repeatable Read | Phantom Read | Mechanism |
| :--- | :--- | :--- | :--- | :--- |
| **Read Uncommitted** (`NOLOCK`) | Possible | Possible | Possible | No shared locks |
| **Read Committed** (Default) | Prevented | Possible | Possible | Short-lived shared locks |
| **Repeatable Read** | Prevented | Prevented | Possible | Shared locks held until `COMMIT` |
| **Serializable** | Prevented | Prevented | Prevented | Key-range locks held until `COMMIT` |
| **RCSI / Snapshot** | Prevented | Prevented (Snapshot) | Prevented (Snapshot) | Row versioning (`tempdb`) — Readers don't block writers! |

**Code Example:**
```sql
-- Enable RCSI at database level (Recommended for high-concurrency .NET web apps)
ALTER DATABASE MyAppDb SET READ_COMMITTED_SNAPSHOT ON;

-- Or use explicit Snapshot Isolation in a session
SET TRANSACTION ISOLATION LEVEL SNAPSHOT;
BEGIN TRANSACTION;
    SELECT Balance FROM dbo.Accounts WHERE AccountId = 1;
COMMIT TRANSACTION;
```

**Follow-up Questions:**  
1. *Why is `WITH (NOLOCK)` dangerous in production?*  
   Besides Dirty Reads, `NOLOCK` can cause **duplicate rows or skipped rows** during page splits (allocation-order scans), or even throw Error 601 ("Could not continue scan with NOLOCK due to data movement").
2. *What is the difference between RCSI and Snapshot Isolation?*  
   RCSI provides statement-level read consistency automatically for all `READ COMMITTED` queries; Snapshot provides transaction-level consistency and throws an update conflict error (3960) if two transactions modify the same row.

**Common Mistake:**  
Sprinkling `WITH (NOLOCK)` on every `SELECT` in stored procedures to "fix blocking" instead of enabling `READ_COMMITTED_SNAPSHOT` or fixing missing indexes.

---

**Q18. How do Locks, Blocking, and Deadlocks work in SQL Server? How do you diagnose (`sp_who2`, `sys.dm_exec_requests`, Deadlock Graph) and prevent them?**  
**Difficulty:** Experienced (2–3 Years)  
**Priority:** Must Know  

**Interview Answer:**  
**Locking** is normal—SQL Server acquires Shared (`S`) locks for reads and Exclusive (`X`) locks for writes (plus Intent `IS`/`IX` locks at table/page level). **Blocking** happens when Session B waits for Session A to release an incompatible lock. A **Deadlock** is a circular wait where Session A holds Resource 1 and waits for Resource 2, while Session B holds Resource 2 and waits for Resource 1; SQL Server's Lock Monitor detects this every ~5 seconds and kills the **victim** (least rollback cost, Error 1205). We diagnose blocking with `sp_who2`, `sys.dm_exec_requests`, or `sp_WhoIsActive`, and deadlocks using Extended Events (`system_health`) Deadlock Graphs.

**Detailed Explanation:**  
- **Diagnosis:**
  - `EXEC sp_who2;` → Check `BlkBy` column (shows the SPID of the blocking session).
  - `sys.dm_exec_requests` → Shows `blocking_session_id`, `wait_type` (e.g., `LCK_M_X`), `wait_time`, and SQL text via `CROSS APPLY sys.dm_exec_sql_text(sql_handle)`.
- **Deadlock Prevention Strategies:**
  1. **Consistent Object Access Order:** Always update `TableA` then `TableB` in all SPs/services.
  2. **Keep Transactions Short:** Never make HTTP/API calls or heavy C# processing inside a SQL transaction.
  3. **Proper Indexing:** Missing indexes cause table scans that lock thousands of rows instead of 1 row.
  4. **Enable RCSI:** Eliminates reader-writer blocking and read/write deadlocks.
  5. **Retry Logic in .NET:** Use EF Core's `EnableRetryOnFailure()` or Polly to retry transient Error 1205.

**Code Example:**
```sql
-- Find currently blocked sessions and what is blocking them
SELECT 
    r.session_id AS BlockedSPID,
    r.blocking_session_id AS BlockingSPID,
    r.wait_type,
    r.wait_time / 1000.0 AS WaitSeconds,
    t.text AS BlockedQuery
FROM sys.dm_exec_requests r
CROSS APPLY sys.dm_exec_sql_text(r.sql_handle) t
WHERE r.blocking_session_id <> 0;
```

**Follow-up Questions:**  
1. *What is Lock Escalation?*  
   When a single statement acquires ~5,000+ row/page locks on a table, SQL Server escalates them to a single **Table Lock** to save memory—which can suddenly block all other users.
2. *How can you influence which session becomes the deadlock victim?*  
   Using `SET DEADLOCK_PRIORITY LOW` (or `HIGH`) in the session.

**Common Mistake:**  
Confusing **Blocking** (normal wait that resolves when the holder commits) with a **Deadlock** (unresolvable circular wait that SQL Server must forcibly terminate).

---

**Q19. How do you read an Execution Plan? Explain Table/Index Scan vs Index Seek, Key Lookup, and Residual Predicate.**  
**Difficulty:** Experienced (2–3 Years)  
**Priority:** Must Know  

**Interview Answer:**  
An **Execution Plan** shows how SQL Server's Query Optimizer executes a query (read **right-to-left, top-to-bottom**). An **Index Seek** jumps directly to matching rows via the B-Tree (fast), whereas a **Table/Clustered Index Scan** reads every row/page (slow for selective queries). A **Key Lookup** occurs when a Non-Clustered Index finds the matching keys, but must jump back to the Clustered Index row-by-row to fetch un-indexed `SELECT` columns. A **Residual Predicate** (shown as a `Predicate` property inside a Seek/Scan) means SQL Server had to read extra rows and filter them after the seek.

**Detailed Explanation:**  
- **Estimated vs Actual Execution Plan:** Always capture the **Actual** plan (`SET STATISTICS IO, TIME ON` + `Ctrl+M` in SSMS) because Estimated plans don't show actual row counts—comparing *Estimated Rows* vs *Actual Rows* is the #1 way to spot stale statistics or parameter sniffing!
- **Fixing Key Lookup:** Add the missing `SELECT` columns to the Non-Clustered Index's `INCLUDE` clause (making it a Covering Index).
- **Seek Predicate vs Residual Predicate:**
  - *Seek Predicate:* Used the B-Tree directly (`WHERE CustomerId = 5`).
  - *Residual Predicate:* Filtered row-by-row *after* reading (`AND Status = 'Pending'` when `Status` isn't in the index key).

**Code Example:**
```sql
SET STATISTICS IO ON;
SET STATISTICS TIME ON;

-- If Index is only on (CustomerId), this causes a Key Lookup for TotalAmount
-- and a Residual Predicate for Status
SELECT OrderId, TotalAmount
FROM dbo.Orders
WHERE CustomerId = 105 AND Status = 'Pending';
```

**Follow-up Questions:**  
1. *Is an Index Scan always bad?*  
   No! For a tiny table (e.g., 50 rows) or when you're selecting 80% of a table, a sequential Scan is faster than random Seek + Key Lookups.
2. *What does `SET STATISTICS IO ON` tell you?*  
   It prints **Logical Reads** (8KB pages read from buffer cache)—reducing logical reads is the purest measure of query tuning.

**Common Mistake:**  
Only looking at the `%` cost numbers in the graphical execution plan (those are *estimates*, not actuals). Always check **Actual Number of Rows** and **Logical Reads**.

---

**Q20. How do you write SARGable queries and optimize slow SQL queries? (Tying to real-world page load improvement)**  
**Difficulty:** Experienced (2–3 Years)  
**Priority:** Must Know  

**Interview Answer:**  
**SARGable** (Search ARGument-able) means writing `WHERE` and `JOIN` predicates so SQL Server can use an **Index Seek** instead of scanning the whole table. The golden rule is: **never wrap an indexed column in a function or calculation** (e.g., use `CreatedAt >= '2025-01-01' AND CreatedAt < '2025-02-01'` instead of `YEAR(CreatedAt) = 2025`). Additionally, avoid `SELECT *` (which causes Key Lookups and excess network I/O), avoid leading wildcards (`LIKE '%abc'`), and add covering indexes. In my role at MPOnline, applying SARGable predicates, eliminating `SELECT *`, and adding targeted composite/covering indexes helped reduce database query overhead and contributed to a **20% improvement in page load times**.

**Detailed Explanation:**  
Common non-SARGable patterns and their SARGable rewrites:
1. `WHERE YEAR(OrderDate) = 2025` → `WHERE OrderDate >= '2025-01-01' AND OrderDate < '2026-01-01'`
2. `WHERE ISNULL(Status, 'New') = 'New'` → `WHERE Status = 'New' OR Status IS NULL`
3. `WHERE Salary * 1.1 > 50000` → `WHERE Salary > 50000 / 1.1`
4. `WHERE Name LIKE '%Singh'` → Cannot seek B-Tree; consider Full-Text Index or trailing wildcard `'Singh%'`.

**Code Example:**
```sql
-- NON-SARGable (Forces Index Scan on CreatedAt)
SELECT OrderId, TotalAmount
FROM dbo.Orders
WHERE CAST(CreatedAt AS DATE) = '2025-05-10';

-- SARGable (Uses Index Seek on CreatedAt)
SELECT OrderId, TotalAmount
FROM dbo.Orders
WHERE CreatedAt >= '2025-05-10' AND CreatedAt < '2025-05-11';
```

**Practical Example:**  
When optimizing a slow dashboard/search endpoint in `[Fill in: Portal/Module Name]`, replacing `SELECT *` with explicit projection (DTO columns), rewriting date-filtering functions into half-open date ranges (`>= Start AND < End`), and adding a covering index eliminated Key Lookups and cut logical reads significantly—contributing to our **20% faster page load time**.

**Follow-up Questions:**  
1. *Why is `SELECT *` harmful even if you ignore network bandwidth?*  
   It prevents Covering Indexes from working (forcing Key Lookups), breaks schema evolution if columns are added, and wastes memory grants when sorting.
2. *In EF Core, how do you accidentally generate non-SARGable SQL?*  
   Using `.ToLower()` on string comparisons (`x.Email.ToLower() == email`) or `.Date` (`x.CreatedAt.Date == today`) in LINQ `Where()` clauses.

**Common Mistake:**  
Thinking adding an index automatically speeds up a query, even when the `WHERE` clause uses `YEAR(Col)` or `ISNULL(Col, '')` which makes the index unusable for a Seek.

---

**Q21. What is SQL Injection and how do you prevent it in T-SQL, Dynamic SQL (`sp_executesql` vs `EXEC`), and .NET?**  
**Difficulty:** Experienced (2–3 Years)  
**Priority:** Must Know  

**Interview Answer:**  
**SQL Injection (SQLi)** occurs when untrusted user input is concatenated directly into a SQL string, allowing an attacker to alter the query's structure (e.g., `' OR 1=1 --`). In T-SQL Dynamic SQL, never use `EXEC(@sql)` with string concatenation; always use **`sp_executesql`** with strongly typed parameters. In .NET, **EF Core LINQ** and **Dapper/ADO.NET parameterized queries** (`SqlParameter`) automatically parameterize values so SQL Server treats input strictly as data, never executable code.

**Detailed Explanation:**  
- **`sp_executesql` vs `EXEC`:**
  1. **Security:** `sp_executesql` supports parameterized inputs (`@p1`), preventing SQLi. `EXEC(@sql)` does not.
  2. **Plan Reuse:** `sp_executesql` produces a single cached execution plan reused across different parameter values, whereas `EXEC` creates a new plan for every literal value (plan cache bloat).
- **Dynamic Column/Table Names:** Parameters cannot replace identifiers (`ORDER BY @SortCol` won't sort!). For dynamic sorting or table names, **whitelist** against allowed values or use `QUOTENAME()`.

**Code Example:**
```sql
-- SAFE Dynamic SQL with sp_executesql
DECLARE @SearchName NVARCHAR(100) = N'Shivansh';
DECLARE @Sql NVARCHAR(MAX) = N'
    SELECT UserId, FullName 
    FROM dbo.Users 
    WHERE FullName LIKE @NamePattern;';

DECLARE @Pattern NVARCHAR(102) = N'%' + @SearchName + N'%';
EXEC sp_executesql 
    @stmt = @Sql, 
    @params = N'@NamePattern NVARCHAR(102)', 
    @NamePattern = @Pattern;
```

**Follow-up Questions:**  
1. *Can Stored Procedures still be vulnerable to SQL Injection?*  
   Yes! If the SP concatenates input into a string and runs `EXEC(@sql)`, it is just as vulnerable as inline SQL.
2. *In EF Core, is `FromSqlRaw` safe?*  
   Only if you pass parameters (`FromSqlRaw("SELECT * FROM Users WHERE Id = {0}", id)`) or use `FromSqlInterpolated($"...")` / `FromSql($"...")` in EF Core 7–10. String concatenation inside `FromSqlRaw` is vulnerable.

**Common Mistake:**  
Thinking "we use Stored Procedures, so we are 100% immune to SQL Injection," while using `EXEC('SELECT ... ' + @Filter)` inside the SP.

---

**Q22. How do you troubleshoot database performance issues in production SQL Server?**  
**Difficulty:** Experienced (2–3 Years)  
**Priority:** Frequently Asked  

**Interview Answer:**  
I follow a structured top-down approach: first check **Wait Stats** (`sys.dm_os_wait_stats`) to see *what* SQL Server is waiting on (CPU `SOS_SCHEDULER_YIELD`, I/O `PAGEIOLATCH_*`, Locks `LCK_M_*`, or Memory). Next, check active blocking via `sys.dm_exec_requests` and top resource-consuming queries via **Query Store** or `sys.dm_exec_query_stats` (sorted by total CPU, logical reads, or elapsed time). Finally, I inspect the **Actual Execution Plan** for Scans, Key Lookups, spills to `tempdb`, and missing index recommendations (`sys.dm_db_missing_index_details`).

**Detailed Explanation:**  
- **Query Store (SQL Server 2016+, enabled by default in SQL 2022):** Acts like a "flight data recorder"—tracks query plans and runtime stats over time, making it trivial to spot **plan regressions** and force a previous good plan.
- **Common Wait Types:**
  - `LCK_M_*`: Locking/blocking issues.
  - `PAGEIOLATCH_SH`: Slow disk or insufficient Buffer Pool RAM (missing indexes causing huge scans).
  - `CXPACKET` / `CXCONSUMER`: Parallelism waits (check `MAXDOP` and `Cost Threshold for Parallelism`).
  - `WRITELOG`: Slow transaction log disk or too many tiny commits.

**Code Example:**
```sql
-- Top 5 queries by Total Logical Reads (I/O) from plan cache
SELECT TOP 5
    qs.execution_count,
    qs.total_logical_reads / qs.execution_count AS AvgLogicalReads,
    qs.total_elapsed_time / 1000.0 / qs.execution_count AS AvgElapsedMs,
    SUBSTRING(qt.text, (qs.statement_start_offset/2)+1,
        ((CASE qs.statement_end_offset WHEN -1 THEN DATALENGTH(qt.text)
          ELSE qs.statement_end_offset END - qs.statement_start_offset)/2)+1) AS QueryText
FROM sys.dm_exec_query_stats qs
CROSS APPLY sys.dm_exec_sql_text(qs.sql_handle) qt
ORDER BY qs.total_logical_reads DESC;
```

**Follow-up Questions:**  
1. *Should you blindly create every index suggested by `sys.dm_db_missing_index_details`?*  
   No! Missing index DMVs suggest one index per query without checking existing overlapping indexes or write overhead. Always consolidate and review them manually.
2. *What is a `tempdb` spill in an execution plan?*  
   When SQL Server underestimates row count and allocates too little memory for a `Sort` or `Hash Match`, it spills data to `tempdb` on disk, drastically slowing the query.

**Common Mistake:**  
Restarting SQL Server to "fix" slowness—this wipes out the plan cache and DMVs, destroying diagnostic evidence while only temporarily masking the root cause.

---

**Q23. How do Modern .NET Data Access patterns (EF Core 9/10 & Dapper) interact with SQL Server compared to Legacy ADO.NET / Stored-Procedure-only architectures?**  
**Difficulty:** Experienced (2–3 Years)  
**Priority:** Frequently Asked  

**Interview Answer:**  
Legacy .NET Framework apps relied heavily on **ADO.NET** (`SqlConnection`, `SqlDataAdapter`, `DataSet`) and **Stored-Procedure-only** layers, which gave full T-SQL control but required massive boilerplate mapping code. Modern **.NET 9/10** apps typically use a **hybrid approach**: **EF Core 9/10** for rapid CRUD, Change Tracking, Migrations, `AsNoTracking()` reads, and bulk `ExecuteUpdateAsync`/`ExecuteDeleteAsync`; paired with **Dapper** or **Stored Procedures** for complex reporting, bulk operations, and performance-critical queries.

**Detailed Explanation:**  
- **EF Core 9/10 Improvements:** Compiled queries, `ExecuteUpdateAsync`/`ExecuteDeleteAsync` (set-based without loading entities into memory), `AsSplitQuery()` to avoid Cartesian explosion on multiple `.Include()`, and `SqlQuery<T>` for raw SQL mapping.
- **Dapper:** Micro-ORM over `SqlConnection`; zero change tracking overhead, maps `IDataReader` directly to C# POCOs/records at near-raw ADO.NET speed.
- **Common Pitfalls in EF Core:** N+1 queries (lazy loading), forgetting `.AsNoTracking()` on read-only APIs, and `NVARCHAR` vs `VARCHAR` parameter mismatches.

| Aspect | Legacy (ADO.NET + SPs) | Modern (EF Core 9/10 + Dapper) |
| :--- | :--- | :--- |
| **Boilerplate Code** | High (`SqlDataReader` manual mapping) | Low (auto-mapping to C# classes/records) |
| **Type Safety** | Weak (`DataSet`, string column names) | Strong (compile-time LINQ checks) |
| **Bulk Updates/Deletes** | Custom SPs / TVPs | `ExecuteUpdateAsync` / `ExecuteDeleteAsync` |
| **Complex Reporting** | Stored Procedures | Dapper + SARGable SQL / Indexed Views |

**Code Example:**
```csharp
// EF Core 9/10: Fast read-only projection + bulk set-based update (no SELECT *)
var activeUsers = await _db.Users
    .AsNoTracking()
    .Where(u => u.IsActive && u.CreatedAt >= startDate)
    .Select(u => new UserDto(u.UserId, u.FullName))
    .ToListAsync();

await _db.Users
    .Where(u => u.LastLogin < cutoffDate)
    .ExecuteUpdateAsync(s => s.SetProperty(u => u.IsActive, false));
```

**Follow-up Questions:**  
1. *How do you pass a list of 5,000 IDs to a Stored Procedure from .NET?*  
   Use a **Table-Valued Parameter (TVP)** via `SqlDbType.Structured` (in ADO.NET/Dapper) or `OPENJSON` with a JSON string parameter in SQL Server 2016+.
2. *What is `AsSplitQuery()` in EF Core?*  
   Instead of one giant `LEFT JOIN` across multiple collections (Cartesian explosion), EF Core executes separate `SELECT` queries per collection.

**Common Mistake:**  
Using EF Core with `.ToList()` *before* `.Where()`, pulling an entire SQL table into .NET memory and filtering in C# instead of SQL.

---

## Level 4 – Tricky and Follow-up Questions

**Q24. What is Parameter Sniffing in SQL Server, why does it happen, and how do you fix it?**  
**Difficulty:** Tricky / Follow-up  
**Priority:** Must Know  

**Interview Answer:**  
**Parameter Sniffing** happens when SQL Server compiles a Stored Procedure or parameterized query using the **first** execution's parameter values to build and cache an execution plan. If data is heavily skewed (e.g., `Country = 'IN'` has 1 million rows, `Country = 'IS'` has 50 rows), a plan optimized for 50 rows (Index Seek + Key Lookup) will be catastrophic when reused for 1 million rows (should be a Scan). Fixes include `OPTION (RECOMPILE)`, `OPTION (OPTIMIZE FOR UNKNOWN)`, covering indexes (so both cases are fast), or **Parameter Sensitive Plan (PSP) Optimization** in SQL Server 2022+.

**Detailed Explanation:**  
Parameter sniffing is actually a *feature* (good 95% of the time), and only becomes a problem with **skewed data distributions**.
- **Fixes:**
  1. **`OPTION (RECOMPILE)`:** Best for infrequently run reporting SPs; compiles a fresh plan every time.
  2. **`OPTION (OPTIMIZE FOR (@Country = 'IN'))` or `OPTIMIZE FOR UNKNOWN`:** Uses average density stats instead of the first sniffed value.
  3. **Fix the Schema/Index:** A Covering Index often eliminates Key Lookups so an Index Seek is fast for *both* 50 rows and 100,000 rows.
  4. **SQL Server 2022+ PSP Optimization:** Automatically caches multiple plans for different parameter value ranges for the same query.

**Code Example:**
```sql
CREATE OR ALTER PROCEDURE dbo.usp_GetOrdersByCountry
    @CountryCode CHAR(2)
AS
BEGIN
    SET NOCOUNT ON;
    SELECT OrderId, CustomerId, TotalAmount
    FROM dbo.Orders
    WHERE CountryCode = @CountryCode
    OPTION (RECOMPILE); -- Prevents bad cached plan reuse on skewed data
END;
```

**Follow-up Questions:**  
1. *Why do people sometimes assign parameters to local variables (`DECLARE @LocalCountry CHAR(2) = @CountryCode`)?*  
   It disables sniffing (forces the optimizer to use average density statistics, like `OPTIMIZE FOR UNKNOWN`), though `OPTION (OPTIMIZE FOR UNKNOWN)` is cleaner and self-documenting.
2. *How do you verify parameter sniffing in an execution plan?*  
   Inspect the `SELECT` operator's Properties → `Parameter List` to see **Parameter Compiled Value** vs **Parameter Runtime Value**.

**Common Mistake:**  
Putting `OPTION (RECOMPILE)` on a high-frequency OLTP query called 5,000 times/second—this spikes CPU usage due to constant recompilation.

---

**Q25. Why does `NOT IN` return zero rows when the subquery contains a `NULL`, and how does `NULL` behave in `COUNT(*)`, `COUNT(col)`, `JOIN`, and `UNIQUE` constraints?**  
**Difficulty:** Tricky / Follow-up  
**Priority:** Must Know  

**Interview Answer:**  
SQL uses **Three-Valued Logic (`TRUE`, `FALSE`, `UNKNOWN`)**. `A NOT IN (1, 2, NULL)` evaluates to `A <> 1 AND A <> 2 AND A <> NULL`. Because `A <> NULL` is always `UNKNOWN`, the `AND` expression can never be `TRUE`, so `WHERE` filters out every row. Additionally, **`COUNT(*)`** counts all rows including `NULL`s, whereas **`COUNT(col)`** ignores `NULL`s; **`JOIN`** never matches `NULL = NULL`; and a **`UNIQUE`** constraint in SQL Server allows only **one `NULL`**.

**Detailed Explanation:**  
- `COUNT(*)` vs `COUNT(col)`: If a table has 10 rows and 3 rows have `Email IS NULL`, `COUNT(*)` = 10, `COUNT(Email)` = 7.
- `GROUP BY`: Unlike `JOIN` and `=`, `GROUP BY` treats all `NULL`s as equal and puts them into a **single `NULL` group**.
- `IS NULL` vs `= NULL`: Unless `SET ANSI_NULLS OFF` (deprecated/discouraged), `col = NULL` always evaluates to `UNKNOWN`. Always use `col IS NULL`.

**Code Example:**
```sql
-- Returns 0 rows if any ManagerId is NULL
SELECT EmpName FROM dbo.Employees WHERE EmpId NOT IN (SELECT ManagerId FROM dbo.Employees);

-- Fix 1: Use NOT EXISTS (Best)
SELECT e.EmpName FROM dbo.Employees e
WHERE NOT EXISTS (SELECT 1 FROM dbo.Employees m WHERE m.ManagerId = e.EmpId);

-- Fix 2: Filter NULLs in subquery
SELECT EmpName FROM dbo.Employees
WHERE EmpId NOT IN (SELECT ManagerId FROM dbo.Employees WHERE ManagerId IS NOT NULL);
```

**Follow-up Questions:**  
1. *What does `IS DISTINCT FROM` (introduced in SQL Server 2022) do?*  
   It allows NULL-safe equality comparisons: `WHERE a.Col IS NOT DISTINCT FROM b.Col` treats `NULL = NULL` as `TRUE`.
2. *Does `AVG(Salary)` include `NULL` salaries in the denominator?*  
   No! `AVG`, `SUM`, `MIN`, `MAX` all ignore `NULL`s completely.

**Common Mistake:**  
Assuming `AVG(Bonus)` divides by total employee count when some employees have `NULL` bonuses. Use `AVG(ISNULL(Bonus, 0))` if `NULL` means `0`.

---

**Q26. What happens when you `ROLLBACK` a transaction that modified a Table Variable (`@table`) vs a Temp Table (`#temp`), and what about nested transactions (`@@TRANCOUNT`)?**  
**Difficulty:** Tricky / Follow-up  
**Priority:** Frequently Asked  

**Interview Answer:**  
A **Temp Table (`#temp`)** participates in transactions, so a `ROLLBACK` undoes all inserts/updates/deletes made to it. A **Table Variable (`@table`)** does **not** participate in user transactions—changes to `@table` survive a `ROLLBACK`! Regarding nested transactions, SQL Server doesn't truly support independent nested commits: `BEGIN TRAN` increments `@@TRANCOUNT`, `COMMIT TRAN` decrements it by 1 (only persisting to disk when `@@TRANCOUNT` hits 0), while **`ROLLBACK TRAN`** rolls back **everything** and resets `@@TRANCOUNT` to 0.

**Detailed Explanation:**  
- **Why `@table` ignores `ROLLBACK`:** This is actually useful! If you want to log error details inside a `CATCH` block *before* rolling back, or capture audit info *during* a rollback, a `@table` variable preserves that data across the `ROLLBACK`.
- **Savepoints (`SAVE TRANSACTION sp1`):** The only way to partially roll back an inner block without rolling back the outer transaction (`ROLLBACK TRANSACTION sp1`).

**Code Example:**
```sql
CREATE TABLE #T (Val INT);
DECLARE @V TABLE (Val INT);

BEGIN TRANSACTION;
    INSERT INTO #T VALUES (1);
    INSERT INTO @V VALUES (1);
ROLLBACK TRANSACTION;

SELECT * FROM #T; -- Empty (0 rows)
SELECT * FROM @V; -- Still has 1 row!
```

**Follow-up Questions:**  
1. *If an inner SP calls `ROLLBACK TRANSACTION`, what happens to the outer SP's transaction?*  
   It rolls back the *entire* transaction and sets `@@TRANCOUNT = 0`, which causes the outer SP's `COMMIT` to throw Error 3902 unless it checks `@@TRANCOUNT` or uses `SAVE TRANSACTION`.

**Common Mistake:**  
Thinking `ROLLBACK TRANSACTION` inside a nested stored procedure only rolls back that inner procedure's changes.

---

**Q27. Why can an `OR` condition or implicit data-type conversion (`NVARCHAR` vs `VARCHAR`) destroy Index Seek performance even when an index exists?**  
**Difficulty:** Tricky / Follow-up  
**Priority:** Frequently Asked  

**Interview Answer:**  
In SQL Server, **Data Type Precedence** dictates that `NVARCHAR` has higher precedence than `VARCHAR` (and `INT` higher than `VARCHAR`). If a `VARCHAR(50)` indexed column is compared to an `NVARCHAR(50)` parameter (which EF Core/ADO.NET sends by default for C# `string`!), SQL Server implicitly converts the **entire column** (`CONVERT_IMPLICIT(NVARCHAR, Col)`) on every row, making the query non-SARGable and forcing an **Index Scan**. Similarly, `WHERE ColA = 1 OR ColB = 2` often forces a Scan unless rewritten as `UNION ALL` (if `ColA` and `ColB` have separate indexes).

**Detailed Explanation:**  
- **C# / EF Core Trap:** C# `string` is Unicode (`NVARCHAR`). If your SQL table column is `VARCHAR(50)` (e.g., `PhoneNumber` or `OrderCode`), EF Core sends `@p0 NVARCHAR(4000)` by default unless you configure `.IsUnicode(false)` or `[Column(TypeName = "varchar(50)")]`.
- **Look for `CONVERT_IMPLICIT`** warning triangles on the `SELECT` or `Index Scan` operator in the execution plan.

**Code Example:**
```sql
-- If Phone is VARCHAR(15) indexed, passing NVARCHAR causes CONVERT_IMPLICIT -> Index Scan!
DECLARE @PhoneNVarchar NVARCHAR(15) = N'9876543210';
SELECT UserId FROM dbo.Users WHERE Phone = @PhoneNVarchar; -- Scan!

-- Fix: Match parameter type to VARCHAR(15) (or configure .IsUnicode(false) in EF Core)
DECLARE @PhoneVarchar VARCHAR(15) = '9876543210';
SELECT UserId FROM dbo.Users WHERE Phone = @PhoneVarchar; -- Index Seek!
```

**Follow-up Questions:**  
1. *How do you fix `CONVERT_IMPLICIT` in EF Core?*  
   Use `.IsUnicode(false)` in Fluent API (`builder.Property(u => u.Phone).IsUnicode(false).HasMaxLength(15);`) or `[Unicode(false)]` attribute in EF Core 6+.
2. *How do you fix `WHERE ColA = @A OR ColB = @B` when both have separate indexes?*  
   Rewrite using `UNION` / `UNION ALL` (with `AND ColA <> @A` on the second branch to avoid duplicates) so SQL Server can do two Index Seeks.

**Common Mistake:**  
Leaving `[Column(TypeName = "varchar(...)")]` / `.IsUnicode(false)` off EF Core string properties when mapping to legacy `VARCHAR` columns, silently causing `CONVERT_IMPLICIT` scans on every query.

---

**Q28. What is the logical query processing order in SQL Server vs the written syntax order, and why can't you use a column alias in `WHERE` or `GROUP BY`?**  
**Difficulty:** Tricky / Follow-up  
**Priority:** Must Know  

**Interview Answer:**  
Although we *write* `SELECT ... FROM ... WHERE ... GROUP BY ... HAVING ... ORDER BY`, SQL Server *logically evaluates* clauses in this order: **`FROM` → `ON` → `JOIN` → `WHERE` → `GROUP BY` → `HAVING` → `SELECT` → `DISTINCT` → `ORDER BY` → `TOP / OFFSET-FETCH`**. Because `SELECT` is evaluated *after* `WHERE`, `GROUP BY`, and `HAVING`, any column alias defined in `SELECT` does not exist yet during those earlier phases—only `ORDER BY` (and `TOP`) can reference `SELECT` aliases.

**Detailed Explanation:**  
Understanding logical query processing order explains almost every "weird" SQL syntax error:
- Why `WHERE` cannot filter on `SUM(Amount)` → `GROUP BY` hasn't run yet; use `HAVING`.
- Why `SELECT Salary * 12 AS AnnualSalary ... WHERE AnnualSalary > 500000` fails → `WHERE` runs before `SELECT`.
- Why `ORDER BY AnnualSalary DESC` *does* work → `ORDER BY` runs after `SELECT`.

**Code Example:**
```sql
-- FAILS: Invalid column name 'AnnualSalary' in WHERE
SELECT EmpName, Salary * 12 AS AnnualSalary
FROM dbo.Employees
WHERE AnnualSalary > 600000;

-- WORKS: Wrap in CTE or repeat expression, and alias works in ORDER BY
SELECT EmpName, Salary * 12 AS AnnualSalary
FROM dbo.Employees
WHERE Salary * 12 > 600000
ORDER BY AnnualSalary DESC;
```

**Follow-up Questions:**  
1. *Where does `CROSS APPLY` fit in the logical order?*  
   In the `FROM` phase, right alongside `JOIN`.
2. *Where do Window Functions (`ROW_NUMBER()`, `SUM() OVER`) get evaluated?*  
   In the `SELECT` phase (after `WHERE`, `GROUP BY`, and `HAVING`, and before `DISTINCT` and `ORDER BY`).

**Common Mistake:**  
Trying to filter on a Window Function (`ROW_NUMBER()`) in the `WHERE` or `HAVING` clause instead of wrapping it in a CTE.

---

## Frequently Asked Practical SQL Interview Questions

Below are **7 must-practice T-SQL problems** with complete schemas, sample data, queries, expected output, and explanations.

---

### Problem 1: Find the Nth Highest Salary (e.g., 3rd Highest Salary)

**Sample Table & Data:**
```sql
CREATE TABLE dbo.Employees (
    EmpId INT PRIMARY KEY,
    EmpName NVARCHAR(50),
    DeptId INT,
    Salary INT
);

INSERT INTO dbo.Employees VALUES
(1, N'Aarav',  10, 90000),
(2, N'Bhavna', 10, 80000),
(3, N'Chirag', 20, 80000),
(4, N'Divya',  20, 70000),
(5, N'Eshan',  10, 60000);
```

**Problem Statement:**  
Write a T-SQL query to find the **3rd highest distinct salary** (and the employee(s) earning it).

**T-SQL Query:**
```sql
WITH RankedSalaries AS (
    SELECT 
        EmpId,
        EmpName,
        Salary,
        DENSE_RANK() OVER (ORDER BY Salary DESC) AS SalaryRank
    FROM dbo.Employees
)
SELECT EmpId, EmpName, Salary
FROM RankedSalaries
WHERE SalaryRank = 3;
```

**Expected Output:**
| EmpId | EmpName | Salary |
| :--- | :--- | :--- |
| 4 | Divya | 70000 |

**Explanation:**  
`DENSE_RANK()` assigns rank `1` to `90000`, rank `2` to both `80000` rows, and rank `3` to `70000` without skipping numbers. (If you only need the scalar number, `SELECT DISTINCT Salary FROM dbo.Employees ORDER BY Salary DESC OFFSET 2 ROWS FETCH NEXT 1 ROW ONLY;` also works).

---

### Problem 2: Department-Wise Top 2 Highest Salaries

**Sample Table & Data:** *(Reusing `dbo.Employees` from Problem 1, adding one more row)*
```sql
INSERT INTO dbo.Employees VALUES (6, N'Farah', 20, 95000);
```

**Problem Statement:**  
Find the top 2 highest-paid employees in **each** department.

**T-SQL Query:**
```sql
WITH DeptRanked AS (
    SELECT 
        DeptId,
        EmpName,
        Salary,
        DENSE_RANK() OVER (PARTITION BY DeptId ORDER BY Salary DESC) AS Rnk
    FROM dbo.Employees
)
SELECT DeptId, EmpName, Salary, Rnk
FROM DeptRanked
WHERE Rnk <= 2
ORDER BY DeptId, Rnk;
```

**Expected Output:**
| DeptId | EmpName | Salary | Rnk |
| :--- | :--- | :--- | :--- |
| 10 | Aarav | 90000 | 1 |
| 10 | Bhavna | 80000 | 2 |
| 20 | Farah | 95000 | 1 |
| 20 | Chirag | 80000 | 2 |

**Explanation:**  
`PARTITION BY DeptId` restarts the ranking for every department. `DENSE_RANK()` ensures ties are included fairly.

---

### Problem 3: Delete Duplicate Rows While Keeping the Oldest/Lowest ID

**Sample Table & Data:**
```sql
CREATE TABLE dbo.Leads (
    LeadId INT PRIMARY KEY,
    Email NVARCHAR(100)
);

INSERT INTO dbo.Leads VALUES
(1, N'raj@example.com'),
(2, N'neha@example.com'),
(3, N'raj@example.com'),
(4, N'raj@example.com'),
(5, N'neha@example.com');
```

**Problem Statement:**  
Remove duplicate `Email` records, keeping only the row with the smallest `LeadId`.

**T-SQL Query:**
```sql
WITH DuplicateCTE AS (
    SELECT 
        LeadId,
        Email,
        ROW_NUMBER() OVER (PARTITION BY Email ORDER BY LeadId ASC) AS RowNum
    FROM dbo.Leads
)
DELETE FROM DuplicateCTE
WHERE RowNum > 1;

SELECT * FROM dbo.Leads;
```

**Expected Output (Remaining Rows):**
| LeadId | Email |
| :--- | :--- |
| 1 | raj@example.com |
| 2 | neha@example.com |

**Explanation:**  
SQL Server allows `DELETE` directly on a CTE! `ROW_NUMBER()` numbers each `Email` group starting at 1 (smallest `LeadId`), so `WHERE RowNum > 1` deletes only the duplicates.

---

### Problem 4: Running Total of Transactions per Account

**Sample Table & Data:**
```sql
CREATE TABLE dbo.AccountTxns (
    TxnId INT PRIMARY KEY,
    AccountId INT,
    TxnDate DATE,
    Amount DECIMAL(10,2)
);

INSERT INTO dbo.AccountTxns VALUES
(1, 101, '2025-01-01', 1000.00),
(2, 101, '2025-01-03', -250.00),
(3, 101, '2025-01-05', 500.00),
(4, 102, '2025-01-02', 300.00),
(5, 102, '2025-01-04', 200.00);
```

**Problem Statement:**  
Calculate the chronological running balance for each `AccountId`.

**T-SQL Query:**
```sql
SELECT 
    AccountId,
    TxnDate,
    Amount,
    SUM(Amount) OVER (
        PARTITION BY AccountId 
        ORDER BY TxnDate, TxnId
        ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
    ) AS RunningBalance
FROM dbo.AccountTxns
ORDER BY AccountId, TxnDate, TxnId;
```

**Expected Output:**
| AccountId | TxnDate | Amount | RunningBalance |
| :--- | :--- | :--- | :--- |
| 101 | 2025-01-01 | 1000.00 | 1000.00 |
| 101 | 2025-01-03 | -250.00 | 750.00 |
| 101 | 2025-01-05 | 500.00 | 1250.00 |
| 102 | 2025-01-02 | 300.00 | 300.00 |
| 102 | 2025-01-04 | 200.00 | 500.00 |

**Explanation:**  
Using `ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW` with `TxnId` as a tie-breaker avoids the slower `RANGE` default and handles same-day transactions deterministically.

---

### Problem 5: Users with 3 or More Consecutive Login Days (Gaps & Islands)

**Sample Table & Data:**
```sql
CREATE TABLE dbo.UserLogins (
    UserId INT,
    LoginDate DATE
);

INSERT INTO dbo.UserLogins VALUES
(1, '2025-02-01'), (1, '2025-02-02'), (1, '2025-02-03'), (1, '2025-02-05'),
(2, '2025-02-01'), (2, '2025-02-03'), (2, '2025-02-04');
```

**Problem Statement:**  
Find all `UserId`s who logged in for at least **3 consecutive days**.

**T-SQL Query:**
```sql
WITH DistinctLogins AS (
    SELECT DISTINCT UserId, LoginDate FROM dbo.UserLogins
),
GroupedIslands AS (
    SELECT 
        UserId,
        LoginDate,
        DATEADD(DAY, -ROW_NUMBER() OVER (PARTITION BY UserId ORDER BY LoginDate), LoginDate) AS IslandKey
    FROM DistinctLogins
)
SELECT UserId, MIN(LoginDate) AS StreakStart, MAX(LoginDate) AS StreakEnd, COUNT(*) AS StreakDays
FROM GroupedIslands
GROUP BY UserId, IslandKey
HAVING COUNT(*) >= 3;
```

**Expected Output:**
| UserId | StreakStart | StreakEnd | StreakDays |
| :--- | :--- | :--- | :--- |
| 1 | 2025-02-01 | 2025-02-03 | 3 |

**Explanation:**  
Subtracting `ROW_NUMBER()` days from `LoginDate` produces the *exact same constant date* (`IslandKey`) for consecutive dates! Grouping by `(UserId, IslandKey)` identifies each consecutive streak.

---

### Problem 6: Recursive Organization Hierarchy with Level & Path

**Sample Table & Data:**
```sql
CREATE TABLE dbo.OrgChart (
    EmpId INT PRIMARY KEY,
    EmpName NVARCHAR(50),
    ManagerId INT NULL
);

INSERT INTO dbo.OrgChart VALUES
(1, N'CEO', NULL),
(2, N'VP Engineering', 1),
(3, N'Tech Lead', 2),
(4, N'Developer', 3);
```

**Problem Statement:**  
Display the full management hierarchy with each employee's level and path from the CEO.

**T-SQL Query:**
```sql
WITH Hierarchy AS (
    SELECT EmpId, EmpName, ManagerId, 0 AS Level, CAST(EmpName AS NVARCHAR(500)) AS HierarchyPath
    FROM dbo.OrgChart
    WHERE ManagerId IS NULL

    UNION ALL

    SELECT c.EmpId, c.EmpName, c.ManagerId, h.Level + 1,
           CAST(h.HierarchyPath + N' -> ' + c.EmpName AS NVARCHAR(500))
    FROM dbo.OrgChart c
    INNER JOIN Hierarchy h ON c.ManagerId = h.EmpId
)
SELECT EmpId, EmpName, Level, HierarchyPath
FROM Hierarchy
ORDER BY Level, EmpId;
```

**Expected Output:**
| EmpId | EmpName | Level | HierarchyPath |
| :--- | :--- | :--- | :--- |
| 1 | CEO | 0 | CEO |
| 2 | VP Engineering | 1 | CEO -> VP Engineering |
| 3 | Tech Lead | 2 | CEO -> VP Engineering -> Tech Lead |
| 4 | Developer | 3 | CEO -> VP Engineering -> Tech Lead -> Developer |

**Explanation:**  
The anchor and recursive columns must match in data type (`NVARCHAR(500)`). Each recursive step appends the child's name and increments `Level`.

---

### Problem 7: Monthly Sales Pivot (Conditional Aggregation vs `PIVOT`)

**Sample Table & Data:**
```sql
CREATE TABLE dbo.CategorySales (
    Category NVARCHAR(30),
    SaleMonth VARCHAR(3),
    Revenue INT
);

INSERT INTO dbo.CategorySales VALUES
(N'Electronics', 'Jan', 5000), (N'Electronics', 'Feb', 7000),
(N'Clothing',    'Jan', 2000), (N'Clothing',    'Mar', 3500);
```

**Problem Statement:**  
Transform rows into columns showing `Jan`, `Feb`, and `Mar` revenue per `Category`.

**T-SQL Query (Conditional Aggregation — cleaner & more flexible than `PIVOT`):**
```sql
SELECT 
    Category,
    SUM(CASE WHEN SaleMonth = 'Jan' THEN Revenue ELSE 0 END) AS Jan,
    SUM(CASE WHEN SaleMonth = 'Feb' THEN Revenue ELSE 0 END) AS Feb,
    SUM(CASE WHEN SaleMonth = 'Mar' THEN Revenue ELSE 0 END) AS Mar
FROM dbo.CategorySales
GROUP BY Category
ORDER BY Category;
```

**Expected Output:**
| Category | Jan | Feb | Mar |
| :--- | :--- | :--- | :--- |
| Clothing | 2000 | 0 | 3500 |
| Electronics | 5000 | 7000 | 0 |

**Explanation:**  
Conditional aggregation (`SUM(CASE WHEN ...)`) handles `NULL`s as `0` effortlessly and allows multiple aggregate columns in one pass, making it preferred over the rigid `PIVOT` syntax in real-world T-SQL.

---

## Quick Revision Cheat Sheet

- **Logical Query Order:** `FROM` → `ON` → `JOIN` → `WHERE` → `GROUP BY` → `HAVING` → `SELECT` → `DISTINCT` → `ORDER BY` → `TOP/OFFSET`.
- **Keys & Indexes:** 1 Clustered Index per table (sorts data physically); up to 999 Non-Clustered Indexes; use `INCLUDE` to create Covering Indexes and eliminate **Key Lookups**.
- **Fragmentation:** `<5%` ignore; `5–30%` `REORGANIZE`; `>30%` `REBUILD`.
- **Temp Objects:** `#Temp` (stats + indexes + rollback); `@Table` (no rollback, small datasets); `CTE` (inline only, not cached).
- **Rankings:** `ROW_NUMBER()` (1,2,3,4), `RANK()` (1,2,2,4), `DENSE_RANK()` (1,2,2,3).
- **Window Frames:** Always prefer `ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW` over default `RANGE` for running totals.
- **NULL Traps:** `NOT IN` returns 0 rows if any `NULL` exists—use `NOT EXISTS`. `COUNT(*)` counts `NULL`s; `COUNT(col)` ignores `NULL`s. SQL Server `UNIQUE` allows only **one** `NULL`.
- **Isolation & Concurrency:** Default is `READ COMMITTED`. Enable **RCSI** (`READ_COMMITTED_SNAPSHOT ON`) in web apps so readers don't block writers. Never abuse `NOLOCK`.
- **SARGability & Security:** Never wrap indexed columns in functions (`YEAR(Col)`), match `VARCHAR`/`NVARCHAR` types to avoid `CONVERT_IMPLICIT`, avoid `SELECT *`, and always use `sp_executesql` or parameterized EF Core/Dapper queries.
- **Error Handling & SPs:** Always include `SET NOCOUNT ON;`, `SET XACT_ABORT ON;`, `TRY...CATCH`, `THROW;`, and `SCOPE_IDENTITY()`.
