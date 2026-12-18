# Day 6 – Database Technologies (MySQL) – Group Functions, GROUP BY, HAVING and Transactions

## Topics Covered

1. Group functions (multi-row / aggregate functions): `COUNT`, `SUM`, `AVG`, `MAX`, `MIN`
2. Limitations of group functions and the MySQL `sql_mode`
3. `GROUP BY` clause (single column and multiple columns)
4. `GROUP BY` with `WHERE`
5. `HAVING` clause (`WHERE` vs `HAVING`)
6. `GROUP BY` with `ORDER BY` and `LIMIT`, and the full `SELECT` syntax
7. Transactions: ACID, `START TRANSACTION`, `COMMIT`, `ROLLBACK`, `autocommit`
8. Savepoints
9. Row locking: optimistic and pessimistic locking
10. Transactions from a Java application (JDBC)

> **How to read this file:** every point has a simple explanation, then the query, what the query does, and its output.
> The outputs shown are the **expected outputs for the sample data** in `classwork-db.sql` (tables `emp`, `dept`, `books`). The `accounts` table used in the transaction topic is created in the examples.
> **Row order:** the order of groups in a `GROUP BY` result is **not guaranteed**. Add `ORDER BY` when the order matters. The outputs below show the groups in the order in which they first appear in the table, which is what MySQL 8.0 usually gives.
> **Login used for the examples:** `mysql -u edac -pedac dacdb`

---

## 1. Group Functions (Multi-row / Aggregate Functions)

**Simple meaning:** the functions studied before (`UPPER`, `SUBSTRING`, `NOW` ...) work on **one row at a time** and give one output for each row. **Group functions work on a group of rows**: they take the data of **many rows** and give **one single result**. So they are called **multi-row functions**, **group functions** or **aggregate functions** (they do operations like sum, average, maximum, minimum, count and standard deviation).

**Diagram: single-row function vs group function**

```
 Single-row function  UPPER(ename)              Group function  SUM(sal)
 ─────────────────────────────────              ────────────────────────────────
  SMITH   ──►  SMITH                             800   ─┐
  allen   ──►  ALLEN                            1600    │
  Ward    ──►  WARD                             1250    ├──► SUM ──►  29025.00
  ...     ──►  ...                              ....   ─┘          (14 rows in, 1 row out)
 (14 rows in, 14 rows out)
```

| Function | Meaning | Works on |
|---|---|---|
| `COUNT(x)` | Number of rows (non-NULL values of `x`) | any type |
| `SUM(x)` | Total of the values | numbers |
| `AVG(x)` | Average of the values | numbers |
| `MAX(x)` | Highest value | numbers, text, dates |
| `MIN(x)` | Lowest value | numbers, text, dates |

**Very important rule: group functions ignore `NULL` values.** (`COUNT(*)` is the only form that counts rows even if every column is `NULL`.)

**Diagram: NULL is ignored (column `comm` of `emp`)**

```
 comm values :  NULL  300  500  NULL  1400  NULL ... 0 ...   (14 rows, only 4 are not NULL)
                       │    │          │               │
                       └────┴──────────┴───────────────┘
 COUNT(comm) = 4     SUM(comm) = 2200.00     AVG(comm) = 2200 / 4 = 550.000000   (not 2200 / 14)
```

```sql
SELECT COUNT(*), COUNT(empno), COUNT(comm), COUNT(DISTINCT deptno) FROM emp;
```

**What it does:** `COUNT(*)` and `COUNT(empno)` count all 14 rows. `COUNT(comm)` counts only the rows where `comm` is **not NULL** (4 employees). `COUNT(DISTINCT deptno)` counts the different departments (3).

**Expected output:**

```
+----------+--------------+-------------+------------------------+
| COUNT(*) | COUNT(empno) | COUNT(comm) | COUNT(DISTINCT deptno) |
+----------+--------------+-------------+------------------------+
|       14 |           14 |           4 |                      3 |
+----------+--------------+-------------+------------------------+
1 row in set (0.00 sec)
```

```sql
SELECT COUNT(comm), COUNT(IFNULL(comm,0)) FROM emp;
```

**What it does:** `IFNULL(comm,0)` replaces `NULL` with 0 **before** counting, so now all 14 rows are counted.

**Expected output:**

```
+-------------+-----------------------+
| COUNT(comm) | COUNT(IFNULL(comm,0)) |
+-------------+-----------------------+
|           4 |                    14 |
+-------------+-----------------------+
1 row in set (0.00 sec)
```

```sql
SELECT SUM(sal), SUM(comm) FROM emp;
```

**What it does:** Total salary of all employees and total commission (the 10 `NULL` commissions are skipped).

**Expected output:**

```
+----------+-----------+
| SUM(sal) | SUM(comm) |
+----------+-----------+
| 29025.00 |   2200.00 |
+----------+-----------+
1 row in set (0.00 sec)
```

```sql
SELECT AVG(sal), AVG(comm), AVG(IFNULL(comm,0)) FROM emp;
```

**What it does:** `AVG(comm)` divides by 4 (only non-NULL values). `AVG(IFNULL(comm,0))` divides by 14, so it gives a different, smaller average. **Choose the one that matches the meaning you need.**

**Expected output:**

```
+-------------+------------+---------------------+
| AVG(sal)    | AVG(comm)  | AVG(IFNULL(comm,0)) |
+-------------+------------+---------------------+
| 2073.214286 | 550.000000 |          157.142857 |
+-------------+------------+---------------------+
1 row in set (0.00 sec)
```

```sql
SELECT MAX(sal), MIN(sal), MAX(ename), MIN(hire) FROM emp;
```

**What it does:** `MAX` and `MIN` also work on text (alphabetical order) and dates (oldest date is the minimum).

**Expected output:**

```
+----------+----------+------------+------------+
| MAX(sal) | MIN(sal) | MAX(ename) | MIN(hire)  |
+----------+----------+------------+------------+
|  5000.00 |   800.00 | WARD       | 1980-12-17 |
+----------+----------+------------+------------+
1 row in set (0.00 sec)
```

### 1.1 `IFNULL()` and `LEAST()` – single-row functions next to group functions

- `IFNULL(x, value)` gives `value` when `x` is `NULL`, otherwise `x`.
- `LEAST(a, b, ...)` gives the **smallest of the values of one row**. It is a **single-row function**. `MIN(x)` is a **group function**: it gives the smallest value of a column **over many rows**.

```
  LEAST(sal, IFNULL(comm,0))  → looks ACROSS the columns of ONE row   (14 rows → 14 results)
  MIN(x)                      → looks DOWN the rows of ONE column     (14 rows →  1 result)
```

```sql
SELECT IFNULL(comm,0) FROM emp;
```

**What it does:** Every `NULL` commission is shown as 0. One result per row (14 rows).

**Expected output:**

```
+----------------+
| IFNULL(comm,0) |
+----------------+
|           0.00 |
|         300.00 |
|         500.00 |
|           0.00 |
|        1400.00 |
|           0.00 |
|           0.00 |
|           0.00 |
|           0.00 |
|           0.00 |
|           0.00 |
|           0.00 |
|           0.00 |
|           0.00 |
+----------------+
14 rows in set (0.00 sec)
```

```sql
SELECT LEAST(sal, IFNULL(comm,0)) FROM emp;
```

**What it does:** For each employee the smaller of salary and commission (0 when there is no commission). One result per row.

**Expected output:**

```
+----------------------------+
| LEAST(sal, IFNULL(comm,0)) |
+----------------------------+
|                       0.00 |
|                     300.00 |
|                     500.00 |
|                       0.00 |
|                    1250.00 |
|                       0.00 |
|                       0.00 |
|                       0.00 |
|                       0.00 |
|                       0.00 |
|                       0.00 |
|                       0.00 |
|                       0.00 |
|                       0.00 |
+----------------------------+
14 rows in set (0.00 sec)
```

```sql
SELECT MIN(LEAST(sal, IFNULL(comm,0))) FROM emp;
```

**What it does:** A group function around a single-row function: first `LEAST` is calculated for each row, then `MIN` picks the smallest of those 14 values.

**Expected output:**

```
+---------------------------------+
| MIN(LEAST(sal, IFNULL(comm,0))) |
+---------------------------------+
|                            0.00 |
+---------------------------------+
1 row in set (0.00 sec)
```

```sql
SELECT MIN(comm), LEAST(sal, IFNULL(comm,0)) FROM emp;
```

**What it does:** A group function (1 value) is mixed with a single-row function (14 values). MySQL cannot decide how to show them together, so this is an **error**.

**Expected output:**

```
ERROR 1140 (42000): In aggregated query without GROUP BY, expression #2 of SELECT list contains nonaggregated column 'dacdb.emp.sal'; this is incompatible with sql_mode=only_full_group_by
```

---

## 2. Limitations of Group Functions (as per the ANSI standard)

