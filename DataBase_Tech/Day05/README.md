# Day 5 – Database Technologies (MySQL) – SQL Functions

## Topics Covered

- What is a function? Single row functions vs Group (multi row / aggregate) functions
- Categories of functions (numeric, string, date-time, control flow, information, misc)
- `HELP` command of MySQL
- Control flow function: `IF()` and nested `IF()`
- Numeric functions: `POW`, `ABS`, `FLOOR`, `CEIL`, `ROUND`
- String functions: `INSTR`, `LEFT`, `SUBSTRING_INDEX`, `CONCAT`, `SUBSTRING`, `UPPER`, `LOWER`, `TRIM`, `LPAD`, `RPAD`, `ASCII`, `CHAR`, `REGEXP_LIKE`
- NULL related functions: `ISNULL`, `IFNULL`, `NULLIF`, `COALESCE`
- List functions: `GREATEST`, `LEAST`
- Date-time and information functions: `VERSION`, `USER`, `DATABASE`, `NOW`, `SYSDATE`, `DATE`, `TIME`, `YEAR`, `MONTH`, `DATEDIFF`, `DATE_ADD`, `TIMEDIFF`, `MAKEDATE`, `MAKETIME`
- Group functions: `SUM`, `AVG`, `MAX`, `MIN`, `COUNT` and their limitations

**How to read this file:** every point has a simple explanation, then the query, what the query does, and its expected output. The sample data is the same as Day 3 (`books` and `emp` from `classwork-db.sql`).
Outputs of `VERSION()`, `USER()`, `DATABASE()`, `NOW()` and `SYSDATE()` depend on your machine and time, so yours will differ.

---

## 1. What is a Function?

**Simple meaning:** a function is a ready-made piece of logic inside the RDBMS. You give it one or more values (arguments), it processes them and returns a result. RDBMS provides many built-in functions to process the data.

Functions are classified in two ways.

**A. By how many rows they work on**

| Type | Input | Output | Examples |
|------|-------|--------|----------|
| Single row function | one or more values/columns from the **same row** | **one value per row** | `ABS()`, `CONCAT()`, `IFNULL()` |
| Multi row / Group / Aggregate function | values from **multiple rows** | **one single value** | `SUM()`, `MIN()`, `MAX()` |

**B. By data type or usage**

Numeric, String, Date and Time, Control flow, Information, Miscellaneous.

```
 SINGLE ROW FUNCTION  (14 rows in  ->  14 rows out)

   emp table                           result
   ┌──────────┐                        ┌──────────┐
   │ row 1    │ ──► ABS / UPPER ──►    │ result 1 │
   │ row 2    │ ──► ABS / UPPER ──►    │ result 2 │
   │ row 3    │ ──► ABS / UPPER ──►    │ result 3 │
   │  ...     │        ...             │  ...     │
   └──────────┘                        └──────────┘
   function works on values of the SAME row, one row at a time


 GROUP FUNCTION  (14 rows in  ->  1 row out)

   emp table
   ┌──────────┐
   │ row 1    │ ─┐
   │ row 2    │ ─┤
   │ row 3    │ ─┼──►  SUM / MAX / AVG  ──►  ┌────────┐
   │  ...     │ ─┤                           │ 1 value│
   │ row 14   │ ─┘                           └────────┘
   └──────────┘
   function works on values from MULTIPLE rows together
```

```sql
-- MySQL's built-in help
HELP Functions;
HELP Control Flow Functions;
HELP Numeric Functions;
HELP IF Function;
```

**What it does:** `HELP` shows the syntax and a short description of any function from the MySQL client. Use it when you forget the syntax.

---

## 2. Control Flow Functions – `IF()`

**Simple meaning:** `IF` is like the `?:` ternary operator of C/Java. If the condition is true it gives the first value, otherwise the second value.

**Syntax:** `IF(condition, expression_if_true, expression_if_false)`

```
                 ┌──────────────┐  true    ┌──────────────────────┐
 IF( condition ) │  condition ? │ ───────► │ expression_if_true   │
                 │              │  false   ├──────────────────────┤
                 └──────────────┘ ───────► │ expression_if_false  │
                                           └──────────────────────┘
```

```sql
-- if book price is less than or equal to 500, not expensive, else expensive.
SELECT name, price, IF(price <= 500, 'not expensive', 'expensive') AS category FROM books;
```

**What it does:** calculates a new column `category` for every book. The table is not changed. This is a computed column.

**Expected output:**

```
+---------------------------------+---------+---------------+
| name                            | price   | category      |
+---------------------------------+---------+---------------+
| Exploring C                     | 123.456 | not expensive |
| Pointers in C                   | 371.019 | not expensive |
| ANSI C Programming              | 334.215 | not expensive |
| ANSI C Programming              | 140.121 | not expensive |
| C++ Complete Reference          | 417.764 | not expensive |
| C++ Primer                      | 620.665 | expensive     |
| C++ Programming Language        | 987.213 | expensive     |
| Java Complete Reference         | 525.121 | expensive     |
| Core Java Volume I              | 575.651 | expensive     |
| Java Programming Language       | 458.238 | not expensive |
| Operating System Concepts       | 567.391 | expensive     |
| Design of UNIX Operating System | 421.938 | not expensive |
| UNIX Internals                  | 352.822 | not expensive |
+---------------------------------+---------+---------------+
13 rows in set (0.00 sec)
```

### 2.1 Nested IF (more than two categories)

`IF` gives only two outcomes. For three outcomes, put another `IF` in the false part.

```
 price < 300 ?
    ├── yes ──► 'not expensive'
    └── no  ──► price <= 600 ?
                    ├── yes ──► 'moderate expensive'
                    └── no  ──► 'very expensive'
```

```sql
-- below 300 : not expensive
-- 300 to 600: moderate expensive
-- above 600 : very expensive
SELECT name, price,
       IF(price < 300, 'not expensive',
          IF(price <= 600, 'moderate expensive', 'very expensive')) AS category
FROM books;
```

**What it does:** the inner `IF` runs only when the first condition is false.

**Expected output:**

