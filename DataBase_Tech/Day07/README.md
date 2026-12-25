# Day 7 – Database Technologies (MySQL) – Joins, ALTER TABLE, Query Performance and Indexes

## Topics Covered

- Entity relations (one-to-one, one-to-many, many-to-one, many-to-many) and normalization
- SQL Joins: why we need them and the types of joins
- Sample tables for joins: `depts`, `emps`, `addr`, `meeting`, `emp_meeting`
- Cross Join (driving table / driven table)
- Inner Join (equi-join and non-equi-join)
- Left Outer Join and Right Outer Join
- Full Outer Join (not in MySQL) and how to simulate it
- Set operators: `UNION` and `UNION ALL`
- Self Join
- Joins with other clauses: three tables, `WHERE`, `GROUP BY`
- DDL – `ALTER TABLE` (add, modify, rename, drop)
- Query performance and `EXPLAIN`
- Indexes: `CREATE INDEX`, how they work, cost before and after

**How to read this file:** every point has a simple explanation, then the query, what it does, and the expected output. The outputs are worked out from the sample data given in section 3 (they are not copied from a live server except where the class screenshots showed them). Row order: without `ORDER BY`, MySQL does not promise any order, so rows may come in a different order on your machine.

---

## 1. Entity Relations

**Simple meaning:** to **avoid redundancy** (repeating the same data again and again), data is organised into **multiple tables**, and the tables are **related** to each other. The entity relations are the outcome of the **normalization** process.

The relation between two tables can be one of these:

| Relation | Meaning | Example from class |
|----------|---------|--------------------|
| One to One | one row in A matches at most one row in B | `emps` → `addr` (one employee has one address) |
| One to Many | one row in A matches many rows in B | `depts` → `emps` (one department has many employees) |
| Many to One | many rows in A match one row in B | `emps` → `depts` (many employees work in one department) |
| Many to Many | many rows in A match many rows in B | `emps` ↔ `meeting` (an employee attends many meetings, a meeting has many employees) |

A many-to-many relation is stored using a **third (link) table**. Here it is `emp_meeting`, which keeps one row for each (meeting, employee) pair.

```
      ┌────────────┐           ┌─────────────┐                ┌──────────────┐
      │   depts    │ 1       * │    emps     │ 1            1 │     addr     │
      │────────────│───────────│─────────────│────────────────│──────────────│
      │ deptno  PK │           │ empno    PK │                │ empno    FK  │
      │ dname      │           │ ename       │                │ tal          │
      └────────────┘           │ deptno   FK │──┐             │ dist         │
                               │ mgr      FK │◄─┘ (self: mgr  └──────────────┘
                               └─────────────┘     refers to
                                     │ 1           empno)
                                     │
                                     │ *
                               ┌─────────────┐ *            1 ┌──────────────┐
                               │ emp_meeting │────────────────│   meeting    │
                               │─────────────│                │──────────────│
                               │ meetno   FK │                │ meetno    PK │
                               │ empno    FK │                │ topic        │
                               └─────────────┘                │ venue        │
                                                              └──────────────┘
   emps ↔ meeting  is MANY-TO-MANY, made of two one-to-many links through emp_meeting
```

---

## 2. SQL Joins

**Simple meaning:** join statements are used to **SELECT data from multiple tables using a single query**.

Typical RDBMS supports these types of joins:

| Join | Gives |
|------|-------|
| Cross Join | every row of table 1 combined with every row of table 2 |
| Inner Join | only the matching rows of both tables |
| Left Outer Join | matching rows + the extra rows of the left table |
| Right Outer Join | matching rows + the extra rows of the right table |
| Full Outer Join | matching rows + the extra rows of both tables (**not supported in MySQL**) |
| Self Join | a table joined with itself |

---

## 3. Sample Tables Used in This Part

```sql
DROP TABLE IF EXISTS depts;
DROP TABLE IF EXISTS emps;
DROP TABLE IF EXISTS addr;
DROP TABLE IF EXISTS meeting;
DROP TABLE IF EXISTS emp_meeting;

CREATE TABLE depts (deptno INT, dname VARCHAR(20));
INSERT INTO depts VALUES (10, 'DEV');
INSERT INTO depts VALUES (20, 'QA');
INSERT INTO depts VALUES (30, 'OPS');
INSERT INTO depts VALUES (40, 'ACC');

CREATE TABLE emps (empno INT, ename VARCHAR(20), deptno INT, mgr INT);
INSERT INTO emps VALUES (1, 'Amit', 10, 4);
INSERT INTO emps VALUES (2, 'Rahul', 10, 3);
INSERT INTO emps VALUES (3, 'Nilesh', 20, 4);
INSERT INTO emps VALUES (4, 'Nitin', 50, 5);
INSERT INTO emps VALUES (5, 'Sarang', 50, NULL);

CREATE TABLE addr (empno INT, tal VARCHAR(20), dist VARCHAR(20));
INSERT INTO addr VALUES (1, 'Gad', 'Kolhapur');
INSERT INTO addr VALUES (2, 'Karad', 'Satara');
INSERT INTO addr VALUES (3, 'Junnar', 'Pune');
INSERT INTO addr VALUES (4, 'Wai', 'Satara');
INSERT INTO addr VALUES (5, 'Karad', 'Satara');

CREATE TABLE meeting (meetno INT, topic VARCHAR(20), venue VARCHAR(20));
INSERT INTO meeting VALUES (100, 'Scheduling', 'Director Cabin');
INSERT INTO meeting VALUES (200, 'Annual meet', 'Board Room');
INSERT INTO meeting VALUES (300, 'App Design', 'Co-director Cabin');

CREATE TABLE emp_meeting (meetno INT, empno INT);
INSERT INTO emp_meeting VALUES (100, 3);
INSERT INTO emp_meeting VALUES (100, 4);
INSERT INTO emp_meeting VALUES (200, 1);
INSERT INTO emp_meeting VALUES (200, 2);
INSERT INTO emp_meeting VALUES (200, 3);
INSERT INTO emp_meeting VALUES (200, 4);
INSERT INTO emp_meeting VALUES (200, 5);
INSERT INTO emp_meeting VALUES (300, 1);
INSERT INTO emp_meeting VALUES (300, 2);
INSERT INTO emp_meeting VALUES (300, 4);
```

**What it does:** drops old copies of the tables (if any) and creates five small tables.