| # | Limitation | Why |
|---|---|---|
| 1 | Cannot select a **column** along with a group function | The group function gives 1 value, the column gives many values |
| 2 | Cannot select a **single-row function** along with a group function | Same reason |
| 3 | Cannot **use a group function in the `WHERE` clause** | `WHERE` works on one row at a time, but a group function needs all the rows |
| 4 | Cannot **nest** one group function in another group function | The inner one already gives a single value (without `GROUP BY`) |

**Diagram: why a column and a group function cannot be shown together**

```
   SELECT ename, SUM(sal) FROM emp;

   ename (14 values)      SUM(sal) (1 value)
   ─────────────          ───────────────
   SMITH                  29025.00
   ALLEN                     ?       ← which row should get it? the shapes do not match
   ...                       ?
```

```sql
SELECT ename, SUM(sal) FROM emp;
```

**What it does:** Limitation 1: a column (`ename`) with a group function.

**Expected output:**

```
ERROR 1140 (42000): In aggregated query without GROUP BY, expression #1 of SELECT list contains nonaggregated column 'dacdb.emp.ename'; this is incompatible with sql_mode=only_full_group_by
```

```sql
SELECT LOWER(ename), SUM(sal) FROM emp;
```

**What it does:** Limitation 2: a single-row function (`LOWER`) with a group function.

**Expected output:**

```
ERROR 1140 (42000): In aggregated query without GROUP BY, expression #1 of SELECT list contains nonaggregated column 'dacdb.emp.ename'; this is incompatible with sql_mode=only_full_group_by
```

```sql
SELECT * FROM emp WHERE sal = MAX(sal);
```

**What it does:** Limitation 3: a group function in `WHERE`.

**Expected output:**

```
ERROR 1111 (HY000): Invalid use of group function
```

```sql
SELECT COUNT(SUM(sal)) FROM emp;
```

**What it does:** Limitation 4: one group function inside another.

**Expected output:**

```
ERROR 1111 (HY000): Invalid use of group function
```

### 2.1 Solutions to the limitations

- **Limitation 1 and 2:** use `GROUP BY` (topic 3), so that each group gives one row.
- **Limitation 3:** use `HAVING` (topic 5) when the condition is on a group, or a **sub-query** when you need the rows (sub-queries are studied later):

```sql
SELECT empno, ename, sal FROM emp WHERE sal = (SELECT MAX(sal) FROM emp);
```

**What it does:** The inner query `(SELECT MAX(sal) FROM emp)` runs first and gives 5000.00. The outer query then finds the employee with that salary.

**Expected output:**

```
+-------+-------+---------+
| empno | ename | sal     |
+-------+-------+---------+
|  7839 | KING  | 5000.00 |
+-------+-------+---------+
1 row in set (0.00 sec)
```

- **Limitation 4:** use `GROUP BY` in an inner query, or a sub-query in the `FROM` clause (later topic).

### 2.2 MySQL configuration (`sql_mode`)

MySQL can run in a mode that **forces the ANSI rules above**. The rule for `GROUP BY` is controlled by `ONLY_FULL_GROUP_BY` in the **`sql_mode`** variable. If this mode is removed, MySQL allows such queries but shows **arbitrary values** for the column, which is wrong data. **Keep the mode ON.**

Steps to make sure `GROUP BY` and the group functions work as per the RDBMS / SQL standards (Windows):

1. Go to `C:\ProgramData\MySQL\MySQL Server 8.0`.
2. Open the file `my.ini` using Notepad or VS Code.
3. Line 108 (the line number may differ): `sql-mode="ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ENGINE_SUBSTITUTION"`
4. Restart the computer **or** restart the MySQL server: press `Windows + R` → type `services.msc` → `MySQL80` → right click → **Stop**, then right click → **Start**.

```sql
SELECT USER(), DATABASE();
SELECT @@sql_mode;
```

**What it does:** Shows the current user and database, and the current `sql_mode` (`@@` reads a server variable).

**Expected output:**

```
+----------------+------------+
| USER()         | DATABASE() |
+----------------+------------+
| edac@localhost | dacdb      |
+----------------+------------+
1 row in set (0.00 sec)

+-----------------------------------------------------------------------+
| @@sql_mode                                                            |
+-----------------------------------------------------------------------+
| ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ENGINE_SUBSTITUTION        |
+-----------------------------------------------------------------------+
1 row in set (0.00 sec)
```

---

## 3. `GROUP BY` Clause

**Simple meaning:** `GROUP BY` **divides the rows into groups** that have the same value in the given column(s), and then a group function is applied **on each group**. The result is **one row per group**.

- `GROUP BY` is used for **analysis of data**, that is, generating **reports and charts**.
- `GROUP BY` on **one column** gives output that can be used to plot a **2-D chart**. `GROUP BY` on **two columns** gives output for a **3-D chart**, and so on.
- `GROUP BY` queries are also called **multi-dimensional / spatial queries**.

**Syntax:** `SELECT colname, GROUPFN(col2name) FROM tablename GROUP BY colname;`

**Syntactical characteristics:**

- A column used in `GROUP BY` **may or may not** be used in the `SELECT` clause. (`SELECT` decides *what to show*.)
- A column that is in `SELECT` (and is not inside a group function) **must be in `GROUP BY`**.

**Diagram: how the rows of `emp` are divided into groups (`GROUP BY deptno`)**

```
 14 rows of emp                       groups made by GROUP BY deptno            COUNT(empno)
 ──────────────                       ──────────────────────────────            ────────────
 SMITH  20  ─┐                        ┌─ deptno 20: SMITH JONES SCOTT ADAMS FORD    →  5
 ALLEN  30  ─┤                        │
 WARD   30  ─┤  rows with the same    ├─ deptno 30: ALLEN WARD MARTIN BLAKE TURNER JAMES  →  6
 JONES  20  ─┤  deptno go to the      │
 MARTIN 30  ─┤  same group      ───►  └─ deptno 10: CLARK KING MILLER               →  3
 ...        ─┘
```

**Diagram: what the server does for a `GROUP BY` query**

```mermaid
flowchart LR
    U["Client (user)"] -- "① SQL with GROUP BY" --> S
    subgraph S["Database server"]
        direction TB
        R2["② Load data from server disk into server RAM"] --> R3["③ Sort data on the GROUP BY columns"]
        R3 --> R4["④ Group similar records by the group columns"]
        R4 --> R5["⑤ Perform the aggregate operations on each group"]
    end
    DK[("Server disk<br/>table rows")] -- "② rows read" --> S
    S -- "⑥ Result sent to client" --> U
```

> **Remember:** `GROUP BY` on **many columns** and/or **too many rows slows down the execution**, because the server has to sort and group all of them.

```sql
SELECT deptno, COUNT(empno) FROM emp;
```

**What it does:** The column `deptno` is selected, but there is no `GROUP BY`. This breaks the rule, so MySQL gives an error.

**Expected output:**

```
ERROR 1140 (42000): In aggregated query without GROUP BY, expression #1 of SELECT list contains nonaggregated column 'dacdb.emp.deptno'; this is incompatible with sql_mode=only_full_group_by
```

```sql
SELECT deptno, COUNT(empno) FROM emp GROUP BY deptno;
-- 14 emps = 3 emps (dept=10), 5 emps (dept=20), 6 emps (dept=30).
```

**What it does:** Counts the employees of each department. 14 employees = 3 (dept 10) + 5 (dept 20) + 6 (dept 30).

**Expected output:**

```
+--------+--------------+
| deptno | COUNT(empno) |
+--------+--------------+
|     20 |            5 |
|     30 |            6 |
|     10 |            3 |
+--------+--------------+
3 rows in set (0.00 sec)
```

**Diagram: the result as a 2-D chart** (x axis = `deptno`, y axis = number of employees)

```
            ●
       ●    │
       │    │
  ●    │    │
  │    │    │
  │    │    │
───────────────
  10   20   30 
```

```sql
SELECT job, AVG(sal) FROM emp GROUP BY job;
```

**What it does:** Average salary of each job. There are 5 different jobs, so there are 5 result rows. (`AVG` of a `DECIMAL(8,2)` column is shown with 6 decimals.)

**Expected output:**

```
+-----------+-------------+
| job       | AVG(sal)    |
+-----------+-------------+
| CLERK     | 1037.500000 |
| SALESMAN  | 1400.000000 |
| MANAGER   | 2758.333333 |
| ANALYST   | 3000.000000 |
| PRESIDENT | 5000.000000 |
+-----------+-------------+
5 rows in set (0.00 sec)
```

**Diagram: the same result as a 2-D chart** (average salary per job; each ● is the value, height is proportional)

```
                 ●
                 │
                 │
                 │
  ●         ●    │
  │         │    │
  │         │    │
  │         │    │    ●
  │    ●    │    │    │
  │    │    │    │    │
─────────────────────────
  A    C    M    P    S  
 A = ANALYST   C = CLERK   M = MANAGER   P = PRESIDENT   S = SALESMAN
```

```sql
SELECT COUNT(empno) FROM emp GROUP BY deptno;
-- grouped column may not be in SELECT statement, however usually result is meaningless/difficult to understand.
```

**What it does:** The grouped column does not need to be in `SELECT`, but the result (3, 5, 6 ...) does not say which count belongs to which department, so it is hard to understand.