```
+---------------------------------+---------+--------------------+
| name                            | price   | category           |
+---------------------------------+---------+--------------------+
| Exploring C                     | 123.456 | not expensive      |
| Pointers in C                   | 371.019 | moderate expensive |
| ANSI C Programming              | 334.215 | moderate expensive |
| ANSI C Programming              | 140.121 | not expensive      |
| C++ Complete Reference          | 417.764 | moderate expensive |
| C++ Primer                      | 620.665 | very expensive     |
| C++ Programming Language        | 987.213 | very expensive     |
| Java Complete Reference         | 525.121 | moderate expensive |
| Core Java Volume I              | 575.651 | moderate expensive |
| Java Programming Language       | 458.238 | moderate expensive |
| Operating System Concepts       | 567.391 | moderate expensive |
| Design of UNIX Operating System | 421.938 | moderate expensive |
| UNIX Internals                  | 352.822 | moderate expensive |
+---------------------------------+---------+--------------------+
13 rows in set (0.00 sec)
```

**Added point – IF vs CASE:**

| | `IF()` | `CASE ... WHEN` |
|---|---|---|
| Standard SQL | No (MySQL function) | Yes (works in every RDBMS) |
| Number of outcomes | 2 (nest for more) | Many, without nesting |
| Best for | simple true/false choice | many conditions |

---

## 3. Numeric Functions

| Function | Meaning |
|----------|---------|
| `POW(x, y)` / `POWER(x, y)` | x raised to the power y |
| `ABS(x)` | absolute value (removes the minus sign) |
| `FLOOR(x)` | immediately **smaller** (or equal) whole number |
| `CEIL(x)` | immediately **higher** (or equal) whole number |
| `ROUND(x, d)` | round x to d digits after the decimal point |

```sql
SELECT POW(2, 4), POW(2, 10), POW(2, 0), POW(2, 0.5), POW(2, -1);
```

**What it does:** powers of 2. Power 0 gives 1, a fraction power gives a root, a negative power gives a fraction.

**Expected output:**

```
+-----------+------------+-----------+--------------------+------------+
| POW(2, 4) | POW(2, 10) | POW(2, 0) | POW(2, 0.5)        | POW(2, -1) |
+-----------+------------+-----------+--------------------+------------+
|        16 |       1024 |         1 | 1.4142135623730951 |        0.5 |
+-----------+------------+-----------+--------------------+------------+
1 row in set (0.00 sec)
```

```sql
SELECT ABS(123), ABS(-123);
```

**Expected output:**

```
+----------+-----------+
| ABS(123) | ABS(-123) |
+----------+-----------+
|      123 |       123 |
+----------+-----------+
```

### FLOOR and CEIL

```sql
SELECT FLOOR(2.7), FLOOR(-2.7);
SELECT CEIL(2.4), CEIL(-2.4);
```

**Expected output:**

```
+------------+-------------+
| FLOOR(2.7) | FLOOR(-2.7) |
+------------+-------------+
|          2 |          -3 |
+------------+-------------+

+-----------+------------+
| CEIL(2.4) | CEIL(-2.4) |
+-----------+------------+
|         3 |         -2 |
+-----------+------------+
```

```
 Number line:   FLOOR goes LEFT (smaller),  CEIL goes RIGHT (higher)

   -3        -2.7    -2.4   -2         2     2.4   2.7     3
 ──┼───────────●───────●────┼─────────┼──────●─────●───────┼──►
   ▲           │       │    ▲         ▲      │     │       ▲
   │           │       └────┘         │      │     └───────┘
   │      FLOOR(-2.7)=-3  CEIL(-2.4)=-2    │  CEIL(2.4)=3
   └──────────┘                           └──┘ FLOOR(2.7)=2 (goes left to 2)

   Careful with negatives: FLOOR(-2.7) is -3 (not -2), CEIL(-2.4) is -2 (not -3).
```

### ROUND

```sql
SELECT ROUND(123.234567, 1), ROUND(123.234567, 4);
SELECT ROUND(12345.678, 0), ROUND(12345.678, -1), ROUND(12345.678, -2);
```

**What it does:** a positive digit count rounds after the decimal point. A zero rounds to a whole number. A **negative** digit count rounds to the left of the decimal point (tens, hundreds, ...).

**Expected output:**

```
+------------------------+------------------------+
| ROUND(123.234567, 1)   | ROUND(123.234567, 4)   |
+------------------------+------------------------+
|                  123.2 |               123.2346 |
+------------------------+------------------------+

+---------------------+----------------------+----------------------+
| ROUND(12345.678, 0) | ROUND(12345.678, -1) | ROUND(12345.678, -2) |
+---------------------+----------------------+----------------------+
|               12346 |                12350 |                12300 |
+---------------------+----------------------+----------------------+
```

```
 ROUND(12345.678, d)  –  which digit position is kept?

   digit:     1   2   3   4   5  .  6   7   8
              │   │   │   │   │     │   │   │
   d = -4 ────┘   │   │   │   │     │   │   │
   d = -3 ────────┘   │   │   │     │   │   │
   d = -2 ────────────┘   │   │     │   │   │   -> 12300
   d = -1 ────────────────┘   │     │   │   │   -> 12350
   d =  0 ────────────────────┘     │   │   │   -> 12346
   d =  1 ──────────────────────────┘   │   │   -> 12345.7
   d =  2 ──────────────────────────────┘   │   -> 12345.68
   d =  3 ──────────────────────────────────┘   -> 12345.678
```

**Added points:**
- `ROUND` rounds halves **up** (away from zero) for exact numbers: `ROUND(2.5)` is 3, `ROUND(-2.5)` is -3.
- `TRUNCATE(x, d)` cuts digits without rounding: `TRUNCATE(123.456, 1)` is 123.4. (This is the function `TRUNCATE`, different from the `TRUNCATE TABLE` statement.)
- `MOD(10, 3)` is 1, `SQRT(16)` is 4, `RAND()` gives a random number from 0 to 1.

---

## 4. String Functions