```
 depts                     emps                                  addr
 ┌────────┬───────┐        ┌───────┬────────┬────────┬─────┐     ┌───────┬────────┬──────────┐
 │ deptno │ dname │        │ empno │ ename  │ deptno │ mgr │     │ empno │ tal    │ dist     │
 ├────────┼───────┤        ├───────┼────────┼────────┼─────┤     ├───────┼────────┼──────────┤
 │   10   │ DEV   │        │   1   │ Amit   │   10   │  4  │     │   1   │ Gad    │ Kolhapur │
 │   20   │ QA    │        │   2   │ Rahul  │   10   │  3  │     │   2   │ Karad  │ Satara   │
 │   30   │ OPS   │        │   3   │ Nilesh │   20   │  4  │     │   3   │ Junnar │ Pune     │
 │   40   │ ACC   │        │   4   │ Nitin  │   50   │  5  │     │   4   │ Wai    │ Satara   │
 └────────┴───────┘        │   5   │ Sarang │   50   │NULL │     │   5   │ Karad  │ Satara   │
                           └───────┴────────┴────────┴─────┘     └───────┴────────┴──────────┘
```

**Things to notice in this data (the whole join lesson depends on them):**

- Nitin and Sarang work in `deptno = 50`, which **does not exist** in `depts`.
- Departments 30 (OPS) and 40 (ACC) have **no employees**.
- Sarang's `mgr` is **NULL** (he is the top boss).
- `deptno` is a column name in **both** `depts` and `emps`.

---

## 4. Cross Join

**Simple meaning:** compares **each row of table 1 with every row of table 2** and gives **all possible combinations** of the two tables. Here: "print all possible departments in which each employee can be".

**Pseudo-code (this is what the server does):**

```
 for each e in emps            // 5 times     (driving table)
 {
     for each d in depts       // 4 times     (driven table)
     {
         print(e.ename, d.dname);
     }
 }                             // total 5 x 4 = 20 times
```

```sql
SELECT ename, dname FROM emps
CROSS JOIN depts;
```

**What it does:** 5 employees x 4 departments = **20 rows**.

**Expected output:**

```
+--------+-------+
| ename  | dname |
+--------+-------+
| Amit   | DEV   |
| Amit   | QA    |
| Amit   | OPS   |
| Amit   | ACC   |
| Rahul  | DEV   |
| Rahul  | QA    |
| Rahul  | OPS   |
| Rahul  | ACC   |
| Nilesh | DEV   |
| Nilesh | QA    |
| Nilesh | OPS   |
| Nilesh | ACC   |
| Nitin  | DEV   |
| Nitin  | QA    |
| Nitin  | OPS   |
| Nitin  | ACC   |
| Sarang | DEV   |
| Sarang | QA    |
| Sarang | OPS   |
| Sarang | ACC   |
+--------+-------+
20 rows in set (0.00 sec)
```

```
   emps (5 rows)                      depts (4 rows)
  ┌─────────────┐                   ┌─────────────┐
  │ 1  Amit     │ ────────────────► │ 10  DEV     │
  │ 2  Rahul    │ ───────┬────────► │ 20  QA      │      every row on the left is
  │ 3  Nilesh   │ ───────┼────────► │ 30  OPS     │      joined to EVERY row on the right
  │ 4  Nitin    │ ───────┴────────► │ 40  ACC     │      5 x 4 = 20 combinations
  │ 5  Sarang   │ ────────────────► │             │
  └─────────────┘                   └─────────────┘
```

**Points:**

- Compares each row of Table1 with every row of Table2, giving all possible combinations.
- In MySQL, the **larger table is called the "driving table"** and the **smaller table the "driven table"**. Each row of the driving table is combined with every row of the driven table (outer loop = driving, inner loop = driven).
- Cross join is the **fastest join**, because **no condition check** is involved.
- The number of result rows = rows of table 1 x rows of table 2. It grows very fast (1000 x 1000 = 1,000,000), so use it carefully.

### 4.1 Same column name in both tables, and table alias

```sql
-- if column names in both tables are same,
-- to avoid conflicts, column names are prepended by tablename.
SELECT emps.ename, depts.dname FROM emps
CROSS JOIN depts;

-- table alias is used to shorten the table names while selecting columns
SELECT e.ename, d.dname FROM emps AS e
CROSS JOIN depts AS d;

-- AS keyword optional
SELECT e.ename, d.dname FROM emps e
CROSS JOIN depts d;
```

**What it does:** all three give the same 20 rows. `e` and `d` are **table aliases**. `AS` is optional.

```sql
SELECT deptno FROM emps CROSS JOIN depts;
```

**What it does:** error. `deptno` exists in both tables, so MySQL does not know which one you mean: `ERROR 1052 (23000): Column 'deptno' in field list is ambiguous`. Write `e.deptno` or `d.deptno`.

**Added points:**
- Once you give a table an alias, use only the alias in that query (`emps.ename` stops working after `FROM emps e`).
- `SELECT * FROM emps, depts;` (comma between tables) is the old way of writing a cross join.

---

## 5. Inner Join

**Simple meaning:** returns the rows from **both tables that satisfy the join condition**. **Non-matching rows from both tables are skipped.**

**Pseudo-code:**

```
 for each e in emps
 {
     for each d in depts
     {
         if (e.deptno == d.deptno)        // the join condition (ON)
             print(e.ename, d.dname);
     }
 }
```

```sql
SELECT e.ename, d.dname FROM emps e
INNER JOIN depts d ON e.deptno = d.deptno;
```

**What it does:** pairs each employee with the department that has the same `deptno`. Nitin and Sarang (dept 50) and departments OPS and ACC have no match, so they are left out.

**Expected output:**

```
+--------+-------+
| ename  | dname |
+--------+-------+
| Amit   | DEV   |
| Rahul  | DEV   |
| Nilesh | QA    |
+--------+-------+
3 rows in set (0.00 sec)
```

```
   depts                          emps
  ┌────┬──────┐               ┌───┬────────┬────────┐
  │ 10 │ DEV  │◄──────────────│ 1 │ Amit   │   10   │  ✔ match
  │ 10 │      │◄──────────────│ 2 │ Rahul  │   10   │  ✔ match
  │ 20 │ QA   │◄──────────────│ 3 │ Nilesh │   20   │  ✔ match
  │ 30 │ OPS  │   (no emp)    │ 4 │ Nitin  │   50   │  ✘ no dept 50  → skipped
  │ 40 │ ACC  │   (no emp)    │ 5 │ Sarang │   50   │  ✘ no dept 50  → skipped
  └────┴──────┘               └───┴────────┴────────┘

            depts (4)     INNER JOIN     emps (5)
              ╭──────────╮╭──────────╮
             (   OPS      (    ███    )     Nitin   )
             (   ACC      (  Amit..   )     Sarang  )      only the shaded middle part
              ╰──────────╯╰──────────╯                      = 3 matching rows
```

**Equi-join and non-equi-join:**

- If the join condition has an **equality check** (`=`), it is an **equi-join**.
- Otherwise (`<`, `>`, `BETWEEN`, ...) it is a **non-equi-join**.

```sql
-- non-equi join (added example): every employee with the departments whose number is higher
SELECT e.ename, d.dname FROM emps e
INNER JOIN depts d ON d.deptno > e.deptno
ORDER BY e.empno, d.deptno;
```