**Expected output:**

```
+--------------+
| COUNT(empno) |
+--------------+
|            5 |
|            6 |
|            3 |
+--------------+
3 rows in set (0.00 sec)
```

### 3.1 `GROUP BY` on Multiple Columns

**Simple meaning:** the rows are grouped by the **combination** of the columns. A group is made for every different pair (`deptno`, `job`). This gives a **3-D result**: two dimensions (`deptno`, `job`) and the value (the count).

First look at the different combinations that exist:

```sql
SELECT DISTINCT deptno, job FROM emp;
```

**What it does:** Lists each existing (`deptno`, `job`) pair once. There are 9 combinations, so `GROUP BY deptno, job` will give 9 groups.

**Expected output:**

```
+--------+-----------+
| deptno | job       |
+--------+-----------+
|     10 | CLERK     |
|     10 | MANAGER   |
|     10 | PRESIDENT |
|     20 | ANALYST   |
|     20 | CLERK     |
|     20 | MANAGER   |
|     30 | CLERK     |
|     30 | MANAGER   |
|     30 | SALESMAN  |
+--------+-----------+
9 rows in set (0.00 sec)
```

```sql
SELECT deptno, job, COUNT(empno) FROM emp
GROUP BY deptno, job;
```

**What it does:** Counts the employees for each department **and** job together. (The rows are shown sorted for easy reading; without `ORDER BY` the order may differ.)

**Expected output:**

```
+--------+-----------+--------------+
| deptno | job       | COUNT(empno) |
+--------+-----------+--------------+
|     10 | CLERK     |            1 |
|     10 | MANAGER   |            1 |
|     10 | PRESIDENT |            1 |
|     20 | ANALYST   |            2 |
|     20 | CLERK     |            2 |
|     20 | MANAGER   |            1 |
|     30 | CLERK     |            1 |
|     30 | MANAGER   |            1 |
|     30 | SALESMAN  |            4 |
+--------+-----------+--------------+
9 rows in set (0.00 sec)
```

**Diagram: the result as a 3-D chart** (x axis 1 = `deptno`, x axis 2 = `job`, height = count)

```
                                          ●
                                          │
                 ●    ●                   │
  ●    ●    ●    │    │    ●    ●    ●    │
─────────────────────────────────────────────
  C    M    P    A    C    M    C    M    S  
   ├── 10 ────┤├──── 20 ────┤├──── 30 ────┤        ← deptno
 C = CLERK   M = MANAGER   P = PRESIDENT   A = ANALYST   S = SALESMAN        ← job
```

---

## 4. `GROUP BY` with `WHERE` Clause

**Simple meaning:** `WHERE` **filters the rows first**. `GROUP BY` then groups only the rows that are left, and the group function is calculated on them.

**Diagram: order of work**

```mermaid
flowchart LR
    A["All rows of the table"] --> B["WHERE<br/>filter the rows"] --> C["GROUP BY<br/>make the groups"] --> D["Group function<br/>(SUM, AVG ...)"] --> E["Result: one row per group"]
```

```sql
SELECT job, SUM(sal) FROM emp
GROUP BY job;
-- all 14 emps are sorted, grouped and sum(sal) is done.
```

**What it does:** No `WHERE`, so all 14 employees are used.

**Expected output:**

```
+-----------+----------+
| job       | SUM(sal) |
+-----------+----------+
| CLERK     |  4150.00 |
| SALESMAN  |  5600.00 |
| MANAGER   |  8275.00 |
| ANALYST   |  6000.00 |
| PRESIDENT |  5000.00 |
+-----------+----------+
5 rows in set (0.00 sec)
```

```sql
SELECT job, SUM(sal) FROM emp
WHERE deptno != 10
GROUP BY job;
-- 11 emps (dept 20 & 30) are sorted, grouped and sum(sal) is done.
```

**What it does:** The 3 employees of department 10 are removed first, so only 11 employees are grouped. The PRESIDENT group disappears completely, because KING works in department 10.

**Expected output:**

```
+----------+----------+
| job      | SUM(sal) |
+----------+----------+
| CLERK    |  2850.00 |
| SALESMAN |  5600.00 |
| MANAGER  |  5825.00 |
| ANALYST  |  6000.00 |
+----------+----------+
4 rows in set (0.00 sec)
```

```sql
SELECT job, SUM(sal) FROM emp
WHERE sal >= 1500
GROUP BY job;
-- 8 emps (whose sal >= 1500) are sorted, grouped and sum(sal) is done.
```

**What it does:** Only the 8 employees whose salary is 1500 or more are grouped.

**Expected output:**

```
+-----------+----------+
| job       | SUM(sal) |
+-----------+----------+
| SALESMAN  |  3100.00 |
| MANAGER   |  8275.00 |
| ANALYST   |  6000.00 |
| PRESIDENT |  5000.00 |
+-----------+----------+
4 rows in set (0.00 sec)
```

```sql
SELECT job, SUM(sal) FROM emp
WHERE job IN ('SALESMAN', 'ANALYST', 'MANAGER')
GROUP BY job;
```

**What it does:** `WHERE` keeps only three jobs, then they are grouped.

**Expected output:**

```
+----------+----------+
| job      | SUM(sal) |
+----------+----------+
| SALESMAN |  5600.00 |
| MANAGER  |  8275.00 |
| ANALYST  |  6000.00 |
+----------+----------+
3 rows in set (0.00 sec)
```

---

## 5. `HAVING` Clause

**Simple meaning:** `HAVING` **filters the groups** after they are made, based on the result of a group function. (`WHERE` cannot do this, because `WHERE` works before the groups exist and cannot use group functions.)

- `HAVING` is used to **filter the result based on an aggregate function calculation**.
- `HAVING` **must be used with `GROUP BY`** and written **immediately after `GROUP BY`**.
- `HAVING` is used to put a condition based on an **aggregate function and/or a grouped column only**.
- Using `HAVING` on **grouped columns slows down the execution**. It is recommended to use the **`WHERE`** clause for them.

**Diagram: `WHERE` vs `HAVING`**

```mermaid
flowchart LR
    A["All rows"] --> W["WHERE<br/>filters ROWS<br/>(no group functions)"] --> G["GROUP BY<br/>makes groups"] --> F["Group function<br/>is calculated"] --> H["HAVING<br/>filters GROUPS<br/>(group functions allowed)"] --> R["Result"]
```

```sql
SELECT job, AVG(sal) FROM emp
GROUP BY job;
```

**What it does:** The average salary of every job (before filtering).

**Expected output:**

```
+-----------+-------------+
| job       | AVG(sal)    |
+-----------+-------------+
| CLERK     | 1037.500000 |
| SALESMAN  | 1400.000000 |
| MANAGER   | 2758.333333 |
| ANALYST   | 3000.000000 |
| PRESIDENT | 5000.000000 |
+-----------+-------------+
5 rows in set (0.00 sec)
```

```sql
-- find jobs whose avg sal is more than 1200.
SELECT job, AVG(sal) FROM emp
WHERE AVG(sal) > 1200
GROUP BY job;
```

**What it does:** A group function in `WHERE` is not allowed.

**Expected output:**

```
ERROR 1111 (HY000): Invalid use of group function
```

```sql
SELECT job, AVG(sal) FROM emp
GROUP BY job
HAVING AVG(sal) > 1200;
```

**What it does:** `HAVING` checks each group after the average is calculated. The CLERK group (average 1037.50) is removed.

**Expected output:**

```
+-----------+-------------+
| job       | AVG(sal)    |
+-----------+-------------+
| SALESMAN  | 1400.000000 |
| MANAGER   | 2758.333333 |
| ANALYST   | 3000.000000 |
| PRESIDENT | 5000.000000 |
+-----------+-------------+
4 rows in set (0.00 sec)
```

```sql
SELECT job, AVG(sal) FROM emp
GROUP BY job
HAVING sal > 1200;
```

**What it does:** `HAVING` can use only aggregate functions or grouped columns (or selected columns). `sal` is neither, so it is an error.

**Expected output:**

```
ERROR 1054 (42S22): Unknown column 'sal' in 'having clause'
```

```sql
SELECT job, SUM(sal) FROM emp
WHERE job IN ('SALESMAN', 'ANALYST', 'MANAGER')
GROUP BY job;
```

**What it does:** Condition on a grouped column using `WHERE`: the unwanted rows are removed **before** grouping (faster).

**Expected output:**

```
+----------+----------+
| job      | SUM(sal) |
+----------+----------+
| SALESMAN |  5600.00 |
| MANAGER  |  8275.00 |
| ANALYST  |  6000.00 |
+----------+----------+
3 rows in set (0.00 sec)
```

```sql
SELECT job, SUM(sal) FROM emp
GROUP BY job
HAVING job IN ('SALESMAN', 'ANALYST', 'MANAGER');
```

**What it does:** Same result with `HAVING`, but all 14 rows are grouped first and the groups are removed afterwards. Slower for big tables, so prefer `WHERE` for conditions on grouped columns.

**Expected output:**