| Function | Meaning | Example | Result |
|----------|---------|---------|--------|
| `ASCII(c)` | ASCII code of the first character | `ASCII('A')` | 65 |
| `CHAR(n, ...)` | characters from ASCII codes | `CHAR(65, 66, 67)` | ABC |
| `CONCAT(s1, s2, ...)` | join strings | `CONCAT('Sun', 'beam')` | Sunbeam |
| `SUBSTRING(s, pos, len)` | part of string (position starts at **1**) | `SUBSTRING('Sunbeam', 4, 3)` | bea |
| `LOWER(s)`, `UPPER(s)` | change case | `UPPER('king')` | KING |
| `TRIM(s)`, `LTRIM(s)`, `RTRIM(s)` | remove spaces (both / left / right) | `TRIM('  hi  ')` | hi |
| `LPAD(s, n, p)`, `RPAD(s, n, p)` | pad to length n on left / right | `LPAD('7', 3, '0')` | 007 |
| `LENGTH(s)` | number of bytes (use `CHAR_LENGTH` for characters) | `LENGTH('Sunbeam')` | 7 |
| `LEFT(s, n)`, `RIGHT(s, n)` | first / last n characters | `LEFT('Sunbeam', 3)` | Sun |
| `INSTR(s, sub)` | position of first match, **0 if not found** | `INSTR('Sunbeam', 'b')` | 4 |
| `SUBSTRING_INDEX(s, d, n)` | part before the n-th delimiter | `SUBSTRING_INDEX('a b c', ' ', 2)` | a b |
| `REGEXP_LIKE(s, pattern)` | 1 if string matches the regular expression (MySQL 8.0+) | `REGEXP_LIKE('KING', '^K')` | 1 |

```sql
SELECT ename, UPPER(ename), LOWER(ename), CONCAT(ename, ' works in dept ', deptno) AS info
FROM emp WHERE deptno = 10;
```

**What it does:** applies string functions on every row of department 10.

**Expected output:**

```
+--------+--------------+--------------+-------------------------+
| ename  | UPPER(ename) | LOWER(ename) | info                    |
+--------+--------------+--------------+-------------------------+
| CLARK  | CLARK        | clark        | CLARK works in dept 10  |
| KING   | KING         | king         | KING works in dept 10   |
| MILLER | MILLER       | miller       | MILLER works in dept 10 |
+--------+--------------+--------------+-------------------------+
3 rows in set (0.00 sec)
```

```sql
SELECT LPAD(empno, 6, '0'), RPAD(ename, 8, '*') FROM emp WHERE deptno = 10;
```

**Expected output:**

```
+---------------------+----------------------+
| LPAD(empno, 6, '0') | RPAD(ename, 8, '*')  |
+---------------------+----------------------+
| 007782              | CLARK***             |
| 007839              | KING****             |
| 007934              | MILLER**             |
+---------------------+----------------------+
3 rows in set (0.00 sec)
```

### 4.1 Class Example: Get the First Word of a String

**Problem:** from the `subject` column, show only the first word (`C Programming` gives `C`, `Java Programming` gives `Java`). A book with a one-word subject (such as `Novell`) must still work.

First add the test book that the class used:

```sql
INSERT INTO books VALUES (1, 'Atlas Shrugged', 'Ayn Rand', 'Novell', 452.45);
```

**What it does:** adds a book whose subject has **no space**.

**Step 1 – find the position of the first space with `INSTR`:**

```sql
SELECT DISTINCT subject, INSTR(subject, ' ') FROM books;
```

**Expected output:**

```
+-------------------+--------------------+
| subject           | INSTR(subject, ' ') |
+-------------------+--------------------+
| C Programming     |                  2 |
| C++ Programming   |                  4 |
| Java Programming  |                  5 |
| Operating Systems |                 10 |
| Novell            |                  0 |
+-------------------+--------------------+
5 rows in set (0.00 sec)
```

```
 'Java Programming'
  J a v a _ P r o g r a m m i n g
  1 2 3 4 5 6 ...
          ▲
          └── INSTR(subject, ' ') = 5   (position of the first space)
```

**Step 2 – take that many characters from the left with `LEFT`:**

```sql
SELECT DISTINCT subject, LEFT(subject, INSTR(subject, ' ')) FROM books;
```

**What it does:** takes characters from the start up to and including the first space. For `Novell` the position is 0, so `LEFT(subject, 0)` gives an **empty string**. That is the problem.

**Expected output** (the trailing space is part of the value):

```
+-------------------+----------------------------------+
| subject           | LEFT(subject, INSTR(subject, ' ')) |
+-------------------+----------------------------------+
| C Programming     | C                                |
| C++ Programming   | C++                              |
| Java Programming  | Java                             |
| Operating Systems | Operating                        |
| Novell            |                                  |
+-------------------+----------------------------------+
5 rows in set (0.00 sec)
```

**Step 3 – use `IF` to handle "space not found":**

```
 if (INSTR(subject, ' ') == 0)      // space not found
        subject                     // take the whole word
 else
        LEFT(subject, INSTR(subject, ' '))   // take n chars up to the space
```

```sql
SELECT DISTINCT subject,
       IF(INSTR(subject, ' ') = 0, subject, LEFT(subject, INSTR(subject, ' '))) AS first_word
FROM books;
```

**Expected output:**

```
+-------------------+------------+
| subject           | first_word |
+-------------------+------------+
| C Programming     | C          |
| C++ Programming   | C++        |
| Java Programming  | Java       |
| Operating Systems | Operating  |
| Novell            | Novell     |
+-------------------+------------+
5 rows in set (0.00 sec)
```

**Step 4 – the short way with `SUBSTRING_INDEX`:**

```sql
SELECT DISTINCT subject, SUBSTRING_INDEX(subject, ' ', 1) AS first_word FROM books;
```

**What it does:** returns everything before the 1st space. If the subject has no space, it returns the whole string. No `IF` needed, and no trailing space.

**Expected output:**

```
+-------------------+------------+
| subject           | first_word |
+-------------------+------------+
| C Programming     | C          |
| C++ Programming   | C++        |
| Java Programming  | Java       |
| Operating Systems | Operating  |
| Novell            | Novell     |
+-------------------+------------+
5 rows in set (0.00 sec)
```