**Expected output:**

```
+--------+-------+
| ename  | dname |
+--------+-------+
| Amit   | QA    |
| Amit   | OPS   |
| Amit   | ACC   |
| Rahul  | QA    |
| Rahul  | OPS   |
| Rahul  | ACC   |
| Nilesh | OPS   |
| Nilesh | ACC   |
+--------+-------+
8 rows in set (0.00 sec)
```

**Added point:** `JOIN` alone means `INNER JOIN`. The order of the two tables does not change an inner join result: `FROM depts d INNER JOIN emps e ON e.deptno = d.deptno` gives the same 3 pairs.

---

## 6. Left Outer Join

**Simple meaning:** returns the **matching rows from both tables along with the additional (non-matching) rows of the left table**. For those additional rows, the **right table values are taken as NULL**. The word `OUTER` is optional.

The **left table** is the one written **before** `LEFT JOIN`.

**Pseudo-code:**

```
 for each e in emps
 {
     found = false;
     for each d in depts
     {
         if (e.deptno == d.deptno)
         {
             print(e.ename, d.dname);
             found = true;
         }
     }
     if (found == false)
         print(e.ename, NULL);           // left row is kept, right side is NULL
 }
```

```sql
-- intersection + extra emps
SELECT e.ename, d.dname FROM emps e
LEFT OUTER JOIN depts d ON e.deptno = d.deptno;
```

**What it does:** all 5 employees are shown. Nitin and Sarang have no department, so `dname` is NULL.

**Expected output:**

```
+--------+-------+
| ename  | dname |
+--------+-------+
| Amit   | DEV   |
| Rahul  | DEV   |
| Nilesh | QA    |
| Nitin  | NULL  |
| Sarang | NULL  |
+--------+-------+
5 rows in set (0.00 sec)
```

```
  Venn:     emps ( 2 only )  ( 3 common )  depts ( 4 only )
                   ███████████████████
                   ← LEFT JOIN keeps all of emps = 2 + 3 = 5 rows
```

```sql
-- intersection + extra depts  (swap the tables: depts is now the left table)
SELECT e.ename, d.dname FROM depts d
LEFT OUTER JOIN emps e ON e.deptno = d.deptno;
```

**What it does:** all 4 departments are shown. OPS and ACC have no employees, so `ename` is NULL.

**Expected output:**

```
+-------+-------+
| ename | dname |
+-------+-------+
| Amit  | DEV   |
| Rahul | DEV   |
| Nilesh| QA    |
| NULL  | OPS   |
| NULL  | ACC   |
+-------+-------+
5 rows in set (0.00 sec)
```

---

## 7. Right Outer Join

**Simple meaning:** returns the **matching rows along with the additional rows of the right table**. For the additional rows, the **left table values are NULL**.

```sql
-- intersection + extra depts
SELECT e.ename, d.dname FROM emps e
RIGHT OUTER JOIN depts d ON e.deptno = d.deptno;
```

**Expected output:**

```
+--------+-------+
| ename  | dname |
+--------+-------+
| Amit   | DEV   |
| Rahul  | DEV   |
| Nilesh | QA    |
| NULL   | OPS   |
| NULL   | ACC   |
+--------+-------+
5 rows in set (0.00 sec)
```

```sql
-- intersection + extra emps
SELECT e.ename, d.dname FROM depts d
RIGHT OUTER JOIN emps e ON e.deptno = d.deptno;
```

**Expected output:**

```
+--------+-------+
| ename  | dname |
+--------+-------+
| Amit   | DEV   |
| Rahul  | DEV   |
| Nilesh | QA    |
| Nitin  | NULL  |
| Sarang | NULL  |
+--------+-------+
5 rows in set (0.00 sec)
```

**Key idea (shown in class):** `A LEFT JOIN B` is the same as `B RIGHT JOIN A`. You can always turn a right join into a left join by swapping the table order. Most people write only left joins.

| Query | Result |
|-------|--------|
| `emps e LEFT JOIN depts d` | all emps (+ NULL dname for Nitin, Sarang) |
| `depts d RIGHT JOIN emps e` | same as above |
| `emps e RIGHT JOIN depts d` | all depts (+ NULL ename for OPS, ACC) |
| `depts d LEFT JOIN emps e` | same as above |

### 7.1 Finding the non-matching rows (added)

Add a `WHERE ... IS NULL` on the other table's column to keep **only** the extra rows.

```sql
-- employees who are NOT in any existing department
SELECT e.ename FROM emps e
LEFT JOIN depts d ON e.deptno = d.deptno
WHERE d.deptno IS NULL;

-- departments which have NO employees
SELECT d.dname FROM depts d
LEFT JOIN emps e ON e.deptno = d.deptno
WHERE e.empno IS NULL;
```

**Expected output:**

```
+--------+        +-------+
| ename  |        | dname |
+--------+        +-------+
| Nitin  |        | OPS   |
| Sarang |        | ACC   |
+--------+        +-------+
2 rows in set     2 rows in set
```

(Use `IS NULL`, never `= NULL`.)

---

## 8. Full Outer Join

**Simple meaning:** returns the **matching rows from both tables along with the additional rows of both tables**. For the additional rows of the left or right table, the opposite table values are NULL.

```
  Venn:     emps ( 2 only )  ( 3 common )  depts ( 2 only )
            ███████████████████████████████████████████
            FULL JOIN = 2 + 3 + 2 = 7 rows
```

```sql
-- intersection + extra emps + extra depts
SELECT e.ename, d.dname FROM emps e
FULL OUTER JOIN depts d ON e.deptno = d.deptno;
```

**What it does:** **not supported in MySQL** (it gives `ERROR 1064 (42000): You have an error in your SQL syntax`). Full outer join is supported in Oracle, MS-SQL and others. In MySQL it is **simulated using set operators** (next section).

---

## 9. Set Operators – UNION and UNION ALL

**Simple meaning:** a set operator combines the **results of two queries** into one result.

| Operator | Meaning |
|----------|---------|
| `UNION` | combines the results of two queries. **Common data is taken only once** (duplicates removed). Used to simulate full outer join |
| `UNION ALL` | combines the results of two queries. **Common data is repeated** (duplicates kept). Faster, because it does not check for duplicates |

**Rules for set operators:**

- Both queries must have the **same number of columns**.
- Matching columns must have **compatible data types**.
- The **column names** of the result come from the **first** query.

### 9.1 Simulation of full outer join

```sql
-- simulation of full join
-- intersection (only once) + extra emps + extra depts
(SELECT e.ename, d.dname FROM emps e
 LEFT OUTER JOIN depts d ON e.deptno = d.deptno)
UNION
(SELECT e.ename, d.dname FROM emps e
 RIGHT OUTER JOIN depts d ON e.deptno = d.deptno);
```