```
+----------+----------+
| job      | SUM(sal) |
+----------+----------+
| SALESMAN |  5600.00 |
| MANAGER  |  8275.00 |
| ANALYST  |  6000.00 |
+----------+----------+
3 rows in set (0.00 sec)
```

| | `WHERE` | `HAVING` |
|---|---|---|
| Filters | **rows** | **groups** |
| Works | **before** `GROUP BY` | **after** `GROUP BY` |
| Group functions (`SUM`, `AVG` ...) | **Not allowed** | **Allowed** |
| Can be used without `GROUP BY` | Yes | Normally no (needs `GROUP BY`) |
| Speed | Faster (fewer rows to group) | Slower for grouped-column conditions |
| Rule of thumb | Use for conditions on normal columns | Use only for conditions on group functions |

---

## 6. `GROUP BY` with `ORDER BY` and `LIMIT`

**Simple meaning:** `ORDER BY` sorts the **groups** (after they are made). It can sort by the grouped column, by a **group function**, by the **column number** or by an **alias**. `LIMIT` then keeps only some of the groups.

```sql
-- print avg sal per job in sorted order of job.
SELECT job, AVG(sal) FROM emp
GROUP BY job
ORDER BY job;
```

**What it does:** The groups are sorted by `job` (A to Z).

**Expected output:**

```
+-----------+-------------+
| job       | AVG(sal)    |
+-----------+-------------+
| ANALYST   | 3000.000000 |
| CLERK     | 1037.500000 |
| MANAGER   | 2758.333333 |
| PRESIDENT | 5000.000000 |
| SALESMAN  | 1400.000000 |
+-----------+-------------+
5 rows in set (0.00 sec)
```

```sql
SELECT job, ROUND(AVG(sal), 2) FROM emp
GROUP BY job
ORDER BY job;
```

**What it does:** `ROUND(x, 2)` rounds the average to 2 decimals. A single-row function **around** a group function is allowed.

**Expected output:**

```
+-----------+--------------------+
| job       | ROUND(AVG(sal), 2) |
+-----------+--------------------+
| ANALYST   |            3000.00 |
| CLERK     |            1037.50 |
| MANAGER   |            2758.33 |
| PRESIDENT |            5000.00 |
| SALESMAN  |            1400.00 |
+-----------+--------------------+
5 rows in set (0.00 sec)
```

```sql
-- print avg sal per job in descending order of avg sal.
SELECT job, AVG(sal) FROM emp
GROUP BY job
ORDER BY AVG(sal) DESC;
```

**What it does:** Sorted by the **group function** itself, highest average first.

**Expected output:**

```
+-----------+-------------+
| job       | AVG(sal)    |
+-----------+-------------+
| PRESIDENT | 5000.000000 |
| ANALYST   | 3000.000000 |
| MANAGER   | 2758.333333 |
| SALESMAN  | 1400.000000 |
| CLERK     | 1037.500000 |
+-----------+-------------+
5 rows in set (0.00 sec)
```

```sql
SELECT job, AVG(sal) FROM emp
GROUP BY job
ORDER BY 2 DESC;
-- sort by 2nd column in SELECT.
```

**What it does:** `2` means the 2nd column of the `SELECT` list (`AVG(sal)`). Same result.

**Expected output:**

```
+-----------+-------------+
| job       | AVG(sal)    |
+-----------+-------------+
| PRESIDENT | 5000.000000 |
| ANALYST   | 3000.000000 |
| MANAGER   | 2758.333333 |
| SALESMAN  | 1400.000000 |
| CLERK     | 1037.500000 |
+-----------+-------------+
5 rows in set (0.00 sec)
```

```sql
SELECT job, AVG(sal) AS avgsal FROM emp
GROUP BY job
ORDER BY avgsal DESC;
```

**What it does:** An **alias** (`avgsal`) can be used in `ORDER BY`. Same result.

**Expected output:**

```
+-----------+-------------+
| job       | avgsal      |
+-----------+-------------+
| PRESIDENT | 5000.000000 |
| ANALYST   | 3000.000000 |
| MANAGER   | 2758.333333 |
| SALESMAN  | 1400.000000 |
| CLERK     | 1037.500000 |
+-----------+-------------+
5 rows in set (0.00 sec)
```

```sql
-- find the dept which spend max/highest on sal of emps
SELECT deptno, SUM(sal) AS sumsal FROM emp
GROUP BY deptno
ORDER BY sumsal DESC
LIMIT 1;
```

**What it does:** Groups by department, sorts the total salaries from the highest and keeps only the first group. Department 20 spends the most.

**Expected output:**

```
+--------+----------+
| deptno | sumsal   |
+--------+----------+
|     20 | 10875.00 |
+--------+----------+
1 row in set (0.00 sec)
```

```sql
-- find the dept which spend second lowest on income (sal+comm) of emps
SELECT deptno, SUM( sal + IFNULL(comm,0.0) ) AS sum_income FROM emp
GROUP BY deptno
ORDER BY sum_income ASC
LIMIT 1,1;
```

**What it does:** Income is salary plus commission (`IFNULL` makes a missing commission 0, otherwise the sum would be `NULL`). The departments sorted from the lowest income are 10, 20 and 30. `LIMIT 1,1` **skips 1 group and shows 1 group**, which is the second lowest.

**Expected output:**

```
+--------+------------+
| deptno | sum_income |
+--------+------------+
|     20 |   10875.00 |
+--------+------------+
1 row in set (0.00 sec)
```

**All income per department (for checking the answer):**

| deptno | sum of sal | sum of comm | sum_income |
|---|---|---|---|
| 10 | 8750.00 | 0.00 | 8750.00 |
| 20 | 10875.00 | 0.00 | 10875.00 |
| 30 | 9400.00 | 2200.00 | 11600.00 |

### 6.1 `SELECT` syntax with all clauses

```sql
SELECT col1, expr1, expr2, ... FROM tablename
WHERE condition
GROUP BY col1, ...
HAVING condition
ORDER BY col1, ...
LIMIT m, n;
```

The clauses must be written in this order. (`HELP SELECT;` shows the complete syntax.)

**Diagram: the order in which the server executes the clauses (different from the order of writing)**

```mermaid
flowchart LR
    F["1. FROM<br/>pick the table"] --> W["2. WHERE<br/>filter rows"] --> G["3. GROUP BY<br/>make groups"] --> H["4. HAVING<br/>filter groups"] --> S["5. SELECT<br/>calculate the columns and aliases"] --> O["6. ORDER BY<br/>sort"] --> L["7. LIMIT<br/>keep some rows"]
```

> This is why `HAVING` and `WHERE` cannot use an alias of `SELECT` in the standard, and `ORDER BY` can.

### 6.2 More useful `GROUP BY` features (added)

```sql
SELECT deptno, GROUP_CONCAT(ename ORDER BY ename SEPARATOR ', ') AS names, COUNT(*) AS cnt FROM emp
GROUP BY deptno
ORDER BY deptno;
```

**What it does:** `GROUP_CONCAT()` joins the values of a group into one text. It shows the people in each department in one row.

**Expected output:**

```
+--------+-------------------------------------------+-----+
| deptno | names                                     | cnt |
+--------+-------------------------------------------+-----+
|     10 | CLARK, KING, MILLER                       |   3 |
|     20 | ADAMS, FORD, JONES, SCOTT, SMITH          |   5 |
|     30 | ALLEN, BLAKE, JAMES, MARTIN, TURNER, WARD |   6 |
+--------+-------------------------------------------+-----+
3 rows in set (0.00 sec)
```

```sql
SELECT deptno, SUM(sal) FROM emp
GROUP BY deptno WITH ROLLUP;
```

**What it does:** `WITH ROLLUP` adds an extra **grand total** row (the `deptno` shown as `NULL`).

**Expected output:**

```
+--------+----------+
| deptno | SUM(sal) |
+--------+----------+
|     20 | 10875.00 |
|     30 |  9400.00 |
|     10 |  8750.00 |
|   NULL | 29025.00 |
+--------+----------+
4 rows in set (0.00 sec)
```

```sql
SELECT comm, COUNT(*) FROM emp
GROUP BY comm;
```

**What it does:** `NULL` values are **put together in one group** by `GROUP BY` (10 employees have no commission).

**Expected output:**

```
+---------+----------+
| comm    | COUNT(*) |
+---------+----------+
|    NULL |       10 |
|  300.00 |        1 |
|  500.00 |        1 |
| 1400.00 |        1 |
|    0.00 |        1 |
+---------+----------+
5 rows in set (0.00 sec)
```

---

## 7. Transactions

**Simple meaning:** a **transaction** is a **set of DML queries executed as a single unit**. Either **all** of them are saved, or **none** of them. If any query of the set fails, the other queries are discarded.

**Example (banking):** table `accounts` (`accid`, `type`, `balance`). Transfer Rs. 5000 from account 1 to account 2 needs two updates:

```sql
UPDATE accounts SET balance = balance - 5000 WHERE accid = 1;   -- debit
UPDATE accounts SET balance = balance + 5000 WHERE accid = 2;   -- credit
```

**Diagram: why they must go together**