**Added point:** the `IF` version keeps a trailing space (`'Java '`). Use `LEFT(subject, INSTR(subject, ' ') - 1)` to avoid it.

```sql
-- clean up the test row
DELETE FROM books WHERE id = 1;
```

---

## 5. NULL Related Operators and Functions

**Recap (Day 3):** `NULL` is a special value in RDBMS that represents **absence of value** in that column. NULL values do not work with relational operators, so special operators are used: `IS NULL`, `IS NOT NULL`, `<=>`.

**New rule:** most functions return NULL if a NULL value is passed as one of their arguments.

Example: `sal + comm` is NULL when `comm` is NULL, and `CONCAT('a', NULL)` is NULL.

| Function | Meaning |
|----------|---------|
| `ISNULL(col)` | returns **1** if the value is NULL, else **0** |
| `IFNULL(col, value)` | if col is NULL, use the given `value`, else col |
| `NULLIF(col, value)` | if col value **equals** the given value, return NULL, else col |
| `COALESCE(v1, v2, v3, ...)` | returns the **first non-NULL** value in the list |

```
 IFNULL(comm, 0)        comm = NULL  ──► 0         comm = 300 ──► 300

 NULLIF(sal, 1500)      sal = 1500   ──► NULL      sal = 800  ──► 800
                        (opposite idea: a real value is turned INTO NULL)

 COALESCE(a, b, c, d)   look left to right, stop at the first value that is not NULL

                        a=NULL → b=NULL → c=12 ✔ → result 12   (d is never looked at)
```

### 5.1 ISNULL and IFNULL

```sql
SELECT comm, ISNULL(comm), IFNULL(comm, 0.0) FROM emp;
```

**Expected output:**

```
+---------+--------------+-------------------+
| comm    | ISNULL(comm) | IFNULL(comm, 0.0) |
+---------+--------------+-------------------+
|    NULL |            1 |              0.00 |
|  300.00 |            0 |            300.00 |
|  500.00 |            0 |            500.00 |
|    NULL |            1 |              0.00 |
| 1400.00 |            0 |           1400.00 |
|    NULL |            1 |              0.00 |
|    NULL |            1 |              0.00 |
|    NULL |            1 |              0.00 |
|    NULL |            1 |              0.00 |
|    0.00 |            0 |              0.00 |
|    NULL |            1 |              0.00 |
|    NULL |            1 |              0.00 |
|    NULL |            1 |              0.00 |
|    NULL |            1 |              0.00 |
+---------+--------------+-------------------+
14 rows in set (0.00 sec)
```

### 5.2 Total Income = salary + commission

```sql
-- print emp name, sal, comm and total income. (wrong: NULL spoils the total)
SELECT ename, sal, comm, sal + comm AS income FROM emp;

-- correct: treat missing commission as 0
SELECT ename, sal, comm, sal + IFNULL(comm, 0.0) AS income FROM emp;
```

**What it does:** the first query gives NULL income for 10 employees. The second gives the right income for all.

**Expected output (second query):**

```
+--------+---------+---------+---------+
| ename  | sal     | comm    | income  |
+--------+---------+---------+---------+
| SMITH  |  800.00 |    NULL |  800.00 |
| ALLEN  | 1600.00 |  300.00 | 1900.00 |
| WARD   | 1250.00 |  500.00 | 1750.00 |
| JONES  | 2975.00 |    NULL | 2975.00 |
| MARTIN | 1250.00 | 1400.00 | 2650.00 |
| BLAKE  | 2850.00 |    NULL | 2850.00 |
| CLARK  | 2450.00 |    NULL | 2450.00 |
| SCOTT  | 3000.00 |    NULL | 3000.00 |
| KING   | 5000.00 |    NULL | 5000.00 |
| TURNER | 1500.00 |    0.00 | 1500.00 |
| ADAMS  | 1100.00 |    NULL | 1100.00 |
| JAMES  |  950.00 |    NULL |  950.00 |
| FORD   | 3000.00 |    NULL | 3000.00 |
| MILLER | 1300.00 |    NULL | 1300.00 |
+--------+---------+---------+---------+
14 rows in set (0.00 sec)
```

### 5.3 NULLIF

```sql
SELECT ename, sal, NULLIF(sal, 1500) FROM emp;
```

**What it does:** where `sal` is exactly 1500 (TURNER) the result is NULL. All other rows show the salary.

**Expected output:**

```
+--------+---------+-------------------+
| ename  | sal     | NULLIF(sal, 1500) |
+--------+---------+-------------------+
| SMITH  |  800.00 |            800.00 |
| ALLEN  | 1600.00 |           1600.00 |
| WARD   | 1250.00 |           1250.00 |
| JONES  | 2975.00 |           2975.00 |
| MARTIN | 1250.00 |           1250.00 |
| BLAKE  | 2850.00 |           2850.00 |
| CLARK  | 2450.00 |           2450.00 |
| SCOTT  | 3000.00 |           3000.00 |
| KING   | 5000.00 |           5000.00 |
| TURNER | 1500.00 |              NULL |
| ADAMS  | 1100.00 |           1100.00 |
| JAMES  |  950.00 |            950.00 |
| FORD   | 3000.00 |           3000.00 |
| MILLER | 1300.00 |           1300.00 |
+--------+---------+-------------------+
14 rows in set (0.00 sec)
```

**Added point (very useful):** `NULLIF` avoids **division by zero**. `10 / NULLIF(x, 0)` gives NULL instead of an error or warning when x is 0.

### 5.4 COALESCE

```sql
SELECT COALESCE(NULL, NULL, 12, 'abc');
```

**What it does:** skips the two NULLs and returns the first non-NULL value, 12.

**Expected output:**

```
+----------------------------------+
| COALESCE(NULL, NULL, 12, 'abc')  |
+----------------------------------+
| 12                               |
+----------------------------------+
1 row in set (0.00 sec)
```