**What it does:** takes the left join result (5 rows) and the right join result (5 rows), then merges them. The 3 matching rows are in both, but `UNION` keeps them only once. 5 + 5 - 3 = **7 rows**.

```
   LEFT JOIN result (5)                    RIGHT JOIN result (5)
  ┌───────────────────┐                  ┌───────────────────┐
  │ Amit    DEV       │ ◄── common ────► │ Amit    DEV       │
  │ Rahul   DEV       │ ◄── common ────► │ Rahul   DEV       │
  │ Nilesh  QA        │ ◄── common ────► │ Nilesh  QA        │
  │ Nitin   NULL      │  (only left)     │ NULL    OPS       │  (only right)
  │ Sarang  NULL      │  (only left)     │ NULL    ACC       │  (only right)
  └───────────────────┘                  └───────────────────┘
```

**Expected output (UNION, 7 rows):**

```
+--------+-------+
| ename  | dname |
+--------+-------+
| Amit   | DEV   |
| Rahul  | DEV   |
| Nilesh | QA    |
| Nitin  | NULL  |
| Sarang | NULL  |
| NULL   | OPS   |
| NULL   | ACC   |
+--------+-------+
7 rows in set (0.00 sec)
```

### 9.2 UNION ALL

```sql
-- intersection (twice) + extra emps + extra depts
-- output of second query is appended to output of first query
(SELECT e.ename, d.dname FROM emps e
 LEFT OUTER JOIN depts d ON e.deptno = d.deptno)
UNION ALL
(SELECT e.ename, d.dname FROM emps e
 RIGHT OUTER JOIN depts d ON e.deptno = d.deptno);
```

**What it does:** simply appends the 5 rows of the second query after the 5 rows of the first query: **10 rows**. The matching rows (Amit, Rahul, Nilesh) appear twice. So this is **not** a correct full outer join.

**Expected output:**

```
+--------+-------+
| ename  | dname |
+--------+-------+
| Amit   | DEV   |
| Rahul  | DEV   |
| Nilesh | QA    |
| Nitin  | NULL  |
| Sarang | NULL  |
| Amit   | DEV   |
| Rahul  | DEV   |
| Nilesh | QA    |
| NULL   | OPS   |
| NULL   | ACC   |
+--------+-------+
10 rows in set (0.00 sec)
```

**Added points:**
- To make a full join without `UNION`, use `UNION ALL` with the second query filtered to only the extra rows: `... UNION ALL SELECT NULL, d.dname FROM depts d LEFT JOIN emps e ON e.deptno = d.deptno WHERE e.empno IS NULL`.
- MySQL 8.0.31 and later also support `INTERSECT` and `EXCEPT`.
- To sort a `UNION` result, put one `ORDER BY` at the very end.

---

## 10. Self Join

**Simple meaning:** when a join is done on the **same table**, it is called a **self join**. Both columns in the join condition belong to the same table. A self join may be an inner join or an outer join.

**Example:** in `emps`, the column `mgr` holds the `empno` of the employee's manager. To print "employee name – manager name", the table is treated as **two copies**: `emps e` (employees) and `emps m` (managers).

```
   emps e  (employee side)                      emps m  (manager side)
  ┌───────┬────────┬────────┬─────┐            ┌───────┬────────┬────────┬─────┐
  │ empno │ ename  │ deptno │ mgr │            │ empno │ ename  │ deptno │ mgr │
  ├───────┼────────┼────────┼─────┤            ├───────┼────────┼────────┼─────┤
  │   1   │ Amit   │   10   │ (4)─┼──────┐     │   1   │ Amit   │   10   │  4  │
  │   2   │ Rahul  │   10   │ (3)─┼───┐  │     │   2   │ Rahul  │   10   │  3  │
  │   3   │ Nilesh │   20   │ (4)─┼─┐ │  │  ┌─►│  (3)  │ Nilesh │   20   │  4  │
  │   4   │ Nitin  │   50   │ (5)─┼┐│ │  └─────►│  (4)  │ Nitin  │   50   │  5  │
  │   5   │ Sarang │   50   │NULL │││ │     ┌──►│  (5)  │ Sarang │   50   │NULL │
  └───────┴────────┴────────┴─────┘└┴─┴─────┘   └───────┴────────┴────────┴─────┘
        e.mgr  =  m.empno      (Sarang has no manager: NULL matches nothing)
```

```sql
SELECT e.ename, m.ename AS mname FROM emps e
INNER JOIN emps m ON e.mgr = m.empno;
```

**What it does:** for each employee `e`, finds the row `m` whose `empno` equals the employee's `mgr`. Sarang's `mgr` is NULL, so he is skipped.

**Expected output:**

```
+--------+--------+
| ename  | mname  |
+--------+--------+
| Amit   | Nitin  |
| Rahul  | Nilesh |
| Nilesh | Nitin  |
| Nitin  | Sarang |
+--------+--------+
4 rows in set (0.00 sec)
```

**Reporting hierarchy built from this output:**

```
            Sarang          (top boss, mgr = NULL)
              │
            Nitin
            /    \
       Nilesh    Amit
          │
        Rahul
```

**Self join with an outer join – to include the top boss:**

```sql
SELECT e.ename, m.ename AS mname FROM emps e
LEFT JOIN emps m ON e.mgr = m.empno;
```

**Expected output:** the same 4 rows plus `Sarang | NULL` (5 rows).

**Point:** a table alias is **compulsory** in a self join, otherwise MySQL cannot tell the two copies apart (`ERROR 1066: Not unique table/alias`).

---

## 11. Joins with Other Clauses

### 11.1 Joining three tables

```sql
SELECT * FROM emps;
SELECT * FROM depts;
SELECT * FROM addr;

-- print ename, dname.
SELECT e.ename, d.dname FROM emps e
INNER JOIN depts d ON e.deptno = d.deptno;

-- print ename, tal of emp.
SELECT e.ename, a.tal FROM emps e
INNER JOIN addr a ON e.empno = a.empno;
```

**Expected output (ename, tal):**

```
+--------+--------+
| ename  | tal    |
+--------+--------+
| Amit   | Gad    |
| Rahul  | Karad  |
| Nilesh | Junnar |
| Nitin  | Wai    |
| Sarang | Karad  |
+--------+--------+
5 rows in set (0.00 sec)
```

```sql
-- print ename, dname and tal of emp.
SELECT e.ename, d.dname, a.tal FROM emps e
INNER JOIN depts d ON e.deptno = d.deptno
INNER JOIN addr a ON e.empno = a.empno;
```

**What it does:** joins **three** tables. Each extra table needs its own `JOIN ... ON ...`. Nitin and Sarang disappear again because the first inner join removes them.

**Expected output:**

