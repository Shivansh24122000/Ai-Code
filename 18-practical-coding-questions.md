# Section 5: Practical Coding Interview Preparation (2–3 Years Experience)

> **Target Profile:** .NET Full-Stack Developer (2–3 Years Experience)  
> **Tech Stack Baseline:** .NET 9 / C# 13, Entity Framework Core (EF Core) 9, MS SQL Server, JavaScript (ES6+), React 18/19, ASP.NET Core Web API  
> **Total Problems:** 36 Hands-On Coding, SQL, Output-Based, Web API, and Debugging Scenarios

---

## Table of Contents

1. [C# Coding Problems (P1–P4)](#1-c-coding-problems)
2. [String Manipulation (P5–P8)](#2-string-manipulation)
3. [Arrays and Collections (P9–P12)](#3-arrays-and-collections)
4. [LINQ-Based Problems (P13–P16)](#4-linq-based-problems)
5. [Basic Data Structures and Algorithms (P17–P20)](#5-basic-data-structures-and-algorithms)
6. [SQL Query Problems (P21–P25)](#6-sql-query-problems)
7. [JavaScript Coding and Output-Based Questions (P26–P31)](#7-javascript-coding-and-output-based-questions)
8. [ASP.NET Core Web API Implementation Scenarios (P32–P33)](#8-aspnet-core-web-api-implementation-scenarios)
9. [Debugging and Error-Fixing Scenarios (P34–P36)](#9-debugging-and-error-fixing-scenarios)
10. [Quick Revision Cheat Sheet](#10-quick-revision-cheat-sheet)

---

## 1. C# Coding Problems

### P1. Character / Element Frequency Counter
**Difficulty:** Beginner | **Priority:** Must Know

**Problem Statement:**  
Given an array of integers (or a string), count the frequency of each unique element and return them in descending order of frequency. If two elements have the same frequency, sort them by their natural ascending order.

**Sample Input:**
```text
nums = [4, 5, 6, 5, 4, 3, 4]
```

**Expected Output:**
```text
4 -> 3
5 -> 2
3 -> 1
6 -> 1
```

**Solution (C# 13 / .NET 9):**
```csharp
using System;
using System.Collections.Generic;
using System.Linq;

public static class FrequencyCounter
{
    public static IEnumerable<(int Value, int Count)> GetFrequencies(int[] nums)
    {
        if (nums is null || nums.Length == 0)
            return [];

        var counts = new Dictionary<int, int>();

        foreach (int num in nums)
        {
            counts[num] = counts.GetValueOrDefault(num) + 1;
        }

        return counts
            .OrderByDescending(kvp => kvp.Value)
            .ThenBy(kvp => kvp.Key)
            .Select(kvp => (kvp.Key, kvp.Value));
    }
}
```

**Step-by-Step Explanation:**
1. Guard against `null` or empty arrays using C# 12+ collection expressions (`[]`).
2. Use a `Dictionary<int, int>` to store each number as the key and its occurrence count as the value.
3. `counts.GetValueOrDefault(num) + 1` avoids an extra `ContainsKey` lookup and cleanly initializes missing keys to `0`.
4. Sort the dictionary entries by frequency descending (`OrderByDescending`), then by value ascending (`ThenBy`) for tie-breaking.

**Time & Space Complexity:**
- **Time Complexity:** $O(n + k \log k)$, where $n$ is the array length and $k$ is the number of unique elements (sorting $k$ keys).
- **Space Complexity:** $O(k)$ for the dictionary.

**Alternative Approach:**
- Using **Language Integrated Query (LINQ)** directly: `nums.GroupBy(x => x).Select(g => (Value: g.Key, Count: g.Count())).OrderByDescending(x => x.Count).ThenBy(x => x.Value)`. Slightly more concise, though `GroupBy` allocates grouping objects internally.
- In .NET 9+, `nums.CountBy(x => x)` is a built-in LINQ method that returns `IEnumerable<KeyValuePair<TKey, int>>` without allocating full `IGrouping` collections.

---

### P2. Find the Second Largest Element in an Array (Single Pass)
**Difficulty:** Beginner | **Priority:** Must Know

**Problem Statement:**  
Given an integer array, find the second largest **distinct** element without sorting the array. If no second largest distinct element exists, throw an `InvalidOperationException` or return `null`.

**Sample Input:**
```text
nums = [12, 35, 1, 10, 34, 35]
```

**Expected Output:**
```text
34
```

**Solution (C# 13):**
```csharp
public static int? FindSecondLargest(int[] nums)
{
    if (nums is null || nums.Length < 2)
        return null;

    int? first = null;
    int? second = null;

    foreach (int num in nums)
    {
        if (first is null || num > first)
        {
            second = first;
            first = num;
        }
        else if (num < first && (second is null || num > second))
        {
            second = num;
        }
    }

    return second;
}
```

**Step-by-Step Explanation:**
1. Initialize `first` and `second` as `null` (using `int?` avoids edge-case bugs when the array contains `int.MinValue`).
2. Iterate through each element `num`:
   - If `num` is greater than `first`, demote `first` to `second` and update `first = num`.
   - Else if `num` is strictly less than `first` (to ensure distinctness) and greater than `second`, update `second = num`.
3. If all elements are identical (e.g., `[5, 5, 5]`), `second` remains `null`.

**Time & Space Complexity:**
- **Time Complexity:** $O(n)$ — single pass through the array.
- **Space Complexity:** $O(1)$ — only two variables used.

**Alternative Approach:**
- `nums.Distinct().OrderByDescending(x => x).Skip(1).FirstOrDefault()` — readable in LINQ, but takes $O(n \log n)$ time and $O(n)$ space. Interviewers specifically test the $O(n)$ single-pass solution.

---

### P3. Valid Anagram Check
**Difficulty:** Beginner | **Priority:** Frequently Asked

**Problem Statement:**  
Given two strings `s` and `t`, return `true` if `t` is an anagram of `s` (case-insensitive, ignoring spaces), and `false` otherwise.

**Sample Input:**
```text
s = "Listen", t = "Silent"
```

**Expected Output:**
```text
true
```

**Solution (C# 13):**
```csharp
public static bool IsAnagram(string s, string t)
{
    if (s is null || t is null)
        return false;

    // Normalize: remove whitespace and convert to lowercase
    Span<int> counts = stackalloc int[26];
    int lenS = 0, lenT = 0;

    foreach (char c in s)
    {
        if (char.IsWhiteSpace(c)) continue;
        char lower = char.ToLowerInvariant(c);
        if (lower is < 'a' or > 'z') return false;
        counts[lower - 'a']++;
        lenS++;
    }

    foreach (char c in t)
    {
        if (char.IsWhiteSpace(c)) continue;
        char lower = char.ToLowerInvariant(c);
        if (lower is < 'a' or > 'z') return false;
        counts[lower - 'a']--;
        lenT++;
    }

    if (lenS != lenT) return false;

    foreach (int count in counts)
    {
        if (count != 0) return false;
    }

    return true;
}
```

**Step-by-Step Explanation:**
1. Use `Span<int>` with `stackalloc int[26]` for zero-heap-allocation frequency tracking of English letters `a–z`.
2. Increment counts for characters in `s` (ignoring whitespace) and decrement for characters in `t`.
3. Verify total non-whitespace lengths match and every bucket in `counts` equals `0`.

**Time & Space Complexity:**
- **Time Complexity:** $O(n + m)$, where $n$ and $m$ are the lengths of `s` and `t`.
- **Space Complexity:** $O(1)$ (fixed 26-element stack-allocated array).

**Alternative Approach:**
- For full Unicode support (not just ASCII `a–z`), replace `stackalloc int[26]` with `Dictionary<char, int>`.
- Sorting both normalized strings (`OrderBy(c => c).SequenceEqual(...)`) is $O(n \log n)$ time and $O(n)$ space.

---

### P4. Thread-Safe LRU (Least Recently Used) Cache
**Difficulty:** Experienced (2–3 Years) | **Priority:** Frequently Asked

**Problem Statement:**  
Design and implement a generic, thread-safe **Least Recently Used (LRU)** cache with a fixed capacity that supports `Get(key)` and `Put(key, value)` operations in $O(1)$ average time complexity.

**Sample Input:**
```text
var cache = new LruCache<int, string>(2);
cache.Put(1, "A");
cache.Put(2, "B");
cache.Get(1);       // returns "A", 1 becomes most recently used
cache.Put(3, "C");  // evicts key 2 (least recently used)
cache.Get(2);       // returns null / default
```

**Expected Output:**
```text
Get(1) -> "A"
Get(2) -> null
```

**Solution (C# 13 / .NET 9):**
```csharp
using System;
using System.Collections.Generic;
using System.Threading;

public sealed class LruCache<TKey, TValue> where TKey : notnull
{
    private readonly int _capacity;
    private readonly Dictionary<TKey, LinkedListNode<(TKey Key, TValue Value)>> _map;
    private readonly LinkedList<(TKey Key, TValue Value)> _list = new();
    private readonly Lock _lock = new(); // .NET 9 System.Threading.Lock

    public LruCache(int capacity)
    {
        if (capacity <= 0)
            throw new ArgumentOutOfRangeException(nameof(capacity), "Capacity must be positive.");

        _capacity = capacity;
        _map = new Dictionary<TKey, LinkedListNode<(TKey, TValue)>>(capacity);
    }

    public bool TryGet(TKey key, out TValue? value)
    {
        lock (_lock)
        {
            if (_map.TryGetValue(key, out var node))
            {
                _list.Remove(node);
                _list.AddFirst(node);
                value = node.Value.Value;
                return true;
            }

            value = default;
            return false;
        }
    }

    public void Put(TKey key, TValue value)
    {
        lock (_lock)
        {
            if (_map.TryGetValue(key, out var existingNode))
            {
                existingNode.Value = (key, value);
                _list.Remove(existingNode);
                _list.AddFirst(existingNode);
                return;
            }

            if (_map.Count >= _capacity)
            {
                var lruNode = _list.Last!;
                _map.Remove(lruNode.Value.Key);
                _list.RemoveLast();
            }

            var newNode = new LinkedListNode<(TKey, TValue)>((key, value));
            _list.AddFirst(newNode);
            _map[key] = newNode;
        }
    }
}
```

**Step-by-Step Explanation:**
1. **Data Structures:** Combine a `Dictionary<TKey, LinkedListNode<...>>` for $O(1)$ lookups with a doubly-linked `LinkedList` to maintain access order in $O(1)$.
2. **Most Recently Used (MRU)** items live at the front (`AddFirst`), while the **LRU** item is at the tail (`Last`).
3. On `TryGet`, if found, move the node to the front.
4. On `Put`, if the key exists, update its value and move to front. If at capacity, remove `Last` from both `_list` and `_map`, then insert the new node at the front.
5. **Thread Safety:** Use .NET 9's `System.Threading.Lock` (faster and more explicit than locking on `new object()`).

**Time & Space Complexity:**
- **Time Complexity:** $O(1)$ for both `TryGet` and `Put`.
- **Space Complexity:** $O(C)$, where $C$ is the cache capacity.

**Alternative Approach:**
- In real-world ASP.NET Core applications, use `IMemoryCache` with `SizeLimit` and `Priority = CacheItemPriority.Normal` rather than writing a custom cache from scratch.

---

## 2. String Manipulation

### P5. Reverse Words in a Sentence
**Difficulty:** Beginner | **Priority:** Must Know

**Problem Statement:**  
Given a string `s`, reverse the order of words. Words are separated by one or more spaces. The returned string should have only a single space separating words and no leading or trailing spaces.

**Sample Input:**
```text
s = "  the   sky is  blue  "
```

**Expected Output:**
```text
"blue is sky the"
```

**Solution (C# 13):**
```csharp
public static string ReverseWords(string s)
{
    if (string.IsNullOrWhiteSpace(s))
        return string.Empty;

    var words = s.Split(' ', StringSplitOptions.RemoveEmptyEntries);
    Array.Reverse(words);
    return string.Join(' ', words);
}
```

**Step-by-Step Explanation:**
1. `Split(' ', StringSplitOptions.RemoveEmptyEntries)` splits on spaces and strips leading, trailing, and consecutive spaces.
2. `Array.Reverse(words)` reverses the array of words in place.
3. `string.Join(' ', words)` concatenates them with a single space.

**Time & Space Complexity:**
- **Time Complexity:** $O(n)$, where $n$ is the length of `s`.
- **Space Complexity:** $O(n)$ for the split word array and output string.

**Alternative Approach:**
- **Two-Pointer / `StringBuilder` from the end** (avoids allocating the intermediate `string[]` array): scan backwards from `s.Length - 1`, find word boundaries `[start, end]`, and append `s.AsSpan(start, end - start + 1)` to a `StringBuilder`.

---

### P6. First Non-Repeating Character in a String
**Difficulty:** Beginner | **Priority:** Must Know

**Problem Statement:**  
Given a string `s`, find the first non-repeating character and return its index. If no such character exists, return `-1`.

**Sample Input:**
```text
s = "swiss"
```

**Expected Output:**
```text
1   // 'w' is at index 1
```

**Solution (C# 13):**
```csharp
public static int FirstUniqChar(string s)
{
    if (string.IsNullOrEmpty(s))
        return -1;

    var freq = new Dictionary<char, int>();

    foreach (char c in s)
    {
        freq[c] = freq.GetValueOrDefault(c) + 1;
    }

    for (int i = 0; i < s.Length; i++)
    {
        if (freq[s[i]] == 1)
            return i;
    }

    return -1;
}
```

**Step-by-Step Explanation:**
1. First pass: count the frequency of every character in `s`.
2. Second pass: iterate through `s` by index; the first character whose frequency is `1` is the answer.
3. If the loop finishes without finding one, return `-1`.

**Time & Space Complexity:**
- **Time Complexity:** $O(n)$ — two linear passes.
- **Space Complexity:** $O(k)$, where $k$ is the number of distinct characters (at most $O(1)$ if restricted to ASCII).

**Alternative Approach:**
- If the input is guaranteed to be lowercase ASCII (`'a'`–`'z'`), use `Span<int> freq = stackalloc int[26]` instead of a `Dictionary<char, int>` for zero heap allocations.

---

### P7. Longest Substring Without Repeating Characters
**Difficulty:** Intermediate | **Priority:** Must Know

**Problem Statement:**  
Given a string `s`, find the length of the longest substring without repeating characters.

**Sample Input:**
```text
s = "abcabcbb"
```

**Expected Output:**
```text
3   // "abc"
```

**Solution (C# 13):**
```csharp
public static int LengthOfLongestSubstring(string s)
{
    if (string.IsNullOrEmpty(s))
        return 0;

    var lastSeen = new Dictionary<char, int>();
    int maxLength = 0;
    int left = 0;

    for (int right = 0; right < s.Length; right++)
    {
        char current = s[right];

        if (lastSeen.TryGetValue(current, out int prevIndex) && prevIndex >= left)
        {
            left = prevIndex + 1;
        }

        lastSeen[current] = right;
        maxLength = Math.Max(maxLength, right - left + 1);
    }

    return maxLength;
}
```

**Step-by-Step Explanation:**
1. Maintain a **sliding window** `[left, right]` and a dictionary `lastSeen` storing each character's most recent index.
2. When `s[right]` is already inside the current window (`prevIndex >= left`), jump `left` directly to `prevIndex + 1`.
3. Update `lastSeen[current] = right` and compute `maxLength`.

**Time & Space Complexity:**
- **Time Complexity:** $O(n)$ — each character is visited once by `right`.
- **Space Complexity:** $O(\min(n, m))$, where $m$ is the character set size.

**Alternative Approach:**
- Using a `HashSet<char>` and advancing `left` one step at a time while removing `s[left]`. Both are $O(n)$, though the `Dictionary` jump avoids inner-loop iterations.

---

### P8. String Compression (Run-Length Encoding)
**Difficulty:** Intermediate | **Priority:** Frequently Asked

**Problem Statement:**  
Implement basic string compression using counts of repeated characters. For example, `"aabcccccaaa"` becomes `"a2b1c5a3"`. If the compressed string is not shorter than the original string, return the original string.

**Sample Input:**
```text
s = "aabcccccaaa"
```

**Expected Output:**
```text
"a2b1c5a3"
```

**Solution (C# 13):**
```csharp
using System.Text;

public static string CompressString(string s)
{
    if (string.IsNullOrEmpty(s) || s.Length <= 2)
        return s;

    var sb = new StringBuilder(s.Length);
    int count = 1;

    for (int i = 1; i <= s.Length; i++)
    {
        if (i < s.Length && s[i] == s[i - 1])
        {
            count++;
        }
        else
        {
            sb.Append(s[i - 1]).Append(count);
            count = 1;

            // Early exit if compressed string already exceeds original length
            if (sb.Length >= s.Length)
                return s;
        }
    }

    return sb.ToString();
}
```

**Step-by-Step Explanation:**
1. Loop from `i = 1` to `s.Length` (inclusive) so the final character group is flushed cleanly when `i == s.Length`.
2. Count consecutive identical characters.
3. On a character change (or end of string), append the character and its count to `StringBuilder`.
4. Early-exit optimization: if `sb.Length >= s.Length`, return `s` immediately.

**Time & Space Complexity:**
- **Time Complexity:** $O(n)$.
- **Space Complexity:** $O(n)$ for the `StringBuilder`.

**Alternative Approach:**
- In-place `char[]` compression (LeetCode 443 variant) using two pointers (`read` and `write`) achieves $O(1)$ extra space when mutating a `char[]` buffer.

---

## 3. Arrays and Collections

### P9. Two Sum
**Difficulty:** Beginner | **Priority:** Must Know

**Problem Statement:**  
Given an array of integers `nums` and an integer `target`, return the indices of the two numbers such that they add up to `target`. Assume exactly one solution exists, and you may not use the same element twice.

**Sample Input:**
```text
nums = [2, 7, 11, 15], target = 9
```

**Expected Output:**
```text
[0, 1]
```

**Solution (C# 13):**
```csharp
public static int[] TwoSum(int[] nums, int target)
{
    var seen = new Dictionary<int, int>();

    for (int i = 0; i < nums.Length; i++)
    {
        int complement = target - nums[i];
        if (seen.TryGetValue(complement, out int index))
        {
            return [index, i];
        }

        seen[nums[i]] = i;
    }

    return [];
}
```

**Step-by-Step Explanation:**
1. Iterate through `nums` once.
2. For each element `nums[i]`, calculate `complement = target - nums[i]`.
3. Check if `complement` is already in `seen`. If yes, return `[index, i]`.
4. Otherwise, store `seen[nums[i]] = i`.

**Time & Space Complexity:**
- **Time Complexity:** $O(n)$ — single pass with $O(1)$ hash lookups.
- **Space Complexity:** $O(n)$ for the dictionary.

**Alternative Approach:**
- If the array is **already sorted**, use **Two Pointers** (`left = 0`, `right = n - 1`) for $O(n)$ time and $O(1)$ space.

---

### P10. Merge Overlapping Intervals
**Difficulty:** Intermediate | **Priority:** Must Know

**Problem Statement:**  
Given an array of intervals where `intervals[i] = [start_i, end_i]`, merge all overlapping intervals and return an array of the non-overlapping intervals.

**Sample Input:**
```text
intervals = [[1, 3], [2, 6], [8, 10], [15, 18]]
```

**Expected Output:**
```text
[[1, 6], [8, 10], [15, 18]]
```

**Solution (C# 13):**
```csharp
public static int[][] MergeIntervals(int[][] intervals)
{
    if (intervals is null || intervals.Length <= 1)
        return intervals ?? [];

    Array.Sort(intervals, (a, b) => a[0].CompareTo(b[0]));

    var merged = new List<int[]> { intervals[0] };

    for (int i = 1; i < intervals.Length; i++)
    {
        int[] current = intervals[i];
        int[] lastMerged = merged[^1];

        if (current[0] <= lastMerged[1])
        {
            lastMerged[1] = Math.Max(lastMerged[1], current[1]);
        }
        else
        {
            merged.Add(current);
        }
    }

    return [.. merged];
}
```

**Step-by-Step Explanation:**
1. Sort intervals by their start time (`a[0]`).
2. Add the first interval to `merged`.
3. For each subsequent interval, compare its `start` (`current[0]`) with the `end` of the last merged interval (`lastMerged[1]`).
4. If `current[0] <= lastMerged[1]`, they overlap—extend `lastMerged[1]` to `Math.Max(lastMerged[1], current[1])`. Otherwise, add `current` as a new interval.

**Time & Space Complexity:**
- **Time Complexity:** $O(n \log n)$ due to sorting.
- **Space Complexity:** $O(n)$ for the output list.

**Alternative Approach:**
- None better in general; sorting by start time is the canonical optimal solution.

---

### P11. Move Zeroes to the End (In-Place)
**Difficulty:** Beginner | **Priority:** Frequently Asked

**Problem Statement:**  
Given an integer array `nums`, move all `0`s to the end of it while maintaining the relative order of the non-zero elements. Must be done **in-place** without making a copy of the array.

**Sample Input:**
```text
nums = [0, 1, 0, 3, 12]
```

**Expected Output:**
```text
[1, 3, 12, 0, 0]
```

**Solution (C# 13):**
```csharp
public static void MoveZeroes(int[] nums)
{
    if (nums is null || nums.Length <= 1)
        return;

    int writeIndex = 0;

    for (int readIndex = 0; readIndex < nums.Length; readIndex++)
    {
        if (nums[readIndex] != 0)
        {
            if (readIndex != writeIndex)
            {
                (nums[writeIndex], nums[readIndex]) = (nums[readIndex], nums[writeIndex]);
            }
            writeIndex++;
        }
    }
}
```

**Step-by-Step Explanation:**
1. Maintain a slow pointer `writeIndex` tracking where the next non-zero element should go.
2. As `readIndex` scans forward, whenever `nums[readIndex] != 0`, swap `nums[writeIndex]` and `nums[readIndex]` (using C# tuple swap) and increment `writeIndex`.
3. Checking `readIndex != writeIndex` avoids redundant self-swaps when there are leading non-zero elements.

**Time & Space Complexity:**
- **Time Complexity:** $O(n)$ — single pass.
- **Space Complexity:** $O(1)$ — in-place.

**Alternative Approach:**
- Copy all non-zero elements forward first, then fill the remaining indices with `0`. Same $O(n)$ time, slightly fewer writes if there are many zeroes.

---

### P12. Find Missing Number & Remove Duplicates In-Place
**Difficulty:** Beginner | **Priority:** Frequently Asked

**Problem Statement:**  
**(A)** Given an array `nums` containing `n` distinct numbers in the range `[0, n]`, return the only number in the range that is missing.  
**(B)** Given a **sorted** integer array `nums`, remove duplicates in-place such that each unique element appears only once, and return the new length `k`.

**Sample Input:**
```text
(A) nums = [3, 0, 1]
(B) sorted = [0, 0, 1, 1, 1, 2, 2, 3]
```

**Expected Output:**
```text
(A) 2
(B) k = 4 (first 4 elements are [0, 1, 2, 3])
```

**Solution (C# 13):**
```csharp
// Part A: Missing Number using XOR (avoids integer overflow)
public static int MissingNumber(int[] nums)
{
    int xor = nums.Length;
    for (int i = 0; i < nums.Length; i++)
    {
        xor ^= i ^ nums[i];
    }
    return xor;
}

// Part B: Remove Duplicates from Sorted Array In-Place
public static int RemoveDuplicates(int[] nums)
{
    if (nums is null || nums.Length == 0)
        return 0;

    int writeIndex = 1;
    for (int readIndex = 1; readIndex < nums.Length; readIndex++)
    {
        if (nums[readIndex] != nums[readIndex - 1])
        {
            nums[writeIndex++] = nums[readIndex];
        }
    }
    return writeIndex;
}
```

**Step-by-Step Explanation:**
1. **Part A:** Since `a ^ a = 0` and `a ^ 0 = a`, XORing all indices `0..n` with all values in `nums` cancels every present number, leaving only the missing number.
2. **Part B:** Since the array is sorted, duplicates are adjacent. Compare `nums[readIndex]` with `nums[readIndex - 1]`; when different, write to `nums[writeIndex]` and advance `writeIndex`.

**Time & Space Complexity:**
- **Time Complexity:** $O(n)$ for both.
- **Space Complexity:** $O(1)$ for both.

**Alternative Approach:**
- For **Part A**, Gauss's formula `n * (n + 1) / 2 - sum` also works in $O(n)$ time and $O(1)$ space, though `long` should be used to prevent overflow for large `n`.

---

## 4. LINQ-Based Problems

### P13. Group By & Top N per Group
**Difficulty:** Intermediate | **Priority:** Must Know

**Problem Statement:**  
Given a list of `Employee` records (`Id`, `Name`, `Department`, `Salary`), use LINQ to find the **top 2 highest-paid employees in each department**.

**Sample Input:**
```text
[
  ("Alice", "IT", 90000), ("Bob", "IT", 110000), ("Charlie", "IT", 85000),
  ("David", "HR", 70000), ("Eve", "HR", 75000), ("Frank", "HR", 65000)
]
```

**Expected Output:**
```text
IT: Bob (110000), Alice (90000)
HR: Eve (75000), David (70000)
```

**Solution (C# 13):**
```csharp
public record Employee(int Id, string Name, string Department, decimal Salary);

public static IEnumerable<(string Department, List<Employee> TopEmployees)> GetTopNPerDepartment(
    IEnumerable<Employee> employees, int topN = 2)
{
    return employees
        .GroupBy(e => e.Department)
        .Select(g => (
            Department: g.Key,
            TopEmployees: g.OrderByDescending(e => e.Salary)
                           .Take(topN)
                           .ToList()
        ));
}
```

**Step-by-Step Explanation:**
1. `GroupBy(e => e.Department)` partitions employees by department.
2. Inside `Select`, sort each group's elements descending by `Salary` and take the first `topN`.
3. Materialize with `.ToList()` so deferred execution doesn't re-evaluate the sort on multiple iterations.

**Time & Space Complexity:**
- **Time Complexity:** $O(n \log n)$ across all groups.
- **Space Complexity:** $O(n)$ for the groups and result lists.

**Alternative Approach:**
- In **EF Core 9**, `GroupBy` followed by `SelectMany` with `OrderByDescending().Take(2)` translates directly to a SQL `ROW_NUMBER() OVER (PARTITION BY Department ORDER BY Salary DESC)` window function!

---

### P14. Flatten Nested Lists with `SelectMany`
**Difficulty:** Beginner | **Priority:** Must Know

**Problem Statement:**  
Given a list of `Order` objects where each order contains a list of `OrderItem`s (`ProductName`, `Quantity`, `UnitPrice`), use LINQ to flatten all items and calculate the **total revenue per product**, sorted by revenue descending.

**Sample Input:**
```text
Order 1: [("Laptop", 1, 1000), ("Mouse", 2, 25)]
Order 2: [("Mouse", 3, 25), ("Keyboard", 1, 75)]
```

**Expected Output:**
```text
Laptop   -> 1000
Mouse    -> 125
Keyboard -> 75
```

**Solution (C# 13):**
```csharp
public record OrderItem(string ProductName, int Quantity, decimal UnitPrice);
public record Order(int OrderId, List<OrderItem> Items);

public static IEnumerable<(string ProductName, decimal TotalRevenue)> GetRevenueByProduct(
    IEnumerable<Order> orders)
{
    return orders
        .Where(o => o.Items is not null)
        .SelectMany(o => o.Items)
        .GroupBy(item => item.ProductName)
        .Select(g => (
            ProductName: g.Key,
            TotalRevenue: g.Sum(item => item.Quantity * item.UnitPrice)
        ))
        .OrderByDescending(x => x.TotalRevenue);
}
```

**Step-by-Step Explanation:**
1. `SelectMany(o => o.Items)` flattens `IEnumerable<List<OrderItem>>` into a single `IEnumerable<OrderItem>`.
2. `GroupBy(item => item.ProductName)` groups all items by product.
3. `g.Sum(item => item.Quantity * item.UnitPrice)` computes total revenue per product.
4. `OrderByDescending` sorts the final projection.

**Time & Space Complexity:**
- **Time Complexity:** $O(m \log k)$, where $m$ is total items across all orders and $k$ is unique products.
- **Space Complexity:** $O(k)$ for grouping.

**Alternative Approach:**
- Query syntax: `from o in orders from item in o.Items group item by item.ProductName into g ...`. Compiles to the exact same `SelectMany` IL.

---

### P15. Find Duplicate Elements Using LINQ
**Difficulty:** Beginner | **Priority:** Frequently Asked

**Problem Statement:**  
Given a list of strings (e.g., email addresses, case-insensitive), return all duplicate values along with their occurrence counts, using LINQ.

**Sample Input:**
```text
emails = ["a@test.com", "b@test.com", "A@test.com", "c@test.com", "b@test.com", "b@test.com"]
```

**Expected Output:**
```text
"a@test.com" -> 2
"b@test.com" -> 3
```

**Solution (C# 13 / .NET 9):**
```csharp
public static IEnumerable<(string Value, int Count)> FindDuplicates(IEnumerable<string> items)
{
    return items
        .GroupBy(x => x, StringComparer.OrdinalIgnoreCase)
        .Where(g => g.Count() > 1)
        .Select(g => (Value: g.Key.ToLowerInvariant(), Count: g.Count()));
}
```

**Step-by-Step Explanation:**
1. Pass `StringComparer.OrdinalIgnoreCase` to `GroupBy` so `"a@test.com"` and `"A@test.com"` land in the same group without allocating lowercased strings for every item.
2. Filter groups where `g.Count() > 1`.
3. Project to a value tuple with the count.

**Time & Space Complexity:**
- **Time Complexity:** $O(n)$.
- **Space Complexity:** $O(n)$ for the internal lookup table.

**Alternative Approach:**
- In .NET 9, `items.CountBy(x => x, StringComparer.OrdinalIgnoreCase).Where(kvp => kvp.Value > 1)` avoids allocating `IGrouping` collections.
- If you only need the duplicate values (not counts), a `HashSet<string>` with `Add` returning `false` is even faster.

---

### P16. LINQ Join & Aggregate (Customers Without Orders / Customer Spend)
**Difficulty:** Intermediate | **Priority:** Frequently Asked

**Problem Statement:**  
Given `customers` and `orders`, use LINQ `GroupJoin` (left outer join) to return every customer's name and their **total spend** (including `0` for customers who have never placed an order).

**Sample Input:**
```text
Customers: [(1, "Alice"), (2, "Bob"), (3, "Charlie")]
Orders:    [(101, CustomerId: 1, Amount: 250), (102, CustomerId: 1, Amount: 150), (103, CustomerId: 3, Amount: 500)]
```

**Expected Output:**
```text
Alice   -> 400
Bob     -> 0
Charlie -> 500
```

**Solution (C# 13):**
```csharp
public record Customer(int Id, string Name);
public record CustomerOrder(int OrderId, int CustomerId, decimal Amount);

public static IEnumerable<(string CustomerName, decimal TotalSpend)> GetCustomerSpend(
    IEnumerable<Customer> customers,
    IEnumerable<CustomerOrder> orders)
{
    return customers.GroupJoin(
        orders,
        c => c.Id,
        o => o.CustomerId,
        (customer, customerOrders) => (
            CustomerName: customer.Name,
            TotalSpend: customerOrders.Sum(o => o.Amount)
        ));
}
```

**Step-by-Step Explanation:**
1. `GroupJoin` performs a left outer join: every `Customer` is paired with an `IEnumerable<CustomerOrder>` of matching orders (which is empty if they have no orders).
2. `customerOrders.Sum(o => o.Amount)` naturally returns `0` for an empty sequence—no `DefaultIfEmpty()` needed when aggregating!

**Time & Space Complexity:**
- **Time Complexity:** $O(n + m)$, where $n$ is customers and $m$ is orders (hash-based join internally).
- **Space Complexity:** $O(m)$ for the internal lookup built on `orders`.

**Alternative Approach:**
- In .NET 10, `LeftJoin` is introduced as a first-class LINQ operator, and in query syntax `join o in orders on c.Id equals o.CustomerId into gj` achieves the same `GroupJoin`.

---

## 5. Basic Data Structures and Algorithms

### P17. Valid Parentheses (Stack)
**Difficulty:** Beginner | **Priority:** Must Know

**Problem Statement:**  
Given a string `s` containing just the characters `'('`, `')'`, `'{'`, `'}'`, `'['`, `']'`, determine if the input string is valid (open brackets must be closed by the same type of brackets in the correct order).

**Sample Input:**
```text
s = "{[()]}"   -> true
s = "{[(])}"   -> false
```

**Expected Output:**
```text
true / false
```

**Solution (C# 13):**
```csharp
public static bool IsValidParentheses(string s)
{
    if (string.IsNullOrEmpty(s))
        return true;

    if (s.Length % 2 != 0)
        return false;

    var stack = new Stack<char>();

    foreach (char c in s)
    {
        switch (c)
        {
            case '(': stack.Push(')'); break;
            case '{': stack.Push('}'); break;
            case '[': stack.Push(']'); break;
            default:
                if (stack.Count == 0 || stack.Pop() != c)
                    return false;
                break;
        }
    }

    return stack.Count == 0;
}
```

**Step-by-Step Explanation:**
1. Odd-length strings can never be balanced—return `false` immediately.
2. Push the **expected closing bracket** onto the stack whenever an opening bracket is seen.
3. On a closing bracket, pop from the stack and verify it matches `c`.
4. At the end, the stack must be empty.

**Time & Space Complexity:**
- **Time Complexity:** $O(n)$.
- **Space Complexity:** $O(n)$ in the worst case (all opening brackets).

**Alternative Approach:**
- Push opening brackets and use a `Dictionary<char, char>` to map closing-to-opening brackets. Pushing the expected closing bracket is cleaner and avoids dictionary lookups.

---

### P18. Reverse a Singly Linked List & Detect Cycle
**Difficulty:** Intermediate | **Priority:** Must Know

**Problem Statement:**  
Given the `head` of a singly linked list:  
**(A)** Reverse the list iteratively and return the new head.  
**(B)** Detect whether the linked list has a cycle in $O(1)$ space.

**Sample Input:**
```text
1 -> 2 -> 3 -> 4 -> null
```

**Expected Output:**
```text
(A) 4 -> 3 -> 2 -> 1 -> null
(B) false (no cycle)
```

**Solution (C# 13):**
```csharp
public class ListNode(int val, ListNode? next = null)
{
    public int Val { get; set; } = val;
    public ListNode? Next { get; set; } = next;
}

public static class LinkedListAlgorithms
{
    // Part A: Iterative Reverse
    public static ListNode? ReverseList(ListNode? head)
    {
        ListNode? prev = null;
        ListNode? current = head;

        while (current is not null)
        {
            ListNode? nextTemp = current.Next;
            current.Next = prev;
            prev = current;
            current = nextTemp;
        }

        return prev;
    }

    // Part B: Floyd's Cycle Detection (Tortoise and Hare)
    public static bool HasCycle(ListNode? head)
    {
        ListNode? slow = head;
        ListNode? fast = head;

        while (fast is not null && fast.Next is not null)
        {
            slow = slow!.Next;
            fast = fast.Next.Next;

            if (ReferenceEquals(slow, fast))
                return true;
        }

        return false;
    }
}
```

**Step-by-Step Explanation:**
1. **Reverse:** Maintain `prev` and `current`. Before reversing `current.Next = prev`, save `current.Next` in `nextTemp`, then advance both pointers.
2. **Cycle Detection:** `slow` moves 1 step, `fast` moves 2 steps. If a cycle exists, `fast` will eventually lap `slow` and they will point to the exact same node (`ReferenceEquals`).

**Time & Space Complexity:**
- **Time Complexity:** $O(n)$ for both.
- **Space Complexity:** $O(1)$ for both.

**Alternative Approach:**
- Recursive reversal is $O(n)$ time and $O(n)$ call-stack space. A `HashSet<ListNode>` detects cycles in $O(n)$ space, whereas Floyd's algorithm uses $O(1)$ space.

---

### P19. Binary Search (Iterative & Lower Bound)
**Difficulty:** Beginner | **Priority:** Must Know

**Problem Statement:**  
Given a sorted integer array `nums` and a `target`, return the index of `target` if found, or `-1` if not found.

**Sample Input:**
```text
nums = [-1, 0, 3, 5, 9, 12], target = 9
```

**Expected Output:**
```text
4
```

**Solution (C# 13):**
```csharp
public static int BinarySearch(int[] nums, int target)
{
    if (nums is null || nums.Length == 0)
        return -1;

    int left = 0;
    int right = nums.Length - 1;

    while (left <= right)
    {
        int mid = left + (right - left) / 2; // Prevents (left + right) integer overflow

        if (nums[mid] == target)
            return mid;

        if (nums[mid] < target)
            left = mid + 1;
        else
            right = mid - 1;
    }

    return -1;
}
```

**Step-by-Step Explanation:**
1. Set `left = 0` and `right = nums.Length - 1`.
2. Compute `mid = left + (right - left) / 2` to avoid integer overflow when `left + right > int.MaxValue`.
3. Narrow the search space by half each iteration until `nums[mid] == target` or `left > right`.

**Time & Space Complexity:**
- **Time Complexity:** $O(\log n)$.
- **Space Complexity:** $O(1)$.

**Alternative Approach:**
- In production C#, use `Array.BinarySearch(nums, target)` or `nums.AsSpan().BinarySearch(target)`.

---

### P20. Recursion with Memoization (Climbing Stairs / Fibonacci)
**Difficulty:** Beginner | **Priority:** Frequently Asked

**Problem Statement:**  
You are climbing a staircase with `n` steps. Each time you can either climb `1` or `2` steps. In how many distinct ways can you climb to the top?

**Sample Input:**
```text
n = 5
```

**Expected Output:**
```text
8   // (1,1,1,1,1), (1,1,1,2), (1,1,2,1), (1,2,1,1), (2,1,1,1), (1,2,2), (2,1,2), (2,2,1)
```

**Solution (C# 13):**
```csharp
public static int ClimbStairsMemo(int n, Dictionary<int, int>? memo = null)
{
    if (n <= 2) return Math.Max(n, 0);

    memo ??= new Dictionary<int, int>();
    if (memo.TryGetValue(n, out int cached))
        return cached;

    int result = ClimbStairsMemo(n - 1, memo) + ClimbStairsMemo(n - 2, memo);
    memo[n] = result;
    return result;
}
```

**Step-by-Step Explanation:**
1. Base cases: `n = 1` has `1` way; `n = 2` has `2` ways.
2. Without memoization, `f(n) = f(n-1) + f(n-2)` takes $O(2^n)$ time due to overlapping subproblems.
3. Caching results in `memo` reduces each subproblem `1..n` to be computed once.

**Time & Space Complexity:**
- **Time Complexity:** $O(n)$ with memoization.
- **Space Complexity:** $O(n)$ for the recursion call stack and dictionary.

**Alternative Approach (Bottom-Up Dynamic Programming — $O(1)$ Space):**
```csharp
public static int ClimbStairsIterative(int n)
{
    if (n <= 2) return Math.Max(n, 0);
    int prev2 = 1, prev1 = 2;
    for (int i = 3; i <= n; i++)
    {
        (prev2, prev1) = (prev1, prev2 + prev1);
    }
    return prev1;
}
```

---

## 6. SQL Query Problems

> **Dialect:** Microsoft SQL Server (T-SQL). Assumes an `Employees(Id, Name, DepartmentId, Salary, CreatedAt)` table and `Departments(Id, Name)` table.

### P21. Nth Highest Salary
**Difficulty:** Intermediate | **Priority:** Must Know

**Problem Statement:**  
Write a SQL query to find the **Nth highest distinct salary** (e.g., 3rd highest) from the `Employees` table. Return `NULL` if there are fewer than `N` distinct salaries.

**Sample Input:**
```text
Salaries: 90000, 80000, 80000, 70000, 60000  |  N = 3
```

**Expected Output:**
```text
70000
```

**Solution (T-SQL):**
```sql
DECLARE @N INT = 3;

WITH RankedSalaries AS (
    SELECT
        Salary,
        DENSE_RANK() OVER (ORDER BY Salary DESC) AS SalaryRank
    FROM Employees
)
SELECT MAX(Salary) AS NthHighestSalary
FROM RankedSalaries
WHERE SalaryRank = @N;
```

**Step-by-Step Explanation:**
1. `DENSE_RANK()` assigns consecutive ranks without gaps for ties (e.g., `90000 -> 1`, `80000 -> 2`, `70000 -> 3`).
2. Filtering `WHERE SalaryRank = @N` selects the Nth distinct salary.
3. Wrapping in `MAX(Salary)` ensures a single row (`NULL` if no rows match) is returned, even when multiple employees share the Nth salary.

**Time & Space Complexity:**
- **Time Complexity:** $O(n \log n)$ for sorting by `Salary` (or $O(n)$ if an index exists on `Salary`).

**Alternative Approach:**
- `SELECT DISTINCT Salary FROM Employees ORDER BY Salary DESC OFFSET (@N - 1) ROWS FETCH NEXT 1 ROW ONLY;` (clean T-SQL `OFFSET/FETCH`, though it returns 0 rows instead of `NULL` if fewer than `N` distinct salaries exist unless wrapped in a subquery).

---

### P22. Department-Wise Top 2 Earners
**Difficulty:** Intermediate | **Priority:** Must Know

**Problem Statement:**  
Write a SQL query to find the **top 2 highest-paid employees in each department**, including department name, employee name, and salary.

**Sample Input:**
```text
IT: Alice (90k), Bob (110k), Charlie (85k)
HR: David (70k), Eve (75k), Frank (65k)
```

**Expected Output:**
```text
HR | Eve   | 75000
HR | David | 70000
IT | Bob   | 110000
IT | Alice | 90000
```

**Solution (T-SQL):**
```sql
WITH DeptRanked AS (
    SELECT
        d.Name AS DepartmentName,
        e.Name AS EmployeeName,
        e.Salary,
        DENSE_RANK() OVER (
            PARTITION BY e.DepartmentId
            ORDER BY e.Salary DESC
        ) AS DeptRank
    FROM Employees e
    INNER JOIN Departments d ON e.DepartmentId = d.Id
)
SELECT DepartmentName, EmployeeName, Salary
FROM DeptRanked
WHERE DeptRank <= 2
ORDER BY DepartmentName, Salary DESC;
```

**Step-by-Step Explanation:**
1. Join `Employees` with `Departments`.
2. Use a **Common Table Expression (CTE)** with `DENSE_RANK() OVER (PARTITION BY e.DepartmentId ORDER BY e.Salary DESC)` to rank salaries independently within each department.
3. Filter `WHERE DeptRank <= 2`.

**Time & Space Complexity:**
- **Time Complexity:** $O(n \log n)$ for partitioning and sorting.

**Alternative Approach:**
- Use `ROW_NUMBER()` instead of `DENSE_RANK()` if you want **strictly at most 2 rows** per department even when salaries tie.

---

### P23. Remove Duplicate Rows Keeping the Latest Record
**Difficulty:** Intermediate | **Priority:** Must Know

**Problem Statement:**  
Given a `Users(Id, Email, UpdatedAt)` table that contains duplicate emails, delete all duplicate rows while **keeping only the most recently updated record** for each email.

**Sample Input:**
```text
(1, 'a@x.com', '2025-01-01'), (2, 'a@x.com', '2025-06-01'), (3, 'b@x.com', '2025-02-01')
```

**Expected Output:**
```text
Remaining rows: (2, 'a@x.com', '2025-06-01'), (3, 'b@x.com', '2025-02-01')
```

**Solution (T-SQL):**
```sql
WITH DuplicateCTE AS (
    SELECT
        Id,
        Email,
        ROW_NUMBER() OVER (
            PARTITION BY Email
            ORDER BY UpdatedAt DESC, Id DESC
        ) AS RowNum
    FROM Users
)
DELETE FROM DuplicateCTE
WHERE RowNum > 1;
```

**Step-by-Step Explanation:**
1. Partition by `Email` and order by `UpdatedAt DESC, Id DESC` (using `Id DESC` as a deterministic tie-breaker).
2. The latest record gets `RowNum = 1`; all older duplicates get `RowNum > 1`.
3. In SQL Server, deleting from a single-table CTE directly deletes the underlying table rows.

**Time & Space Complexity:**
- **Time Complexity:** $O(n \log n)$ for the window sort.

**Alternative Approach:**
- `DELETE u FROM Users u WHERE EXISTS (SELECT 1 FROM Users u2 WHERE u2.Email = u.Email AND (u2.UpdatedAt > u.UpdatedAt OR (u2.UpdatedAt = u.UpdatedAt AND u2.Id > u.Id)));`

---

### P24. Running Total (Cumulative Sum)
**Difficulty:** Intermediate | **Priority:** Frequently Asked

**Problem Statement:**  
Given a `Transactions(Id, AccountId, TransactionDate, Amount)` table, calculate the **running total** balance per account ordered by `TransactionDate` and `Id`.

**Sample Input:**
```text
(1, 100, '2025-01-01', 500), (2, 100, '2025-01-02', -100), (3, 100, '2025-01-03', 200)
```

**Expected Output:**
```text
1 | 100 | 2025-01-01 |  500 | RunningTotal: 500
2 | 100 | 2025-01-02 | -100 | RunningTotal: 400
3 | 100 | 2025-01-03 |  200 | RunningTotal: 600
```

**Solution (T-SQL):**
```sql
SELECT
    Id,
    AccountId,
    TransactionDate,
    Amount,
    SUM(Amount) OVER (
        PARTITION BY AccountId
        ORDER BY TransactionDate, Id
        ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
    ) AS RunningTotal
FROM Transactions
ORDER BY AccountId, TransactionDate, Id;
```

**Step-by-Step Explanation:**
1. `SUM(Amount) OVER (...)` computes a window aggregate without collapsing rows.
2. `PARTITION BY AccountId` resets the running total for each account.
3. Explicitly specifying `ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW` is both faster than the default `RANGE` (avoids tempdb spooling) and handles tie dates deterministically.

**Time & Space Complexity:**
- **Time Complexity:** $O(n \log n)$ (or $O(n)$ with a covering index on `(AccountId, TransactionDate, Id)`).

**Alternative Approach:**
- Self-join (`t1.TransactionDate >= t2.TransactionDate`) is $O(n^2)$ and should be avoided in favor of window functions.

---

### P25. Consecutive Days (Gaps and Islands Problem)
**Difficulty:** Experienced (2–3 Years) | **Priority:** Frequently Asked

**Problem Statement:**  
Given a `UserLogins(UserId, LoginDate)` table (with `LoginDate` as `DATE`), find all users who logged in for **at least 3 consecutive days**.

**Sample Input:**
```text
(1, '2025-05-01'), (1, '2025-05-02'), (1, '2025-05-03'), (2, '2025-05-01'), (2, '2025-05-03')
```

**Expected Output:**
```text
UserId: 1
```

**Solution (T-SQL):**
```sql
WITH DistinctLogins AS (
    SELECT DISTINCT UserId, LoginDate
    FROM UserLogins
),
GroupedStreaks AS (
    SELECT
        UserId,
        LoginDate,
        DATEADD(DAY, -ROW_NUMBER() OVER (PARTITION BY UserId ORDER BY LoginDate), LoginDate) AS StreakGroup
    FROM DistinctLogins
)
SELECT DISTINCT UserId
FROM GroupedStreaks
GROUP BY UserId, StreakGroup
HAVING COUNT(*) >= 3;
```

**Step-by-Step Explanation:**
1. First deduplicate `(UserId, LoginDate)` in case a user logged in multiple times on the same day.
2. Subtract `ROW_NUMBER()` (in days) from `LoginDate`. For consecutive dates (e.g., May 1 - 1 = Apr 30, May 2 - 2 = Apr 30, May 3 - 3 = Apr 30), the resulting `StreakGroup` date is **identical**!
3. Group by `(UserId, StreakGroup)` and filter `HAVING COUNT(*) >= 3`.

**Time & Space Complexity:**
- **Time Complexity:** $O(n \log n)$.

**Alternative Approach:**
- Using `LEAD(LoginDate, 2) OVER (PARTITION BY UserId ORDER BY LoginDate)` and checking `DATEDIFF(DAY, LoginDate, Lead2Date) = 2`. Very clean for fixed `N = 3`, while Gaps-and-Islands works for any streak length.

---

## 7. JavaScript Coding and Output-Based Questions

### P26. Implement `debounce` and `throttle`
**Difficulty:** Intermediate | **Priority:** Must Know

**Problem Statement:**  
Implement reusable `debounce(fn, delay)` and `throttle(fn, limit)` utility functions in JavaScript. Explain when to use each.

**Sample Input:**
```javascript
const onSearch = debounce((q) => console.log("Searching:", q), 300);
onSearch("r"); onSearch("re"); onSearch("react");
```

**Expected Output:**
```text
Searching: react   // (logged once, 300ms after the last call)
```

**Solution (ES6+):**
```javascript
function debounce(fn, delay) {
  let timerId = null;

  return function (...args) {
    const context = this;
    clearTimeout(timerId);
    timerId = setTimeout(() => {
      fn.apply(context, args);
    }, delay);
  };
}

function throttle(fn, limit) {
  let inThrottle = false;

  return function (...args) {
    if (!inThrottle) {
      fn.apply(this, args);
      inThrottle = true;
      setTimeout(() => {
        inThrottle = false;
      }, limit);
    }
  };
}
```

**Step-by-Step Explanation:**
1. **Debounce:** Resets the timer on every invocation; `fn` only executes after `delay` ms of **inactivity** (ideal for search inputs, window resize).
2. **Throttle:** Executes `fn` immediately, then ignores subsequent calls until `limit` ms have elapsed (ideal for scroll events, button double-click prevention).
3. Both preserve `this` context and arguments via `fn.apply(context, args)`.

**Time & Space Complexity:**
- **Time Complexity:** $O(1)$ per call.
- **Space Complexity:** $O(1)$ closure state.

**Alternative Approach:**
- Timestamp-based throttle (`Date.now() - lastRan >= limit`) or trailing-edge throttle if the final event must also fire.

---

### P27. Deep Clone an Object & Flatten a Nested Array
**Difficulty:** Intermediate | **Priority:** Must Know

**Problem Statement:**  
**(A)** Write a recursive `deepClone(obj)` function that handles nested objects, arrays, and circular references.  
**(B)** Write a recursive `flattenArray(arr)` function without using `Array.prototype.flat()`.

**Sample Input:**
```javascript
(A) const original = { a: 1, b: { c: [2, 3] } };
(B) flattenArray([1, [2, [3, 4], 5], 6]);
```

**Expected Output:**
```text
(A) Deep copy where mutating clone.b.c does not affect original.b.c
(B) [1, 2, 3, 4, 5, 6]
```

**Solution (ES6+):**
```javascript
// Part A: Deep Clone (handling circular references with WeakMap)
function deepClone(value, seen = new WeakMap()) {
  if (value === null || typeof value !== "object") {
    return value;
  }

  if (value instanceof Date) return new Date(value.getTime());
  if (value instanceof RegExp) return new RegExp(value);

  if (seen.has(value)) {
    return seen.get(value);
  }

  const clone = Array.isArray(value) ? [] : {};
  seen.set(value, clone);

  for (const key of Reflect.ownKeys(value)) {
    clone[key] = deepClone(value[key], seen);
  }

  return clone;
}

// Part B: Flatten Nested Array
function flattenArray(arr) {
  const result = [];
  for (const item of arr) {
    if (Array.isArray(item)) {
      result.push(...flattenArray(item));
    } else {
      result.push(item);
    }
  }
  return result;
}
```

**Step-by-Step Explanation:**
1. **Deep Clone:** Primitives return as-is. `WeakMap` tracks already-cloned objects to prevent infinite recursion on circular references.
2. **Flatten Array:** Check `Array.isArray(item)` recursively and spread nested results into `result`.

**Time & Space Complexity:**
- **Time Complexity:** $O(n)$ where $n$ is total nodes/elements.
- **Space Complexity:** $O(d)$ recursion depth + $O(n)$ output.

**Alternative Approach:**
- In modern browsers & Node 17+, `structuredClone(obj)` is built-in for deep cloning (though it throws on functions). For flattening, `arr.flat(Infinity)` is built-in.

---

### P28. Output-Based: Event Loop (Macrotasks vs Microtasks)
**Difficulty:** Intermediate | **Priority:** Must Know

**Problem Statement:**  
Predict the exact console output of the following JavaScript code:

```javascript
console.log("1");

setTimeout(() => console.log("2"), 0);

Promise.resolve()
  .then(() => {
    console.log("3");
    setTimeout(() => console.log("4"), 0);
  })
  .then(() => console.log("5"));

console.log("6");
```

**Expected Output:**
```text
1
6
3
5
2
4
```

**Step-by-Step Explanation:**
1. **Synchronous code** runs first: `"1"`, then `"6"`.
2. `setTimeout(..., 0)` schedules `"2"` in the **Macrotask Queue**.
3. `Promise.then` schedules `"3"` in the **Microtask Queue**.
4. After the call stack clears, the Event Loop drains **all** Microtasks before taking the next Macrotask:
   - `"3"` logs and schedules `"4"` in the Macrotask Queue.
   - Chained `.then` logs `"5"`.
5. Microtask queue is now empty; Event Loop runs Macrotasks in FIFO order: `"2"`, then `"4"`.

---

### P29. Output-Based: Closures & `var` vs `let` in Loops
**Difficulty:** Beginner | **Priority:** Must Know

**Problem Statement:**  
Predict the exact console output:

```javascript
for (var i = 0; i < 3; i++) {
  setTimeout(() => console.log("var:", i), 10);
}

for (let j = 0; j < 3; j++) {
  setTimeout(() => console.log("let:", j), 10);
}
```

**Expected Output:**
```text
var: 3
var: 3
var: 3
let: 0
let: 1
let: 2
```

**Step-by-Step Explanation:**
1. `var` is **function-scoped** (or global here), so all three callbacks close over the **same** `i` variable, which has reached `3` by the time the timers execute.
2. `let` is **block-scoped**, creating a fresh lexical binding `j` for each iteration (`0`, `1`, `2`).

---

### P30. Output-Based: `this` Binding (Arrow Functions vs Regular Functions)
**Difficulty:** Intermediate | **Priority:** Frequently Asked

**Problem Statement:**  
Predict the exact console output:

```javascript
const user = {
  name: "Shivansh",
  greetRegular() {
    console.log("Regular:", this.name);
  },
  greetArrow: () => {
    console.log("Arrow:", this?.name);
  },
  greetDelayed() {
    setTimeout(function () {
      console.log("Timeout Regular:", this?.name);
    }, 0);
    setTimeout(() => {
      console.log("Timeout Arrow:", this.name);
    }, 0);
  }
};

user.greetRegular();
user.greetArrow();
user.greetDelayed();
```

**Expected Output:**
```text
Regular: Shivansh
Arrow: undefined
Timeout Regular: undefined
Timeout Arrow: Shivansh
```

**Step-by-Step Explanation:**
1. `user.greetRegular()` is called as a method on `user`, so `this` is `user` (`"Shivansh"`).
2. `greetArrow` is an arrow function defined in the enclosing (module/global) scope—object literals do **not** create a `this` scope, so `this` is `undefined` (strict mode) or `window`.
3. Inside `greetDelayed`, the `setTimeout` regular function is invoked standalone, losing `user` as `this` (`undefined`). The `setTimeout` arrow function lexically inherits `this` from `greetDelayed`, which is `user` (`"Shivansh"`).

---

### P31. Output-Based: `async/await` Execution Order & Microtasks
**Difficulty:** Tricky / Follow-up | **Priority:** Frequently Asked

**Problem Statement:**  
Predict the exact console output:

```javascript
async function async1() {
  console.log("A");
  await async2();
  console.log("B");
}

async function async2() {
  console.log("C");
}

console.log("D");
async1();
new Promise((resolve) => {
  console.log("E");
  resolve();
}).then(() => {
  console.log("F");
});
console.log("G");
```

**Expected Output:**
```text
D
A
C
E
G
B
F
```

**Step-by-Step Explanation:**
1. `"D"` logs synchronously.
2. `async1()` runs synchronously up to `await`: logs `"A"`, calls `async2()`, which logs `"C"` synchronously.
3. `await async2()` suspends `async1` and queues the continuation (`"B"`) as a **microtask**.
4. The `Promise` executor runs synchronously: logs `"E"`, resolves, and queues `"F"` as a **microtask**.
5. `"G"` logs synchronously.
6. Microtasks drain in FIFO order: `"B"`, then `"F"`.

---

## 8. ASP.NET Core Web API Implementation Scenarios

### P32. Paginated & Filtered Endpoint with DTOs and `CancellationToken`
**Difficulty:** Experienced (2–3 Years) | **Priority:** Must Know

**Problem Statement:**  
Implement an ASP.NET Core Web API controller (or Minimal API) endpoint `GET /api/products` that supports:
- Filtering by `search` term and `categoryId`
- Sorting (`sortBy`, `desc`)
- Pagination (`pageNumber`, `pageSize` with safe upper bounds)
- Returning a `PagedResponse<ProductDto>` without tracking entities in EF Core, and honoring `CancellationToken`.

**Sample Input:**
```http
GET /api/products?search=laptop&pageNumber=1&pageSize=10&sortBy=price&desc=true
```

**Expected Output (HTTP 200 OK):**
```json
{
  "items": [ { "id": 5, "name": "Pro Laptop", "price": 1200.00 } ],
  "pageNumber": 1,
  "pageSize": 10,
  "totalCount": 1,
  "totalPages": 1
}
```

**Solution (.NET 9 / EF Core 9):**
```csharp
using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;

public record ProductQueryParams(
    string? Search,
    int? CategoryId,
    string SortBy = "name",
    bool Desc = false,
    int PageNumber = 1,
    int PageSize = 10);

public record ProductDto(int Id, string Name, decimal Price, string CategoryName);

public record PagedResponse<T>(
    IReadOnlyList<T> Items,
    int PageNumber,
    int PageSize,
    int TotalCount)
{
    public int TotalPages => (int)Math.Ceiling(TotalCount / (double)PageSize);
}

[ApiController]
[Route("api/[controller]")]
public class ProductsController(AppDbContext db) : ControllerBase
{
    private const int MaxPageSize = 100;

    [HttpGet]
    [ProducesResponseType(typeof(PagedResponse<ProductDto>), StatusCodes.Status200OK)]
    public async Task<ActionResult<PagedResponse<ProductDto>>> GetProducts(
        [FromQuery] ProductQueryParams query,
        CancellationToken ct)
    {
        int page = Math.Max(1, query.PageNumber);
        int pageSize = Math.Clamp(query.PageSize, 1, MaxPageSize);

        var productsQuery = db.Products
            .AsNoTracking()
            .AsQueryable();

        if (!string.IsNullOrWhiteSpace(query.Search))
        {
            string term = query.Search.Trim();
            productsQuery = productsQuery.Where(p => p.Name.Contains(term));
        }

        if (query.CategoryId.HasValue)
        {
            productsQuery = productsQuery.Where(p => p.CategoryId == query.CategoryId.Value);
        }

        int totalCount = await productsQuery.CountAsync(ct);

        productsQuery = (query.SortBy.ToLowerInvariant(), query.Desc) switch
        {
            ("price", true)  => productsQuery.OrderByDescending(p => p.Price),
            ("price", false) => productsQuery.OrderBy(p => p.Price),
            ("name", true)   => productsQuery.OrderByDescending(p => p.Name),
            _                => productsQuery.OrderBy(p => p.Name)
        };

        var items = await productsQuery
            .Skip((page - 1) * pageSize)
            .Take(pageSize)
            .Select(p => new ProductDto(p.Id, p.Name, p.Price, p.Category.Name))
            .ToListAsync(ct);

        return Ok(new PagedResponse<ProductDto>(items, page, pageSize, totalCount));
    }
}
```

**Step-by-Step Explanation:**
1. **Validation & Bounds:** `Math.Clamp` prevents clients from requesting `pageSize=1000000` (Denial of Service protection).
2. **`AsNoTracking()` + `.Select(...)`:** Avoids EF Core change-tracker overhead and projects only needed columns directly in SQL.
3. **Deterministic Sorting:** Always apply `OrderBy` before `Skip`/`Take` so SQL Server pagination is consistent.
4. **`CancellationToken`:** Passed to `CountAsync(ct)` and `ToListAsync(ct)` so aborted HTTP requests immediately cancel the SQL query.

**Time & Space Complexity:**
- **DB Complexity:** $O(\log n + \text{pageSize})$ with proper indexes; `CountAsync` is $O(n)$ unless cached or keyset-paginated.

**Alternative Approach:**
- For very large tables (millions of rows), replace offset pagination (`Skip/Take`) with **Keyset (Cursor) Pagination** (`WHERE Id > @lastId ORDER BY Id TAKE @pageSize`).

---

### P33. Global Exception Handler Using `IExceptionHandler` (.NET 8/9)
**Difficulty:** Experienced (2–3 Years) | **Priority:** Must Know

**Problem Statement:**  
Implement a centralized global exception handler in ASP.NET Core 9 that catches unhandled exceptions, logs them with a correlation/trace ID, maps domain exceptions to appropriate HTTP status codes, and returns RFC 7807/9457 `ProblemDetails`.

**Sample Input:**
```text
Service throws: NotFoundException("Order 42 not found")
```

**Expected Output (HTTP 404 Not Found):**
```json
{
  "type": "https://httpstatuses.com/404",
  "title": "Resource Not Found",
  "status": 404,
  "detail": "Order 42 not found",
  "traceId": "00-abc123...-01"
}
```

**Solution (.NET 9):**
```csharp
using Microsoft.AspNetCore.Diagnostics;
using Microsoft.AspNetCore.Mvc;

public sealed class NotFoundException(string message) : Exception(message);
public sealed class BusinessRuleException(string message) : Exception(message);

public sealed class GlobalExceptionHandler(ILogger<GlobalExceptionHandler> logger)
    : IExceptionHandler
{
    public async ValueTask<bool> TryHandleAsync(
        HttpContext httpContext,
        Exception exception,
        CancellationToken cancellationToken)
    {
        logger.LogError(
            exception,
            "Unhandled exception occurred. TraceId: {TraceId}",
            httpContext.TraceIdentifier);

        var (statusCode, title) = exception switch
        {
            NotFoundException     => (StatusCodes.Status404NotFound, "Resource Not Found"),
            BusinessRuleException => (StatusCodes.Status400BadRequest, "Business Rule Violation"),
            UnauthorizedAccessException => (StatusCodes.Status401Unauthorized, "Unauthorized"),
            _                     => (StatusCodes.Status500InternalServerError, "Internal Server Error")
        };

        var problemDetails = new ProblemDetails
        {
            Status = statusCode,
            Title = title,
            Detail = statusCode == StatusCodes.Status500InternalServerError
                ? "An unexpected error occurred. Please contact support."
                : exception.Message,
            Instance = httpContext.Request.Path
        };
        problemDetails.Extensions["traceId"] = httpContext.TraceIdentifier;

        httpContext.Response.StatusCode = statusCode;
        await httpContext.Response.WriteAsJsonAsync(problemDetails, cancellationToken);

        return true; // Exception is handled
    }
}

// Registration in Program.cs:
// builder.Services.AddExceptionHandler<GlobalExceptionHandler>();
// builder.Services.AddProblemDetails();
// app.UseExceptionHandler();
```

**Step-by-Step Explanation:**
1. `IExceptionHandler` (introduced in .NET 8, standard in .NET 9) replaces boilerplate custom `RequestDelegate` `try/catch` middleware.
2. Pattern-match `exception` to map domain exceptions (`NotFoundException`, `BusinessRuleException`) to HTTP 4xx codes while hiding internal stack traces on 500 errors.
3. Return `true` to signal that the exception was handled and stop further handlers.

**Alternative Approach:**
- Legacy `.NET 6/7` custom middleware (`InvokeAsync` with `try { await _next(context); } catch (Exception ex) { ... }`). `IExceptionHandler` is preferred in .NET 8/9 because it integrates natively with `UseExceptionHandler()` and `ProblemDetails`.

---

## 9. Debugging and Error-Fixing Scenarios

### P34. Fix an `async void` & Deadlock Bug
**Difficulty:** Experienced (2–3 Years) | **Priority:** Must Know

**Problem Statement:**  
Identify and fix the bugs in the following code snippet from a legacy/hybrid .NET application:

```csharp
// BUGGY CODE
public class ReportController : ControllerBase
{
    [HttpGet("summary")]
    public ActionResult<string> GetSummary()
    {
        NotifyAuditLog(); // Fire-and-forget?
        var data = FetchSummaryAsync().Result; // Deadlock risk!
        return Ok(data);
    }

    private async void NotifyAuditLog()
    {
        await Task.Delay(100);
        throw new InvalidOperationException("Audit service down");
    }

    private async Task<string> FetchSummaryAsync()
    {
        await Task.Delay(200);
        return "Summary Ready";
    }
}
```

**What Goes Wrong:**
1. **`FetchSummaryAsync().Result` (Sync-over-Async):** Blocks the request thread, causing **Thread Pool Starvation** in ASP.NET Core and a **deadlock** in environments with a `SynchronizationContext` (like legacy ASP.NET MVC 5 / WPF / WinForms).
2. **`async void NotifyAuditLog()`:** Exceptions thrown inside `async void` cannot be caught by `try/catch` or global exception middleware—they crash the entire w3wp/Kestrel process!

**Fixed Solution:**
```csharp
public class ReportController(ILogger<ReportController> logger) : ControllerBase
{
    [HttpGet("summary")]
    public async Task<ActionResult<string>> GetSummary(CancellationToken ct)
    {
        // Await properly, or offload to a BackgroundService / Channel if truly fire-and-forget
        await NotifyAuditLogSafeAsync(ct);
        string data = await FetchSummaryAsync(ct);
        return Ok(data);
    }

    private async Task NotifyAuditLogSafeAsync(CancellationToken ct)
    {
        try
        {
            await Task.Delay(100, ct);
            // Audit logic
        }
        catch (Exception ex) when (ex is not OperationCanceledException)
        {
            logger.LogWarning(ex, "Non-critical audit log failed.");
        }
    }

    private async Task<string> FetchSummaryAsync(CancellationToken ct)
    {
        await Task.Delay(200, ct);
        return "Summary Ready";
    }
}
```

**Step-by-Step Explanation:**
1. Make the controller action `async Task<ActionResult<string>>` and `await` `FetchSummaryAsync(ct)` instead of calling `.Result` or `.Wait()`.
2. Change `async void` to `async Task` so exceptions are captured on the returned `Task` and can be handled safely.
3. For true fire-and-forget work in ASP.NET Core, enqueue a message to a `Channel<T>` consumed by a `BackgroundService` rather than using `async void` or unawaited `Task.Run`.

---

### P35. Fix an EF Core N+1 Query & Change-Tracking Bug
**Difficulty:** Experienced (2–3 Years) | **Priority:** Must Know

**Problem Statement:**  
The following endpoint is slow in production and throws an `InvalidOperationException` during updates. Identify and fix both issues:

```csharp
// BUGGY CODE
[HttpGet("orders")]
public async Task<IActionResult> GetOrdersWithCustomer()
{
    var orders = await _db.Orders.ToListAsync(); // Query 1
    var result = new List<object>();

    foreach (var order in orders)
    {
        // N+1 Bug: executes 1 SQL query per order!
        var customer = await _db.Customers.FindAsync(order.CustomerId);
        result.Add(new { order.Id, CustomerName = customer?.Name });
    }
    return Ok(result);
}

[HttpPut("orders/{id}")]
public async Task<IActionResult> UpdateOrderStatus(int id, string status)
{
    var existing = await _db.Orders.AsNoTracking().FirstOrDefaultAsync(o => o.Id == id);
    if (existing is null) return NotFound();

    existing.Status = status;
    await _db.SaveChangesAsync(); // Tracking Bug: 0 rows updated!
    return NoContent();
}
```

**What Goes Wrong:**
1. **N+1 Query Problem:** Fetching 500 orders executes `1 + 500 = 501` database round-trips.
2. **Tracking Bug:** `AsNoTracking()` tells EF Core not to track `existing`. Mutating `existing.Status` and calling `SaveChangesAsync()` does **nothing** in the database!

**Fixed Solution:**
```csharp
[HttpGet("orders")]
public async Task<IActionResult> GetOrdersWithCustomer(CancellationToken ct)
{
    // Single SQL JOIN via projection (no tracking needed for read-only)
    var result = await _db.Orders
        .AsNoTracking()
        .Select(o => new
        {
            o.Id,
            CustomerName = o.Customer.Name
        })
        .ToListAsync(ct);

    return Ok(result);
}

[HttpPut("orders/{id}")]
public async Task<IActionResult> UpdateOrderStatus(int id, string status, CancellationToken ct)
{
    // Option A: ExecuteUpdateAsync (EF Core 7+/9) — zero round-trip SELECT!
    int rowsAffected = await _db.Orders
        .Where(o => o.Id == id)
        .ExecuteUpdateAsync(s => s.SetProperty(o => o.Status, status), ct);

    return rowsAffected == 0 ? NotFound() : NoContent();
}
```

**Step-by-Step Explanation:**
1. **Fix N+1:** Use `.Select(...)` projection (or `.Include(o => o.Customer)` if full entities are needed) so EF Core generates a single `INNER/LEFT JOIN` SQL query.
2. **Fix Tracking:** Either remove `AsNoTracking()` when loading an entity for modification, or use EF Core 7+/9's `ExecuteUpdateAsync` to execute a direct SQL `UPDATE` without loading the entity into memory at all.

---

### P36. Fix a React Stale Closure `useEffect` Bug
**Difficulty:** Intermediate | **Priority:** Must Know

**Problem Statement:**  
The following React counter component starts an interval, but `count` stays stuck at `1` in the UI. Identify why and fix it:

```jsx
// BUGGY CODE
import { useEffect, useState } from "react";

export function AutoCounter() {
  const [count, setCount] = useState(0);

  useEffect(() => {
    const id = setInterval(() => {
      console.log("Tick, count is:", count);
      setCount(count + 1); // Stale closure!
    }, 1000);

    // Missing cleanup!
  }, []); // Empty dependency array

  return <div>Count: {count}</div>;
}
```

**What Goes Wrong:**
1. **Stale Closure:** Because the `useEffect` dependency array is `[]`, the `setInterval` callback captures `count` from the **initial render** (`count = 0`). Every tick executes `setCount(0 + 1)`, keeping `count` stuck at `1`.
2. **Memory Leak:** There is no cleanup function (`clearInterval(id)`), so StrictMode (in React 18/19 dev) or unmounting leaves orphaned intervals running.

**Fixed Solution:**
```jsx
import { useEffect, useState } from "react";

export function AutoCounter() {
  const [count, setCount] = useState(0);

  useEffect(() => {
    const id = setInterval(() => {
      // Functional state update always receives the latest state
      setCount((prevCount) => prevCount + 1);
    }, 1000);

    return () => clearInterval(id); // Cleanup on unmount
  }, []);

  return <div>Count: {count}</div>;
}
```

**Step-by-Step Explanation:**
1. Use the **functional updater** `setCount(prev => prev + 1)` so React provides the latest queued state without needing `count` in the dependency array (which would otherwise tear down and recreate the interval every second).
2. Always return `() => clearInterval(id)` from `useEffect` to prevent memory leaks and double-interval bugs in React 18/19 `<StrictMode>`.

---

## 10. Quick Revision Cheat Sheet

| Category | Key Pattern / Rule of Thumb | Complexity / Gotcha |
| :--- | :--- | :--- |
| **C# Collections** | `Dictionary.GetValueOrDefault(k)` + `stackalloc` `Span<int>` for ASCII | Avoid `int.MinValue` sentinel; use `int?` |
| **LRU Cache** | `Dictionary<TKey, LinkedListNode<T>>` + `LinkedList<T>` + `.NET 9 Lock` | $O(1)$ `Get` and `Put`; production uses `IMemoryCache` |
| **Strings / Sliding Window** | `Dictionary<char, int>` storing last-seen index; jump `left = prev + 1` | Check `prevIndex >= left` before jumping |
| **Arrays** | Two-pointer (`read`/`write`) for in-place; XOR for missing number | Check `read != write` before tuple swap |
| **LINQ** | `GroupBy` + `OrderByDescending().Take(N)`; `GroupJoin` for left outer join | `.NET 9` has `CountBy`; beware deferred execution |
| **Data Structures** | Push expected closing bracket on `Stack`; Tortoise & Hare for cycles | `mid = left + (right - left) / 2` avoids overflow |
| **SQL Window Functions** | `DENSE_RANK()` (Nth/Top N), `ROW_NUMBER()` (dedup), `SUM() OVER (ROWS ...)` | Gaps & Islands: `DATEADD(DAY, -ROW_NUMBER(), Date)` |
| **JS Event Loop** | Sync -> **All Microtasks** (`Promise`, `await` continuation) -> **1 Macrotask** | `var` shares loop binding; arrow `this` is lexical |
| **ASP.NET Core 9** | `AsNoTracking()` + `.Select()` + `CancellationToken` + `IExceptionHandler` | Clamp `pageSize`; always `OrderBy` before `Skip/Take` |
| **Debugging** | Never `.Result` or `async void`; `ExecuteUpdateAsync` / `.Select()`; `prev => prev + 1` | Always return `clearInterval` in `useEffect` |