```sql
-- if comm is non-null, return it; otherwise return sal.
SELECT comm, sal, COALESCE(comm, sal) FROM emp;
```

**Expected output:**

```
+---------+---------+--------------------+
| comm    | sal     | COALESCE(comm, sal) |
+---------+---------+--------------------+
|    NULL |  800.00 |             800.00 |
|  300.00 | 1600.00 |             300.00 |
|  500.00 | 1250.00 |             500.00 |
|    NULL | 2975.00 |            2975.00 |
| 1400.00 | 1250.00 |            1400.00 |
|    NULL | 2850.00 |            2850.00 |
|    NULL | 2450.00 |            2450.00 |
|    NULL | 3000.00 |            3000.00 |
|    NULL | 5000.00 |            5000.00 |
|    0.00 | 1500.00 |               0.00 |
|    NULL | 1100.00 |            1100.00 |
|    NULL |  950.00 |             950.00 |
|    NULL | 3000.00 |            3000.00 |
|    NULL | 1300.00 |            1300.00 |
+---------+---------+--------------------+
14 rows in set (0.00 sec)
```

Note TURNER: `comm` is **0.00, which is not NULL**, so COALESCE returns 0.00.

**IFNULL vs COALESCE:** `IFNULL` takes exactly 2 arguments. `COALESCE` takes any number of arguments and is standard SQL (works in other databases too).

---

## 6. List Functions

**Simple meaning:** these functions take **any number of arguments** (a list of values) and work on them in the same row.

| Function | Meaning |
|----------|---------|
| `GREATEST(v1, v2, ...)` | largest value of the list |
| `LEAST(v1, v2, ...)` | smallest value of the list |
| `COALESCE(...)`, `CONCAT(...)` | also take any number of arguments |

```sql
SELECT GREATEST(34, 56, 78, 12, 45);
-- 78

SELECT LEAST(34, 56, 78, 12, 45);
-- 12
```

**Expected output:**

```
+------------------------------+      +---------------------------+
| GREATEST(34, 56, 78, 12, 45) |      | LEAST(34, 56, 78, 12, 45) |
+------------------------------+      +---------------------------+
|                           78 |      |                        12 |
+------------------------------+      +---------------------------+
```

```sql
-- biggest of salary and commission per employee (commission treated as 0 when missing)
SELECT ename, sal, comm, GREATEST(sal, IFNULL(comm, 0)) AS biggest FROM emp WHERE deptno = 30;
```

**Expected output:**

```
+--------+---------+---------+---------+
| ename  | sal     | comm    | biggest |
+--------+---------+---------+---------+
| ALLEN  | 1600.00 |  300.00 | 1600.00 |
| WARD   | 1250.00 |  500.00 | 1250.00 |
| MARTIN | 1250.00 | 1400.00 | 1400.00 |
| BLAKE  | 2850.00 |    NULL | 2850.00 |
| TURNER | 1500.00 |    0.00 | 1500.00 |
| JAMES  |  950.00 |    NULL |  950.00 |
+--------+---------+---------+---------+
6 rows in set (0.00 sec)
```

**Important:** `GREATEST` and `LEAST` return **NULL if any argument is NULL**. That is why `IFNULL` is used above.

**Do not confuse:** `GREATEST` works across **columns of one row**. `MAX` works down **rows of one column** (group function).

---

## 7. Date-Time and Information Functions

### 7.1 Information functions

| Function | Meaning |
|----------|---------|
| `VERSION()` | version of the MySQL server |
| `USER()` | current user (user@host) |
| `DATABASE()` | currently selected database |

```sql
SELECT VERSION(), USER(), DATABASE();
```

**Expected output** (your values will differ):

```
+-----------+----------------+------------+
| VERSION() | USER()         | DATABASE() |
+-----------+----------------+------------+
| 8.0.36    | root@localhost | dacdb      |
+-----------+----------------+------------+
1 row in set (0.00 sec)
```

### 7.2 Date-time data types

| Data type | Storage (bytes) | Format | Example |
|-----------|-----------------|--------|---------|
| `DATE` | 3 | `YYYY-MM-DD` | 2024-03-15 |
| `TIME` | 3 | `hh:mm:ss` | 10:30:45 |
| `DATETIME` | 5 | `YYYY-MM-DD hh:mm:ss` | 2024-03-15 10:30:45 |
| `TIMESTAMP` | 4 | `YYYY-MM-DD hh:mm:ss` | 2024-03-15 10:30:45 |
| `YEAR` | 1 | `YYYY` | 2024 |

(Storage bytes as shown in the class slide. Fractional seconds need extra bytes.)

**Added point:** `TIMESTAMP` uses 4 bytes, so it covers only 1970 to 2038. It is stored in UTC and converted to the session time zone. `DATETIME` covers year 1000 to 9999 and is not converted.

### 7.3 Current date and time

| Function | Meaning |
|----------|---------|
| `NOW()` | current date and time (fixed at the **start** of the statement) |
| `SYSDATE()` | current date and time at the **moment it runs** |
| `CURDATE()`, `CURTIME()` | only date / only time |

```sql
SELECT NOW(), SYSDATE(), CURDATE(), CURTIME();
```

**Expected output** (example, your time will differ):

```
+---------------------+---------------------+------------+-----------+
| NOW()               | SYSDATE()           | CURDATE()  | CURTIME() |
+---------------------+---------------------+------------+-----------+
| 2026-12-17 10:30:45 | 2026-12-17 10:30:45 | 2026-12-17 | 10:30:45  |
+---------------------+---------------------+------------+-----------+
1 row in set (0.00 sec)
```

Difference: in `SELECT NOW(), SLEEP(2), NOW();` both `NOW()` values are the same. With `SYSDATE()` the second value is 2 seconds later.

### 7.4 Extract parts of a date or time

| Function | Meaning |
|----------|---------|
| `DATE(x)` | date part of a datetime |
| `TIME(x)` | time part of a datetime |
| `DAYOFMONTH(d)`, `MONTH(d)`, `YEAR(d)` | parts of a date |
| `HOUR(t)`, `MINUTE(t)`, `SECOND(t)` | parts of a time |