```
+--------+-------+--------+
| ename  | dname | tal    |
+--------+-------+--------+
| Amit   | DEV   | Gad    |
| Rahul  | DEV   | Karad  |
| Nilesh | QA    | Junnar |
+--------+-------+--------+
3 rows in set (0.00 sec)
```

```sql
-- print ename, dname and tal of emp. (keep employees even without a department)
SELECT e.ename, d.dname, a.tal FROM emps e
LEFT OUTER JOIN depts d ON e.deptno = d.deptno
INNER JOIN addr a ON e.empno = a.empno;
```

**What it does:** the `LEFT OUTER JOIN` keeps Nitin and Sarang (dname = NULL). The `INNER JOIN addr` then matches all five because everybody has an address.

**Expected output:**

```
+--------+-------+--------+
| ename  | dname | tal    |
+--------+-------+--------+
| Amit   | DEV   | Gad    |
| Rahul  | DEV   | Karad  |
| Nilesh | QA    | Junnar |
| Nitin  | NULL  | Wai    |
| Sarang | NULL  | Karad  |
+--------+-------+--------+
5 rows in set (0.00 sec)
```

**Point:** the **type of join decides which rows survive**. Choose the join type carefully when you join more than two tables.

### 11.2 Join with GROUP BY

```sql
SELECT * FROM emps;
SELECT * FROM depts;

SELECT deptno, COUNT(empno) FROM emps
GROUP BY deptno;
```

**Expected output:**

```
+--------+--------------+
| deptno | COUNT(empno) |
+--------+--------------+
|     10 |            2 |
|     20 |            1 |
|     50 |            2 |
+--------+--------------+
3 rows in set (0.00 sec)
```

This shows only deptno numbers, not names, and 50 is not a real department. To show names, join with `depts`:

```sql
SELECT e.ename, d.dname FROM emps e
LEFT OUTER JOIN depts d ON e.deptno = d.deptno;

-- print dname and number of emps in dept.
SELECT d.dname, COUNT(e.empno) FROM emps e
LEFT OUTER JOIN depts d ON e.deptno = d.deptno
GROUP BY d.dname;
```

**What it does:** employees are grouped by department name. Nitin and Sarang have `dname = NULL`, and all NULLs make **one group**.

**Expected output:**

```
+-------+----------------+
| dname | COUNT(e.empno) |
+-------+----------------+
| DEV   |              2 |
| QA    |              1 |
| NULL  |              2 |
+-------+----------------+
3 rows in set (0.00 sec)
```

OPS and ACC are **not** shown, because they have no employees and `emps` is the left table. To show every department, including the empty ones, put `depts` on the left:

```sql
SELECT d.dname, COUNT(e.empno) AS emps FROM depts d
LEFT OUTER JOIN emps e ON e.deptno = d.deptno
GROUP BY d.dname;
```

**Expected output:**

```
+-------+------+
| dname | emps |
+-------+------+
| DEV   |    2 |
| QA    |    1 |
| OPS   |    0 |
| ACC   |    0 |
+-------+------+
4 rows in set (0.00 sec)
```

`COUNT(e.empno)` gives 0 for OPS and ACC, because `e.empno` is NULL there and `COUNT(column)` skips NULLs. (`COUNT(*)` would wrongly give 1.)

### 11.3 Join with WHERE

```sql
-- print ename, dname for emps with empno 2 and 3.
SELECT e.ename, d.dname FROM emps e
INNER JOIN depts d ON e.deptno = d.deptno
WHERE e.empno IN (2, 3);
```

**What it does:** `ON` decides how the rows are matched. `WHERE` then filters the joined rows.

**Expected output:**

```
+--------+-------+
| ename  | dname |
+--------+-------+
| Rahul  | DEV   |
| Nilesh | QA    |
+--------+-------+
2 rows in set (0.00 sec)
```

**ON vs WHERE in an outer join (added, important):**

| | `ON` | `WHERE` |
|---|------|---------|
| Job | the rule for **matching** rows | filters the **final** rows |
| Effect in a LEFT JOIN | non-matching left rows are still kept (right side NULL) | a condition on the right table can **remove** the NULL rows and turn the join into an inner join |

### 11.4 Many-to-many join through the link table (added)

```sql
-- which employee attended which meeting topic?
SELECT e.ename, m.topic FROM emps e
INNER JOIN emp_meeting em ON e.empno = em.empno
INNER JOIN meeting m ON em.meetno = m.meetno
ORDER BY e.ename, m.topic;
```

**What it does:** goes `emps → emp_meeting → meeting`. The link table `emp_meeting` is the bridge for the many-to-many relation.

**Expected output:**

```
+--------+-------------+
| ename  | topic       |
+--------+-------------+
| Amit   | Annual meet |
| Amit   | App Design  |
| Nilesh | Annual meet |
| Nilesh | Scheduling  |
| Nitin  | Annual meet |
| Nitin  | App Design  |
| Nitin  | Scheduling  |
| Rahul  | Annual meet |
| Rahul  | App Design  |
| Sarang | Annual meet |
+--------+-------------+
10 rows in set (0.00 sec)
```

```sql
-- number of meetings per employee
SELECT e.ename, COUNT(em.meetno) AS meetings FROM emps e
LEFT JOIN emp_meeting em ON e.empno = em.empno
GROUP BY e.ename
ORDER BY meetings DESC, e.ename;
```

**Expected output:**

```
+--------+----------+
| ename  | meetings |
+--------+----------+
| Nitin  |        3 |
| Amit   |        2 |
| Nilesh |        2 |
| Rahul  |        2 |
| Sarang |        1 |
+--------+----------+
5 rows in set (0.00 sec)
```

---

## 12. Quick Summary of All Joins

| Join | Rows returned | Rows for our sample data |
|------|---------------|--------------------------|
| Cross | all combinations (5 x 4) | 20 |
| Inner | matching only | 3 |
| Left outer (`emps` left) | matching + extra emps | 5 |
| Right outer (`emps` left, `depts` right) | matching + extra depts | 5 |
| Full outer (simulated, `UNION`) | matching + extra emps + extra depts | 7 |
| Self (`emps` with `emps`, inner) | rows where `e.mgr = m.empno` | 4 |

```
        emps only      common      depts only
       ┌─────────┐   ┌─────────┐   ┌─────────┐
       │  Nitin  │   │  Amit   │   │  OPS    │
       │  Sarang │   │  Rahul  │   │  ACC    │
       │  (2)    │   │  Nilesh │   │  (2)    │
       └─────────┘   │  (3)    │   └─────────┘
                     └─────────┘
 INNER JOIN               :            ███████
 LEFT  JOIN (emps left)   :  █████████████████
 RIGHT JOIN (depts right) :            █████████████████
 FULL  JOIN               :  █████████████████████████████
```

---

## 13. DDL – ALTER Statement

**Simple meaning:** `ALTER` is used to **modify** objects of the database: table, view, function, procedure, ... `ALTER TABLE` is used to **change the table structure**.