```
 Without a transaction                       With a transaction
 ─────────────────────                       ──────────────────
 debit  account 1   ✔  (done)                START TRANSACTION
 ── power failure ──  ✘                      debit  account 1  ✔
 credit account 2   ✘  (never done)          ── power failure ── ✘
 → Rs. 5000 has disappeared!                 → everything is undone, both balances are as before ✔
```

### 7.1 ACID properties

Every RDBMS transaction has the **ACID** properties:

| Letter | Property | Meaning |
|---|---|---|
| **A** | **Atomicity** | All queries are executed as a **single unit**. If any query fails, the other queries are discarded. |
| **C** | **Consistency** | When the transaction is completed, **all clients see the same data**. (The database goes from one correct state to another correct state.) |
| **I** | **Isolation** | Multiple transactions (by the same or multiple clients) are processed **concurrently** without disturbing each other. |
| **D** | **Durable** | When the transaction is completed, **all the data is saved on the disk** (it survives a crash). |

### 7.2 Transaction management commands

| Command | Meaning |
|---|---|
| `START TRANSACTION;` | Begins a transaction. (`BEGIN;` also works.) |
| `COMMIT WORK;` | **Final save**: all changes are permanently saved. `WORK` is an optional ANSI keyword (`COMMIT;` is the same). |
| `ROLLBACK WORK;` | **Discard**: all changes of the transaction are cancelled. `WORK` is optional. |

```
  START TRANSACTION;                START TRANSACTION;
     dml 1;                            dml 1;
     dml 2;                            dml 2;
     dml 3;                            dml 3;
  COMMIT WORK;   → final save       ROLLBACK WORK;   → discard (everything is undone)
```

**How it works inside (a simple model):**

- If **no transaction is started**, every DML query is **auto-committed** (saved at once).
- Once a transaction is started, all DML changes are saved in a **temporary table on the server** (not in the main table). A temporary table is internally created for each transaction.
- When a `SELECT` is executed during the transaction, the **merged result (original table + changes)** is sent to that client.
- The transaction is **completed when `COMMIT` or `ROLLBACK`** is done.
  - `COMMIT`: all changes recorded in the temporary table of that transaction are **permanently saved into the main table**.
  - `ROLLBACK`: all changes recorded in the temporary table are **permanently discarded**.
- Any DML operation done **after the completion** of a transaction is again auto-committed.

```mermaid
flowchart TD
    A["No transaction<br/>(autocommit = 1)<br/>every DML is saved at once"] -- "START TRANSACTION" --> B["Transaction running<br/>changes go to a temporary area<br/>only this client sees them"]
    B -- "more DML" --> B
    B -- "COMMIT" --> C["Changes saved permanently<br/>in the main table"]
    B -- "ROLLBACK" --> D["Changes discarded<br/>main table is unchanged"]
    B -- "any DDL statement" --> C
    B -- "EXIT / power or network failure" --> D
    C --> A
    D --> A
```

> **Note:** MySQL really does this with the **InnoDB** storage engine (undo log and row versions instead of a temporary table). The "temporary table" idea is a simple way to understand it. Tables of the old **MyISAM** engine do **not** support transactions.

### 7.3 Demo: transfer money (`COMMIT`) and cancel a transfer (`ROLLBACK`)

```sql
-- banking: accounts table (accid, type, balance, ...)
CREATE TABLE accounts(accid INT, type VARCHAR(20), balance DECIMAL(10,2));
INSERT INTO accounts VALUES (1, 'Saving', 50000);
INSERT INTO accounts VALUES (2, 'Saving', 500);
SELECT * FROM accounts;
```

**What it does:** Creates the table and two accounts. Account 1 has 50000 and account 2 has 500. (Each insert is auto-committed.)

**Expected output:**

```
+-------+--------+----------+
| accid | type   | balance  |
+-------+--------+----------+
|     1 | Saving | 50000.00 |
|     2 | Saving |   500.00 |
+-------+--------+----------+
2 rows in set (0.00 sec)
```

```sql
START TRANSACTION;
UPDATE accounts SET balance = balance - 5000 WHERE accid = 1;
SELECT * FROM accounts;
```

**What it does:** The debit is done **inside the transaction**. This client already sees the new balance.

**Expected output:**

```
+-------+--------+----------+
| accid | type   | balance  |
+-------+--------+----------+
|     1 | Saving | 45000.00 |
|     2 | Saving |   500.00 |
+-------+--------+----------+
2 rows in set (0.00 sec)
```

```sql
UPDATE accounts SET balance = balance + 5000 WHERE accid = 2;
SELECT * FROM accounts;
```

**What it does:** The credit is done. Both changes are still only in the transaction (not yet permanent).

**Expected output:**

```
+-------+--------+----------+
| accid | type   | balance  |
+-------+--------+----------+
|     1 | Saving | 45000.00 |
|     2 | Saving |  5500.00 |
+-------+--------+----------+
2 rows in set (0.00 sec)
```

```sql
COMMIT WORK;
SELECT * FROM accounts;
```

**What it does:** `COMMIT` saves both changes permanently as one unit. The balances stay as they are.

**Expected output:**

```
+-------+--------+----------+
| accid | type   | balance  |
+-------+--------+----------+
|     1 | Saving | 45000.00 |
|     2 | Saving |  5500.00 |
+-------+--------+----------+
2 rows in set (0.00 sec)
```

```sql
START TRANSACTION;
UPDATE accounts SET balance = balance - 2000 WHERE accid = 1;
SELECT * FROM accounts;
UPDATE accounts SET balance = balance + 2000 WHERE accid = 2;
SELECT * FROM accounts;
```

**What it does:** A second transfer of Rs. 2000. Inside the transaction the balances are 43000 and 7500.

**Expected output:**

```
+-------+--------+----------+
| accid | type   | balance  |
+-------+--------+----------+
|     1 | Saving | 43000.00 |
|     2 | Saving |  7500.00 |
+-------+--------+----------+
2 rows in set (0.00 sec)
```

```sql
ROLLBACK WORK;
SELECT * FROM accounts;
```

**What it does:** `ROLLBACK` throws away both updates. The balances are back to the last committed values.

**Expected output:**

```
+-------+--------+----------+
| accid | type   | balance  |
+-------+--------+----------+
|     1 | Saving | 45000.00 |
|     2 | Saving |  5500.00 |
+-------+--------+----------+
2 rows in set (0.00 sec)
```

### 7.4 `autocommit`

- In MySQL the variable `autocommit` is **1 by default**, so **every DML command is auto-committed** into the database (each query is its own transaction).
- Setting `autocommit = 0` means **a transaction is always running**: after each `COMMIT` or `ROLLBACK`, the current transaction is completed and a **new transaction starts immediately and automatically**.
- `autocommit` can be changed at two levels:

| Level | Applies to | How |
|---|---|---|
| **Session level** | Only the **current client session** (when the client exits, the setting is restored) | `SET autocommit = 0;` |
| **Global level** | **All sessions of all users** | Set in the `my.ini` file (by the database admin) |

```sql
SELECT @@autocommit;
```

**What it does:** The default value is 1 (autocommit ON).

**Expected output:**

```
+--------------+
| @@autocommit |
+--------------+
|            1 |
+--------------+
1 row in set (0.00 sec)
```

```sql
SET autocommit = 0;
SELECT @@autocommit;
```

**What it does:** Turns autocommit OFF for this session.

**Expected output:**

```
Query OK, 0 rows affected (0.00 sec)

+--------------+
| @@autocommit |
+--------------+
|            0 |
+--------------+
1 row in set (0.00 sec)
```

```sql
SELECT * FROM dept;
DELETE FROM dept;
SELECT * FROM dept;
```

**What it does:** With autocommit OFF, the `DELETE` is inside a running transaction. This client sees an empty table.

**Expected output:**

```
+--------+------------+----------+
| deptno | dname      | loc      |
+--------+------------+----------+
|     10 | ACCOUNTING | NEW YORK |
|     20 | RESEARCH   | DALLAS   |
|     30 | SALES      | CHICAGO  |
|     40 | OPERATIONS | BOSTON   |
+--------+------------+----------+
4 rows in set (0.00 sec)

Query OK, 4 rows affected (0.00 sec)

Empty set (0.00 sec)
```

```sql
ROLLBACK;
SELECT * FROM dept;
```

**What it does:** The delete is cancelled and the 4 departments are back. (Run `SET autocommit = 1;` to go back to the default.)

**Expected output:**

```
Query OK, 0 rows affected (0.00 sec)

+--------+------------+----------+
| deptno | dname      | loc      |
+--------+------------+----------+
|     10 | ACCOUNTING | NEW YORK |
|     20 | RESEARCH   | DALLAS   |
|     30 | SALES      | CHICAGO  |
|     40 | OPERATIONS | BOSTON   |
+--------+------------+----------+
4 rows in set (0.00 sec)
```

### 7.5 DDL statements commit the transaction automatically

- A transaction is a set of **DML** statements.
- If **any DDL statement** (`CREATE`, `ALTER`, `DROP`, `TRUNCATE` ...) is executed, the **current transaction is automatically committed**. After that, `ROLLBACK` has nothing to undo.

