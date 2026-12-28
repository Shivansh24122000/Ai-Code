# Category 6: ADO.NET and Entity Framework Core

> **Target Profile:** .NET Full-Stack Developer (2–3 Years Experience)  
> **Version Baseline:** .NET 9 / .NET 10 (C# 13/14), Entity Framework Core (EF Core) 9/10, Microsoft SQL Server, `Microsoft.Data.SqlClient` (contrasted with legacy .NET Framework, `System.Data.SqlClient`, and Entity Framework 6 / EF6)  
> **Context Note:** Tailored for migrating enterprise systems (such as RSK at MPOnline) from legacy ADO.NET + direct Stored Procedures (SPs) to modern EF Core.

---

## Level 1 – Beginner (Fundamentals, Definitions & Syntax)

---

**Q1. What is ADO.NET, and how does its architecture work?**
**Difficulty:** Beginner
**Priority:** Must Know

**Interview Answer:**
ADO.NET (ActiveX Data Objects for .NET) is .NET's foundational, low-level data access technology that bridges .NET applications and relational databases like SQL Server. Its architecture has two main layers: **Connected components** (Data Providers such as `SqlConnection`, `SqlCommand`, and `SqlDataReader`) for fast, direct database operations, and **Disconnected components** (`DataSet`, `DataTable`, and `SqlDataAdapter`) for working with data in memory without holding an open database connection. In modern .NET 9/10, EF Core and Dapper both sit on top of ADO.NET's `DbConnection` and `DbCommand` abstractions under the hood.

**Detailed Explanation:**
Every ORM (Object-Relational Mapper) in .NET—including EF Core and Dapper—ultimately uses ADO.NET to talk to the database.
ADO.NET relies on **Data Providers**, which are database-specific implementations of standard interfaces (`IDbConnection`, `IDbCommand`, `IDataReader`, `IDataAdapter`):
1. **Managed vs. Unmanaged Providers:**
   - **Managed Providers** (e.g., `Microsoft.Data.SqlClient`, `Npgsql` for PostgreSQL) are written 100% in managed C#/.NET code, running inside the CLR (Common Language Runtime). They offer better performance, cross-platform support, and no COM (Component Object Model) interop overhead.
   - **Unmanaged / Legacy Providers** (e.g., `System.Data.OleDb`, `System.Data.Odbc`) wrap native unmanaged C/C++ drivers (OLE DB / ODBC) through COM interop, adding marshaling overhead and typically restricting deployment to Windows.
2. **Legacy vs. Modern SqlClient:**
   - Legacy .NET Framework used `System.Data.SqlClient` (built into the framework).
   - Modern .NET (.NET 8/9/10) uses the NuGet package **`Microsoft.Data.SqlClient`**, which is actively maintained, cross-platform, and supports modern Azure/SQL Server security features (like Microsoft Entra ID authentication and Always Encrypted).

**Practical Example:**
In a legacy module of RSK, database calls go directly through `SqlConnection` and `SqlCommand` to execute stored procedures. Even after migrating to EF Core, EF Core internally opens a `Microsoft.Data.SqlClient.SqlConnection` and reads results via a `SqlDataReader`.

**Code Example:**
```csharp
using Microsoft.Data.SqlClient;

// Modern .NET uses Microsoft.Data.SqlClient (managed provider)
await using var conn = new SqlConnection(connectionString);
await conn.OpenAsync();
await using var cmd = new SqlCommand("SELECT COUNT(*) FROM dbo.Applications", conn);
int count = (int)(await cmd.ExecuteScalarAsync())!;
```

**Follow-up Questions:**
- *Q: Is ADO.NET deprecated in .NET 9/10?*  
  A: No. ADO.NET is the foundational layer that EF Core and Dapper are built upon. It is still used directly for ultra-low-level or bulk operations (`SqlBulkCopy`).
- *Q: What are the four core objects of an ADO.NET Data Provider?*  
  A: `Connection` (`SqlConnection`), `Command` (`SqlCommand`), `DataReader` (`SqlDataReader`), and `DataAdapter` (`SqlDataAdapter`).

**Common Mistake:**
Thinking EF Core replaces ADO.NET entirely at runtime, or installing the legacy `System.Data.SqlClient` NuGet package in new .NET 9/10 projects instead of `Microsoft.Data.SqlClient`.

---

**Q2. What is `SqlConnection`, how do connection strings work, and why must you wrap it in a `using` statement?**
**Difficulty:** Beginner
**Priority:** Must Know

**Interview Answer:**
`SqlConnection` represents a physical or pooled network session to a SQL Server database. It is configured via a **connection string** containing the server address, database name, authentication method, and pooling or timeout settings. Because `SqlConnection` holds unmanaged network sockets and database session resources, it implements `IDisposable` and `IAsyncDisposable`. Wrapping it in a `using` (or `await using`) block guarantees that `Dispose()`/`Close()` is called even if an exception occurs, returning the connection safely to the connection pool and preventing connection leaks.

**Detailed Explanation:**
A SQL Server connection string is a semicolon-separated key-value string:
- `Server=myServer;Database=RSK_DB;Trusted_Connection=True;TrustServerCertificate=True;` (Windows Authentication)
- `Server=myServer;Database=RSK_DB;User Id=appUser;Password=...;Encrypt=True;` (SQL Authentication)

Note an important breaking change in modern `Microsoft.Data.SqlClient` (v4.0+): **`Encrypt=True` is now the default**. For local development with self-signed certificates, you must explicitly add `TrustServerCertificate=True;` or configure a valid TLS (Transport Layer Security) certificate.

When `using` finishes, `SqlConnection.Dispose()` does not necessarily destroy the TCP (Transmission Control Protocol) socket—if connection pooling is enabled (default), it **clears the state and returns the connection to the pool** for reuse.

**Practical Example:**
In an ASP.NET Core Web API, never store a `SqlConnection` as a `static` or Singleton field. Always create, open, use, and dispose it per request or per unit of work, and store the connection string securely in `appsettings.json` / User Secrets / Azure Key Vault rather than hardcoding it.

**Code Example:**
```csharp
// C# 8+ using declaration: automatically disposed at the end of the method scope
public async Task<string?> GetApplicantNameAsync(int id, string connStr, CancellationToken ct)
{
    await using var connection = new SqlConnection(connStr);
    await connection.OpenAsync(ct);

    await using var command = new SqlCommand(
        "SELECT FullName FROM dbo.Applicants WHERE Id = @Id", connection);
    command.Parameters.Add("@Id", System.Data.SqlDbType.Int).Value = id;

    var result = await command.ExecuteScalarAsync(ct);
    return result as string;
}
```

**Follow-up Questions:**
- *Q: What happens if you call `Close()` vs `Dispose()` on `SqlConnection`?*  
  A: `Close()` returns the connection to the pool, allowing it to be reopened later on the same object. `Dispose()` calls `Close()` and clears the connection string, marking the object for garbage collection.
- *Q: What is the difference between `using` and `await using`?*  
  A: `await using` calls `DisposeAsync()`, which asynchronously cleans up resources without blocking a thread pool thread.

**Common Mistake:**
Calling `connection.Close()` manually at the end of a method without a `try/finally` or `using` block. If an exception is thrown during command execution, `Close()` is skipped and the connection leaks.

---

**Q3. Explain `SqlCommand` and the difference between `ExecuteReader`, `ExecuteNonQuery`, and `ExecuteScalar`.**
**Difficulty:** Beginner
**Priority:** Must Know

**Interview Answer:**
`SqlCommand` represents a T-SQL (Transact-SQL) statement or stored procedure to execute against SQL Server. It provides three primary execution methods depending on what the query returns:
- **`ExecuteReader()`**: Returns a `SqlDataReader` for reading one or more result sets (rows and columns), typically from `SELECT` queries.
- **`ExecuteNonQuery()`**: Executes commands that do not return rows (`INSERT`, `UPDATE`, `DELETE`, DDL statements) and returns an `int` representing the number of rows affected.
- **`ExecuteScalar()`**: Returns the first column of the first row as an `object?`, ideal for aggregate queries (`COUNT(*)`, `SUM()`) or fetching a single generated ID (`SCOPE_IDENTITY()`).

**Detailed Explanation:**
Choosing the right `Execute*` method avoids unnecessary memory allocation and network overhead:
- `ExecuteScalar()` discards any additional rows or columns returned by SQL Server, making it faster and lighter than opening a full `SqlDataReader` for a single value.
- `ExecuteNonQuery()` returns `-1` for DDL (Data Definition Language) statements like `CREATE TABLE` or when `SET NOCOUNT ON` is active inside a stored procedure!

**Code Example:**
```csharp
await using var conn = new SqlConnection(connStr);
await conn.OpenAsync();

// 1. ExecuteScalar: single value
await using var countCmd = new SqlCommand("SELECT COUNT(*) FROM dbo.Orders", conn);
int totalOrders = Convert.ToInt32(await countCmd.ExecuteScalarAsync());

// 2. ExecuteNonQuery: INSERT/UPDATE/DELETE
await using var updateCmd = new SqlCommand(
    "UPDATE dbo.Orders SET Status = @Status WHERE Id = @Id", conn);
updateCmd.Parameters.Add("@Status", SqlDbType.VarChar, 20).Value = "Approved";
updateCmd.Parameters.Add("@Id", SqlDbType.Int).Value = 101;
int rowsAffected = await updateCmd.ExecuteNonQueryAsync();

// 3. ExecuteReader: multiple rows/columns
await using var readCmd = new SqlCommand("SELECT Id, Status FROM dbo.Orders", conn);
await using SqlDataReader reader = await readCmd.ExecuteReaderAsync();
while (await reader.ReadAsync())
{
    Console.WriteLine($"{reader.GetInt32(0)}: {reader.GetString(1)}");
}
```

**Follow-up Questions:**
- *Q: What does `ExecuteNonQuery()` return if a stored procedure has `SET NOCOUNT ON`?*  
  A: It returns `-1` because SQL Server suppresses the `DONE_IN_PROC` row-count messages.
- *Q: What does `ExecuteScalar()` return if the query matches zero rows?*  
  A: It returns `null` (whereas if a row exists and the column value is SQL `NULL`, it returns `DBNull.Value`).

**Common Mistake:**
Casting `ExecuteScalar()` directly to `(int)` when the query might return `null` or `DBNull.Value` (e.g., `SELECT MAX(Amount)` on an empty table), causing a `NullReferenceException` or `InvalidCastException`.

---

**Q4. What is `SqlDataReader`, and why is it described as forward-only, read-only, and connected?**
**Difficulty:** Beginner
**Priority:** Must Know

**Interview Answer:**
`SqlDataReader` is a high-performance, streaming cursor over SQL Server query results. It is **connected** because the underlying `SqlConnection` must stay open while reading; **forward-only** because it reads rows sequentially from first to last without moving backward; and **read-only** because you cannot modify data through it. Because it streams one row at a time into memory rather than loading the entire result set at once, it is the fastest and most memory-efficient way to read large datasets in ADO.NET.

**Detailed Explanation:**
- **Streaming behavior:** `SqlDataReader` reads rows directly from the network buffer as `Read()` / `ReadAsync()` is called. Memory usage remains constant regardless of whether the query returns 10 rows or 1,000,000 rows.
- **Typed Getters:** Using `reader.GetInt32(ordinal)` or `reader.GetString(ordinal)` avoids boxing value types compared to the indexer `reader["ColumnName"]`, which returns `object`. Cache column ordinals via `reader.GetOrdinal("ColumnName")` before the `while` loop for best performance.
- **Handling `DBNull`:** Always check `await reader.IsDBNullAsync(ordinal)` before calling typed getters on nullable columns, otherwise `SqlDataReader` throws `SqlNullValueException`.

**Code Example:**
```csharp
await using var cmd = new SqlCommand("SELECT Id, Remarks FROM dbo.Applications", conn);
await using var reader = await cmd.ExecuteReaderAsync();

int idOrd = reader.GetOrdinal("Id");
int remarksOrd = reader.GetOrdinal("Remarks");

var list = new List<(int Id, string? Remarks)>();
while (await reader.ReadAsync())
{
    int id = reader.GetInt32(idOrd);
    string? remarks = await reader.IsDBNullAsync(remarksOrd)
        ? null
        : reader.GetString(remarksOrd);
    list.Add((id, remarks));
}
```

**Follow-up Questions:**
- *Q: Can a `SqlDataReader` read multiple result sets from a single stored procedure?*  
  A: Yes, by calling `await reader.NextResultAsync()` to advance from the first result set to the next.
- *Q: What does `CommandBehavior.CloseConnection` do when passed to `ExecuteReader`?*  
  A: It automatically closes the `SqlConnection` as soon as the `SqlDataReader` is closed/disposed.

**Common Mistake:**
Returning a `SqlDataReader` from a repository method where the `SqlConnection` was created inside a `using` block—the connection closes as soon as the method returns, and the caller gets `InvalidOperationException: Invalid attempt to call Read when reader is closed`.

---

**Q5. What are `DataSet`, `DataTable`, and `SqlDataAdapter`? How do they enable disconnected architecture?**
**Difficulty:** Beginner
**Priority:** Must Know

**Interview Answer:**
`DataTable` is an in-memory representation of a single database table (rows and columns), and `DataSet` is an in-memory collection of multiple `DataTable`s along with their relationships and constraints. `SqlDataAdapter` acts as the bridge between SQL Server and a `DataSet`/`DataTable`: its `Fill()` method opens the connection, fetches data into memory, and immediately closes the connection—enabling **disconnected architecture**. Its `Update()` method later pushes tracked in-memory row changes back to the database.

**Detailed Explanation:**
In legacy applications (like Windows Forms, ASP.NET Web Forms, or older RSK modules), `SqlDataAdapter` + `DataSet` was widely used because it kept database connections open for the shortest possible time while allowing UI controls (like `GridView`) to bind, sort, filter, and edit data offline.

#### Comparison: Connected vs. Disconnected Architecture

| Feature | Connected Architecture | Disconnected Architecture |
| :--- | :--- | :--- |
| **Core Classes** | `SqlConnection`, `SqlCommand`, `SqlDataReader` | `SqlDataAdapter`, `DataSet`, `DataTable` |
| **Connection State** | Must remain **open** while reading data | Opened briefly by `Fill()`/`Update()`, then **closed** |
| **Memory Usage** | Very low (streams one row at a time) | High (loads entire result set into RAM) |
| **Navigation & Editing** | Forward-only, read-only | Random access, supports editing, sorting, filtering |
| **Best Use Case** | High-throughput web APIs, streaming large data | Legacy desktop/Web Forms data binding, XML/tabular manipulation |

#### Comparison: `SqlDataReader` vs. `DataSet`

| Aspect | `SqlDataReader` | `DataSet` |
| :--- | :--- | :--- |
| **Speed** | Fastest (no object/table overhead) | Slower (allocates rows, columns, metadata) |
| **Multiple Tables** | Sequential via `NextResult()` | All tables accessible simultaneously by name/index |
| **Change Tracking** | None | Built-in (`DataRowState`: Added, Modified, Deleted) |
| **Modern .NET Usage** | Used under the hood by EF Core & Dapper | Rarely used in new APIs; replaced by `List<DTO>` / EF Core |

**Code Example:**
```csharp
var dataTable = new DataTable();
using (var conn = new SqlConnection(connStr))
using (var adapter = new SqlDataAdapter("SELECT Id, Name FROM dbo.Districts", conn))
{
    // Fill opens connection, populates DataTable, and closes connection automatically
    adapter.Fill(dataTable);
}

// Connection is now closed; we can iterate in-memory
foreach (DataRow row in dataTable.Rows)
{
    Console.WriteLine($"{row["Id"]} - {row["Name"]}");
}
```

**Follow-up Questions:**
- *Q: How does `SqlDataAdapter.Update()` know which SQL commands to run for modified rows?*  
  A: It inspects each `DataRow.RowState` (`Added`, `Modified`, `Deleted`) and executes its `InsertCommand`, `UpdateCommand`, or `DeleteCommand` (which can be auto-generated by `SqlCommandBuilder` for single-table queries).
- *Q: Why are `DataSet` and `DataTable` avoided in modern ASP.NET Core APIs?*  
  A: They lack compile-time type safety, consume more memory, serialize poorly to JSON compared to strongly typed DTOs (Data Transfer Objects), and have historical XML deserialization security pitfalls.

**Common Mistake:**
Calling `conn.Open()` manually before `adapter.Fill(ds)` and forgetting to close it—if you leave the connection closed, `SqlDataAdapter.Fill()` opens and closes it automatically; if you open it yourself, `Fill()` leaves it open!

---

**Q6. What is an ORM, what is Object-Relational Impedance Mismatch, and how does EF Core differ from legacy EF6?**
**Difficulty:** Beginner
**Priority:** Must Know

**Interview Answer:**
An **ORM (Object-Relational Mapper)** is a framework that maps C# domain objects (classes and properties) to relational database tables (rows and columns), eliminating repetitive boilerplate ADO.NET mapping code. It bridges the **object-relational impedance mismatch**—the structural differences between OOP (Object-Oriented Programming) concepts like inheritance, object graphs, and references versus relational concepts like tables, foreign keys, and scalar types. **EF Core** is a complete, lightweight, cross-platform rewrite of legacy **Entity Framework 6 (EF6)**, built for modern .NET with far better performance, LINQ translation, and features like batching and `ExecuteUpdate`.

**Detailed Explanation:**
**Impedance Mismatch Examples:**
- **Granularity:** A `Customer` class may contain an `Address` value object, while the database stores both in one `Customers` table (solved via EF Core Owned Types / Complex Types).
- **Inheritance:** C# supports `Employee : Person`, whereas SQL tables don't have native inheritance (solved via TPH — Table-Per-Hierarchy, TPT — Table-Per-Type, or TPC — Table-Per-Concrete-Type).
- **Identity & Associations:** C# uses object references (`order.Customer`); SQL uses foreign key IDs (`CustomerId`).

**EF6 (Legacy .NET Framework) vs. EF Core (Modern .NET 9/10):**
- **Platform:** EF6 is tied to Windows/.NET Framework (with limited .NET Core 3+ support via EF 6.3+); EF Core is cross-platform (Windows, Linux, macOS, Docker).
- **Architecture:** EF6 used EDMX (XML-based designer files) and `ObjectContext`; EF Core is Code/Fluent-API-first, modular, and DI-friendly.
- **Performance:** EF Core supports automatic SQL command batching, `DbContext` pooling, compiled queries, `AsNoTrackingWithIdentityResolution`, and bulk `ExecuteUpdateAsync`/`ExecuteDeleteAsync`.

**Follow-up Questions:**
- *Q: Does EF Core support EDMX visual designers?*  
  A: No. EF Core removed EDMX; Database First in EF Core generates C# entity classes and `DbContext` via `Scaffold-DbContext`.
- *Q: What is a POCO?*  
  A: Plain Old CLR Object—a simple C# class without framework base classes or persistence attributes, which EF Core supports cleanly.

**Common Mistake:**
Assuming EF Core is just a minor version upgrade of EF6. Many EF6 features (like automatic lazy loading without configuration, EDMX, or `EntityFunctions`) work completely differently or were redesigned in EF Core.

---

**Q7. What are `DbContext` and `DbSet<T>` in EF Core, and why is `DbContext` registered as `Scoped`?**
**Difficulty:** Beginner
**Priority:** Must Know

**Interview Answer:**
`DbContext` is the primary class in EF Core that represents a session with the database, combining the **Unit of Work** and **Repository** patterns. It manages database connections, tracks entity changes, and executes queries/saves via `SaveChanges()`. `DbSet<T>` represents a queryable collection of a specific entity type mapped to a database table or view. In ASP.NET Core, `DbContext` is registered as **Scoped** (one instance per HTTP request) because it is **not thread-safe** and holds an internal Change Tracker whose state should not leak across different users' requests.

**Detailed Explanation:**
- **Why not Singleton?** `DbContext` is stateful (its Change Tracker caches every tracked entity) and not thread-safe. Concurrent HTTP requests sharing a Singleton `DbContext` would corrupt state and throw `InvalidOperationException`.
- **Why not Transient?** If a single HTTP request injects `DbContext` into a Controller and two Services, `Scoped` ensures all three share the **same** `DbContext` instance—so they participate in the same Unit of Work and `SaveChangesAsync()` commits everything atomically.

**Code Example:**
```csharp
public class AppDbContext : DbContext
{
    public AppDbContext(DbContextOptions<AppDbContext> options) : base(options) { }

    public DbSet<Application> Applications => Set<Application>();
    public DbSet<Applicant> Applicants => Set<Applicant>();
}

// Program.cs registration (Scoped by default)
builder.Services.AddDbContext<AppDbContext>(options =>
    options.UseSqlServer(builder.Configuration.GetConnectionString("DefaultConnection")));
```

**Follow-up Questions:**
- *Q: What if you need a `DbContext` inside a `BackgroundService` (which is a Singleton)?*  
  A: Inject `IServiceScopeFactory` and create a manual `using var scope = _scopeFactory.CreateScope()` per iteration, or use `IDbContextFactory<AppDbContext>`.
- *Q: Can you query a table without adding a `DbSet<T>` property to `DbContext`?*  
  A: Yes, using `context.Set<MyEntity>()` as long as `MyEntity` is configured in `OnModelCreating`.

**Common Mistake:**
Injecting `AppDbContext` directly into a Singleton service, which triggers ASP.NET Core's scope validation error at startup (`Cannot consume scoped service from singleton`).

---

## Level 2 – Intermediate (Internal Working, Practical Implementation & Comparisons)

---

**Q8. How do parameterized queries prevent SQL injection, and why is `Parameters.AddWithValue()` dangerous compared to `Parameters.Add()`?**
**Difficulty:** Intermediate
**Priority:** Must Know

**Interview Answer:**
Parameterized queries separate SQL code from user-supplied data. Instead of concatenating strings, SQL Server receives a parameterized command (e.g., `WHERE Email = @Email`) and treats the parameter value strictly as literal data, never as executable SQL—completely preventing SQL injection. However, using `cmd.Parameters.AddWithValue("@Email", email)` is a major performance anti-pattern because ADO.NET **infers** the SQL data type and size from the C# value. For strings, this causes SQL Server to generate a separate execution plan for every string length (plan cache bloat) or pass `NVARCHAR` against a `VARCHAR` column, preventing index usage.

**Detailed Explanation:**
Why `AddWithValue` hurts SQL Server performance:
1. **Type Mismatch & Index Scans:** In C#, `string` is Unicode. `AddWithValue("@Code", "RSK01")` sends it as `NVARCHAR(5)`. If the SQL column `Code` is `VARCHAR(20)`, SQL Server must perform an implicit conversion (`CONVERT_IMPLICIT`) on every row in the table, turning a fast **Index Seek** into a slow **Index Scan**.
2. **Plan Cache Bloat:** `AddWithValue` sets parameter size to the exact length of the input string (`NVARCHAR(5)` vs `NVARCHAR(12)`), forcing SQL Server to compile and cache different execution plans for different input lengths.
3. **Explicit `Add()`:** Using `cmd.Parameters.Add("@Code", SqlDbType.VarChar, 20).Value = code;` locks the exact SQL type and size, ensuring consistent execution plans and proper index seeks.

**Practical Example:**
In an RSK search endpoint querying by Citizen ID (`VARCHAR(15)`), switching from `AddWithValue` to `Add("@CitizenId", SqlDbType.VarChar, 15)` can eliminate full table scans on millions of rows.

**Code Example:**
```csharp
// BAD: SQL Injection risk
var badCmd = new SqlCommand($"SELECT * FROM Users WHERE Email = '{email}'", conn);

// RISKY FOR PERFORMANCE: AddWithValue infers NVARCHAR(email.Length)
var slowCmd = new SqlCommand("SELECT * FROM Users WHERE Email = @Email", conn);
slowCmd.Parameters.AddWithValue("@Email", email);

// BEST PRACTICE: Explicit SqlDbType and size
var goodCmd = new SqlCommand("SELECT * FROM Users WHERE Email = @Email", conn);
goodCmd.Parameters.Add("@Email", SqlDbType.VarChar, 100).Value = email;
```

**Follow-up Questions:**
- *Q: Does EF Core suffer from the `AddWithValue` problem?*  
  A: No, when columns have configured max lengths (e.g., `.HasMaxLength(100)` and `.IsUnicode(false)`), EF Core generates properly typed and sized parameters. Without `HasMaxLength`, EF Core defaults to `NVARCHAR(4000)` or `NVARCHAR(MAX)` depending on the query.
- *Q: Can a stored procedure still be vulnerable to SQL injection?*  
  A: Yes, if the stored procedure internally concatenates parameters into dynamic SQL and executes it via `EXEC(@sql)` instead of `sp_executesql` with parameters.

**Common Mistake:**
Thinking `AddWithValue` is "safe enough" because it prevents SQL injection, while ignoring the severe index-scan and plan-cache issues it causes in production SQL Server.

---

**Q9. How do you execute a Stored Procedure in ADO.NET with Input, Output, and Return Value parameters?**
**Difficulty:** Intermediate
**Priority:** Must Know

**Interview Answer:**
To execute a stored procedure in ADO.NET, set `cmd.CommandType = CommandType.StoredProcedure` and set `cmd.CommandText` to the procedure name. Input parameters use the default `ParameterDirection.Input`, while output parameters set `Direction = ParameterDirection.Output` (and must specify `Size` for variable-length types like `VarChar`). Return values use `ParameterDirection.ReturnValue`. Crucially, if the stored procedure also returns a `SqlDataReader`, output and return parameters are **only populated after the `SqlDataReader` is closed or disposed**.

**Detailed Explanation:**
SQL Server sends `OUTPUT` parameter values and the `RETURN` status code at the very end of the TDS (Tabular Data Stream) response—after all result rows. Therefore, attempting to read `outParam.Value` before finishing and closing the `SqlDataReader` will return `null` or `DBNull.Value`.

**Code Example:**
```csharp
await using var conn = new SqlConnection(connStr);
await conn.OpenAsync();

await using var cmd = new SqlCommand("dbo.usp_CreateApplication", conn);
cmd.CommandType = CommandType.StoredProcedure;

// Input parameter
cmd.Parameters.Add("@ApplicantName", SqlDbType.NVarChar, 100).Value = "Shivansh";

// Output parameter
var outIdParam = new SqlParameter("@NewAppId", SqlDbType.Int)
{
    Direction = ParameterDirection.Output
};
cmd.Parameters.Add(outIdParam);

// Return value parameter
var returnParam = new SqlParameter
{
    Direction = ParameterDirection.ReturnValue
};
cmd.Parameters.Add(returnParam);

await cmd.ExecuteNonQueryAsync();

int newAppId = (int)outIdParam.Value;
int statusCode = (int)returnParam.Value;
```

**Follow-up Questions:**
- *Q: How do you pass a list of IDs to a stored procedure in ADO.NET?*  
  A: Use a Table-Valued Parameter (TVP) by creating a SQL `TYPE ... AS TABLE`, passing a `DataTable` or `SqlDataRecord` list with `SqlDbType.Structured` and `TypeName = "dbo.IntListType"`.
- *Q: How do you call a stored procedure with Output parameters in EF Core?*  
  A: Use `context.Database.ExecuteSqlRawAsync("EXEC dbo.usp_CreateApplication @ApplicantName, @NewAppId OUT", nameParam, outIdParam)` with `SqlParameter`.

**Common Mistake:**
Forgetting to specify `Size` on an `Output` string parameter (`SqlDbType.VarChar`), which causes `InvalidOperationException: String[1]: the Size property has an invalid size of 0`.

---

**Q10. How do database transactions work in ADO.NET (`SqlTransaction` vs `TransactionScope`)?**
**Difficulty:** Intermediate
**Priority:** Must Know

**Interview Answer:**
A database transaction groups multiple SQL operations into a single ACID (Atomicity, Consistency, Isolation, Durability) unit—either all succeed (`Commit`) or all fail (`Rollback`). In ADO.NET, **`SqlTransaction`** is a lightweight, connection-level local transaction started via `conn.BeginTransaction()`, where every `SqlCommand` must explicitly attach `cmd.Transaction = tx`. **`TransactionScope`** (from `System.Transactions`) is an ambient transaction model that automatically enlists any connections opened inside its `using` block, supports distributed transactions across multiple databases, and commits only when `scope.Complete()` is called.

**Detailed Explanation:**
- **When to use `SqlTransaction`:** Single database, single connection. Lowest overhead, explicit control, async-friendly (`BeginTransactionAsync`, `CommitAsync`, `RollbackAsync`).
- **When to use `TransactionScope`:** Coordinating across multiple `DbContext` instances, ADO.NET + EF Core together, or multiple databases. Note that `TransactionScope` in async methods requires `TransactionScopeAsyncFlowOption.Enabled`, otherwise ambient transaction flow breaks across `await` boundaries! Also, opening two different connections inside a `TransactionScope` can escalate to MSDTC (Microsoft Distributed Transaction Coordinator), which is Windows-focused.

**Code Example:**
```csharp
await using var conn = new SqlConnection(connStr);
await conn.OpenAsync();
await using var tx = (SqlTransaction)await conn.BeginTransactionAsync();

try
{
    await using var cmd1 = new SqlCommand("UPDATE Accounts SET Balance -= 500 WHERE Id = 1", conn, tx);
    await cmd1.ExecuteNonQueryAsync();

    await using var cmd2 = new SqlCommand("UPDATE Accounts SET Balance += 500 WHERE Id = 2", conn, tx);
    await cmd2.ExecuteNonQueryAsync();

    await tx.CommitAsync();
}
catch
{
    await tx.RollbackAsync();
    throw;
}
```

**Follow-up Questions:**
- *Q: Does EF Core `SaveChangesAsync()` automatically use a transaction?*  
  A: Yes. `SaveChangesAsync()` wraps all generated `INSERT`/`UPDATE`/`DELETE` statements in an implicit transaction. For multiple `SaveChangesAsync()` calls, use `await using var tx = await context.Database.BeginTransactionAsync()`.
- *Q: What happens if you forget to call `scope.Complete()` in `TransactionScope`?*  
  A: When `Dispose()` runs at the end of the `using` block, `TransactionScope` automatically rolls back the transaction.

**Common Mistake:**
Using `new TransactionScope()` in an `async` method without `TransactionScopeAsyncFlowOption.Enabled`, which causes `InvalidOperationException` when `await` resumes on a different thread.

---

**Q11. Compare Code First vs Database First (`Scaffold-DbContext`) in EF Core. Which approach fits migrating a legacy ADO.NET database like RSK?**
**Difficulty:** Intermediate
**Priority:** Must Know

**Interview Answer:**
In **Code First**, you write C# entity classes and `DbContext` configuration (Data Annotations or Fluent API) first, and EF Core generates the database schema via Migrations. In **Database First**, the database already exists, and you reverse-engineer it using `Scaffold-DbContext` (or `dotnet ef dbcontext scaffold`) to generate C# entities and `DbContext`. When migrating an existing enterprise ADO.NET system like RSK where the SQL Server schema, tables, and stored procedures already exist in production, **Database First** is the ideal starting point—often followed by transitioning to Code First migrations once the baseline is established.

**Detailed Explanation:**
- **Code First:** Best for greenfield projects. Full control over domain models, clean Git version history of schema changes via Migrations.
- **Database First (`Scaffold-DbContext`):** Best for brownfield/legacy databases. You can scaffold specific tables (`-Tables Applicants,Orders`) to migrate incrementally module-by-module rather than scaffolding 200 tables at once.
- **Hybrid Strategy for Legacy Migration:** Scaffold the existing tables into EF Core, remove the connection string from `OnConfiguring` (moving it to DI), and optionally create an initial migration with empty `Up()`/`Down()` for the baseline so future schema changes can use EF Core Migrations.

**Code Example:**
```powershell
# .NET CLI: Scaffold only specific tables using Fluent API
dotnet ef dbcontext scaffold "Name=ConnectionStrings:DefaultConnection" Microsoft.EntityFrameworkCore.SqlServer `
  --output-dir Models `
  --context-dir Data `
  --context RskDbContext `
  --table Applications --table Applicants `
  --no-onconfiguring
```

**Follow-up Questions:**
- *Q: What happens if you re-run `Scaffold-DbContext --force` after manually editing generated entity classes?*  
  A: Your manual edits will be overwritten. To avoid this, scaffold into `partial` classes and put custom properties/methods in separate partial files.
- *Q: Does `Scaffold-DbContext` scaffold Stored Procedures?*  
  A: No, out of the box EF Core only scaffolds tables and views. Tools like **EF Core Power Tools** can reverse-engineer stored procedures into C# methods.

**Common Mistake:**
Leaving the hardcoded connection string inside `OnConfiguring` generated by `Scaffold-DbContext`, instead of passing `--no-onconfiguring` and configuring it via `Program.cs` / `appsettings.json`.

---

**Q12. How do EF Core Migrations work (`Add-Migration`, `Update-Database`), and how do you safely deploy migrations to production?**
**Difficulty:** Intermediate
**Priority:** Must Know

**Interview Answer:**
EF Core Migrations track incremental schema changes by comparing your current C# `DbContext` model against a generated `ModelSnapshot` file. `Add-Migration <Name>` creates a C# migration class with `Up()` (apply) and `Down()` (rollback) methods, while `Update-Database` executes pending migrations and records them in the `__EFMigrationsHistory` table. In production, you should **never** call `context.Database.Migrate()` at app startup in multi-instance environments or run `Update-Database` directly from a developer machine; instead, generate **idempotent SQL scripts** (`dotnet ef migrations script --idempotent`) and review/apply them in your CI/CD pipeline.

**Detailed Explanation:**
Why startup `Database.Migrate()` is dangerous in production:
1. **Concurrency Race Conditions:** If 3 Kubernetes pods or IIS instances start simultaneously, they may race to apply the same migration.
2. **Least Privilege:** The application's runtime SQL user should only have `SELECT/INSERT/UPDATE/DELETE/EXEC` permissions—not `DDL` permissions (`ALTER TABLE`, `DROP TABLE`).
3. **Idempotent Scripts:** `--idempotent` wraps every migration's SQL inside `IF NOT EXISTS (SELECT * FROM __EFMigrationsHistory WHERE MigrationId = '...')`, making the script safe to run multiple times against any environment regardless of its current version.

**Code Example:**
```powershell
# 1. Create a migration
dotnet ef migrations add AddApplicationStatusIndex

# 2. Apply locally
dotnet ef database update

# 3. Generate idempotent SQL script for CI/CD production deployment
dotnet ef migrations script --idempotent --output ./artifacts/migrate.sql
```

**Follow-up Questions:**
- *Q: How does EF Core know which migrations have already been applied?*  
  A: It queries the `__EFMigrationsHistory` table in the target database.
- *Q: What are EF Core Migration Bundles (`dotnet ef migrations bundle`)?*  
  A: A self-contained executable generated by the EF Core CLI that runs migrations in CI/CD pipelines without needing the .NET SDK or source code on the deployment agent.

**Common Mistake:**
Manually deleting a migration file from the `Migrations/` folder without running `dotnet ef migrations remove`, which leaves `ModelSnapshot.cs` out of sync with the remaining migrations.

---

**Q13. How does EF Core Change Tracking work? Explain `EntityState` and `SaveChanges()`.**
**Difficulty:** Intermediate
**Priority:** Must Know

**Interview Answer:**
EF Core's `ChangeTracker` maintains a snapshot of every tracked entity's original property values when it is loaded from the database. Each entity has an `EntityState`: `Unchanged`, `Added`, `Modified`, `Deleted`, or `Detached`. When `SaveChanges()` or `SaveChangesAsync()` is called, EF Core runs `DetectChanges()`, compares current property values against the original snapshot, generates minimal SQL (`INSERT`, `UPDATE` for only the changed columns, or `DELETE`), executes them inside a transaction, and resets states to `Unchanged` (or `Detached` for deleted entities).

**Detailed Explanation:**
The 5 `EntityState` values:
1. **`Unchanged`**: Loaded by a tracking query; no properties modified.
2. **`Added`**: Added via `DbSet.Add()`; `SaveChanges()` generates an `INSERT`.
3. **`Modified`**: At least one property changed (or marked via `Entry(e).State = EntityState.Modified`); `SaveChanges()` generates an `UPDATE`.
4. **`Deleted`**: Marked via `DbSet.Remove()`; `SaveChanges()` generates a `DELETE`.
5. **`Detached`**: Not tracked by the `DbContext` (e.g., created with `new`, or loaded with `.AsNoTracking()`).

**Code Example:**
```csharp
var app = await context.Applications.FindAsync(42); // State: Unchanged
if (app is not null)
{
    app.Status = "Verified"; // DetectChanges() marks Status as Modified -> State: Modified
    // Generates: UPDATE Applications SET Status = @p0 WHERE Id = @p1 (only Status!)
    await context.SaveChangesAsync();
}
```

**Follow-up Questions:**
- *Q: How do you update a single column on a detached entity without querying it first?*  
  A: Attach it (`context.Attach(entity)`), mark only that property as modified (`context.Entry(entity).Property(x => x.Status).IsModified = true`), and call `SaveChangesAsync()`—or use `ExecuteUpdateAsync()` in EF Core 7+.
- *Q: What does `ChangeTracker.Clear()` do?*  
  A: It detaches all currently tracked entities from the `DbContext`, freeing memory during batch processing loops.

**Common Mistake:**
Expecting `SaveChangesAsync()` to persist changes on an entity fetched with `.AsNoTracking()`, which does nothing because the entity is `Detached`.

---

**Q14. Explain the three loading strategies in EF Core: Eager, Explicit, and Lazy Loading.**
**Difficulty:** Intermediate
**Priority:** Must Know

**Interview Answer:**
EF Core supports three ways to load related navigation properties:
- **Eager Loading** (`Include` / `ThenInclude`): Loads related entities upfront in the same query using SQL `JOIN`s (or split queries). Best default when you know you need the related data.
- **Explicit Loading** (`Entry(entity).Collection(...).LoadAsync()`): Loads related data on demand in a separate query after the parent entity is already loaded. Useful when related data is only needed conditionally.
- **Lazy Loading**: Automatically queries the database when a navigation property is first accessed in code (requires `Microsoft.EntityFrameworkCore.Proxies` and `virtual` navigation properties, or `ILazyLoader`). It is generally discouraged in Web APIs because it easily causes N+1 queries and serialization surprises.

#### Comparison: Eager vs. Explicit vs. Lazy Loading

| Feature | Eager Loading | Explicit Loading | Lazy Loading |
| :--- | :--- | :--- | :--- |
| **Syntax** | `.Include(x => x.Items)` | `context.Entry(x).Collection(p => p.Items).LoadAsync()` | `public virtual ICollection<Item> Items { get; set; }` |
| **When Data Loads** | Upfront with the main query | Manually when `.LoadAsync()` is called | Implicitly on first property access |
| **DB Round-Trips** | 1 (or 1 per collection with `AsSplitQuery`) | 1 extra per explicit `.LoadAsync()` | 1 extra per parent row (high N+1 risk) |
| **Works with `AsNoTracking()`** | Yes | No (entity must be tracked) | No (requires tracked proxy + open `DbContext`) |
| **Web API Suitability** | **High** (predictable, explicit) | **Medium** (good for conditional loading) | **Low** (hidden queries, JSON serializer traps) |

**Code Example:**
```csharp
// 1. Eager Loading
var orders = await context.Orders
    .Include(o => o.Customer)
    .Include(o => o.Items)
        .ThenInclude(i => i.Product)
    .ToListAsync();

// 2. Explicit Loading (with optional filtering)
var order = await context.Orders.FindAsync(10);
if (order is not null && includeItems)
{
    await context.Entry(order)
        .Collection(o => o.Items)
        .Query()
        .Where(i => i.Quantity > 0)
        .LoadAsync();
}
```

**Follow-up Questions:**
- *Q: How do you filter an `.Include()` collection in EF Core?*  
  A: Filtered Include is supported natively: `.Include(o => o.Items.Where(i => !i.IsCancelled))`.
- *Q: Why is Lazy Loading dangerous with `System.Text.Json` serialization?*  
  A: Returning an entity from a Controller causes the JSON serializer to access every navigation property, triggering dozens of synchronous database queries—and potentially throwing `ObjectDisposedException` if `DbContext` was already disposed, or infinite loops on circular references.

**Common Mistake:**
Using `.Include()` when you only need 2 columns from a related table—using `.Select(...)` projection instead avoids `Include` overhead and fetches only the required columns.

---

**Q15. How does LINQ to Entities translate C# queries into SQL using Expression Trees?**
**Difficulty:** Intermediate
**Priority:** Frequently Asked

**Interview Answer:**
When you write a LINQ query against a `DbSet<T>`, the C# compiler does **not** compile your lambda expressions (like `x => x.Status == "Pending"`) into executable IL (Intermediate Language) delegates (`Func<T, bool>`). Instead, because `DbSet<T>` implements `IQueryable<T>`, the compiler builds an **Expression Tree** (`Expression<Func<T, bool>>`)—an in-memory data structure representing the code's syntax. EF Core's query provider inspects this Expression Tree at runtime, translates the nodes into a SQL AST (Abstract Syntax Tree), generates parameterized T-SQL, and caches the compiled query plan.

**Detailed Explanation:**
- `Func<T, bool>` is compiled executable code (opaque to EF Core).
- `Expression<Func<T, bool>>` is inspectable metadata (binary operators, member access, method calls like `.StartsWith()`, `.Contains()`).
- **Deferred Execution:** Building the `IQueryable` chain (`.Where().OrderBy().Take()`) only builds the Expression Tree. No SQL is sent to SQL Server until you **materialize** the query (`ToListAsync()`, `FirstOrDefaultAsync()`, `CountAsync()`, `foreach`).

**Code Example:**
```csharp
// No SQL executed yet — only Expression Tree construction
IQueryable<Application> query = context.Applications
    .Where(a => a.DistrictId == 5 && a.SubmittedOn >= cutoffDate)
    .OrderByDescending(a => a.SubmittedOn);

// SQL is generated and executed here (parameterized T-SQL)
var results = await query.Take(20).ToListAsync();
```

**Follow-up Questions:**
- *Q: Does EF Core re-parse the Expression Tree every time the same LINQ query runs?*  
  A: EF Core caches the translated SQL in its internal memory cache keyed by the expression tree structure, though parameter values are substituted cleanly.
- *Q: What happens if you pass a `Func<Application, bool>` variable to `.Where()` on a `DbSet`?*  
  A: It binds to `Enumerable.Where`, switching to `IEnumerable<T>` and pulling the **entire table** into memory before filtering!

**Common Mistake:**
Calling `.ToList()` too early in a repository method and then applying `.Where()` or `.Take()` in the service layer—forcing SQL Server to send all rows over the network.

---

**Q16. What is the difference between `IQueryable<T>` and `IEnumerable<T>` in EF Core, and how does client-side vs server-side evaluation work?**
**Difficulty:** Intermediate
**Priority:** Must Know

**Interview Answer:**
`IEnumerable<T>` executes LINQ operations **in-memory (client-side)** using `Func<T, bool>` delegates, while `IQueryable<T>` builds **Expression Trees** that EF Core translates into SQL for **server-side execution** on the database. In EF Core 3.0+, automatic client-side evaluation of untranslatable `Where`/`OrderBy` clauses was removed: if EF Core cannot translate a filter into SQL, it throws an `InvalidOperationException` at runtime rather than silently pulling the whole table into RAM. Client evaluation is only allowed in the final top-level `.Select()` projection.

#### Comparison: `IQueryable<T>` vs. `IEnumerable<T>`

| Aspect | `IQueryable<T>` | `IEnumerable<T>` |
| :--- | :--- | :--- |
| **Namespace** | `System.Linq` (inherits `IEnumerable<T>`) | `System.Collections.Generic` |
| **Lambda Type** | `Expression<Func<T, bool>>` | `Func<T, bool>` |
| **Execution Location** | **Server-side** (translated to SQL) | **Client-side** (in .NET application memory) |
| **Filtering & Paging** | `WHERE`, `OFFSET/FETCH` run in SQL | Pulls all rows first, then filters in RAM |
| **Custom C# Methods** | Not allowed in `Where` (unless mapped via `DbFunction`) | Allowed freely |
| **Best Used For** | Building database queries before materialization | Iterating already-fetched in-memory collections |

**Code Example:**
```csharp
// SERVER-SIDE (IQueryable): SQL runs SELECT TOP(10) ... WHERE Status = 'Active'
var active = await context.Applications
    .Where(a => a.Status == "Active")
    .Take(10)
    .ToListAsync();

// CLIENT-SIDE TRAP (IEnumerable): Pulls ALL rows from DB into memory, then takes 10!
IEnumerable<Application> allApps = context.Applications;
var slowActive = allApps
    .Where(a => a.Status == "Active")
    .Take(10)
    .ToList();
```

**Follow-up Questions:**
- *Q: Should repository methods return `IQueryable<T>`?*  
  A: Opinions vary: returning `IQueryable<T>` allows flexible composing (paging, projections) in services, but leaks EF Core/ORM concerns outside the data layer. Returning `Task<List<TDto>>` or using the Specification pattern keeps boundaries clean.
- *Q: How do you explicitly switch from `IQueryable` to `IEnumerable` when you intentionally want client-side evaluation?*  
  A: Call `.AsEnumerable()` after server-side filtering has narrowed down the dataset.

**Common Mistake:**
Assigning a `DbSet<T>` to an `IEnumerable<T>` variable or returning `IEnumerable<T>` from a helper method, unknowingly disabling SQL translation for all subsequent `.Where()` and `.Skip()/.Take()` calls.

---

## Level 3 – Experienced (2–3 Years: Real-World Scenarios, Performance & Architecture)

---

**Q17. How does Connection Pooling work in ADO.NET and EF Core, what do `Min Pool Size` and `Max Pool Size` do, and how do you diagnose and fix connection leaks?**
**Difficulty:** Experienced (2–3 Years)
**Priority:** Must Know

**Interview Answer:**
Opening a physical TCP connection and authenticating with SQL Server is expensive. **Connection Pooling** solves this by maintaining a pool of open physical connections per unique connection string. When you call `SqlConnection.Close()` or `Dispose()`, the physical connection is not closed—it is reset (`sp_reset_connection`) and returned to the pool for reuse. `Min Pool Size` (default `0`) pre-warms a minimum number of connections, while `Max Pool Size` (default `100`) caps concurrent connections. A **connection leak** happens when connections are opened and never disposed, eventually exhausting `Max Pool Size` and causing `InvalidOperationException: Timeout expired. The timeout period elapsed prior to obtaining a connection from the pool.`

**Detailed Explanation:**
- **Pool Key:** Pools are partitioned by exact connection string (including credentials). Changing even whitespace or `Application Name` creates a separate pool.
- **Symptoms of a Leak:** The app works fine under light load, then suddenly throws pool-exhaustion timeouts under moderate traffic.
- **Diagnosing Leaks:**
  1. Check SQL Server via `sys.dm_exec_sessions` / `sp_who2` for hundreds of `sleeping` connections from your app.
  2. Monitor `.NET Data Provider for SqlServer` counters (`NumberOfActiveConnectionPools`, `NumberOfPooledConnections`) via `dotnet-counters`.
  3. Audit code for `SqlConnection` or `SqlDataReader` without `using` blocks, or `async void` methods swallowing disposal.

**Practical Example:**
In an ADO.NET codebase like RSK, a helper method returning a `SqlDataReader` without `CommandBehavior.CloseConnection` (or an unclosed `SqlConnection` on an exception path) is the #1 cause of pool exhaustion during peak application submission windows.

**Code Example:**
```csharp
// Connection string tuning example
// Max Pool Size=200 for high-concurrency APIs; Min Pool Size=10 to avoid cold-start latency
var connStr = "Server=prod-sql;Database=RSK_DB;Integrated Security=True;" +
              "Min Pool Size=10;Max Pool Size=200;Connect Timeout=15;Pooling=True;";
```

**Follow-up Questions:**
- *Q: Does EF Core have its own connection pool separate from ADO.NET?*  
  A: No. EF Core uses `Microsoft.Data.SqlClient`'s ADO.NET connection pool automatically. (`AddDbContextPool` pools `DbContext` instances, not SQL connections.)
- *Q: What does `SqlConnection.ClearAllPools()` do?*  
  A: It empties all connection pools in the AppDomain (useful only in rare failover/diagnostic scenarios).

**Common Mistake:**
Increasing `Max Pool Size` from `100` to `1000` to "fix" pool exhaustion timeouts instead of fixing the underlying un-disposed `SqlConnection` leak or slow, long-running queries holding connections open.

---

**Q18. What is `AsNoTracking()`, when should you use it, and when do you need `AsNoTrackingWithIdentityResolution()`?**
**Difficulty:** Experienced (2–3 Years)
**Priority:** Must Know

**Interview Answer:**
By default, EF Core tracks every entity returned by a query in the `ChangeTracker` so it can detect modifications for `SaveChanges()`. For **read-only queries** (like `GET` API endpoints), this tracking overhead wastes CPU and memory. Adding `.AsNoTracking()` disables change tracking, making read queries significantly faster and lighter. However, if a no-tracking query joins related data (e.g., 50 `Order`s sharing the same `Customer`), `AsNoTracking()` creates 50 duplicate `Customer` objects in memory. **`.AsNoTrackingWithIdentityResolution()`** solves this by using a temporary lookup table during materialization so all 50 `Order`s point to the single `Customer` instance—without adding them to the `ChangeTracker`.

**Detailed Explanation:**
- **Global Configuration:** For read-heavy APIs or CQRS (Command Query Responsibility Segregation) query handlers, you can set `optionsBuilder.UseQueryTrackingBehavior(QueryTrackingBehavior.NoTracking)` globally and opt into tracking with `.AsTracking()` only on write endpoints.
- **Note on Projections:** If your query uses `.Select(x => new OrderDto { ... })` without returning entity types, EF Core **never** tracks the DTOs anyway—so `AsNoTracking()` is redundant on pure DTO projections.

**Code Example:**
```csharp
// Read-only list endpoint: fast, zero ChangeTracker overhead
var apps = await context.Applications
    .AsNoTracking()
    .Where(a => a.Status == "Submitted")
    .ToListAsync(ct);

// Read-only with shared parent navigation: avoids duplicate Customer instances
var orders = await context.Orders
    .AsNoTrackingWithIdentityResolution()
    .Include(o => o.Customer)
    .ToListAsync(ct);
```

**Follow-up Questions:**
- *Q: Can you call `context.Update(entity)` on an entity loaded with `AsNoTracking()`?*  
  A: Yes, `Update()` attaches the entity and marks all properties as `Modified`, though it will generate an `UPDATE` for every column rather than just the changed ones.
- *Q: Does `AsNoTracking()` affect `FindAsync()`?*  
  A: `FindAsync()` always checks the `ChangeTracker` first and tracks the returned entity; it cannot be combined with `AsNoTracking()`.

**Common Mistake:**
Using `AsNoTracking()` on a query whose entities you intend to modify and persist via `SaveChangesAsync()`, resulting in silent no-ops where no SQL `UPDATE` is executed.

---

**Q19. What is the N+1 query problem in EF Core, how does it happen, and how do you detect and fix it?**
**Difficulty:** Experienced (2–3 Years)
**Priority:** Must Know

**Interview Answer:**
The **N+1 query problem** occurs when an application executes **1 query** to fetch a list of `N` parent records, and then executes **`N` additional queries** inside a loop (or during JSON serialization) to fetch related child records for each parent. It typically happens due to **Lazy Loading**, or calling `FirstOrDefaultAsync` / `LoadAsync` inside a `foreach` loop. You detect it by inspecting EF Core SQL logs, SQL Server Profiler, or tools like MiniProfiler, and you fix it using **Eager Loading (`.Include()`)** or **Projections (`.Select()`)** to fetch all required data in a single round-trip.

**Practical Example:**
Suppose an RSK dashboard loads 500 `Applications` and accesses `app.Applicant.FullName` in a loop with Lazy Loading enabled. Instead of 1 SQL query, EF Core fires **501 separate SQL queries**, causing severe network latency and database CPU spikes.

**Code Example:**
```csharp
// BAD: N+1 Queries (1 query for orders + N queries inside loop)
var orders = await context.Orders.ToListAsync();
foreach (var order in orders)
{
    // If lazy loading is on, or querying DB inside loop:
    var count = await context.OrderItems.CountAsync(i => i.OrderId == order.Id);
}

// GOOD: Single SQL query using Projection (.Select)
var orderSummaries = await context.Orders
    .Select(o => new
    {
        o.Id,
        CustomerName = o.Customer.Name,
        ItemCount = o.Items.Count
    })
    .ToListAsync();
```

**Follow-up Questions:**
- *Q: How do you log EF Core's generated SQL in development to catch N+1 queries?*  
  A: Configure `optionsBuilder.LogTo(Console.WriteLine, LogLevel.Information)` or set `"Microsoft.EntityFrameworkCore.Database.Command": "Information"` in `appsettings.Development.json`.
- *Q: Can N+1 happen even without Lazy Loading?*  
  A: Yes—whenever developers call a repository method (e.g., `await _repo.GetItemsByOrderId(order.Id)`) inside a `foreach` loop.

**Common Mistake:**
Turning on Lazy Loading proxies "for convenience" in an ASP.NET Core API and assuming EF Core is smart enough to batch the queries—it isn't; each property access fires a separate round-trip.

---

**Q20. How do you optimize EF Core performance for high-throughput APIs?**
**Difficulty:** Experienced (2–3 Years)
**Priority:** Must Know

**Interview Answer:**
To get near-ADO.NET/Dapper performance in EF Core, focus on five key optimizations:
1. **Projections (`.Select()`):** Fetch only the columns you need into DTOs instead of whole entities (`SELECT *`).
2. **`AsNoTracking()`:** Eliminate Change Tracker overhead on read-only entity queries.
3. **Bulk Operations (`ExecuteUpdateAsync` / `ExecuteDeleteAsync`):** Update or delete thousands of rows in a single SQL statement without loading entities into memory (EF Core 7+).
4. **Compiled Queries (`EF.CompileAsyncQuery`):** Pre-compile frequently executed LINQ queries to skip Expression Tree parsing overhead on hot paths.
5. **Batching & Split Queries:** EF Core automatically batches multiple `INSERT/UPDATE/DELETE` commands in `SaveChangesAsync()` into fewer round-trips, and `AsSplitQuery()` prevents Cartesian Explosion on multi-collection `Include`s.

**Code Example:**
```csharp
// 1. Bulk Update without loading entities into RAM (EF Core 7+/9/10)
int updatedRows = await context.Applications
    .Where(a => a.Status == "Draft" && a.CreatedOn < cutoff)
    .ExecuteUpdateAsync(s => s
        .SetProperty(a => a.Status, "Expired")
        .SetProperty(a => a.UpdatedOn, DateTime.UtcNow));

// 2. Compiled Query for hot-path lookups
private static readonly Func<AppDbContext, int, Task<ApplicationDto?>> GetAppByIdQuery =
    EF.CompileAsyncQuery((AppDbContext ctx, int id) =>
        ctx.Applications
            .Where(a => a.Id == id)
            .Select(a => new ApplicationDto(a.Id, a.Status))
            .FirstOrDefault());
```

**Follow-up Questions:**
- *Q: Do `ExecuteUpdateAsync` and `ExecuteDeleteAsync` update entities already tracked in the `ChangeTracker`?*  
  A: No! They execute directly against the database and bypass the `ChangeTracker`, so any tracked entities in memory will be stale unless detached or reloaded.
- *Q: How does EF Core batching work in `SaveChangesAsync()`?*  
  A: EF Core groups multiple `INSERT`/`UPDATE`/`DELETE` statements (up to a provider-specific batch size, e.g., 42 statements for SQL Server) into a single network round-trip.

**Common Mistake:**
Loading 10,000 rows with `.ToListAsync()`, looping through them in C# to change a flag, and calling `SaveChangesAsync()`—instead of a single `ExecuteUpdateAsync()` call.

---

**Q21. What is `AddDbContextPool` (DbContext Pooling) vs `AddDbContext`, and what are its rules and pitfalls?**
**Difficulty:** Experienced (2–3 Years)
**Priority:** Frequently Asked

**Interview Answer:**
Normally, `AddDbContext` creates and disposes a new `DbContext` instance on every HTTP request, which allocates internal services and Change Tracker structures repeatedly. **`AddDbContextPool`** maintains a pool of reusable `DbContext` instances (default pool size: 1024). When a request finishes, EF Core resets the `DbContext` state (clearing the Change Tracker) and returns it to the pool instead of disposing it—improving throughput and reducing GC (Garbage Collection) pressure in high-traffic APIs.

**Detailed Explanation:**
**Strict Rules & Pitfalls of `AddDbContextPool`:**
- Because the `DbContext` instance survives across multiple HTTP requests, **you must not store per-request state** (like `CurrentUserId` or `TenantId`) in fields inside `AppDbContext`—and **scoped services cannot be injected into a pooled `DbContext` constructor**!
- If you need `CurrentUserId` for global query filters or audit fields with `DbContext` pooling, use a `DbContext` interceptor (`SaveChangesInterceptor`) or `IDbContextFactory` instead.

**Code Example:**
```csharp
// Program.cs: Pooling reduces allocations in high-throughput APIs
builder.Services.AddDbContextPool<AppDbContext>(options =>
    options.UseSqlServer(builder.Configuration.GetConnectionString("DefaultConnection")),
    poolSize: 128);
```

**Follow-up Questions:**
- *Q: What happens if more concurrent requests arrive than `poolSize`?*  
  A: EF Core creates temporary `DbContext` instances on demand and disposes them after the request instead of returning them to the pool.
- *Q: Does `AddDbContextPool` work with multi-tenant global query filters that depend on `ICurrentTenantService`?*  
  A: Not directly via constructor injection, because pooled `DbContext` instances cannot depend on Scoped services.

**Common Mistake:**
Switching `AddDbContext` to `AddDbContextPool` in a codebase that injects `IHttpContextAccessor` or a Scoped `ICurrentUser` into `AppDbContext`'s constructor, causing runtime DI errors or cross-request data leaks.

---

**Q22. Compare ADO.NET vs EF Core vs Dapper. When should you choose each?**
**Difficulty:** Experienced (2–3 Years)
**Priority:** Must Know

**Interview Answer:**
**ADO.NET** is the lowest-level, fastest data access layer with full control over SQL and `SqlDataReader`, but requires tedious boilerplate mapping. **Dapper** is a lightweight "micro-ORM" that extends `IDbConnection` with fast, reflection/IL-emitted mapping from raw SQL or stored procedures to C# objects—ideal for read-heavy queries and legacy stored procedure integration. **EF Core** is a full-featured ORM providing LINQ, Change Tracking, Migrations, and relationship management—ideal for rapid CRUD development and rich domain models. In real enterprise apps, combining **EF Core for writes/domain logic** with **Dapper (or EF Core raw SQL) for complex reporting** gives the best balance.

#### Comparison: ADO.NET vs. Dapper vs. EF Core

| Feature | ADO.NET | Dapper (Micro-ORM) | EF Core (Full ORM) |
| :--- | :--- | :--- | :--- |
| **Abstraction Level** | Low-level (manual everything) | Thin wrapper over `IDbConnection` | High-level ORM (Unit of Work) |
| **Performance** | Fastest (zero mapping overhead) | Near ADO.NET (IL-emitted mapping) | Very fast with `AsNoTracking` & Projections; slight overhead for tracking |
| **SQL Writing** | 100% manual SQL / SPs | 100% manual SQL / SPs | LINQ-to-SQL (plus `SqlQuery<T>` raw SQL) |
| **Change Tracking** | None | None | Built-in (`ChangeTracker`) |
| **Migrations / Schema** | None (manual SQL scripts) | None | Built-in (`Add-Migration`) |
| **Boilerplate Code** | High (`SqlCommand`, `while (reader.Read())`) | Very Low (`conn.QueryAsync<T>(...)`) | Very Low |
| **Best Use Case** | `SqlBulkCopy`, ultra-low-level streaming | Complex reporting, legacy SPs, read-heavy microservices | Business CRUD, domain models, rapid development |

**Code Example:**
```csharp
// Dapper example: clean mapping of a stored procedure without EF Core tracking overhead
await using var conn = new SqlConnection(connStr);
var report = await conn.QueryAsync<DistrictSummaryDto>(
    "dbo.usp_GetDistrictSummary",
    new { FinancialYear = "2025-26" },
    commandType: CommandType.StoredProcedure);
```

**Follow-up Questions:**
- *Q: Can EF Core 8/9/10 execute raw SQL and map to arbitrary DTOs without a `DbSet` like Dapper does?*  
  A: Yes! EF Core 8+ introduced `context.Database.SqlQuery<TDto>($"...")` which maps raw SQL/SP results directly to unmapped classes or records.
- *Q: Is it okay to use EF Core and Dapper together in the same ASP.NET Core project?*  
  A: Yes, it is a very common CQRS pattern—EF Core for Commands (writes) and Dapper for Queries (reads)—and they can even share the same underlying `SqlConnection` and transaction.

**Common Mistake:**
Treating EF Core vs. Dapper/ADO.NET as an all-or-nothing choice when migrating a system, rather than using EF Core for standard CRUD and keeping Dapper/ADO.NET where raw SQL shines.

---

**Q23. When migrating an application like RSK from ADO.NET stored procedures to EF Core, when should you convert to LINQ and when should you keep Stored Procedures?**
**Difficulty:** Experienced (2–3 Years)
**Priority:** Must Know

**Interview Answer:**
When migrating from ADO.NET to EF Core, convert **standard CRUD operations, simple-to-moderate joins, paginated grids, and transactional business workflows** into EF Core LINQ queries—this improves maintainability, compile-time type safety, unit testability, and eliminates duplicated SP boilerplate. However, **keep Stored Procedures** for heavy multi-table analytical reporting, complex CTEs (Common Table Expressions) / window functions, cursor/temp-table batch processing, or operations shared with external legacy systems/SSRS reports.

**Detailed Explanation:**
- **Convert to EF Core LINQ when:**
  - The SP is just a basic `INSERT`, `UPDATE`, `DELETE`, or `SELECT ... WHERE` with dynamic optional filters.
  - Business logic was trapped inside T-SQL `IF/ELSE` blocks that belong in C# domain services where they can be unit-tested and version-controlled cleanly.
- **Keep Stored Procedures (called via EF Core `FromSql` / `SqlQuery` / Dapper) when:**
  - The SP uses SQL-specific optimizations like `#TempTables`, `MERGE`, `PIVOT`, or complex window functions (`ROW_NUMBER()`, `RANK()`).
  - DBA (Database Administrator) tuning requires tweaking execution plans or query hints without redeploying the .NET application.
  - Bulk ingestion uses `SqlBulkCopy` or Table-Valued Parameters.

**Practical Example:**
In RSK, migrating `[Fill in: e.g., application submission & status tracking]` from CRUD stored procedures to EF Core LINQ + `SaveChangesAsync()` makes validation and auditing much cleaner, while keeping a heavy `[Fill in: e.g., state-wide financial reconciliation]` stored procedure intact and invoking it via `context.Database.SqlQuery<T>()`.

**Code Example:**
```csharp
// Calling a kept Stored Procedure cleanly from EF Core 8/9/10
var year = "2025-26";
var summary = await context.Database
    .SqlQuery<DistrictSummaryDto>($"EXEC dbo.usp_GetDistrictSummary @FinancialYear = {year}")
    .ToListAsync(ct);
```

**Follow-up Questions:**
- *Q: Is `Database.SqlQuery<T>($"...")` with string interpolation safe from SQL injection?*  
  A: Yes! EF Core takes `FormattableString` and automatically converts interpolated variables into `@p0`, `@p1` SQL parameters. (Never use `SqlQueryRaw` with `$""` string interpolation!)
- *Q: How do you handle `SqlBulkCopy` in an EF Core project?*  
  A: Extract the underlying connection via `(SqlConnection)context.Database.GetDbConnection()`, open it if needed, and run `SqlBulkCopy` directly.

**Common Mistake:**
Rewriting a 300-line reporting stored procedure into a massive nested LINQ query just for purity, resulting in slow, unreadable SQL and worse performance than the original SP.

---

## Level 4 – Tricky and Follow-up Questions (Edge Cases & Interviewer Traps)

---

**Q24. Why does `SqlDataReader` fail if you open a second command on the same connection, and what are the tradeoffs of enabling MARS?**
**Difficulty:** Tricky / Follow-up
**Priority:** Frequently Asked

**Interview Answer:**
By default, SQL Server allows only **one active command/result set at a time** per `SqlConnection`. If you open a `SqlDataReader` and try to execute another `SqlCommand` (or a second `SaveChanges` / query) on the same connection before closing the first reader, ADO.NET throws `InvalidOperationException: There is already an open DataReader associated with this Connection which must be closed first.` Enabling **MARS (Multiple Active Result Sets)** via `MultipleActiveResultSets=True` in the connection string allows interleaved readers on one connection, but adds protocol overhead, breaks true async streaming performance, and can cause subtle SQL Server transaction/deadlock issues.

**Detailed Explanation:**
- **Better Fix than MARS:** Materialize the first query into memory (`.ToListAsync()`) before running the second query, or use `.Include()` / `.Select()` to combine them into one query, or use two separate connections.
- **When MARS is actually needed:** Rare legacy codebases where refactoring nested `SqlDataReader` loops isn't immediately possible, or specific EF Core lazy-loading scenarios (which should be avoided anyway).

**Code Example:**
```csharp
// TRAP: Executing a command while reader1 is still open (fails without MARS)
await using var reader1 = await cmd1.ExecuteReaderAsync();
while (await reader1.ReadAsync())
{
    // Throws InvalidOperationException unless MultipleActiveResultSets=True
    await cmd2.ExecuteNonQueryAsync();
}

// FIX: Read into memory first, close reader1, then run cmd2
```

**Follow-up Questions:**
- *Q: Can you get the "already an open DataReader" error in EF Core?*  
  A: Yes! If you iterate an `IQueryable` using `foreach` (synchronous) or `await foreach` (`AsAsyncEnumerable()`) and execute another EF Core query on the same `DbContext` inside the loop.

**Common Mistake:**
Blindly adding `MultipleActiveResultSets=True` to every connection string as a habit, which masks N+1/nested-reader anti-patterns and hurts SQL Server throughput.

---

**Q25. What is the "Cartesian Explosion" problem with `.Include()` on multiple collections, and how does `AsSplitQuery()` solve it (and introduce a consistency risk)?**
**Difficulty:** Tricky / Follow-up
**Priority:** Must Know

**Interview Answer:**
When you `.Include()` two or more collection navigations on the same entity (e.g., `Order` with 10 `Items` and 5 `Payments`), EF Core's default single-query mode generates SQL `LEFT JOIN`s across all tables, producing `10 × 5 = 50` rows for a single order—**Cartesian Explosion**. This multiplies network bandwidth and slows materialization. Calling **`.AsSplitQuery()`** tells EF Core to execute separate SQL queries (one for `Orders`, one for `Items`, one for `Payments`), eliminating duplicate data. However, because separate queries are not executed in a single snapshot by default, **concurrent writes between queries can cause inconsistent data** unless wrapped in a transaction with `Snapshot` or `Serializable` isolation.

**Code Example:**
```csharp
// Single query -> Cartesian Explosion if Items & Payments both have many rows
// Split query -> 3 clean SQL queries (Orders, Items, Payments)
var orders = await context.Orders
    .Include(o => o.Items)
    .Include(o => o.Payments)
    .AsSplitQuery()
    .ToListAsync();
```

**Follow-up Questions:**
- *Q: Does EF Core warn you when a query might cause Cartesian Explosion?*  
  A: Yes, EF Core logs a `RelationalEventId.MultipleCollectionIncludeWarning` telling you to consider `AsSplitQuery()`.
- *Q: Can `AsSplitQuery()` be configured globally?*  
  A: Yes, via `options.UseSqlServer(connStr, o => o.UseQuerySplittingBehavior(QuerySplittingBehavior.SplitQuery))`, and overridden per query with `.AsSingleQuery()`.

**Common Mistake:**
Using `.AsSplitQuery()` on a paginated query (`.Skip().Take()`) without an `.OrderBy()` on a unique key—which can cause child rows to mismatch if ordering isn't deterministic across the split queries.

---

**Q26. Why does `DbContext` throw `"A second operation was started on this context instance before a previous operation completed"` in async code, even with `Scoped` DI?**
**Difficulty:** Tricky / Follow-up
**Priority:** Must Know

**Interview Answer:**
Even when `DbContext` is registered as `Scoped` (one per HTTP request), a single HTTP request can still hit `DbContext` concurrently if you forget to `await` an async EF Core call or if you run multiple EF Core queries in parallel using `Task.WhenAll(query1, query2)` on the **same** `DbContext` instance. Because `DbContext` is not thread-safe and allows only one active async operation at a time, it throws `InvalidOperationException`.

**Code Example:**
```csharp
// TRAP: Running two queries in parallel on the SAME Scoped DbContext
var appsTask = context.Applications.ToListAsync();
var usersTask = context.Applicants.ToListAsync();
await Task.WhenAll(appsTask, usersTask); // THROWS InvalidOperationException!

// FIX 1: Await sequentially (most common)
var apps = await context.Applications.ToListAsync();
var users = await context.Applicants.ToListAsync();

// FIX 2: If true parallelism is needed, use IDbContextFactory<AppDbContext>
```

**Follow-up Questions:**
- *Q: How do you safely run parallel EF Core queries if an endpoint genuinely needs it?*  
  A: Register `builder.Services.AddDbContextFactory<AppDbContext>(...)` and create a separate `DbContext` per parallel task.

**Common Mistake:**
Blaming DI lifetime ("maybe `DbContext` was registered as Singleton?") when the real bug is `Task.WhenAll` or a missing `await` inside the same HTTP request.

---

**Q27. In EF Core, why can `IQueryable` queries with custom C# methods or `string.Equals(..., StringComparison.OrdinalIgnoreCase)` throw translation exceptions?**
**Difficulty:** Tricky / Follow-up
**Priority:** Frequently Asked

**Interview Answer:**
Because `IQueryable` expressions must be translated into SQL, EF Core can only translate .NET methods that it explicitly knows how to map to SQL functions. Custom C# methods have no SQL equivalent, and `string.Equals(a, b, StringComparison.OrdinalIgnoreCase)` cannot be translated reliably because SQL Server's case-sensitivity depends on the **column's Collation** (e.g., `SQL_Latin1_General_CP1_CI_AS` is already case-insensitive), not a runtime flag. Calling them inside `.Where()` throws `InvalidOperationException: The LINQ expression ... could not be translated`.

**Code Example:**
```csharp
// THROWS translation exception in EF Core
var bad = await context.Applicants
    .Where(a => a.Email.Equals(inputEmail, StringComparison.OrdinalIgnoreCase))
    .ToListAsync();

// FIX: Use == (relies on SQL Server CI collation) or EF.Functions.Collate
var good = await context.Applicants
    .Where(a => a.Email == inputEmail)
    .ToListAsync();
```

**Follow-up Questions:**
- *Q: How can you use SQL-specific functions like `LIKE` or `DATEDIFF` in LINQ?*  
  A: Use `EF.Functions` (e.g., `EF.Functions.Like(a.Name, "S%")` or `EF.Functions.DateDiffDay(a.CreatedOn, DateTime.UtcNow)`).

**Common Mistake:**
Using `.ToLower() == input.ToLower()` inside `.Where()` to force case-insensitivity in SQL Server—this prevents SQL Server from using an index on that column (non-SARGable query), whereas SQL Server's default `CI` collation is already case-insensitive.

---

**Q28. What happens if you call `context.Update(entity)` on a detached entity vs modifying a tracked entity, and how can `Update()` cause data loss or concurrency issues?**
**Difficulty:** Tricky / Follow-up
**Priority:** Frequently Asked

**Interview Answer:**
When you load an entity with tracking and change one property (`app.Status = "Approved"`), EF Core marks **only `Status`** as modified and generates `UPDATE Applications SET Status = @p0 WHERE Id = @p1`. In contrast, calling `context.Update(detachedEntity)` marks **every single scalar property** on that entity as `Modified`, generating an `UPDATE` for all columns. If `detachedEntity` came from an API request DTO that omitted or defaulted fields (like `CreatedOn = default` or `Remarks = null`), `Update()` will **overwrite existing database values with nulls/defaults** and can even recursively attach and overwrite child navigation properties!

**Code Example:**
```csharp
// DANGEROUS: Overwrites ALL columns (e.g., CreatedBy, CreatedOn) with entity's current values
context.Applications.Update(detachedApp);
await context.SaveChangesAsync();

// SAFE: Load tracked entity, map only allowed fields (or use ExecuteUpdateAsync)
var existing = await context.Applications.FindAsync(dto.Id);
if (existing is not null)
{
    existing.Status = dto.Status;
    await context.SaveChangesAsync(); // Updates ONLY Status
}
```

**Follow-up Questions:**
- *Q: How do you handle optimistic concurrency in EF Core?*  
  A: Add a `[Timestamp]` (`byte[] RowVersion`) property or `[ConcurrencyCheck]` on a column. EF Core includes it in the `WHERE` clause of `UPDATE`/`DELETE` and throws `DbUpdateConcurrencyException` if another user modified the row first.

**Common Mistake:**
Passing a bound `[HttpPut]` entity directly into `context.Update(entity)` instead of mapping a DTO onto a loaded entity or using `ExecuteUpdateAsync`.

---

## Quick Revision Cheat Sheet

- **ADO.NET Core:**
  - Modern provider: **`Microsoft.Data.SqlClient`** (managed, cross-platform, `Encrypt=True` by default).
  - Always wrap `SqlConnection`, `SqlCommand`, `SqlDataReader`, `SqlTransaction` in `using` / `await using`.
  - `ExecuteReader` (rows), `ExecuteNonQuery` (affected row count for `INSERT/UPDATE/DELETE`), `ExecuteScalar` (single value).
  - **Never** use `Parameters.AddWithValue()`—use `Parameters.Add("@p", SqlDbType.VarChar, 50).Value = val` to avoid `CONVERT_IMPLICIT` index scans and plan cache bloat.
  - Stored Procedures: `CommandType.StoredProcedure`; `Output`/`ReturnValue` parameters are populated **only after** `SqlDataReader` is closed.
  - **Connection Pooling:** Enabled by default (`Min Pool Size=0`, `Max Pool Size=100`). Leaks = un-disposed connections.

- **EF Core Fundamentals:**
  - `DbContext` = Unit of Work + Change Tracker; **not thread-safe**; register as **Scoped** (or use `AddDbContextPool` for high throughput, without scoped constructor dependencies).
  - **Code First** (Migrations: `Add-Migration`, `Update-Database`, production: `dotnet ef migrations script --idempotent`) vs **Database First** (`Scaffold-DbContext`, ideal for legacy DBs like RSK).
  - `EntityState`: `Added`, `Modified`, `Deleted`, `Unchanged`, `Detached`.

- **Querying & Performance:**
  - `IQueryable<T>` = Expression Trees (SQL server-side); `IEnumerable<T>` = `Func<>` (in-memory client-side).
  - Read-only queries: use **`.AsNoTracking()`** (or `.AsNoTrackingWithIdentityResolution()` when sharing related objects) and **`.Select()` projections**.
  - **N+1 Problem:** Fix Lazy Loading / loop queries with `.Include()` or `.Select()`.
  - **Cartesian Explosion:** Multiple collection `.Include()`s → fix with **`.AsSplitQuery()`**.
  - **Bulk Ops (EF Core 7+):** **`ExecuteUpdateAsync` / `ExecuteDeleteAsync`** bypass Change Tracker and run a single SQL statement.
  - **EF Core vs Dapper vs ADO.NET:** Use EF Core for domain CRUD/migrations, Dapper/Stored Procs for heavy reporting, and ADO.NET (`SqlBulkCopy`) for raw bulk ingestion.