> **Class note:** using `ALTER TABLE` on a **production database is bad practice / strictly prohibited**. Table structure changes should be done in development and testing and applied through a planned release.

| Task | Syntax |
|------|--------|
| Add new column | `ALTER TABLE table ADD col TYPE;` |
| Add many columns | `ALTER TABLE table ADD c1 TYPE, ADD c2 TYPE;` (class slide shows `ADD c1 TYPE, c2 TYPE`) |
| Modify a column | `ALTER TABLE table MODIFY col NEW_TYPE;` |
| Rename a column | `ALTER TABLE table CHANGE old_col new_col TYPE;` |
| Drop a column | `ALTER TABLE table DROP COLUMN col;` |
| Rename the table | `ALTER TABLE table RENAME TO new_table;` |

### 13.1 Class example

```sql
USE dacdb;

SHOW TABLES;

CREATE TABLE temp (id INT, val CHAR(10));

DESC temp;

INSERT INTO temp VALUES (1, 'ABCD'), (2, 'WXYZ');

SELECT * FROM temp;

ALTER TABLE temp ADD sal DOUBLE;

DESC temp;

SELECT * FROM temp;

INSERT INTO temp VALUES (3, 'abc', 4550.0), (4, 'xyz', 6344.2);

SELECT * FROM temp;

ALTER TABLE temp ADD sal DOUBLE;
```

**What it does and the expected outputs:**

`DESC temp;` (first time):

```
+-------+----------+------+-----+---------+-------+
| Field | Type     | Null | Key | Default | Extra |
+-------+----------+------+-----+---------+-------+
| id    | int      | YES  |     | NULL    |       |
| val   | char(10) | YES  |     | NULL    |       |
+-------+----------+------+-----+---------+-------+
2 rows in set (0.00 sec)
```

After `ALTER TABLE temp ADD sal DOUBLE;` the new column is added at the end and **old rows get NULL** in it:

```
+------+------+------+
| id   | val  | sal  |
+------+------+------+
|    1 | ABCD | NULL |
|    2 | WXYZ | NULL |
+------+------+------+
2 rows in set (0.00 sec)
```

After inserting two more rows with a salary:

```
+------+------+--------+
| id   | val  | sal    |
+------+------+--------+
|    1 | ABCD |   NULL |
|    2 | WXYZ |   NULL |
|    3 | abc  |   4550 |
|    4 | xyz  | 6344.2 |
+------+------+--------+
4 rows in set (0.00 sec)
```

The last line (`ALTER TABLE temp ADD sal DOUBLE;` a second time) is an **error**, because the column already exists: `ERROR 1060 (42S21): Duplicate column name 'sal'`.

### 13.2 More ALTER examples (added)

```sql
ALTER TABLE temp MODIFY val CHAR(20);            -- change data type / size
ALTER TABLE temp CHANGE val name VARCHAR(30);    -- rename column val to name (type must be repeated)
ALTER TABLE temp DROP COLUMN sal;                -- remove a column and its data
ALTER TABLE temp RENAME TO temp2;                -- rename table
```

Each gives `Query OK, 0 rows affected` (or `Query OK, 4 rows affected` when the rows are rebuilt) with `Records: 4  Duplicates: 0  Warnings: 0`.

**Added warnings:**
- `DROP COLUMN` destroys the data in that column. It cannot be rolled back (DDL).
- `MODIFY` to a smaller size or an incompatible type can lose or reject data.
- `ALTER` on a big table can take a long time and block other users.

### 13.3 Dropping a primary key

```sql
DESC dept;
```

```
+--------+-------------+------+-----+---------+-------+
| Field  | Type        | Null | Key | Default | Extra |
+--------+-------------+------+-----+---------+-------+
| deptno | int         | NO   | PRI | NULL    |       |
| dname  | varchar(40) | YES  |     | NULL    |       |
| loc    | varchar(40) | YES  |     | NULL    |       |
+--------+-------------+------+-----+---------+-------+
3 rows in set (0.00 sec)
```

```sql
ALTER TABLE dept DROP PRIMARY KEY;
```

```
Query OK, 4 rows affected (3.13 sec)
Records: 4  Duplicates: 0  Warnings: 0
```

```sql
DESC dept;
```

```
+--------+-------------+------+-----+---------+-------+
| Field  | Type        | Null | Key | Default | Extra |
+--------+-------------+------+-----+---------+-------+
| deptno | int         | NO   |     | NULL    |       |
| dname  | varchar(40) | YES  |     | NULL    |       |
| loc    | varchar(40) | YES  |     | NULL    |       |
+--------+-------------+------+-----+---------+-------+
3 rows in set (0.15 sec)
```

**What it does:** the `PRI` key mark is gone. Note that `deptno` is still `NOT NULL` (`Null = NO`), because that rule was only a side effect of the primary key and stays. "4 rows affected" and 3.13 sec show the table was **rebuilt**.

---

## 14. Query Performance

**Simple meaning:** the same result can be produced by different queries, and some are **more efficient** than others. MySQL gives every query a **cost** number.

- The query **cost** depends on: **machine settings, MySQL version, optimization settings**.
- **Lower query cost means a more efficient query.**
- Costs are only for **comparing** two queries on **your own** server. Do not compare the numbers with another machine.

### 14.1 EXPLAIN

`EXPLAIN` shows the **execution plan** (how MySQL will run the query) without running it. `FORMAT=JSON` adds the cost.

```sql
SELECT job, SUM(sal) FROM emp
WHERE job IN ('ANALYST', 'SALESMAN')
GROUP BY job;

SELECT job, SUM(sal) FROM emp
GROUP BY job
HAVING job IN ('ANALYST', 'SALESMAN');

EXPLAIN FORMAT=JSON
SELECT job, SUM(sal) FROM emp
WHERE job IN ('ANALYST', 'SALESMAN')
GROUP BY job;

EXPLAIN FORMAT=JSON
SELECT job, SUM(sal) FROM emp
GROUP BY job
HAVING job IN ('ANALYST', 'SALESMAN');
```

**What it does:** the first two queries give the **same result** (from Day 6):

```
+----------+----------+
| job      | SUM(sal) |
+----------+----------+
| SALESMAN |  5600.00 |
| ANALYST  |  6000.00 |
+----------+----------+
```

The two `EXPLAIN` queries let you compare the **`query_cost`** of the `WHERE` version and the `HAVING` version. Filtering with `WHERE` first means fewer rows to group, so it is the recommended form.

**What a typical `EXPLAIN FORMAT=JSON` output looks like (shortened):**

```json
{
  "query_block": {
    "select_id": 1,
    "cost_info": {
      "query_cost": "1.65"
    },
    "table": {
      "table_name": "emp",
      "access_type": "ALL",
      "rows_examined_per_scan": 14
    }
  }
}
```