```sql
SELECT DATE('2024-03-15 10:30:45'), TIME('2024-03-15 10:30:45'),
       DAYOFMONTH('2024-03-15'), MONTH('2024-03-15'), YEAR('2024-03-15'),
       HOUR('10:30:45'), MINUTE('10:30:45'), SECOND('10:30:45');
```

**Expected output:**

```
+-----------------------------+-----------------------------+--------------------------+------------------+-----------------+------------------+--------------------+--------------------+
| DATE('2024-03-15 10:30:45') | TIME('2024-03-15 10:30:45') | DAYOFMONTH('2024-03-15') | MONTH('2024-03-15') | YEAR('2024-03-15') | HOUR('10:30:45') | MINUTE('10:30:45') | SECOND('10:30:45') |
+-----------------------------+-----------------------------+--------------------------+------------------+-----------------+------------------+--------------------+--------------------+
| 2024-03-15                  | 10:30:45                    |                       15 |                3 |            2024 |               10 |                 30 |                 45 |
+-----------------------------+-----------------------------+--------------------------+------------------+-----------------+------------------+--------------------+--------------------+
1 row in set (0.00 sec)
```

```
  '2024-03-15 10:30:45'
   └──┬──┘ └─┬┘ └─┬┘ └─┬─┘ └┬┘ └┬┘
    YEAR  MONTH DAY  HOUR MIN SEC
         ◄─ DATE() ─►  ◄─ TIME() ─►
```

Using it on the table:

```sql
SELECT ename, hire, YEAR(hire) AS hire_year, MONTH(hire) AS hire_month FROM emp WHERE deptno = 10;
```

**Expected output:**

```
+--------+------------+-----------+------------+
| ename  | hire       | hire_year | hire_month |
+--------+------------+-----------+------------+
| CLARK  | 1981-06-09 |      1981 |          6 |
| KING   | 1981-11-17 |      1981 |         11 |
| MILLER | 1982-01-23 |      1982 |          1 |
+--------+------------+-----------+------------+
3 rows in set (0.00 sec)
```

**Added point:** `WHERE YEAR(hire) = 1982` works, but `WHERE hire BETWEEN '1982-01-01' AND '1982-12-31'` is better on big tables because it can use an index.

### 7.5 Date calculations and construction

| Function | Meaning |
|----------|---------|
| `DATEDIFF(d1, d2)` | number of days from d2 to d1 |
| `DATE_ADD(d, INTERVAL n unit)` | add n days / months / years ... to a date |
| `TIMEDIFF(t1, t2)` | difference of two times |
| `MAKEDATE(year, dayofyear)` | create a date from year and day number |
| `MAKETIME(h, m, s)` | create a time |

```sql
SELECT DATEDIFF('2024-03-15', '2024-03-01'),
       DATE_ADD('2024-03-15', INTERVAL 10 DAY),
       TIMEDIFF('12:30:00', '10:15:30'),
       MAKEDATE(2024, 60),
       MAKETIME(10, 30, 45);
```

**Expected output:**

```
+--------------------------------------+-----------------------------------------+----------------------------------+--------------------+----------------------+
| DATEDIFF('2024-03-15', '2024-03-01') | DATE_ADD('2024-03-15', INTERVAL 10 DAY) | TIMEDIFF('12:30:00', '10:15:30') | MAKEDATE(2024, 60) | MAKETIME(10, 30, 45) |
+--------------------------------------+-----------------------------------------+----------------------------------+--------------------+----------------------+
|                                   14 | 2024-03-25                              | 02:14:30                         | 2024-02-29         | 10:30:45             |
+--------------------------------------+-----------------------------------------+----------------------------------+--------------------+----------------------+
1 row in set (0.00 sec)
```

2024 is a leap year, so day number 60 is 29 February.

```sql
-- how many days has each employee in dept 10 worked until 1990-01-01?
SELECT ename, hire, DATEDIFF('1990-01-01', hire) AS days_worked FROM emp WHERE deptno = 10;
```

**Expected output:**

```
+--------+------------+-------------+
| ename  | hire       | days_worked |
+--------+------------+-------------+
| CLARK  | 1981-06-09 |        3128 |
| KING   | 1981-11-17 |        2967 |
| MILLER | 1982-01-23 |        2900 |
+--------+------------+-------------+
3 rows in set (0.00 sec)
```

---

## 8. Group Functions (Aggregate / Multi Row Functions)

**Simple meaning:** a group function takes the data of **many rows** and returns **one row** (one value). They are used for aggregate operations like sum, average, maximum, minimum, count or standard deviation. So they are called "Multi Row Functions", "Group Functions" or "Aggregate Functions".

| Function | Meaning |
|----------|---------|
| `SUM(col)` | total of the values |
| `AVG(col)` | average of the values |
| `MAX(col)` | largest value |
| `MIN(col)` | smallest value |
| `COUNT(col)` | number of non-NULL values |
| `COUNT(*)` | number of rows (NULL or not) |
| `STD(col)` / `STDDEV(col)` | standard deviation |

```sql
SELECT SUM(sal), AVG(sal), MAX(sal), MIN(sal), COUNT(*) FROM emp;
```

**What it does:** 14 rows are reduced to a single row.

**Expected output:**

```
+----------+-------------+----------+----------+----------+
| SUM(sal) | AVG(sal)    | MAX(sal) | MIN(sal) | COUNT(*) |
+----------+-------------+----------+----------+----------+
| 29025.00 | 2073.214286 |  5000.00 |   800.00 |       14 |
+----------+-------------+----------+----------+----------+
1 row in set (0.00 sec)
```

```
 sal column                         group functions
 ┌─────────┐
 │  800.00 │ ─┐
 │ 1600.00 │ ─┤                       SUM  ──► 29025.00
 │ 1250.00 │ ─┤                       AVG  ──► 2073.214286
 │ 2975.00 │ ─┼──► (all 14 values) ──►MAX  ──► 5000.00
 │   ...   │ ─┤                       MIN  ──►  800.00
 │ 1300.00 │ ─┘                       COUNT──►    14
 └─────────┘
```