```sql
SELECT @@autocommit;
START TRANSACTION;
SELECT * FROM dept;
INSERT INTO dept VALUES (50, 'SECURITY', 'JAMMU');
SELECT * FROM dept;
CREATE TABLE temp(id INT, val CHAR(20));
-- DDL command: commits the current tx i.e. all changes are saved permanently.
ROLLBACK;
-- nothing to discard: changes were already saved.
SELECT * FROM dept;
```

**What it does:** The `INSERT` is inside the transaction, then the DDL `CREATE TABLE` commits it silently. The `ROLLBACK` cannot bring department 50 back out, so it stays.

(Assume `autocommit` is back to 1.)

**Expected output:**

```
+--------------+
| @@autocommit |
+--------------+
|            1 |
+--------------+

Query OK, 0 rows affected (0.00 sec)

+--------+------------+----------+
| deptno | dname      | loc      |
+--------+------------+----------+
|     10 | ACCOUNTING | NEW YORK |
|     20 | RESEARCH   | DALLAS   |
|     30 | SALES      | CHICAGO  |
|     40 | OPERATIONS | BOSTON   |
+--------+------------+----------+
4 rows in set (0.00 sec)

Query OK, 1 row affected (0.00 sec)

+--------+------------+----------+
| deptno | dname      | loc      |
+--------+------------+----------+
|     10 | ACCOUNTING | NEW YORK |
|     20 | RESEARCH   | DALLAS   |
|     30 | SALES      | CHICAGO  |
|     40 | OPERATIONS | BOSTON   |
|     50 | SECURITY   | JAMMU    |
+--------+------------+----------+
5 rows in set (0.00 sec)

Query OK, 0 rows affected (0.02 sec)

Query OK, 0 rows affected (0.00 sec)

+--------+------------+----------+
| deptno | dname      | loc      |
+--------+------------+----------+
|     10 | ACCOUNTING | NEW YORK |
|     20 | RESEARCH   | DALLAS   |
|     30 | SALES      | CHICAGO  |
|     40 | OPERATIONS | BOSTON   |
|     50 | SECURITY   | JAMMU    |
+--------+------------+----------+
5 rows in set (0.00 sec)
```

### 7.6 Exit and failures

- Any **power failure, system failure or network failure** automatically **rolls back** the current (uncommitted) transaction.
- When the client **exits** (`EXIT;`), the current transaction is also **rolled back**.
- Transactions are **isolated** from each other and are consistent.

```sql
START TRANSACTION;
SELECT * FROM dept;
DELETE FROM dept WHERE deptno = 50;
SELECT * FROM dept;
EXIT;
```

**What it does:** Department 50 is deleted only inside the transaction. The client exits **without** `COMMIT`.

**Expected output:**

```
+--------+------------+----------+
| deptno | dname      | loc      |
+--------+------------+----------+
|     10 | ACCOUNTING | NEW YORK |
|     20 | RESEARCH   | DALLAS   |
|     30 | SALES      | CHICAGO  |
|     40 | OPERATIONS | BOSTON   |
|     50 | SECURITY   | JAMMU    |
+--------+------------+----------+
5 rows in set (0.00 sec)

Query OK, 1 row affected (0.00 sec)

+--------+------------+----------+
| deptno | dname      | loc      |
+--------+------------+----------+
|     10 | ACCOUNTING | NEW YORK |
|     20 | RESEARCH   | DALLAS   |
|     30 | SALES      | CHICAGO  |
|     40 | OPERATIONS | BOSTON   |
+--------+------------+----------+
4 rows in set (0.00 sec)

Bye
```

```sql
-- on new login
SELECT * FROM dept;
```

**What it does:** The delete was rolled back by the `EXIT`, so department 50 is still there. (Clean up with `DELETE FROM dept WHERE deptno = 50;` before the next examples.)

**Expected output:**

```
+--------+------------+----------+
| deptno | dname      | loc      |
+--------+------------+----------+
|     10 | ACCOUNTING | NEW YORK |
|     20 | RESEARCH   | DALLAS   |
|     30 | SALES      | CHICAGO  |
|     40 | OPERATIONS | BOSTON   |
|     50 | SECURITY   | JAMMU    |
+--------+------------+----------+
5 rows in set (0.00 sec)
```

---

## 8. Savepoints

**Simple meaning:** a **savepoint** is the **state of the database tables (data) at a moment inside a transaction**. It is a bookmark. You can later **roll back to a savepoint** and keep the work done before it, instead of cancelling the whole transaction.

- Create savepoints at the **end of each logical section of work**.
- The user may choose to **roll back to any of the savepoints**.
- **`COMMIT` always commits the whole transaction.**
- **`ROLLBACK` or `COMMIT` clears all savepoints.**

**Diagram: savepoints**

```
 START TRANSACTION;                ──► temp table is created
    dml 1;  ✔ ┐
    dml 2;  ✔ ┘ ───────────────────► changes added in temp table
 SAVEPOINT sa1;                    ──► savepoint S1 (state after dml 2)  ◄───────────────┐
    dml 3;  ✘ ┐                                                                            │
    dml 4;  ✘ ┘ ───────────────────► changes added in temp table  ┐                        │
 SAVEPOINT sa2;                    ──► savepoint S2               │  these changes are     │
    dml 5;  ✘ ┐                                                   │  DISCARDED             │
    dml 6;  ✘ ┘ ───────────────────► changes added in temp table  ┘                        │
 ROLLBACK TO sa1;                  ──► changes made after sa1 are discarded ──────────────┘
    dml 7;  ✔ ┐
    dml 8;  ✔ ┘ ───────────────────► changes added in temp table
 COMMIT;  (or ROLLBACK)            ──► COMMIT saves dml 1, 2, 7, 8.  ROLLBACK would discard the temp table.
```

| Command | Meaning |
|---|---|
| `SAVEPOINT name;` | Creates a savepoint |
| `ROLLBACK TO name;` | Undoes the changes made after that savepoint. The transaction **continues** (it is not finished). Savepoints created after `name` are removed. |
| `RELEASE SAVEPOINT name;` | Removes a savepoint (no data change) |

```sql
START TRANSACTION;
INSERT INTO dept VALUES (60, 'HR', 'PUNE');       -- dml 1
SAVEPOINT sa1;
INSERT INTO dept VALUES (70, 'IT', 'MUMBAI');    -- dml 2
SAVEPOINT sa2;
INSERT INTO dept VALUES (90, 'TEST', 'GOA');     -- dml 3
SELECT * FROM dept;
```

**What it does:** (Department 50 is present from the earlier example.) Three rows are inserted. Two savepoints are set between them.

**Expected output:**

```
+--------+------------+----------+
| deptno | dname      | loc      |
+--------+------------+----------+
|     10 | ACCOUNTING | NEW YORK |
|     20 | RESEARCH   | DALLAS   |
|     30 | SALES      | CHICAGO  |
|     40 | OPERATIONS | BOSTON   |
|     50 | SECURITY   | JAMMU    |
|     60 | HR         | PUNE     |
|     70 | IT         | MUMBAI   |
|     90 | TEST       | GOA      |
+--------+------------+----------+
8 rows in set (0.00 sec)
```

```sql
ROLLBACK TO sa1;
SELECT * FROM dept;
```

**What it does:** The changes made **after** `sa1` (departments 70 and 90) are discarded. Department 60 (before `sa1`) is kept. The transaction is still open.

**Expected output:**

```
+--------+------------+----------+
| deptno | dname      | loc      |
+--------+------------+----------+
|     10 | ACCOUNTING | NEW YORK |
|     20 | RESEARCH   | DALLAS   |
|     30 | SALES      | CHICAGO  |
|     40 | OPERATIONS | BOSTON   |
|     50 | SECURITY   | JAMMU    |
|     60 | HR         | PUNE     |
+--------+------------+----------+
6 rows in set (0.00 sec)
```

```sql
ROLLBACK TO sa2;
```

**What it does:** `sa2` was created after `sa1`, so it was removed by the rollback to `sa1`. It no longer exists.

**Expected output:**

```
ERROR 1305 (42000): SAVEPOINT sa2 does not exist
```

```sql
INSERT INTO dept VALUES (80, 'ADMIN', 'DELHI');
COMMIT;
SELECT * FROM dept;
```

**What it does:** One more insert, then `COMMIT` saves the **whole** transaction: 60 and 80 are permanent, 70 and 90 never were. All savepoints are now cleared.

**Expected output:**

```
+--------+------------+----------+
| deptno | dname      | loc      |
+--------+------------+----------+
|     10 | ACCOUNTING | NEW YORK |
|     20 | RESEARCH   | DALLAS   |
|     30 | SALES      | CHICAGO  |
|     40 | OPERATIONS | BOSTON   |
|     50 | SECURITY   | JAMMU    |
|     60 | HR         | PUNE     |
|     80 | ADMIN      | DELHI    |
+--------+------------+----------+
7 rows in set (0.00 sec)
```