| Field | Meaning |
|-------|---------|
| `query_cost` | the cost number. Lower is better |
| `access_type: ALL` | **full table scan**: every row is read |
| `access_type: ref` / `range` | an **index** is used |
| `rows_examined_per_scan` | how many rows MySQL expects to read |

Class also ran `EXPLAIN FORMAT=JSON` on joins to compare their cost:

```sql
SELECT e.ename, m.ename mname FROM emp e
INNER JOIN emp m ON e.mgr = m.empno;

EXPLAIN FORMAT=JSON
SELECT e.ename, m.ename mname FROM emp e
INNER JOIN emp m ON e.mgr = m.empno;

SELECT e.ename, d.dname FROM emp e
INNER JOIN dept d ON e.deptno = d.deptno;

EXPLAIN FORMAT=JSON
SELECT e.ename, d.dname FROM emp e
INNER JOIN dept d ON e.deptno = d.deptno;
```

(These use the original `emp` and `dept` tables from the earlier days, with the self join and the normal join.)

---

## 15. Indexes

**Simple meaning:** an **index** enables **faster searching** in a table on the **indexed columns**. It works like the index at the back of a book: instead of reading every page, you look in the sorted list and jump straight to the page.

**Syntax:**

```sql
CREATE INDEX idx_name ON tablename(colname);
```

**Points:**

- One table can have **multiple indexes** on different columns / orders.
- Typically indexes are stored as a data structure (like **B-TREE** or **HASH**) **on disk**.
- Indexes are **updated during DML operations**. So **DML operations (INSERT, UPDATE, DELETE) are slower on indexed tables**.

### 15.1 How an index works

```
   CREATE INDEX idx_emp_job ON emp(job);

   (internal) index table                       emp table (rows in any order on disk)
   sorted by job
   ┌─────┬──────┐                              ┌─────────────────────────┐
   │ job │ addr │                              │  row  job = C(LERK)     │◄─┐
   ├─────┼──────┤                              │  row  job = M(ANAGER)   │  │
   │  A  │  ●───┼─────────────────────────────►│  row  job = A(NALYST)   │  │
   │  C  │  ●───┼──────────────────────────────►  row  job = C           │◄─┤  the 3 CLERK rows
   │  C  │  ●───┼──────────────────────────────►  row  job = M           │  │  are found together
   │  C  │  ●───┼──────────────────────────────►  row  job = C           │◄─┘  in the sorted index
   │  M  │  ●───┼─────────────────────────────►│  row  job = S(ALESMAN)  │
   │  M  │  ●───┼─────────────────────────────►│  row  job = S           │
   │  S  │  ●───┼───────────────────────────── └─────────────────────────┘
   │  S  │  ●───┼─────────────────────────────
   └─────┴──────┘
   Without index : read ALL rows and check job   (full table scan)
   With index    : search the sorted index (quick), then go straight to the matching rows
```

The index keeps the column values **sorted**, each with an **address (pointer)** to its row in the table. Searching a sorted list is much faster than scanning the whole table.

### 15.2 Class demo – cost before and after an index

```sql
SELECT * FROM emp WHERE job = 'CLERK';

EXPLAIN FORMAT=JSON
SELECT * FROM emp WHERE job = 'CLERK';
-- cost = 1.65

DESC emp;

CREATE INDEX idx_emp_job ON emp(job);

DESC emp;

EXPLAIN FORMAT=JSON
SELECT * FROM emp WHERE job = 'CLERK';
-- cost = 0.90
```

**What it does:** before the index, MySQL scans all 14 rows (cost **1.65**). After `CREATE INDEX`, MySQL uses the index (cost **0.90**).

`DESC emp;` after creating the index shows a `MUL` mark in the `Key` column for `job` (`MUL` = a non-unique index, the value can repeat):

```
+--------+---------------+------+-----+---------+-------+
| Field  | Type          | Null | Key | Default | Extra |
+--------+---------------+------+-----+---------+-------+
| ...    | ...           | ...  |     | ...     |       |
| job    | varchar(9)    | YES  | MUL | NULL    |       |
| ...    | ...           | ...  |     | ...     |       |
+--------+---------------+------+-----+---------+-------+
```

```sql
SELECT * FROM emp WHERE deptno = 20;

EXPLAIN FORMAT=JSON
SELECT * FROM emp WHERE deptno = 20;
-- 1.65

CREATE INDEX idx_emp_deptno ON emp(deptno);

EXPLAIN FORMAT=JSON
SELECT * FROM emp WHERE deptno = 20;
-- 1.00
```

| Query | Cost without index | Cost with index |
|-------|--------------------|-----------------|
| `WHERE job = 'CLERK'` | 1.65 | 0.90 |
| `WHERE deptno = 20` | 1.65 | 1.00 |

(The numbers are the ones shown in class. Yours may differ a little with your MySQL version and settings. The gain is small here because `emp` has only 14 rows. On a table with lakhs of rows the difference is huge.)

### 15.3 Managing indexes (added)

```sql
SHOW INDEX FROM emp;                 -- list the indexes of a table
DROP INDEX idx_emp_job ON emp;       -- remove an index
CREATE UNIQUE INDEX idx_emp_ename ON emp(ename);   -- unique index: no duplicate values allowed
CREATE INDEX idx_dept_job ON emp(deptno, job);     -- composite index on two columns
```

### 15.4 When to use an index and when not (added)

| Create an index on | Avoid indexes on |
|--------------------|-------------------|
| columns often used in `WHERE` | very small tables (a full scan is already fast) |
| columns used in `JOIN ... ON` (foreign key columns) | columns with very few different values (like a yes/no flag) |
| columns used in `ORDER BY` / `GROUP BY` | tables with very heavy `INSERT`/`UPDATE`/`DELETE` |
| columns with many different values | columns that are rarely searched |

**Points:**

- A **primary key** and a **unique** column get an index automatically.
- `LIKE '%H'` (wildcard at the start) cannot use a normal index. `LIKE 'B%'` can (Day 3).
- Every extra index costs **disk space** and makes **DML slower**. Do not index everything.
- InnoDB (the default engine) uses **B-TREE** indexes. HASH indexes are used by the MEMORY engine.

---

## Additional Important Points

### 1. Order of the tables in a join

| Join | Does the table order matter? |
|------|------------------------------|
| Inner, Cross | No (same rows, row order may differ) |
| Left / Right outer | **Yes** – the left (or right) table is the one whose extra rows are kept |

### 2. Join and the NULL values

`NULL = NULL` is never true, so rows with NULL in the join column **never match** in a join. That is why Sarang (`mgr = NULL`) is missing from the inner self join and Nitin/Sarang have no match in `depts` only because dept 50 is missing.

### 3. Using `USING` and `NATURAL JOIN` (added)

If both tables have the join column with the **same name**, you can write:

```sql
SELECT e.ename, d.dname FROM emps e INNER JOIN depts d USING (deptno);
```

It gives the same 3 rows as the `ON e.deptno = d.deptno` version, and `deptno` appears once. `NATURAL JOIN` joins on all same-named columns automatically, which is risky. Prefer the explicit `ON`.

### 4. Old (comma) join syntax

`SELECT e.ename, d.dname FROM emps e, depts d WHERE e.deptno = d.deptno;` is the old style of an inner join. If you forget the `WHERE`, you get a cross join. The `JOIN ... ON` style is clearer.

### 5. Join + DISTINCT / ORDER BY / LIMIT

All clauses from the earlier days work with joins. The order of writing: `SELECT [DISTINCT] ... FROM ... JOIN ... ON ... WHERE ... GROUP BY ... HAVING ... ORDER BY ... LIMIT ...`

---

## Common Mistakes

| Mistake | Problem |
|---------|---------|
| Forgetting the `ON` condition in an inner join | MySQL accepts it and gives a cross join (huge result) |
| `SELECT deptno FROM emps JOIN depts ...` | Ambiguous column (error 1052). Write `e.deptno` |
| Self join without table aliases | Error. Aliases `e` and `m` are compulsory |
| `ON e.mgr = NULL` or `WHERE x = NULL` | Never true. Use `IS NULL` |
| Expecting an inner join to show Nitin and Sarang | Inner join drops non-matching rows. Use `LEFT JOIN` |
| `COUNT(*)` for "number of employees per department" in an outer join | Counts the NULL row as 1. Use `COUNT(e.empno)` |
| Writing `FULL OUTER JOIN` in MySQL | Syntax error. Use `LEFT JOIN UNION RIGHT JOIN` |
| Using `UNION ALL` to simulate full join | Matching rows come twice. Use `UNION` |
| `UNION` with a different number of columns | Error 1222: The used SELECT statements have a different number of columns |
| Putting a condition on the right table in `WHERE` after a `LEFT JOIN` | Removes the NULL rows. The join behaves like an inner join. Put it in `ON` |
| Running `ALTER TABLE` on a production database | Locks the table, can lose data, not allowed in real projects |
| Adding an index on every column | Slows down all DML and wastes disk space |
| Comparing `query_cost` numbers between different machines | The cost is meaningful only on the same server |

---

## Important Clarifications

| Topic | Clarification |
|-------|---------------|
| `JOIN` vs `INNER JOIN` | Same thing in MySQL |
| `LEFT JOIN` vs `LEFT OUTER JOIN` | Same thing. `OUTER` is optional |
| `A LEFT JOIN B` vs `B RIGHT JOIN A` | Same result |
| Driving / driven table | In class: the larger table is the driving (outer loop) table. In practice the MySQL optimizer picks the order, so do not depend on row order |
| `UNION` vs `UNION ALL` | `UNION` removes duplicate rows. `UNION ALL` keeps them and is faster |
| `UNION` vs `JOIN` | `JOIN` puts columns of two tables **side by side**. `UNION` stacks rows of two queries **one below the other** |
| Equi vs non-equi join | Equi uses `=` in the condition. Non-equi uses other operators |
| `ALTER ... CHANGE` vs `MODIFY` | `CHANGE` renames a column (and sets its type). `MODIFY` changes only the type |
| `MUL` in `DESC` | The column is the first column of a non-unique index |
| Lower `query_cost` | More efficient query on that machine and MySQL version |

---

## Interview Questions

**1. Why do we use joins?** To select data from multiple related tables with a single query.

**2. What are the types of joins?** Cross, inner, left outer, right outer, full outer and self join.

**3. What is a cross join? How many rows does it return?** Every row of table 1 combined with every row of table 2. Rows = m x n (here 5 x 4 = 20).

**4. What is an inner join?** Returns only the rows that satisfy the join condition in both tables. Non-matching rows are skipped.

**5. What is the difference between equi-join and non-equi-join?** Equi-join uses an equality condition (`=`). Non-equi-join uses other comparison operators.

**6. What is the difference between left outer join and inner join?** Left outer join also returns the non-matching rows of the left table with NULLs for the right table columns.

**7. Is full outer join supported in MySQL? How do you get its result?** Not supported. Combine a left outer join and a right outer join with `UNION`.

**8. What is the difference between `UNION` and `UNION ALL`?** `UNION` removes duplicates (common data once). `UNION ALL` keeps duplicates.

**9. What is a self join? Give an example.** A table joined with itself, using table aliases. Example: employee and manager from the same `emps` table with `e.mgr = m.empno`.

**10. How do you find the employees who have no department?** `emps e LEFT JOIN depts d ON e.deptno = d.deptno WHERE d.deptno IS NULL`.

**11. How do you show all departments with the number of employees, including empty departments?** `depts d LEFT JOIN emps e ... GROUP BY d.dname` with `COUNT(e.empno)`.

**12. How is a many-to-many relation stored?** In a third (link) table that holds the keys of both tables, for example `emp_meeting`.

**13. What does `ALTER TABLE` do? Give 3 uses.** Changes the table structure: add a column, modify a column, rename a column or table, drop a column.

**14. What is an index? Why is it used?** A separate sorted structure (B-tree/hash) with pointers to rows, used to search faster on the indexed column.

**15. What is the disadvantage of indexes?** They take disk space and make INSERT/UPDATE/DELETE slower because the indexes must be updated too.

**16. How do you check the efficiency of a query in MySQL?** Use `EXPLAIN` (or `EXPLAIN FORMAT=JSON`) and compare the `query_cost`. A lower cost is better.

**17. What does `EXPLAIN` show when a full table scan happens?** `access_type: ALL`.

---

## Learning Outcomes

After Day 7 you can:

- Describe the one-to-one, one-to-many, many-to-one and many-to-many relations and why tables are split.
- Write cross joins, inner joins (equi and non-equi), left joins and right joins.
- Explain why a full outer join is missing in MySQL and simulate it with `UNION`.
- Use `UNION` and `UNION ALL` correctly.
- Write a self join with table aliases (employee – manager).
- Join three or more tables, and combine joins with `WHERE` and `GROUP BY`.
- Find unmatched rows with `LEFT JOIN ... IS NULL`.
- Add, modify, rename and drop columns, and rename or alter tables with `ALTER TABLE`.
- Compare queries using `EXPLAIN FORMAT=JSON` and the `query_cost`.
- Create indexes, explain how they speed up searching, and explain their cost on DML.

---

## Repository Contents

```
Day7/
 ├── README.md          – this file
 ├── (class notes)      – notes: ER relations, sample tables, cross join, inner/outer joins
 ├── (class notes)      – notes: full join simulation, set operators, self join, joins with other clauses
 ├── (class notes)      – notes: ALTER TABLE, query performance, indexes
```

(Use the same file names as in your own repository.)