### 8.1 NULL values are ignored by group functions

```sql
SELECT COUNT(*), COUNT(comm), SUM(comm), AVG(comm), AVG(IFNULL(comm, 0)) FROM emp;
```

**What it does:** `comm` has 10 NULLs and 4 real values (300, 500, 1400, 0). Group functions skip the NULLs, so `COUNT(comm)` is 4 and `AVG(comm)` is 2200 / 4. When NULL should count as 0, wrap the column in `IFNULL`: the average becomes 2200 / 14.

**Expected output:**

```
+----------+-------------+-----------+------------+-----------------------+
| COUNT(*) | COUNT(comm) | SUM(comm) | AVG(comm)  | AVG(IFNULL(comm, 0))  |
+----------+-------------+-----------+------------+-----------------------+
|       14 |           4 |   2200.00 | 550.000000 |            157.142857 |
+----------+-------------+-----------+------------+-----------------------+
1 row in set (0.00 sec)
```

```sql
SELECT COUNT(deptno), COUNT(DISTINCT deptno), COUNT(DISTINCT job) FROM emp;
```

**What it does:** `DISTINCT` inside `COUNT` counts each different value once.

**Expected output:**

```
+---------------+------------------------+---------------------+
| COUNT(deptno) | COUNT(DISTINCT deptno) | COUNT(DISTINCT job) |
+---------------+------------------------+---------------------+
|            14 |                      3 |                   5 |
+---------------+------------------------+---------------------+
1 row in set (0.00 sec)
```

**Added points:**
- `COUNT(*)` counts rows. `COUNT(col)` counts only rows where col is **not NULL**.
- `MAX` and `MIN` also work on text and dates: `MIN(hire)` is `1980-12-17`, `MAX(ename)` is `WARD`.
- `SUM` and `AVG` of an empty set or an all-NULL column return NULL. `COUNT` returns 0.

### 8.2 Limitations of Group Functions

| # | Limitation | Wrong query | Error |
|---|-----------|-------------|-------|
| 1 | Cannot select a group function **along with a column** | `SELECT ename, MAX(sal) FROM emp;` | ERROR 1140 (42000): In aggregated query without GROUP BY, expression #1 of SELECT list contains nonaggregated column ... |
| 2 | Cannot select a group function along with a **single row function** | `SELECT UPPER(ename), SUM(sal) FROM emp;` | ERROR 1140 (same reason) |
| 3 | Cannot use a group function in the **WHERE** clause | `SELECT * FROM emp WHERE sal > AVG(sal);` | ERROR 1111 (HY000): Invalid use of group function |
| 4 | Cannot **nest** a group function in another group function | `SELECT MAX(AVG(sal)) FROM emp;` | ERROR 1111 (HY000): Invalid use of group function |

**Why does limitation 1 happen?** `MAX(sal)` gives **1 row** but `ename` has **14 rows**. The result table cannot have columns of different lengths.

```
   SELECT ename, MAX(sal) FROM emp;

     ename column          MAX(sal) column
     ┌────────┐            ┌──────────┐
     │ SMITH  │            │ 5000.00  │
     │ ALLEN  │            └──────────┘
     │ WARD   │                 1 value
     │  ...   │      ✗  lengths do not match (14 vs 1)
     │ MILLER │
     └────────┘
      14 values
```

**Why does limitation 3 happen?** `WHERE` runs row by row, **before** the group function can see all the rows. The group function result is not ready yet.

**How to solve these later:**
- Limitations 1 and 3 are solved with `GROUP BY`, `HAVING` and **subqueries**. For example, employees earning above average: `SELECT * FROM emp WHERE sal > (SELECT AVG(sal) FROM emp);`
- Older MySQL versions (before 5.7.5) allowed limitation 1 and returned a random `ename`. Do not rely on it.

---

## 9. Single Row vs Group Functions – Comparison

| | Single row function | Group function |
|---|---|---|
| Input | one or more values of **one row** | values of **many rows** |
| Output | one value **per row** | **one value** for all rows |
| Rows returned | same as table rows | 1 row |
| Examples | `ABS`, `UPPER`, `IFNULL`, `IF`, `NOW` | `SUM`, `AVG`, `MAX`, `MIN`, `COUNT` |
| NULL handling | usually returns NULL for NULL input | **ignores** NULL values |
| Use in WHERE | allowed | **not allowed** |
| Mix with a column in SELECT | allowed | not allowed (without GROUP BY) |
| Nesting | allowed (`UPPER(LEFT(ename, 3))`) | not allowed |

---

## Additional Important Points

### 1. Functions can be used in many clauses

```sql
SELECT UPPER(ename) FROM emp                       -- in SELECT
WHERE LENGTH(ename) = 4                            -- in WHERE (single row functions only)
ORDER BY LOWER(ename);                             -- in ORDER BY
```

### 2. Functions can be nested

The innermost function runs first, and its result goes to the outer function.

```sql
SELECT UPPER(LEFT(ename, 3)) FROM emp WHERE empno = 7839;
-- LEFT('KING', 3) -> 'KIN' -> UPPER('KIN') -> 'KIN'
```

### 3. Functions without a table

`SELECT` does not always need `FROM`. For a quick test you can write `SELECT ABS(-5);`. This is how many examples in this file were run.

### 4. Always give an alias to a computed column

The column heading of `sal + IFNULL(comm, 0.0)` is ugly. Use `AS income`. You can then use the alias in `ORDER BY` (but not in `WHERE`, see Day 3).

### 5. Function names are not case sensitive

`select upper('a')` and `SELECT UPPER('a')` are the same. Column names in the function are also not case sensitive in MySQL on Windows. Writing keywords in capital letters is only a habit for readability.

### 6. No space between function name and bracket

Write `COUNT(*)`, not `COUNT (*)`. MySQL treats some function names as keywords and a space can give a syntax error.

### 7. Quick choice guide for NULL functions