Clean up the practice rows: `DELETE FROM dept WHERE deptno IN (50, 60, 80);` (auto-committed).

---

## 9. Isolation and Row Locking

### 9.1 Other clients do not see uncommitted changes (isolation)

While a transaction is running, **only that client sees its own changes**. Other clients see the **old committed values** until the first client does `COMMIT`.

```mermaid
sequenceDiagram
    participant A as Client A (edac)
    participant DB as Database
    participant B as Client B (root)
    A->>DB: START TRANSACTION
    A->>DB: UPDATE accounts SET balance = balance - 200 WHERE accid = 1
    A->>DB: SELECT * FROM accounts
    DB-->>A: 1 = 44800 (A sees its own change)
    B->>DB: SELECT * FROM accounts
    DB-->>B: 1 = 45000 (B still sees the OLD value)
    A->>DB: COMMIT
    B->>DB: SELECT * FROM accounts
    DB-->>B: 1 = 44800 (now the change is visible)
```

```sql
-- Client A
START TRANSACTION;
UPDATE accounts SET balance = balance - 200 WHERE accid = 1;
SELECT * FROM accounts;
```

**What it does:** Client A sees its own change (44800).

**Expected output:**

```
+-------+--------+----------+
| accid | type   | balance  |
+-------+--------+----------+
|     1 | Saving | 44800.00 |
|     2 | Saving |  5500.00 |
+-------+--------+----------+
2 rows in set (0.00 sec)
```

```sql
-- Client B (at the same time)
SELECT * FROM accounts;
```

**What it does:** Client B still sees the **old committed** balance (45000), because A has not committed.

**Expected output:**

```
+-------+--------+----------+
| accid | type   | balance  |
+-------+--------+----------+
|     1 | Saving | 45000.00 |
|     2 | Saving |  5500.00 |
+-------+--------+----------+
2 rows in set (0.00 sec)
```

```sql
-- Client A
COMMIT;
-- Client B
SELECT * FROM accounts;
```

**What it does:** After A's `COMMIT`, B sees the new balance (44800).

**Expected output:**

```
+-------+--------+----------+
| accid | type   | balance  |
+-------+--------+----------+
|     1 | Saving | 44800.00 |
|     2 | Saving |  5500.00 |
+-------+--------+----------+
2 rows in set (0.00 sec)
```

### 9.2 Row locking (optimistic locking, done automatically)

- When a user **updates or deletes a row inside a transaction**, that row is **locked** and becomes **read-only for the other users**.
- The other users **see the old row values** until the first user commits.
- If other users try to **modify or delete the locked row**, their transaction processing is **blocked** until the row is unlocked.
- Other users **can `INSERT`** into that table. They can also **`UPDATE` or `DELETE` other rows**.
- The locks are **released automatically when `COMMIT` / `ROLLBACK`** is done by the user.
- This whole process is done **automatically in MySQL**. It is commonly called **"optimistic locking"** in this context.

```mermaid
sequenceDiagram
    participant A as Client A (edac)
    participant DB as Table dept (row 40)
    participant B as Client B (root)
    A->>DB: START TRANSACTION
    A->>DB: UPDATE dept SET loc = 'PUNE' WHERE deptno = 40
    Note over DB: row 40 is now LOCKED by A
    B->>DB: SELECT * FROM dept
    DB-->>B: row 40 shows BOSTON (old value, reading is allowed)
    B->>DB: INSERT a new department / UPDATE another row
    DB-->>B: allowed
    B->>DB: DELETE FROM dept WHERE deptno = 40
    Note over B,DB: B waits... (blocked)
    DB-->>B: ERROR 1205 Lock wait timeout exceeded
    A->>DB: COMMIT
    Note over DB: lock released
```

```sql
-- Client A (edac)
START TRANSACTION;
UPDATE dept SET loc = 'PUNE' WHERE deptno = 40;
```

**What it does:** Client A changes row 40. The row is locked until A finishes.

**Expected output:**

```
Query OK, 0 rows affected (0.00 sec)

Query OK, 1 row affected (0.02 sec)
Rows matched: 1  Changed: 1  Warnings: 0
```

```sql
-- Client B (root)
SELECT * FROM dept;
```

**What it does:** Reading is **not blocked**. B sees the old value (BOSTON).

**Expected output:**

```
+--------+------------+----------+
| deptno | dname      | loc      |
+--------+------------+----------+
|     10 | ACCOUNTING | NEW YORK |
|     20 | RESEARCH   | DALLAS   |
|     30 | SALES      | CHICAGO  |
|     40 | OPERATIONS | BOSTON   |
+--------+------------+----------+
4 rows in set (0.00 sec)
```

```sql
-- Client B (root)
DELETE FROM dept WHERE deptno = 40;
```

**What it does:** B tries to change the locked row, so it **waits**. If A does not commit within the lock wait time (**50 seconds** by default, variable `innodb_lock_wait_timeout`), MySQL gives an error. The error only cancels this statement, not the whole transaction.

**Expected output:**

```
ERROR 1205 (HY000): Lock wait timeout exceeded; try restarting transaction
```

```sql
-- Client A (edac)
COMMIT;
SELECT * FROM dept;
```

**What it does:** After A commits, the lock is released and everybody sees location PUNE for department 40.

**Expected output:**

```
+--------+------------+----------+
| deptno | dname      | loc      |
+--------+------------+----------+
|     10 | ACCOUNTING | NEW YORK |
|     20 | RESEARCH   | DALLAS   |
|     30 | SALES      | CHICAGO  |
|     40 | OPERATIONS | PUNE     |
+--------+------------+----------+
4 rows in set (0.00 sec)
```

### 9.3 Pessimistic locking (`SELECT ... FOR UPDATE`)

- **Optimistic locking:** MySQL locks the row **automatically after** the update/delete (inside a transaction).
- **Pessimistic locking:** the **user locks a row in advance**, **before** updating or deleting it (inside a transaction), using `SELECT ... FOR UPDATE`. Other users who try to lock the same row with `FOR UPDATE` **wait** until the first user finishes.

```mermaid
sequenceDiagram
    participant A as Client A (edac)
    participant DB as Row 40 of dept
    participant B as Client B (root)
    A->>DB: (1) START TRANSACTION
    A->>DB: (2) SELECT * FROM dept WHERE deptno = 40 FOR UPDATE
    Note over DB: row 40 is locked in advance
    B->>DB: (3) SELECT * FROM dept WHERE deptno = 40 FOR UPDATE
    Note over B,DB: blocked (waiting)
    A->>DB: (4) UPDATE dept SET loc = 'BOSTON' WHERE deptno = 40
    A->>DB: (5) COMMIT
    Note over DB: lock released
    DB-->>B: (6) row is returned now, with the NEW value
```

```sql
-- Client A (edac)
START TRANSACTION;
SELECT * FROM dept WHERE deptno = 40 FOR UPDATE;
-- lock the row for update/delete
```

**What it does:** Client A reads row 40 and **locks it** at the same time.

**Expected output:**

```
+--------+------------+--------+
| deptno | dname      | loc    |
+--------+------------+--------+
|     40 | OPERATIONS | BOSTON |
+--------+------------+--------+
1 row in set (0.00 sec)
```

```sql
-- Client B (root)
SELECT * FROM dept WHERE deptno = 40 FOR UPDATE;
-- blocked
```

**What it does:** B asks for the same lock, so B **waits** (it shows no prompt, the cursor just waits).

**Expected output:**

```
(waiting ... the statement does not return)
```

```sql
-- Client A (edac)
UPDATE dept SET loc = 'MUMBAI' WHERE deptno = 40;
COMMIT;
-- lock released
```

**What it does:** A changes the row and commits. The lock is released.

**Expected output:**

```
Query OK, 1 row affected (0.02 sec)
Rows matched: 1  Changed: 1  Warnings: 0

Query OK, 0 rows affected (0.00 sec)
```

```sql
-- Client B (root): the waiting statement now finishes
```

**What it does:** B gets the row with the **new** value, after having waited for the time A took.

**Expected output:**

```
+--------+------------+--------+
| deptno | dname      | loc    |
+--------+------------+--------+
|     40 | OPERATIONS | MUMBAI |
+--------+------------+--------+
1 row in set (0.00 sec)
```

| | Optimistic (automatic) | Pessimistic (`FOR UPDATE`) |
|---|---|---|
| Who locks the row | MySQL, **automatically** | The user, **in advance** |
| When the lock is taken | **After** `UPDATE` / `DELETE` | **Before** (`SELECT ... FOR UPDATE`) |
| Lock released | on `COMMIT` / `ROLLBACK` | on `COMMIT` / `ROLLBACK` |
| Use when | normal updates | you read a value, calculate, then update it, and nobody should change it in between |

### 9.4 Important extras (added)

- Restore the practice value: `UPDATE dept SET loc = 'BOSTON' WHERE deptno = 40;`
- `SELECT ... FOR SHARE` (MySQL 8.0) lets others **read** the row but not change it. `FOR UPDATE NOWAIT` returns an error **at once** instead of waiting. `FOR UPDATE SKIP LOCKED` skips locked rows.
- **Deadlock:** two transactions each wait for a row locked by the other. InnoDB detects it, **rolls back one transaction** (error 1213) and the other continues. The application should retry.
- **Isolation levels** (how much other transactions are visible). MySQL InnoDB default is `REPEATABLE READ`.

