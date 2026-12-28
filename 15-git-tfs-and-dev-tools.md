# Category 15: Git, TFS, and Development Tools

> **Target Role:** .NET Full-Stack Developer (2–3 Years Experience)  
> **Tech Stack Baseline:** .NET 9 / .NET 10, ASP.NET Core, Angular (Standalone / Signals) / React 18/19 / Flutter, MS SQL Server, Git, GitHub Actions, Azure DevOps / TFS (Team Foundation Server), Visual Studio 2022+, Visual Studio Code, IIS (Internet Information Services)  
> **Preparation Context:** Designed for technical interviews at Indian IT service companies, product-based companies, startups, and MNCs.

---

## Table of Contents

- [Level 1 – Beginner (Q1–Q6)](#level-1--beginner)
- [Level 2 – Intermediate (Q7–Q13)](#level-2--intermediate)
- [Level 3 – Experienced (2–3 Years) (Q14–Q20)](#level-3--experienced-23-years)
- [Level 4 – Tricky and Follow-up Questions (Q21–Q24)](#level-4--tricky-and-follow-up-questions)
- [Quick Revision Cheat Sheet](#quick-revision-cheat-sheet)

---

## Level 1 – Beginner

### Q1. What is Version Control, and what is the difference between Centralized (CVCS) and Distributed (DVCS) version control systems?

**Difficulty:** Beginner  
**Priority:** Must Know  

**Interview Answer:**  
A Version Control System (VCS) tracks changes to source code over time so multiple developers can collaborate, revert mistakes, and maintain release history. In a Centralized Version Control System (CVCS) like TFS/TFVC (Team Foundation Version Control) or SVN (Subversion), there is a single central server holding the entire history, and developers check out files from it. In a Distributed Version Control System (DVCS) like Git, every developer clones the complete repository—including full commit history—locally, enabling offline commits, fast branching, and peer-to-peer or remote collaboration.

**Detailed Explanation:**  
- **CVCS (Centralized):**
  - One authoritative server stores all file versions.
  - Developers pull only the latest snapshot of files they need.
  - Requires network connectivity to commit/check in, view history, or create branches.
  - If the central server fails without backups, history is at risk (single point of failure).
- **DVCS (Distributed):**
  - Every `git clone` downloads the entire repository history (`.git` folder).
  - Commits, diffs, logs, and branching happen locally at disk speed without network latency.
  - Remote servers (GitHub, Azure Repos, GitLab) act as shared coordination hubs, not the sole copy of history.

**Practical Example:**  
In legacy enterprise .NET Framework projects using TFS/TFVC, if the on-premise TFS server goes down for maintenance, developers cannot check in code or view commit history. With Git (DVCS), a developer on a train without Wi-Fi can still commit five logical changes locally, switch branches, and `git push` when back online.

**Follow-up Questions:**
1. *Why did the industry largely migrate from CVCS to DVCS?*  
   **Answer:** Cheap local branching/merging, offline productivity, built-in cryptographic integrity (SHA-1/SHA-256 hashes), and better support for Pull Request (PR) workflows.
2. *Is GitHub the same as Git?*  
   **Answer:** No. Git is the local distributed VCS tool; GitHub is a cloud hosting platform built around Git that adds PRs, Issues, Branch Protection, and GitHub Actions.

**Common Mistake:**  
Saying "Git is centralized when you use GitHub." Even when using GitHub as a central team hub, Git remains distributed because every developer's machine holds a full copy of the repository.

---

### Q2. Explain Git's architecture: Working Directory, Staging Area (Index), Local Repository, and Remote Repository, along with blobs, trees, and commits.

**Difficulty:** Beginner  
**Priority:** Must Know  

**Interview Answer:**  
Git uses a four-stage architecture: the **Working Directory** (files on disk you edit), the **Staging Area / Index** (a snapshot buffer preparing the next commit), the **Local Repository** (`.git` directory storing committed snapshots), and the **Remote Repository** (shared server like GitHub or Azure Repos). Internally, Git is a content-addressable filesystem built on three core objects: **blobs** (file contents), **trees** (directories/filenames pointing to blobs or other trees), and **commits** (snapshots pointing to a root tree, parent commit(s), author, and message).

**Detailed Explanation:**  
- **Four Areas:**
  1. **Working Directory:** Your checked-out files where you write C# or TypeScript code.
  2. **Staging Area (Index):** Stored in `.git/index`. `git add` hashes file contents and places them here so you can craft clean, focused commits instead of committing every modified file at once.
  3. **Local Repository:** Stored in `.git/objects` and `.git/refs`. `git commit` permanently records the staged snapshot locally.
  4. **Remote Repository:** Hosted copy (`origin`) synced via `fetch`, `pull`, and `push`.
- **Git Object Model (DAG – Directed Acyclic Graph):**
  - **Blob:** Stores raw file content (compressed, identified by SHA hash), without filename or timestamps.
  - **Tree:** Represents a folder; maps filenames and permissions to blob hashes or sub-tree hashes.
  - **Commit:** Points to one top-level Tree object, zero or more parent Commit hashes, author/committer metadata, and the commit message.
  - **Branch / Tag:** Just lightweight pointers (41-byte files) referencing a specific commit hash. `HEAD` is a pointer to the currently checked-out branch (or commit).

**Code Example:**  
```bash
# Inspect Git objects under the hood
git cat-file -t HEAD        # Outputs: commit
git cat-file -p HEAD        # Shows root tree hash, parent commit, author, message
git ls-tree HEAD            # Lists trees and blobs in the current commit
```

**Follow-up Questions:**
1. *Does Git store file diffs or full snapshots for each commit?*  
   **Answer:** Conceptually, Git stores full snapshots (trees + blobs). If a file hasn't changed between commits, the new tree simply points to the existing blob hash (deduplication), and packfiles later delta-compress objects for disk efficiency.
2. *What is `HEAD` in Git?*  
   **Answer:** `HEAD` is a symbolic reference pointing to your current branch (e.g., `ref: refs/heads/main`), which in turn points to the latest commit on that branch.

**Common Mistake:**  
Thinking `git add` moves files or creates a commit. `git add` only updates the Staging Area (Index) with the current file snapshot; if you edit the file again before `git commit`, you must run `git add` again.

---

### Q3. What are the essential daily Git commands (`init`, `clone`, `status`, `add`, `commit`, `log`, `diff`, `branch`, `checkout`/`switch`, `cherry-pick`) and when do you use each?

**Difficulty:** Beginner  
**Priority:** Must Know  

**Interview Answer:**  
On a daily basis, we use `git clone` (or `git init` for new repos) to set up a project, `git status` and `git diff` to inspect changes before staging, `git add` and `git commit` to record snapshots, `git log` to inspect history, `git branch` and `git switch` (modern replacement for `checkout` when changing branches) to isolate feature work, and `git cherry-pick` to copy a specific commit—such as a production hotfix—onto another branch.

**Detailed Explanation:**  
- `git init`: Initializes a new `.git` repository in an existing local folder.
- `git clone <url>`: Downloads a remote repository and sets up `origin` tracking.
- `git status`: Shows untracked, modified, and staged files, plus current branch status.
- `git add <file>` / `git add -p`: Stages changes (or specific hunks interactively with `-p`).
- `git commit -m "message"`: Creates a commit from the Staging Area.
- `git log --oneline --graph --decorate`: Displays commit history cleanly.
- `git diff` / `git diff --staged`: Compares Working Directory vs Index, or Index vs `HEAD`.
- `git branch`: Lists, creates, or deletes branches.
- `git switch <branch>` (or `git switch -c <new-branch>`): Modern Git (2.23+) command specifically for switching/creating branches, replacing overloaded `git checkout`.
- `git cherry-pick <commit-hash>`: Applies the changes of a single commit from another branch onto the current branch as a new commit.

**Code Example:**  
```bash
# Typical daily feature workflow
git switch main
git pull origin main
git switch -c feature/payment-webhook

# After editing files
git status
git diff
git add src/PaymentService.cs
git commit -m "feat: validate Razorpay webhook signature"

# View compact history
git log --oneline -n 5
```

**Follow-up Questions:**
1. *What is the difference between `git add .` and `git add -A`?*  
   **Answer:** In modern Git (2.x+), `git add -A` stages all changes (new, modified, deleted) across the entire repo, whereas `git add .` stages changes in the current directory and its subdirectories.
2. *Why did Git introduce `git switch` and `git restore`?*  
   **Answer:** `git checkout` was overloaded—it both switched branches and discarded file changes, leading to accidental data loss. Git 2.23 split it into `git switch` (branches) and `git restore` (files).

**Common Mistake:**  
Running `git add .` blindly without running `git status` or `git diff`, accidentally committing `appsettings.Development.json` secrets, `bin/`/`obj/` artifacts, or `console.log` statements.

---

### Q4. What is the difference between `git fetch` and `git pull`?

**Difficulty:** Beginner  
**Priority:** Must Know  

**Interview Answer:**  
`git fetch` downloads new commits, branches, and tags from the remote repository into your local remote-tracking branches (like `origin/main`) without modifying your working directory or current branch. `git pull` is a two-step command that runs `git fetch` followed immediately by `git merge` (or `git rebase` if configured) into your current local branch. `fetch` is safe for inspecting incoming changes; `pull` integrates them right away.

**Detailed Explanation:**  
When working in a team, running `git fetch` lets you inspect what teammates pushed (`git log HEAD..origin/main` or `git diff main origin/main`) before deciding whether to merge or rebase. Running `git pull` directly updates your current branch, which can trigger immediate merge conflicts if you have overlapping local commits.

| Aspect | `git fetch` | `git pull` |
| :--- | :--- | :--- |
| **What it does** | Downloads remote metadata & objects only | Runs `git fetch` + `git merge` (or `rebase`) |
| **Modifies Working Directory?** | No | Yes (updates current branch & files) |
| **Risk of Merge Conflicts?** | None | Yes, if local & remote diverged |
| **Updates Remote-Tracking Refs?** | Yes (`origin/main`) | Yes (`origin/main` and local `main`) |
| **Best Used When** | Reviewing team changes before integrating | Syncing a clean local branch with remote |

**Code Example:**  
```bash
# Safe inspection workflow
git fetch origin
git log HEAD..origin/main --oneline   # See incoming commits
git merge origin/main                 # Integrate when ready

# Direct sync (fetch + rebase to avoid unnecessary merge commits)
git pull --rebase origin main
```

**Follow-up Questions:**
1. *How do you clean up deleted remote branches locally during a fetch?*  
   **Answer:** Use `git fetch --prune` (or `git fetch -p`), which removes stale `origin/*` tracking branches that no longer exist on the remote.
2. *What does `git pull --rebase` do?*  
   **Answer:** Instead of creating a merge commit, it fetches remote changes and replays your unpushed local commits on top of the updated remote branch.

**Common Mistake:**  
Running `git pull` while having uncommitted local edits and getting confused by "Your local changes to the following files would be overwritten by merge." Always `git status` and commit or `git stash` first.

---

### Q5. What is `git stash`, and how do `stash push`, `pop`, `apply`, and `list` work?

**Difficulty:** Beginner  
**Priority:** Frequently Asked  

**Interview Answer:**  
`git stash` temporarily shelves uncommitted changes (both staged and unstaged tracked files) onto a local stack so you can switch branches or pull updates with a clean working directory. `git stash push -m "msg"` saves changes with a descriptive label, `git stash list` displays saved stashes, `git stash apply` reapplies a stash while keeping it in the list, and `git stash pop` reapplies the top stash and removes it from the stack.

**Detailed Explanation:**  
- **Default behavior:** `git stash` (or `git stash push`) saves tracked modified and staged files, reverting the working directory to `HEAD`.
- **Untracked files:** By default, new untracked files are *not* stashed unless you pass `-u` (`--include-untracked`).
- **`apply` vs `pop`:** Use `apply` when you might need the same temporary changes on multiple branches; use `pop` for normal one-time restoration. Note that if `pop` causes a merge conflict, Git keeps the stash in the stack so you don't lose work.

**Practical Example:**  
You are halfway through refactoring an Angular reactive form on `feature/kyc-form` when your manager asks for an urgent hotfix on `main`. You run `git stash push -u -m "WIP: KYC form validation"`, switch to `main`, fix and push the hotfix, switch back to `feature/kyc-form`, and run `git stash pop`.

**Code Example:**  
```bash
# Save tracked + untracked files with a message
git stash push -u -m "WIP: EF Core pagination query"

# View all stashes
git stash list
# Output: stash@{0}: On feature/orders: WIP: EF Core pagination query

# Reapply without deleting from stash list
git stash apply stash@{0}

# Reapply top stash and remove it from list
git stash pop

# Delete a specific stash
git stash drop stash@{0}
```

**Follow-up Questions:**
1. *Can you create a new branch directly from a stash?*  
   **Answer:** Yes: `git stash branch <new-branch-name> stash@{0}` creates a branch from the commit where the stash was created, applies the stash, and drops it.
2. *Are stashes pushed to GitHub/remote when you run `git push`?*  
   **Answer:** No, stashes are strictly local to `.git/refs/stash`.

**Common Mistake:**  
Forgetting `-u` when stashing newly created files (like a new C# DTO or Angular component), then switching branches and wondering why those new files followed you to the other branch.

---

### Q6. What is the difference between Visual Studio and Visual Studio Code, and when should you use each for .NET + Angular/React/Flutter development?

**Difficulty:** Beginner  
**Priority:** Must Know  

**Interview Answer:**  
Visual Studio (VS 2022+) is a full-featured Integrated Development Environment (IDE) built specifically for .NET and C++ on Windows, offering deep MSBuild/Solution integration, advanced memory/CPU profilers, IIS Express/Kestrel debugging, and SQL Server Data Tools out of the box. Visual Studio Code (VS Code) is a lightweight, cross-platform extensible code editor ideal for frontend stacks like Angular, React, TypeScript, Flutter, and lightweight .NET CLI workflows. In a .NET Full-Stack role, it is common to run both side by side: Visual Studio for the ASP.NET Core backend and VS Code for the Angular/React/Flutter frontend.

**Detailed Explanation:**  
- **Visual Studio (IDE):**
  - Heavyweight, Windows-only (VS for Mac was retired).
  - Best-in-class C# IntelliSense, Refactoring, Immediate Window, Diagnostic Tools (memory snapshots, CPU profiling), EF Core Power Tools, and built-in Publish profiles to IIS/Azure.
  - Required if you maintain legacy .NET Framework (Web Forms, WCF, MVC 5) solutions.
- **Visual Studio Code (Editor):**
  - Fast startup, cross-platform (Windows, macOS, Linux).
  - Powered by extensions: **C# Dev Kit** (for .NET), **Angular Language Service**, **ESLint/Prettier**, **Flutter/Dart**.
  - Integrated terminal makes running `ng serve`, `npm run dev`, `flutter run`, or `dotnet watch` effortless.

**Practical Example:**  
In a full-stack project with an ASP.NET Core 9 Web API and an Angular 19 frontend, you open the `.sln` file in Visual Studio to attach the debugger, inspect EF Core LINQ queries, and step through middleware, while keeping the `client-app/` folder open in VS Code for fast TypeScript editing, Tailwind/SCSS styling, and Jest/Karma test runs.

**Follow-up Questions:**
1. *Can you build and debug .NET 9/10 applications purely in VS Code?*  
   **Answer:** Yes, using the **C# Dev Kit** extension and .NET SDK CLI (`dotnet build`, `dotnet test`, `dotnet watch`), though Visual Studio still has superior profiling and legacy `.NET Framework` support.
2. *What is the difference between `.sln` (or `.slnx`) and `.csproj`?*  
   **Answer:** `.csproj` defines a single project's dependencies, target framework (`net9.0`), and build settings; `.sln` (or the newer XML-based `.slnx` in .NET 9+) groups multiple related projects together.

**Common Mistake:**  
Trying to open a legacy .NET Framework 4.8 Web Forms or WCF project in VS Code—MSBuild/IIS Express integration and designers require full Visual Studio.

---

## Level 2 – Intermediate

### Q7. Explain TFS (Team Foundation Server) / Azure DevOps TFVC — how do check-in/check-out and shelvesets work compared to Git branches?

**Difficulty:** Intermediate  
**Priority:** Frequently Asked  

**Interview Answer:**  
TFS (now rebranded as Azure DevOps Server) supports two version control engines: Git and TFVC (Team Foundation Version Control). TFVC is a centralized system where developers map server paths to local workspaces, **check out** files to edit them (optionally locking them on the server), and **check in** changes directly to the central repository. Instead of lightweight local branches, TFVC uses **Shelvesets** to temporarily store uncommitted changes on the server for code review or context switching.

**Detailed Explanation:**  
- **Check-out / Check-in:** In TFVC Server Workspaces, files are read-only locally until checked out. Checking in immediately pushes changes to the central server (there is no local commit history).
- **Shelvesets vs Git Branches:**
  - A **Shelveset** is a named snapshot of pending changes stored on the TFS server without affecting the main codebase. Developers use shelvesets to pause work, hand off code to a teammate, or request a pre-checkin code review.
  - A **Git Branch** is a full, versioned pointer to a chain of commits. You can commit 20 incremental steps locally on a Git branch, whereas a TFVC shelveset is a flat set of pending changes with no commit history inside it.
- **Legacy vs Modern:** Older Indian enterprise/government projects (`.NET Framework 4.x`, Web Forms, MVC 5) frequently use TFS/TFVC. Modern Azure DevOps projects default to **Azure Repos (Git)**.

| Feature | Git (DVCS) | TFS / TFVC (CVCS) |
| :--- | :--- | :--- |
| **Architecture** | Distributed (full repo cloned locally) | Centralized (server holds history) |
| **Offline Commits** | Yes | No (must connect to server to check in) |
| **Branching** | Instant, lightweight pointers | Heavyweight (creates server-side folder copies) |
| **Temporary Work** | Local `git stash` or feature branches | Server-side **Shelvesets** |
| **Code Review Workflow** | Pull Requests (PRs) on branches | Shelveset Code Reviews or Gated Check-ins |
| **File Locking** | Not supported (merge-based) | Supported (exclusive check-out lock, e.g., `.edmx`/binary files) |

**Practical Example:**  
In a TFS/TFVC environment, if you need to switch from a half-done tax calculation module to an urgent production bug, you right-click Pending Changes in Visual Studio Team Explorer, click **Shelve**, give it a name, uncheck "Preserve pending changes locally," fix the bug, check in, and later **Unshelve** your work.

**Follow-up Questions:**
1. *What is a Gated Check-in in TFS/TFVC?*  
   **Answer:** A server policy that intercepts a developer's check-in, builds it as a shelveset on the build server, runs tests, and only commits it to the repository if the build succeeds—similar to PR validation builds in Git.
2. *What is the difference between a TFVC Server Workspace and a Local Workspace?*  
   **Answer:** Server Workspaces keep files read-only until explicitly checked out from the server; Local Workspaces allow offline edits/renames and detect changes locally, though check-in still requires the server.

**Common Mistake:**  
Confusing TFS (the overall ALM platform—now Azure DevOps Server) with TFVC (the centralized version control system). Azure DevOps/TFS supports *both* TFVC and Git repositories.

---

### Q8. Compare Git Flow, GitHub Flow, and Trunk-Based Development. Which branching strategy fits a 2–3 year .NET Full-Stack team best?

**Difficulty:** Intermediate  
**Priority:** Must Know  

**Interview Answer:**  
**Git Flow** uses long-lived `main` and `develop` branches plus `feature/`, `release/`, and `hotfix/` branches—ideal for versioned software with scheduled releases. **GitHub Flow** simplifies this to a single `main` branch (always deployable) and short-lived feature branches merged via Pull Requests—great for web apps and SaaS. **Trunk-Based Development (TBD)** has developers integrate small changes directly into `main` (or via 1-day-lived branches) using Feature Flags, enabling true CI/CD. For most modern ASP.NET Core + Angular/React web teams, **GitHub Flow** (or lightweight TBD) is the sweet spot.

**Detailed Explanation:**  
- **Git Flow:**
  - *Pros:* Clear separation of production (`main`), integration (`develop`), and upcoming releases (`release/v2.1`).
  - *Cons:* High merge-conflict overhead, complex for continuous deployment.
- **GitHub Flow:**
  - *Pros:* Simple—branch from `main`, open PR, pass automated CI checks & code review, merge to `main`, deploy.
  - *Cons:* Harder if you must support multiple deployed production versions simultaneously (e.g., on-premise client installs).
- **Trunk-Based Development:**
  - *Pros:* Eliminates "merge hell" by keeping branches tiny (< 1–2 days) and hiding incomplete features behind **Feature Flags** (e.g., `Microsoft.FeatureManagement` in .NET).
  - *Cons:* Requires strong automated test coverage and discipline.

**Practical Example:**  
If your team deploys an ASP.NET Core + Angular portal to IIS or Azure weekly/daily, **GitHub Flow** works cleanly: `main` represents production, developers create `feature/jira-104-invoice-pdf`, raise a PR, run `dotnet test` + `ng test` in CI, and merge. If you work on a desktop/on-prem product with `v1.0` and `v2.0` supported for different clients, **Git Flow** is justified.

**Follow-up Questions:**
1. *How do you deploy incomplete features safely in Trunk-Based Development?*  
   **Answer:** Using Feature Flags / Toggles (e.g., `IFeatureManager` in .NET) so the code is merged to `main` but disabled in `appsettings.Production.json` until ready.
2. *What is Branch by Abstraction?*  
   **Answer:** Creating an interface abstraction (e.g., `IPaymentGateway`) so a new implementation can be built and tested incrementally on `main` without breaking the existing active implementation.

**Common Mistake:**  
Adopting full Git Flow for a small 4-person web API team doing continuous deployment—creating unnecessary ceremony with `develop` and `release` branches that constantly drift out of sync.

---

### Q9. How do merge conflicts happen in Git, and how do you resolve them cleanly in an IDE or CLI?

**Difficulty:** Intermediate  
**Priority:** Must Know  

**Interview Answer:**  
A merge conflict happens when two branches modify the same lines of the same file (or one branch deletes a file that another branch modified), so Git cannot automatically decide which version to keep. To resolve it cleanly, you inspect the conflict markers (`<<<<<<<`, `=======`, `>>>>>>>`) or use a 3-way merge tool (in Visual Studio or VS Code), choose or combine the correct logic, remove all conflict markers, stage the resolved file with `git add`, run your build/tests to verify nothing broke, and complete the merge or rebase.

**Detailed Explanation:**  
When Git merges, it performs a 3-way merge using:
1. **Base:** Common ancestor commit.
2. **Ours (`HEAD`):** Your current branch's changes.
3. **Theirs:** The incoming branch's changes.

If both branches changed different files or different parts of the same file, Git auto-merges. If they overlap on the same lines, Git pauses and writes conflict markers into the file.

**Code Example:**  
```csharp
// Example conflict in Program.cs
<<<<<<< HEAD (Current Change)
builder.Services.AddScoped<IPaymentService, RazorpayService>();
=======
builder.Services.AddScoped<IPaymentService, StripeService>();
builder.Services.AddScoped<INotificationService, EmailService>();
>>>>>>> feature/notifications (Incoming Change)
```

```bash
# Resolution steps via CLI
git status                          # Identify conflicted files
# Edit Program.cs to keep both RazorpayService and EmailService, remove markers
dotnet build                        # Verify code compiles!
git add Program.cs                  # Mark conflict as resolved
git commit                          # Complete the merge (or `git rebase --continue`)

# If you get stuck and want to cancel safely:
git merge --abort                   # Or `git rebase --abort`
```

**Follow-up Questions:**
1. *How can teams minimize merge conflicts in `.csproj` or `package-lock.json`?*  
   **Answer:** Merge frequently (small PRs), avoid reformatting untouched files, and for `package-lock.json`, regenerate it via `npm install` after resolving `package.json` rather than manually editing lockfile hashes.
2. *What is `git rerere`?*  
   **Answer:** "Reuse Recorded Resolution"—a Git setting (`git config --global rerere.enabled true`) that remembers how you resolved a conflict and automatically applies the same resolution if you hit it again during a rebase.

**Common Mistake:**  
Clicking "Accept Incoming" or "Accept Current" blindly in VS Code without reading both blocks, accidentally deleting a teammate's bug fix or leaving syntax errors without running `dotnet build` before committing.

---

### Q10. What is `git merge` vs `git rebase`? Explain the Golden Rule of Rebasing.

**Difficulty:** Intermediate  
**Priority:** Must Know  

**Interview Answer:**  
Both `git merge` and `git rebase` integrate changes from one branch into another, but they handle history differently. `git merge` preserves the exact branching history by creating a new **merge commit** with two parents. `git rebase` rewrites history by taking your feature branch commits and replaying them one by one on top of the target branch, producing a clean, linear history. The **Golden Rule of Rebasing** is: **never rebase a public or shared branch** (like `main` or a branch teammates have pulled), because rewriting commit hashes breaks everyone else's local history.

**Detailed Explanation:**  
- **`git merge`:** Non-destructive. Keeps every commit hash intact and records the exact point where branches diverged and rejoined. Useful for merging completed PRs into `main` (auditable history).
- **`git rebase`:** Rewrites commit hashes (because parent commit hashes change). Great for updating your *local* feature branch with the latest `main` before opening a PR, keeping history clean and `git bisect`-friendly.

| Aspect | `git merge` | `git rebase` |
| :--- | :--- | :--- |
| **History Style** | Non-linear, preserves branch topology | Linear, clean single-line history |
| **Merge Commit** | Creates a new merge commit (unless fast-forward) | No merge commit created |
| **Commit Hashes** | Preserved (immutable) | Rewritten (new SHA hashes generated) |
| **Conflict Resolution** | Resolved all at once in the merge commit | Resolved commit-by-commit as they replay |
| **Safe on Shared Branches?** | Yes | **No** (violates Golden Rule) |

**Code Example:**  
```bash
# Scenario: Update your local feature branch with latest main cleanly
git switch feature/orders
git fetch origin
git rebase origin/main

# If a conflict occurs during rebase:
# 1. Fix conflict  2. git add <file>  3. git rebase --continue
```

**Follow-up Questions:**
1. *What is a Fast-Forward merge?*  
   **Answer:** When the target branch (`main`) has no new commits since you branched off, Git simply moves the `main` pointer forward to your feature branch tip without creating a merge commit (unless `--no-ff` is passed).
2. *What is Interactive Rebase (`git rebase -i`)?*  
   **Answer:** It lets you clean up local commits before a PR—squashing `"fix typo"` commits (`squash`/`fixup`), reordering commits, or editing commit messages (`reword`).

**Common Mistake:**  
Running `git rebase` on a shared branch and then running `git push --force`, which overwrites teammates' commits or forces everyone to re-clone/reset.

---

### Q11. Compare `git reset` (`--soft`, `--mixed`, `--hard`) and `git revert`. When should you use each?

**Difficulty:** Intermediate  
**Priority:** Must Know  

**Interview Answer:**  
`git reset` moves the current branch pointer backward to an earlier commit, effectively **rewriting history**, and is best used only for local, unpushed commits. It has three modes: `--soft` (moves `HEAD` only, keeping changes staged), `--mixed` (default—moves `HEAD` and unstages changes, keeping them in the working directory), and `--hard` (moves `HEAD` and discards both staged and working directory changes). `git revert` is **safe for shared branches** because it does not erase history; instead, it creates a *new* commit that applies the exact inverse of a target commit.

**Detailed Explanation:**  
Think of `reset` as "undoing local work before anyone sees it," and `revert` as "safely undoing a mistake that is already on `main`."

| Command | Moves `HEAD`? | Updates Staging (Index)? | Updates Working Dir? | Safe on Pushed/Shared Branch? |
| :--- | :--- | :--- | :--- | :--- |
| `git reset --soft HEAD~1` | Yes | No (changes stay staged) | No (files intact) | No |
| `git reset --mixed HEAD~1` | Yes | Yes (changes unstaged) | No (files intact) | No |
| `git reset --hard HEAD~1` | Yes | Yes (wiped) | Yes (wiped!) | No |
| `git revert <commit>` | Advances forward | N/A (creates new commit) | Applies inverse changes | **Yes** |

**Code Example:**  
```bash
# 1. Combine last 2 unpushed commits into 1 clean commit
git reset --soft HEAD~2
git commit -m "feat: complete order validation"

# 2. Discard all local uncommitted changes & last commit (DANGER: destructive)
git reset --hard HEAD~1

# 3. Safely undo a buggy commit already pushed to main
git revert a1b2c3d
git push origin main
```

**Follow-up Questions:**
1. *How do you unstage a single file without discarding its edits?*  
   **Answer:** `git restore --staged <file>` (modern) or `git reset HEAD <file>` (legacy).
2. *Can you revert a merge commit?*  
   **Answer:** Yes, using `git revert -m 1 <merge-commit-hash>`, where `-m 1` tells Git which parent (usually `main`) to keep as the mainline.

**Common Mistake:**  
Using `git reset --hard` on `main` after pushing, then trying to `git push` and getting rejected—or worse, force-pushing and breaking teammates' repositories.

---

### Q12. How do Pull Requests (PRs) work, what should be on a PR code review checklist, and when should you squash commits?

**Difficulty:** Intermediate  
**Priority:** Must Know  

**Interview Answer:**  
A Pull Request (PR) is a collaboration mechanism (in GitHub, Azure Repos, or GitLab) to propose merging a feature branch into a target branch like `main`, triggering automated CI checks and peer code review before integration. A solid PR checklist verifies correctness, edge cases, security (no hardcoded secrets or SQL injection), performance (no N+1 queries in EF Core), unit tests, and clean code/naming. **Squash and Merge** combines all noisy WIP commits from the feature branch into a single clean commit on `main`.

**Detailed Explanation:**  
- **PR Lifecycle:**
  1. Push feature branch → Open PR with clear title, Jira/Azure Boards ticket link, and summary of *why* the change was made.
  2. Automated CI runs build, linters, and unit tests.
  3. Reviewers leave comments (nitpicks vs blocking issues).
  4. Author pushes fixes, gets approval, and merges.
- **PR Code Review Checklist (.NET + Frontend):**
  - **Architecture & Logic:** Single responsibility, proper async/await (no `.Result` / `.Wait()` deadlocks), `CancellationToken` passed to DB/HTTP calls.
  - **Data & Performance:** EF Core `AsNoTracking()` for read-only queries, pagination applied, no N+1 loops, no `SELECT *` / over-fetching.
  - **Security:** Input validation (FluentValidation/DataAnnotations), `[Authorize]` attributes on new endpoints, no secrets/connection strings committed.
  - **Frontend (Angular/React):** Unsubscribed observables (`takeUntilDestroyed` or `async` pipe) to prevent memory leaks, proper loading/error states.
  - **Tests:** Unit/integration tests cover new logic and edge cases.
- **When to Squash vs Merge Commit:**
  - **Squash:** When a feature branch has 15 messy commits (`"wip"`, `"fix build"`, `"review comment"`). Keeps `main` clean with 1 commit per PR/ticket.
  - **Merge Commit (`--no-ff`):** When commits on the feature branch are already curated, atomic, and you want to preserve individual commit granularity.

**Follow-up Questions:**
1. *What makes a PR "too big" and how do you avoid it?*  
   **Answer:** PRs over ~300–400 lines get rubber-stamped ("LGTM"). Break large features into stacked/small PRs (e.g., DB migration + Entity PR, then API endpoint PR, then UI PR).
2. *What is the difference between "Squash and Merge" and "Rebase and Merge" on GitHub?*  
   **Answer:** "Squash and Merge" collapses all branch commits into 1 new commit on `main`; "Rebase and Merge" replays every individual commit from the PR linearly onto `main` without a merge commit.

**Common Mistake:**  
Opening a PR with 40 changed files across unrelated features, no description, and failing CI tests—wasting reviewers' time.

---

### Q13. Explain `dotnet build` vs `dotnet publish`, Debug vs Release configurations, and how `appsettings.Production.json` works in .NET 9/10.

**Difficulty:** Intermediate  
**Priority:** Must Know  

**Interview Answer:**  
`dotnet build` compiles source code into intermediate binaries (`.dll`s) inside `bin/Debug/` or `bin/Release/` for local development and testing. `dotnet publish` compiles the app *and* gathers everything needed for deployment—application binaries, NuGet dependencies, static assets (`wwwroot`), `appsettings.*.json`, and optionally the .NET runtime (self-contained)—into a clean `publish/` folder. **Debug** builds disable compiler optimizations and include full symbols (`.pdb`) for step-through debugging, whereas **Release** builds enable JIT/compiler optimizations for maximum production performance.

**Detailed Explanation:**  
- **Configuration Loading (`appsettings.Production.json`):**
  - ASP.NET Core's `WebApplication.CreateBuilder(args)` automatically loads `appsettings.json` first, then layers `appsettings.{Environment}.json` (e.g., `appsettings.Production.json`) on top, overriding matching keys.
  - Environment is controlled by `ASPNETCORE_ENVIRONMENT` (or `DOTNET_ENVIRONMENT`), which defaults to `Production` if unset!
  - Environment variables and Azure Key Vault / User Secrets override JSON files.
- **Framework-Dependent vs Self-Contained Publish:**
  - **Framework-Dependent (default):** Smaller output; requires the .NET 9/10 Runtime installed on the target server (e.g., via IIS Hosting Bundle).
  - **Self-Contained (`--self-contained true`):** Bundles the .NET runtime with your app; larger output, but runs even if .NET isn't installed on the server.

| Aspect | Debug Configuration | Release Configuration |
| :--- | :--- | :--- |
| **Compiler Optimizations** | Disabled (code executes line-by-line) | Enabled (inlining, dead-code removal) |
| **Preprocessor Symbols** | `DEBUG` and `TRACE` defined | Only `TRACE` defined (`#if DEBUG` excluded) |
| **Debug Symbols (`.pdb`)** | Full (`full` / `portable`) | Minimal (`portable` or stripped) |
| **Performance** | Slower, higher memory usage | Fast, production-ready |
| **Default Output Path** | `bin/Debug/net9.0/` | `bin/Release/net9.0/` |

**Code Example:**  
```bash
# Build in Release mode
dotnet build -c Release

# Framework-dependent publish for IIS / Linux server
dotnet publish -c Release -o ./publish

# Self-contained publish for Windows x64
dotnet publish -c Release -r win-x64 --self-contained true -o ./publish
```

**Follow-up Questions:**
1. *Why should you never store production database passwords directly in `appsettings.Production.json` in Git?*  
   **Answer:** Anyone with repo access can read them. Instead, inject secrets at runtime via Environment Variables, IIS/Azure App Service Configuration, or Azure Key Vault.
2. *What happens if `ASPNETCORE_ENVIRONMENT` is not set on a production IIS server?*  
   **Answer:** ASP.NET Core safely defaults to `Production`, so `appsettings.Production.json` is loaded and developer exception pages are disabled.

**Common Mistake:**  
Deploying the contents of `bin/Debug/net9.0/` to production instead of running `dotnet publish -c Release`, resulting in missing NuGet dependencies, slower execution, and exposed debug info.

---

## Level 3 – Experienced (2–3 Years)

### Q14. What debugging techniques do you use in Visual Studio and Browser DevTools for a .NET + Angular/React full-stack issue?

**Difficulty:** Experienced (2–3 Years)  
**Priority:** Must Know  

**Interview Answer:**  
When debugging a full-stack issue, I first isolate whether the bug is in the frontend, network contract, or backend using Browser DevTools' **Network tab** (checking HTTP status codes, request payloads, CORS headers, and response bodies). On the backend in Visual Studio, I use **Conditional Breakpoints** (e.g., break only when `orderId == 1052` inside a loop), **Watch** and **Immediate** windows to evaluate expressions or test fixes live, **Call Stack** to trace async execution, **Exception Settings** (breaking on thrown exceptions before they're swallowed), and **Hot Reload** to tweak code without restarting the server.

**Detailed Explanation:**  
- **Browser DevTools (Frontend + API Boundary):**
  - **Network Tab:** Filter by `Fetch/XHR`, inspect Status (`400` validation vs `401` expired JWT vs `500` server crash), check `Authorization` header, and use "Copy as cURL / Fetch" to replay requests.
  - **Console & Sources:** Set breakpoints in TypeScript via Source Maps, inspect Angular/React component state.
- **Visual Studio Debugging (Backend):**
  - **Conditional Breakpoints & Tracepoints:** Right-click a breakpoint → *Conditions* (e.g., `user.Role == "Admin"`) or *Actions* (log a message to Output without pausing execution—great for timing/race conditions).
  - **Watch Window:** Pin complex expressions like `dbContext.ChangeTracker.Entries().Count()`.
  - **Immediate Window:** Execute C# expressions at runtime while paused (e.g., `jsonSerializer.Serialize(dto)` or mutating a variable to test an edge case).
  - **Call Stack:** Trace which controller/middleware/service invoked the current method.
  - **Exception Settings (`Ctrl+Alt+E`):** Check "Common Language Runtime Exceptions" to break immediately when an exception is *thrown* (even if caught in a `try/catch` block that hides it).
  - **Hot Reload:** Apply C# or Razor/CSS edits while debugging (`Alt+F10`) without losing in-memory state.

**Practical Example:**  
Suppose an Angular form submits an order and receives a `400 Bad Request` silently. I open Chrome DevTools → Network tab → see the `400` response body showing a `ModelState` validation error on `DeliveryDate` timezone format. I then place a Conditional Breakpoint in Visual Studio's `OrdersController.Create` (`dto.CustomerId == 42`), inspect the bound `dto` in the Watch window, and verify the fix.

**Follow-up Questions:**
1. *How do you debug an issue that only happens on an IIS server and not on `localhost`?*  
   **Answer:** Check structured logs (Serilog/Application Insights/Event Viewer), enable `stdoutLogEnabled="true"` briefly in `web.config` for startup crashes, or use Visual Studio Remote Debugger (`msvsmon.exe`) in staging.
2. *What is the difference between Step Over (`F10`), Step Into (`F11`), and Step Out (`Shift+F11`)?*  
   **Answer:** `F10` executes the current line without entering method calls; `F11` dives into the called method; `Shift+F11` finishes the current method and returns to the caller.

**Common Mistake:**  
Relying solely on `Console.WriteLine` / `console.log` and restarting the app repeatedly instead of using Conditional Breakpoints, the Immediate Window, and the Network tab.

---

### Q15. How do you deploy an ASP.NET Core (.NET 9/10) application to IIS? Explain Application Pools, `.NET Hosting Bundle`, `web.config`, and In-Process vs Out-of-Process hosting.

**Difficulty:** Experienced (2–3 Years)  
**Priority:** Must Know  

**Interview Answer:**  
To host an ASP.NET Core app on IIS (Internet Information Services), you first install the **.NET Hosting Bundle** (which includes the .NET Runtime and the **ASP.NET Core Module – ANCM**). Next, you create an IIS **Application Pool** with `.NET CLR Version` set to **"No Managed Code"** (because CoreCLR runs outside the legacy .NET Framework CLR), point an IIS Site/Application to the `dotnet publish` folder, and ensure `web.config` is present. By default, ASP.NET Core uses **In-Process hosting**, running directly inside `w3wp.exe` for higher throughput, whereas **Out-of-Process** uses IIS as a reverse proxy forwarding requests to Kestrel (`dotnet.exe`).

**Detailed Explanation:**  
- **Why "No Managed Code" in the App Pool?** Legacy ASP.NET 4.x loaded the .NET Framework CLR into `w3wp.exe`. ASP.NET Core uses ANCM (`AspNetCoreModuleV2`) to boot .NET 9/10 instead.
- **In-Process vs Out-of-Process:**
  - **In-Process (`hostingModel="inprocess"`):** Default since .NET Core 3.0. Runs your app inside the IIS worker process (`w3wp.exe`) using `IISHttpServer`. Faster because there is no local HTTP hop between IIS and Kestrel.
  - **Out-of-Process (`hostingModel="outofprocess"`):** IIS acts strictly as a reverse proxy forwarding HTTP traffic to a separate `dotnet.exe` process running Kestrel. Useful if you need multiple apps sharing an App Pool (not recommended) or specific Kestrel-only features.
- **`web.config`:** Automatically generated by `dotnet publish`. It configures `AspNetCoreModuleV2` and tells IIS which `.dll` to launch.

**Code Example:**  
```xml
<!-- Auto-generated web.config for ASP.NET Core on IIS -->
<?xml version="1.0" encoding="utf-8"?>
<configuration>
  <location path="." inheritInChildApplications="false">
    <system.webServer>
      <handlers>
        <add name="aspNetCore" path="*" verb="*" modules="AspNetCoreModuleV2" resourceType="Unspecified" />
      </handlers>
      <aspNetCore processPath="dotnet"
                  arguments=".\MyApi.dll"
                  stdoutLogEnabled="false"
                  stdoutLogFile=".\logs\stdout"
                  hostingModel="inprocess" />
    </system.webServer>
  </location>
</configuration>
```

**Follow-up Questions:**
1. *What error do you get on IIS if the .NET Hosting Bundle is missing or outdated?*  
   **Answer:** Usually `HTTP Error 500.19` (cannot read `web.config` because `aspNetCore` module is unknown) or `HTTP Error 500.31` (specified version of Microsoft.AspNetCore.App was not found).
2. *Should two ASP.NET Core In-Process apps share the same IIS Application Pool?*  
   **Answer:** No! Only one In-Process ASP.NET Core app can run per Application Pool; each app must have its own dedicated App Pool.

**Common Mistake:**  
Leaving the IIS Application Pool set to `.NET CLR Version v4.0` instead of `No Managed Code`, or forgetting to grant `IIS_IUSRS` / `IIS AppPool\<PoolName>` read/write permissions on log or upload folders.

---

### Q16. How do you achieve near-zero-downtime deployments on IIS using `app_offline.htm` or blue-green/slot strategies?

**Difficulty:** Experienced (2–3 Years)  
**Priority:** Frequently Asked  

**Interview Answer:**  
On Windows IIS, running `w3wp.exe` locks `.dll` files, so copying new publish files directly fails with "file in use" errors. For single-server IIS deployments, dropping an `app_offline.htm` file into the site's root directory tells the ASP.NET Core Module to gracefully shut down the app, release all file locks, and serve that maintenance page to incoming users. Once the new files are copied, deleting `app_offline.htm` restarts the app on the next request. For true zero-downtime, teams use **Blue-Green deployments** (two IIS sites/ports behind a load balancer or ARR) or **Azure App Service Deployment Slots**.

**Detailed Explanation:**  
1. **`app_offline.htm` Pattern (Automated via CI/CD or PowerShell):**
   - Step 1: Copy `app_offline.htm` (e.g., a clean "Updating, back in 10 seconds" page) to the IIS physical path.
   - Step 2: Wait 2–5 seconds for ANCM to drain active requests and release DLL locks.
   - Step 3: Mirror/copy the new `publish/` folder (excluding `app_offline.htm`).
   - Step 4: Delete `app_offline.htm`. The very next HTTP request boots the updated app.
2. **True Zero-Downtime (Blue-Green / Load Balancer):**
   - Maintain two identical servers or IIS sites (Blue = live, Green = idle).
   - Deploy and warm up Green (hit `/health` endpoint), then switch the Load Balancer (Nginx, F5, AWS ALB, or IIS ARR) to route traffic to Green.

**Code Example:**  
```powershell
# PowerShell deployment snippet for IIS using app_offline.htm
$sitePath = "C:\inetpub\wwwroot\MyApi"
$publishPath = "C:\builds\MyApi\publish"

"<html><body><h3>System updating. Please refresh in a moment.</h3></body></html>" | Out-File "$sitePath\app_offline.htm"
Start-Sleep -Seconds 3

robocopy $publishPath $sitePath /MIR /XF app_offline.htm web.config

Remove-Item "$sitePath\app_offline.htm" -Force
```

**Follow-up Questions:**
1. *Why do we sometimes exclude `web.config` or `appsettings.Production.json` during `robocopy`?*  
   **Answer:** If server-specific settings (like `ASPNETCORE_ENVIRONMENT` or connection strings) were configured directly on the server's files, `/MIR` would overwrite or delete them unless excluded or managed via CI/CD variables.
2. *What happens to in-memory sessions or `IMemoryCache` when `app_offline.htm` restarts the App Pool?*  
   **Answer:** They are wiped. That's why production apps should use stateless JWTs or distributed caching (Redis / SQL Server cache) instead of in-memory state.

**Common Mistake:**  
Manually stopping the entire IIS server (affecting all hosted sites) instead of using `app_offline.htm` or stopping only the specific Application Pool.

---

### Q17. Explain CI/CD fundamentals: Continuous Integration vs Continuous Delivery vs Continuous Deployment, and walk through a typical .NET + Angular pipeline.

**Difficulty:** Experienced (2–3 Years)  
**Priority:** Must Know  

**Interview Answer:**  
**Continuous Integration (CI)** is the practice of automatically building and testing every code commit/PR pushed to the repository so integration bugs are caught immediately. **Continuous Delivery (CD)** extends CI by automatically packaging and deploying validated artifacts to staging/QA environments, with a manual approval gate before production. **Continuous Deployment** removes the manual gate—every commit that passes all automated tests deploys straight to production. A typical .NET + Angular pipeline has Restore, Build, Test, Publish/Artifact, and Deploy stages.

**Detailed Explanation:**  
- **Typical .NET 9 + Angular CI/CD Pipeline Stages:**
  1. **Trigger:** PR opened or code pushed to `main`.
  2. **Backend CI:** `dotnet restore` → `dotnet build -c Release --no-restore` → `dotnet test --no-build` → `dotnet publish -c Release`.
  3. **Frontend CI:** `npm ci` (clean install from `package-lock.json`) → `npm run lint` → `npm test -- --watch=false` → `ng build --configuration production`.
  4. **Security / Quality Gates (Optional):** SonarQube scan, `dotnet list package --vulnerable`.
  5. **Publish Artifacts:** Zip/upload `publish/` and `dist/` artifacts.
  6. **CD (Deploy):** Deploy to Dev/Staging → Run smoke/health checks → Manual approval (Delivery) → Deploy to Production (IIS / Azure App Service / Docker).

**Practical Example:**  
In an enterprise project using Azure Pipelines or GitHub Actions, we use `npm ci` instead of `npm install` in CI so the build uses exact locked dependency versions and fails fast if `package-lock.json` is out of sync with `package.json`.

**Follow-up Questions:**
1. *Why use `npm ci` instead of `npm install` in CI pipelines?*  
   **Answer:** `npm ci` deletes `node_modules`, installs strictly from `package-lock.json`, never modifies the lockfile, and is faster and reproducible.
2. *How do you handle EF Core database migrations in a CI/CD pipeline?*  
   **Answer:** Generate an idempotent SQL script (`dotnet ef migrations script --idempotent`) during CI and apply it in the CD stage before starting the new app version, rather than running `Database.Migrate()` on app startup across multiple instances.

**Common Mistake:**  
Confusing Continuous Delivery with Continuous Deployment, or deploying without running automated tests (`dotnet test`) in the CI stage.

---

### Q18. How do GitHub Actions and Branch Protection rules work together to enforce code quality in a repository?

**Difficulty:** Experienced (2–3 Years)  
**Priority:** Frequently Asked  

**Interview Answer:**  
**GitHub Actions** is a YAML-based CI/CD automation engine inside GitHub that runs workflows on events like `push` or `pull_request`. **Branch Protection rules** (or Rulesets) lock down critical branches like `main` so no one can push directly or bypass quality gates. When combined, Branch Protection requires a Pull Request, at least 1–2 peer approvals, and **required status checks** (such as a passing GitHub Actions `build-and-test` workflow) before the "Merge" button is enabled.

**Detailed Explanation:**  
- **Key Branch Protection Settings on `main`:**
  - *Require a pull request before merging* (blocks direct `git push origin main`).
  - *Require approvals* (e.g., 1+ reviewer, dismiss stale approvals when new commits are pushed).
  - *Require status checks to pass before merging* (links directly to GitHub Actions job names).
  - *Require branches to be up to date before merging* (ensures PR is tested against latest `main`).
  - *Do not allow bypassing the above settings* (even for admins, if desired).

**Code Example:**  
```yaml
# .github/workflows/dotnet-ci.yml
name: .NET CI

on:
  pull_request:
    branches: [ "main" ]
  push:
    branches: [ "main" ]

jobs:
  build-and-test:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4
      - name: Setup .NET 9
        uses: actions/setup-dotnet@v4
        with:
          dotnet-version: '9.0.x'
      - run: dotnet restore
      - run: dotnet build --no-restore -c Release
      - run: dotnet test --no-build -c Release
```

**Follow-up Questions:**
1. *How do you store API keys or deployment passwords in GitHub Actions?*  
   **Answer:** In **GitHub Secrets** (Repository or Environment secrets), accessed in YAML via `${{ secrets.DEPLOY_PASSWORD }}`, which are automatically masked in build logs.
2. *What is the difference between `on: push` and `on: pull_request`?*  
   **Answer:** `push` runs after commits hit a branch; `pull_request` runs on a temporary merge commit between the PR branch and `main` before merging.

**Common Mistake:**  
Setting up a GitHub Actions CI workflow that fails on broken tests, but forgetting to mark that job as a **Required Status Check** in Branch Protection—allowing developers to merge red PRs anyway.

---

### Q19. How do you use `git cherry-pick` in a real-world production hotfix scenario without bringing unfinished feature commits into `main`?

**Difficulty:** Experienced (2–3 Years)  
**Priority:** Frequently Asked  

**Interview Answer:**  
`git cherry-pick <commit-hash>` copies a single specific commit from one branch and applies it as a brand-new commit onto your current branch. In a production hotfix scenario, if a developer accidentally fixed a critical bug inside a feature branch that also has 10 unfinished commits, we create a `hotfix/` branch from `main`, `git cherry-pick` *only* that bug-fix commit hash onto the hotfix branch, test it, and merge the hotfix PR into `main` without pulling in any unfinished feature code.

**Detailed Explanation:**  
- Because `cherry-pick` creates a **new commit** (with a new SHA hash) on the target branch, it does not drag along parent commits from the source branch.
- Using `git cherry-pick -x <hash>` appends `(cherry picked from commit <hash>)` to the commit message, which is great for traceability.

**Code Example:**  
```bash
# Find the exact bug-fix commit hash on the feature branch
git log feature/new-checkout --oneline

# Switch to main and create a clean hotfix branch
git switch main
git pull origin main
git switch -c hotfix/null-tax-fix

# Apply ONLY the specific fix commit (e.g., 9f8e7d6)
git cherry-pick -x 9f8e7d6

# Push and open PR to main
git push -u origin hotfix/null-tax-fix
```

**Follow-up Questions:**
1. *What happens later when `feature/new-checkout` is merged into `main`?*  
   **Answer:** Git is usually smart enough to recognize identical changes and skip them, though if surrounding lines changed, you may get a minor conflict that resolves cleanly.
2. *Can you cherry-pick a range of commits?*  
   **Answer:** Yes, `git cherry-pick A..B` (excludes `A`, includes `B`) or `git cherry-pick A^..B` (includes `A` through `B`).

**Common Mistake:**  
Trying to `git merge feature/new-checkout` into `main` just to get one bug fix, accidentally deploying half-finished features to production.

---

### Q20. You accidentally committed a sensitive `appsettings.Development.json` connection string or API key to Git. How do you handle it?

**Difficulty:** Experienced (2–3 Years)  
**Priority:** Must Know  

**Interview Answer:**  
First and foremost, if the commit was already pushed to a remote repository (especially public or shared), **assume the secret is compromised and rotate/revoke the API key or password immediately**. Removing it from Git history alone is not enough because bots or caches may have already read it. Second, remove the secret from the latest commit (and add the file to `.gitignore`), or if it must be scrubbed from past commits, use `git filter-repo` (or BFG Repo-Cleaner) and force-push—followed by coordinating with teammates to re-clone.

**Detailed Explanation:**  
- **Case 1: Committed locally, NOT pushed yet:**
  - Remove the secret, `git add`, and `git commit --amend` (if it was the last commit), or use `git rebase -i` to edit/drop the commit.
- **Case 2: Already pushed:**
  1. **Rotate the secret immediately** (regenerate SQL password, JWT key, or API key).
  2. Remove the file from Git tracking without deleting it locally: `git rm --cached appsettings.Development.json`.
  3. Add it to `.gitignore` and commit.
  4. Use `dotnet user-secrets` locally for development secrets so they live outside the repo folder (`%APPDATA%\Microsoft\UserSecrets\`).

**Code Example:**  
```bash
# Stop tracking a committed secrets file while keeping it on disk
git rm --cached appsettings.Development.json
echo "appsettings.Development.json" >> .gitignore
git add .gitignore
git commit -m "chore: untrack local secrets file and update gitignore"

# Better practice: use .NET User Secrets for local dev
dotnet user-secrets init
dotnet user-secrets set "ConnectionStrings:DefaultConnection" "Server=.;Database=DevDb;..."
```

**Follow-up Questions:**
1. *Why doesn't adding a file to `.gitignore` stop Git from tracking it?*  
   **Answer:** `.gitignore` only ignores *untracked* files. If a file was already committed, you must run `git rm --cached <file>` first.
2. *How do GitHub Secret Scanning / Push Protection help prevent this?*  
   **Answer:** GitHub automatically scans pushes for known token patterns (Azure, AWS, Stripe, GitHub PATs) and blocks the push before the secret ever enters the repository.

**Common Mistake:**  
Simply deleting the secret in a *new* commit and thinking it's safe—the secret is still plainly visible in `git log -p` of the previous commit!

---

## Level 4 – Tricky and Follow-up Questions

### Q21. If you ran `git reset --hard` by mistake and lost local commits, is your code gone forever? How does `git reflog` save you?

**Difficulty:** Tricky / Follow-up  
**Priority:** Must Know  

**Interview Answer:**  
No, committed code is almost never lost immediately after `git reset --hard`. Git maintains a local **Reference Log (`git reflog`)** that records every movement of `HEAD` and branch pointers (commits, resets, rebases, checkouts) for ~30–90 days before garbage collection (`git gc`) cleans up unreachable objects. By running `git reflog`, you can find the commit hash right before the accidental reset and restore it with `git reset --hard <hash>` or `git switch -c recovery <hash>`. *(Note: uncommitted changes that were never `git commit`-ed or `git stash`-ed cannot be recovered by `reflog`.)*

**Detailed Explanation:**  
Even though `git reset --hard HEAD~2` moves the branch pointer backward, the old commit objects still sit inside `.git/objects` as "dangling commits" until Git's garbage collector runs. `git reflog` is your local safety net.

**Code Example:**  
```bash
# View the history of HEAD movements
git reflog
# Output:
# a1b2c3d HEAD@{0}: reset: moving to HEAD~2
# f9e8d7c HEAD@{1}: commit: feat: implement PDF invoice export  <-- Lost commit!
# 1234567 HEAD@{2}: commit: feat: add invoice DTO

# Recover the lost commits
git reset --hard f9e8d7c
# Or safely inspect in a new branch first:
git switch -c rescue-branch f9e8d7c
```

**Follow-up Questions:**
1. *What if you ran `git reset --hard` on uncommitted working directory changes?*  
   **Answer:** Uncommitted changes were never stored as Git commit objects, so `reflog` cannot recover them (unless you had staged them via `git add`, in which case dangling blobs might still be in `.git/objects` via `git fsck`, or your IDE's Local History has them).
2. *Is `git reflog` shared with teammates when you push?*  
   **Answer:** No, `reflog` is strictly local to your machine.

**Common Mistake:**  
Panicking and deleting the local folder or re-cloning the repo after a bad reset/rebase—which actually *does* destroy your local `reflog` and unpushed dangling commits.

---

### Q22. What happens if you rebase a branch that has already been pushed and pulled by teammates? Why does `git push --force-with-lease` exist instead of `--force`?

**Difficulty:** Tricky / Follow-up  
**Priority:** Frequently Asked  

**Interview Answer:**  
Rebasing rewrites commit hashes, so your local branch and the remote branch now have diverged histories, causing a normal `git push` to be rejected. If you run `git push --force`, you blindly overwrite the remote branch—potentially erasing new commits a teammate just pushed while you were rebasing. `git push --force-with-lease` is the safe alternative: it checks whether the remote branch still matches the commit your local repo last fetched (`origin/<branch>`). If a teammate pushed new work in the meantime, `--force-with-lease` rejects the push so you don't overwrite their code.

**Detailed Explanation:**  
- **When is force-pushing acceptable?** Only on your *own* personal feature/PR branch (e.g., after an interactive rebase or `git commit --amend` to address PR feedback), and always using `--force-with-lease`.
- **When is it never acceptable?** On `main`, `develop`, or shared release branches.

**Code Example:**  
```bash
# After cleaning up your own PR branch with rebase:
git push --force-with-lease origin feature/my-pr-branch
```

**Follow-up Questions:**
1. *What is the trap with `--force-with-lease` if you have a background auto-fetch tool (like VS Code GitLens)?*  
   **Answer:** If your IDE silently runs `git fetch` in the background, your local `origin/branch` pointer updates automatically, which can trick `--force-with-lease` into thinking you've seen the teammate's commit! (`--force-if-includes` in Git 2.30+ adds an extra check for this.)
2. *How do you recover if a teammate force-pushed over your commits?*  
   **Answer:** Use `git reflog` locally to find your commits, or fetch and merge/cherry-pick them back.

**Common Mistake:**  
Using `git push -f` out of habit whenever Git rejects a push, instead of investigating *why* the histories diverged or using `--force-with-lease`.

---

### Q23. Why does `git checkout` vs `git switch` / `git restore` exist in modern Git, and what is a "Detached HEAD" state?

**Difficulty:** Tricky / Follow-up  
**Priority:** Frequently Asked  

**Interview Answer:**  
`git checkout` historically did two completely unrelated jobs: switching branches and discarding uncommitted file changes, which made it easy to accidentally wipe edits. Git 2.23 split this into `git switch` (for branches) and `git restore` (for working tree/staged files). A **Detached HEAD** state happens when `HEAD` points directly to a specific commit hash (or tag like `v1.0.0`) instead of a branch name. If you make new commits while in Detached HEAD and then switch back to `main`, those commits become orphaned and won't belong to any branch unless you create a branch there.

**Detailed Explanation:**  
- **How you enter Detached HEAD:** Running `git checkout <commit-hash>` or `git switch --detach <tag>` to inspect an older release.
- **How to save work made in Detached HEAD:** Run `git switch -c fix-from-old-tag` before leaving, which attaches a new branch pointer to your commits.

**Code Example:**  
```bash
# Modern equivalents of overloaded `git checkout`
git switch -c feature/auth          # Was: git checkout -b feature/auth
git restore Program.cs              # Was: git checkout -- Program.cs
git restore --staged Program.cs     # Was: git reset HEAD Program.cs

# If you are in Detached HEAD and want to keep commits you just made:
git switch -c rescue-detached-work
```

**Follow-up Questions:**
1. *If you accidentally switch away from Detached HEAD without creating a branch, how do you recover those commits?*  
   **Answer:** Run `git reflog`, locate the commit hash you were on, and run `git switch -c rescue-branch <hash>`.
2. *When is Detached HEAD intentionally used?*  
   **Answer:** Inside CI/CD pipelines (GitHub Actions / Azure Pipelines checks out the exact commit SHA) or during `git bisect` when hunting down which commit introduced a bug.

**Common Mistake:**  
Ignoring the "You are in 'detached HEAD' state" warning, making 3 commits, running `git switch main`, and thinking the commits are now on `main`.

---

### Q24. In IIS deployment of a .NET + Angular SPA, why do you get a 404 error when refreshing an Angular route like `/dashboard/users` even though the app loads at `/`? How do you fix it in `web.config` or ASP.NET Core?

**Difficulty:** Tricky / Follow-up  
**Priority:** Must Know  

**Interview Answer:**  
When you navigate inside an Angular/React SPA (Single Page Application), client-side routing updates the browser URL to `/dashboard/users` without requesting anything from the server. However, when you hit **F5 (Refresh)** or open `/dashboard/users` directly, the browser sends an HTTP `GET /dashboard/users` request to IIS/ASP.NET Core. Because there is no physical folder/file at `wwwroot/dashboard/users`, IIS returns a `404 Not Found`. You fix this by configuring **SPA Fallback Routing**: either via `app.MapFallbackToFile("index.html")` in ASP.NET Core's `Program.cs`, or via an IIS URL Rewrite rule in `web.config` (if hosted as a pure static site on IIS).

**Detailed Explanation:**  
- **Option 1: ASP.NET Core hosting the Angular/React `dist/` in `wwwroot`:**
  - `app.UseStaticFiles()` serves existing files (`main.js`, `styles.css`, `/api/...` routes).
  - `app.MapFallbackToFile("index.html")` catches any unmatched GET route and serves `index.html`, letting Angular's Router take over on the client.
- **Option 2: Standalone IIS Static Site (requires IIS URL Rewrite Module):**
  - If the requested path is not a real file (`{REQUEST_FILENAME}` is not a file/directory) and not an `/api/` call, rewrite internally to `/index.html`.

**Code Example:**  
```csharp
// Fix in ASP.NET Core Program.cs
app.UseDefaultFiles();
app.UseStaticFiles();
app.MapControllers();

// Must come AFTER MapControllers() so /api/* still hits controllers!
app.MapFallbackToFile("index.html");
```

```xml
<!-- Fix in IIS web.config for standalone Angular/React static site -->
<system.webServer>
  <rewrite>
    <rules>
      <rule name="Angular Routes" stopProcessing="true">
        <match url=".*" />
        <conditions logicalGrouping="MatchAll">
          <add input="{REQUEST_FILENAME}" matchType="IsFile" negate="true" />
          <add input="{REQUEST_FILENAME}" matchType="IsDirectory" negate="true" />
          <add input="{REQUEST_URI}" pattern="^/(api)" negate="true" />
        </conditions>
        <action type="Rewrite" url="/index.html" />
      </rule>
    </rules>
  </rewrite>
</system.webServer>
```

**Follow-up Questions:**
1. *What happens if you place `app.MapFallbackToFile("index.html")` BEFORE `app.MapControllers()` or forget the `/api` exclusion?*  
   **Answer:** Non-existent `/api/missing` calls might return `200 OK` with `index.html` HTML instead of a proper `404` JSON error.
2. *In Angular, what is the older alternative to PathLocationStrategy that avoids server rewrite rules?*  
   **Answer:** `HashLocationStrategy` (URLs like `/#/dashboard/users`), because browsers never send the `#` fragment to the server—though clean path URLs with fallback routing are preferred for SEO and modern apps.

**Common Mistake:**  
Testing the Angular/React app only by clicking links from `/` and shipping to IIS without ever testing a browser refresh (`F5`) on a nested route.

---

## Quick Revision Cheat Sheet

### 1. Essential Git Commands at a Glance
| Task | Modern Command |
| :--- | :--- |
| Clone / Init repo | `git clone <url>` / `git init` |
| Check state & changes | `git status` / `git diff` / `git diff --staged` |
| Stage & commit | `git add <file>` (or `-p`) → `git commit -m "msg"` |
| Switch / create branch | `git switch <branch>` / `git switch -c <new>` |
| Discard file edits | `git restore <file>` |
| Unstage a file | `git restore --staged <file>` |
| Fetch vs Pull | `git fetch origin` (safe inspect) vs `git pull --rebase` |
| Stash work | `git stash push -u -m "msg"` → `git stash list` → `git stash pop` |
| Copy 1 commit | `git cherry-pick -x <hash>` |
| Undo pushed commit safely | `git revert <hash>` |
| Undo local commit | `git reset --soft HEAD~1` (keep staged) / `--mixed` / `--hard` |
| Recover after bad reset | `git reflog` → `git reset --hard <hash>` |
| Force push safely (PR branch) | `git push --force-with-lease` |

### 2. Core Rules & Mental Models
- **Git Object Model:** **Blob** (file content) → **Tree** (folder/filenames) → **Commit** (snapshot + parent + metadata). Branches are just 41-byte pointers.
- **Golden Rule of Rebasing:** Never rebase a shared/public branch (`main`). Rebase only your local feature branch.
- **TFS/TFVC vs Git:** TFVC is centralized (check-in/check-out, server-side **Shelvesets**, file locking); Git is distributed (local commits, lightweight branches, `git stash`, PRs).
- **Branching Strategies:** **Git Flow** (versioned releases) | **GitHub Flow** (web apps/continuous delivery) | **Trunk-Based** (tiny branches + Feature Flags).
- **VS vs VS Code:** Visual Studio for `.NET` backend, profilers, IIS publish, legacy `.NET Framework`; VS Code for Angular/React/Flutter & lightweight CLI workflows.
- **Build & Publish:** `dotnet build` compiles for dev; `dotnet publish -c Release` packages for deployment. `appsettings.Production.json` overrides `appsettings.json` when `ASPNETCORE_ENVIRONMENT=Production` (default).
- **IIS Deployment Checklist:**
  1. Install **.NET Hosting Bundle** (Runtime + ANCM).
  2. Set IIS App Pool `.NET CLR Version` = **No Managed Code** (1 app per App Pool for In-Process).
  3. Deploy via `app_offline.htm` (releases DLL locks) or Blue-Green slots.
  4. Configure `MapFallbackToFile("index.html")` or IIS URL Rewrite for Angular/React SPA routes.
- **CI/CD:** **CI** (auto build + test on PR/commit) → **Continuous Delivery** (auto stage + manual prod gate) → **Continuous Deployment** (auto to prod). Use `npm ci` + `dotnet test` + GitHub Branch Protection Required Checks.