| Situation | Use |
|-----------|-----|
| Only want to know if the value is NULL | `ISNULL(col)` or `col IS NULL` |
| Replace NULL with a default value | `IFNULL(col, default)` |
| Replace NULL with first available of many columns | `COALESCE(c1, c2, c3)` |
| Turn a special value (like 0 or -1) into NULL | `NULLIF(col, value)` |
| Avoid division by zero | `x / NULLIF(y, 0)` |

---

## Common Mistakes

| Mistake | Problem |
|---------|---------|
| `SELECT ename, MAX(sal) FROM emp;` | Group function with a column. Error 1140 |
| `WHERE sal > AVG(sal)` | Group function in WHERE. Error 1111. Use a subquery |
| `SELECT sal + comm FROM emp;` and trusting the total | NULL spoils it. Use `IFNULL(comm, 0)` |
| `COUNT(comm)` when you want all rows | It ignores NULLs. Use `COUNT(*)` |
| `ROUND(x, -1)` thinking it adds a decimal | Negative digits round to tens, hundreds ... |
| `FLOOR(-2.7)` expecting -2 | FLOOR goes down, so the answer is -3 |
| `SUBSTRING(s, 0, 3)` | Positions start at **1**. Position 0 gives an empty string |
| `LEFT(subject, INSTR(subject, ' '))` when no space | `INSTR` returns 0, so the result is empty. Handle it with `IF` or use `SUBSTRING_INDEX` |
| `GREATEST(sal, comm)` when comm is NULL | The whole result is NULL. Use `IFNULL` |
| `COMM = NULL` | Never true. Use `IS NULL` |
| Space between function name and `(` | Can give a syntax error |

---

## Important Clarifications

| Topic | Clarification |
|-------|---------------|
| `IF()` vs `IF` statement | `IF()` is a function used inside a query. The `IF ... THEN` statement is used only inside stored programs |
| `NULLIF` vs `IFNULL` | Opposite jobs. `IFNULL` removes a NULL. `NULLIF` creates a NULL |
| `ISNULL()` vs `IS NULL` | `ISNULL(x)` returns 1 or 0 (a value). `x IS NULL` is a condition used in WHERE |
| `CEIL` and `CEILING` | Same function |
| `POW` and `POWER` | Same function |
| `GREATEST` vs `MAX` | `GREATEST` compares values in one row. `MAX` compares one column across all rows |
| `NOW()` vs `SYSDATE()` | `NOW()` is the time when the statement started. `SYSDATE()` is the time when that function runs |
| `COUNT(*)` vs `COUNT(col)` | `COUNT(*)` counts all rows. `COUNT(col)` skips NULLs |
| `REGEXP_LIKE` | Available from MySQL 8.0. In older versions use `col REGEXP 'pattern'` |

---

## Interview Questions

**1. What is a function in SQL?** A built-in routine that takes input values and returns a result. It is used to process data.

**2. What is the difference between single row and group functions?** A single row function gives one output per input row (`ABS`, `UPPER`). A group function takes many rows and gives one output (`SUM`, `MAX`).

**3. Name the group functions.** `SUM`, `AVG`, `MAX`, `MIN`, `COUNT` (also `STD`).

**4. Do group functions consider NULL values?** No, they ignore NULL (except `COUNT(*)`, which counts rows).

**5. What are the limitations of group functions?** They cannot be selected with a normal column or a single row function, cannot be used in WHERE, and cannot be nested.

**6. What is the difference between `COUNT(*)` and `COUNT(comm)`?** `COUNT(*)` counts all rows (14). `COUNT(comm)` counts only non-NULL values (4).

**7. What does `IFNULL(comm, 0)` do?** Gives 0 when `comm` is NULL, else gives `comm`.

**8. What is the difference between `IFNULL` and `NULLIF`?** `IFNULL(a, b)` returns b if a is NULL. `NULLIF(a, b)` returns NULL if a equals b.

**9. What does `COALESCE` do?** Returns the first non-NULL value from its list of arguments.

**10. What is the difference between `FLOOR` and `CEIL`?** `FLOOR` gives the nearest whole number below (or equal), `CEIL` gives the nearest above (or equal).

**11. What is the result of `ROUND(12345.678, -2)`?** 12300.

**12. How do you get the first word of a string?** `SUBSTRING_INDEX(str, ' ', 1)`. It also works when there is no space.

**13. What does `INSTR` return if the substring is not found?** 0.

**14. What is the difference between `NOW()` and `SYSDATE()`?** `NOW()` is fixed at statement start. `SYSDATE()` is the actual time of execution.

**15. How do you find the difference between two dates in days?** `DATEDIFF(date1, date2)`.

**16. Why can a group function not be used in WHERE?** WHERE filters row by row before grouping, so the aggregate value is not available yet.

**17. What is the difference between `IF()` and `CASE`?** `IF()` is MySQL specific and has two outcomes. `CASE` is standard SQL and handles many conditions.

**18. What is the difference between `GREATEST` and `MAX`?** `GREATEST` works across values of one row. `MAX` works across rows of a column.

---

## Learning Outcomes

After Day 5 you can:

- Explain what a function is and classify functions as single row or group functions.
- Use `HELP` to look up any function in MySQL.
- Use `IF()` and nested `IF()` to create computed columns.
- Use numeric functions `POW`, `ABS`, `FLOOR`, `CEIL` and `ROUND` (including negative digits).
- Use string functions, and extract a first word with `INSTR`, `LEFT` and `SUBSTRING_INDEX`.
- Handle NULL with `ISNULL`, `IFNULL`, `NULLIF` and `COALESCE`.
- Use `GREATEST` and `LEAST` on a list of values.
- Use information and date-time functions (`VERSION`, `USER`, `DATABASE`, `NOW`, `DATEDIFF`, `DATE_ADD`, `MAKEDATE` ...).
- Use `SUM`, `AVG`, `MAX`, `MIN` and `COUNT`, and explain how they treat NULL.
- List the four limitations of group functions and explain why they exist.

---

## Repository Contents

```
Day5/
 ├── README.md          – this file
 ├── day08.md           – class notes: SQL functions (control flow, numeric, string, NULL, list, date-time)
```