| Level | Dirty read (see uncommitted data) | Non-repeatable read | Phantom rows |
|---|---|---|---|
| `READ UNCOMMITTED` | possible | possible | possible |
| `READ COMMITTED` | not possible | possible | possible |
| `REPEATABLE READ` (default) | not possible | not possible | mostly not possible in InnoDB |
| `SERIALIZABLE` | not possible | not possible | not possible |

```sql
SELECT @@transaction_isolation;
```

**What it does:** Shows the isolation level of the current session.

**Expected output:**

```
+-------------------------+
| @@transaction_isolation |
+-------------------------+
| REPEATABLE-READ         |
+-------------------------+
1 row in set (0.00 sec)
```

---

## 10. Transactions from a Java Application (JDBC)

A Java application does not type `START TRANSACTION`. It talks to the RDBMS through **JDBC** (Java Database Connectivity). JDBC sends the **SQL** to the database and brings the **result** back. The SQL transaction commands have a matching JDBC call:

```mermaid
flowchart LR
    J["Java App"] -- "SQL" --> JD["JDBC"]
    JD -- "SQL" --> R["RDBMS"]
    R -- "Result" --> JD
    JD -- "Result" --> J
```

| SQL command | JDBC call (`con` is the `Connection` object) |
|---|---|
| `START TRANSACTION;` | `con.setAutoCommit(false);` |
| `COMMIT;` | `con.commit();` |
| `ROLLBACK;` | `con.rollback();` |

```
 START TRANSACTION;        con.setAutoCommit(false);
     ...                       ...   (executeUpdate calls)
 COMMIT;      OR           con.commit();      OR
 ROLLBACK;                 con.rollback();
```

(The JDBC calls are shown only to explain the connection; they are studied in detail in the Java database programming topic.)

---

## Additional Important Points

- **`COUNT(*)` vs `COUNT(col)`:** `COUNT(*)` counts rows. `COUNT(col)` counts non-NULL values. `COUNT(DISTINCT col)` counts different non-NULL values.
- **`AVG` and `NULL`:** `AVG(col)` ignores NULL rows, so it divides by the number of non-NULL values. Use `AVG(IFNULL(col,0))` if NULL should mean 0.
- **`SUM` of no rows** (or of all NULL) is `NULL`, but `COUNT` is 0.
- **`GROUP BY` and `NULL`:** all NULL values go into one group.
- **Group order:** do not depend on the order of groups. Use `ORDER BY`.
- **Condition on a group function** → `HAVING`. **Condition on a normal column** → `WHERE`.
- **A `SELECT` column must be grouped:** every selected column that is not inside a group function must be in `GROUP BY` (`ONLY_FULL_GROUP_BY`).
- **Rows affected / matched:** `UPDATE ... Rows matched: 1 Changed: 1` tells how many rows were found and how many really changed.
- **Always `COMMIT` or `ROLLBACK`** when you are done, otherwise the row locks stay and block other users.
- **Keep transactions short** to reduce waiting and deadlocks.
- A transaction can contain only **DML** (`INSERT`, `UPDATE`, `DELETE`) and `SELECT ... FOR UPDATE`. A DDL statement ends the transaction with an automatic `COMMIT`.
- `ROLLBACK TO savepoint` does **not** end the transaction; `ROLLBACK` does.

---

## Important Clarifications

| Topic | Clarification |
|---|---|
| "Cannot select a column along with a group function" | This is the ANSI rule. MySQL enforces it through `ONLY_FULL_GROUP_BY` (ON by default in 8.0). Without that mode, MySQL accepts it but the column shows an arbitrary row's value. |
| `HAVING` and aliases | MySQL lets `HAVING` and `ORDER BY` use a select alias, but this is an extension. Standard SQL does not allow an alias in `HAVING`. |
| Order of groups | With `GROUP BY`, older MySQL (5.7) sorted the groups. MySQL 8.0 does **not** sort, so use `ORDER BY`. |
| "Consistency" (ACID) | Means the database moves from one **valid** state to another and keeps its rules (constraints). Seeing the same data to all clients after commit is a result of it. |
| "Isolation" (ACID) | Concurrent transactions do not see each other's **uncommitted** changes. |
| Temporary table for each transaction | A teaching model. InnoDB actually changes the rows and keeps old versions in an **undo log** (MVCC), so that other clients can read the old values. |
| "Optimistic locking" | Here it means MySQL's automatic row lock after an update/delete. In general database books, *optimistic locking* usually means **no lock at all**: a version column is checked at update time and the update fails if somebody changed the row. The automatic row lock of InnoDB is closer to *pessimistic* locking. |
| `COMMIT WORK`, `ROLLBACK WORK` | `WORK` is an optional ANSI keyword. `COMMIT` and `ROLLBACK` work the same. |
| Lock wait timeout | Error 1205 means only that the **statement** waited too long (default 50 s). The transaction stays open, and the locks held earlier stay. |
| `INT(4)` / `DESC dept` | Output of `DESCRIBE` shows `int` in MySQL 8.0.19. The `(4)` display width is deprecated. |
| `EXIT` | Ends the session and rolls back the open transaction. |

---

## Interview Questions

**1. What are group functions? Name five.**
Functions that take the values of many rows and return one value: `COUNT`, `SUM`, `AVG`, `MAX`, `MIN`. Also called multi-row or aggregate functions.

**2. How do group functions treat `NULL`?**
They ignore `NULL` values (except `COUNT(*)`).

**3. What are the limitations of group functions?**
Cannot select a column or a single-row function with them (without `GROUP BY`), cannot use them in `WHERE`, cannot nest one in another.

**4. What is `GROUP BY`? What is the rule for the `SELECT` list?**
It divides the rows into groups and gives one result row per group. A selected column outside a group function must be in `GROUP BY`. A grouped column need not be selected.

**5. What is the difference between `WHERE` and `HAVING`?**
`WHERE` filters rows before grouping and cannot use group functions. `HAVING` filters groups after grouping and can use group functions.

**6. Write a query to find the department with the highest total salary.**
`SELECT deptno, SUM(sal) AS s FROM emp GROUP BY deptno ORDER BY s DESC LIMIT 1;`

**7. What is the execution order of the `SELECT` clauses?**
`FROM`, `WHERE`, `GROUP BY`, `HAVING`, `SELECT`, `ORDER BY`, `LIMIT`.

**8. What is a transaction? What are the ACID properties?**
A set of DML queries executed as one unit. Atomicity, Consistency, Isolation, Durability.

**9. What is `autocommit`?**
A MySQL variable (default 1) that saves every DML statement immediately. With `0`, a transaction is always open until `COMMIT` or `ROLLBACK`.

**10. What happens to an open transaction if a DDL statement is executed, or if the client exits?**
A DDL statement commits it automatically. `EXIT` or a failure rolls it back.

**11. What is a savepoint?**
A marker inside a transaction. `ROLLBACK TO savepoint` undoes only the work done after it. `COMMIT` still saves the whole transaction.

**12. What is row locking? Optimistic vs pessimistic?**
A row changed in a transaction is locked for other users until `COMMIT`/`ROLLBACK`. Here: MySQL locks automatically after the update (optimistic). With `SELECT ... FOR UPDATE` the user locks the row in advance (pessimistic).

**13. What does "Lock wait timeout exceeded" mean?**
A statement waited for a locked row longer than `innodb_lock_wait_timeout` (50 s by default).

**14. How are transaction commands written in JDBC?**
`con.setAutoCommit(false)`, `con.commit()`, `con.rollback()`.

---

## Learning Outcomes

After Day 6 you can:

- Use `COUNT`, `SUM`, `AVG`, `MAX` and `MIN`, and explain how they treat `NULL`.
- Explain the limitations of group functions and the role of `ONLY_FULL_GROUP_BY`.
- Write `GROUP BY` queries on one and many columns, and explain the steps the server follows.
- Combine `GROUP BY` with `WHERE`, `HAVING`, `ORDER BY` and `LIMIT`, and say which clause to use for which condition.
- Explain what a transaction is, the ACID properties, and use `START TRANSACTION`, `COMMIT`, `ROLLBACK` and `autocommit`.
- Use savepoints to cancel part of a transaction.
- Explain isolation, row locking, optimistic and pessimistic locking, and the lock wait timeout.
- Map SQL transaction commands to the JDBC calls.

---

## Repository Contents

```
Day6/
 ├── README.md          – this file
 ├── day08.md           – notes: group functions, limitations, sql_mode
 ├── day10.md           – notes: GROUP BY, HAVING, ORDER BY, LIMIT, transactions
 ├── day11.md           – notes: autocommit, DDL commit, savepoints
 ├── day12.md           – notes: row locking, optimistic and pessimistic locking
 └── classwork-db.sql   – books, dept, emp, bonus, salgrade, dummy tables
```
