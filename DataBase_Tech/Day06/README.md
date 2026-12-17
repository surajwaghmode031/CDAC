
# Day 6 – Database Technologies (MySQL)

## Topics Covered

1. Group Functions (Aggregate Functions)
2. Limitations of Group Functions
3. MySQL Configuration – ONLY_FULL_GROUP_BY
4. GROUP BY Clause
5. Internal Working of GROUP BY
6. GROUP BY with Multiple Columns
7. GROUP BY with WHERE Clause
8. HAVING Clause
9. WHERE vs HAVING
10. GROUP BY with ORDER BY and LIMIT
11. SELECT Query Execution Order
12. Transactions
13. ACID Properties
14. Transaction Control Language (TCL)
15. Autocommit
16. Implicit Commit
17. Transaction Management with Savepoints
18. Internal Working of Transactions
19. Row-Level Locking
20. Optimistic and Pessimistic Locking
21. Lock Wait Timeout and Deadlock
22. Transaction Isolation Levels
23. Transaction Management using JDBC
24. Important Interview Questions

---

# 1. Group Functions (Aggregate Functions)

Group functions are functions that operate on a group of rows and return a single result for each group.

- Input  : Multiple rows
- Output : Single value per group

Group functions are also called:

- Aggregate Functions
- Multi-Row Functions

They are used to perform mathematical and statistical operations on table data.

## Diagram: Single-Row Function vs Group Function

```text
        Single-Row Function
        ===================

        Input              Output

        SMITH  ──────────► smith

        ALLEN  ──────────► allen

        WARD   ──────────► ward

             LOWER(ename)

        3 rows             3 rows


          Group Function
          ==============

        Input

         800  ──────┐
                    │
        1600  ──────┼────► SUM(sal) ────► 3650
                    │
        1250  ──────┘

        3 rows                           1 row
```

## 1.1 Important Group Functions

| Function | Argument | Return Value |
|---|---|---|
| SUM() | Numeric expression | Sum of values |
| AVG() | Numeric expression | Average of values |
| MAX() | Column or expression | Maximum value |
| MIN() | Column or expression | Minimum value |
| COUNT() | Column, expression or * | Number of values or rows |
| STDDEV() | Numeric expression | Population standard deviation |
| VARIANCE() | Numeric expression | Population variance |

## Syntax

```sql
SELECT aggregate_function(column)
FROM table_name;
```

## Example 1: COUNT()

```sql
SELECT COUNT(empno) FROM emp;
```

What it does:

Counts the number of employees.

Expected output:

```text
+--------------+
| COUNT(empno) |
+--------------+
|           14 |
+--------------+
```

## Example 2: SUM()

```sql
SELECT SUM(sal) FROM emp;
```

What it does:

Calculates the total salary of all employees.

Expected output:

```text
+----------+
| SUM(sal) |
+----------+
| 29025.00 |
+----------+
```

## Example 3: AVG()

```sql
SELECT ROUND(AVG(sal), 2) AS avg_salary
FROM emp;
```

What it does:

Calculates the average salary and rounds it to two decimal places.

Expected output:

```text
+------------+
| avg_salary |
+------------+
|    2073.21 |
+------------+
```

## Example 4: MAX() and MIN()

```sql
SELECT MAX(sal), MIN(sal)
FROM emp;
```

Expected output:

```text
+----------+----------+
| MAX(sal) | MIN(sal) |
+----------+----------+
|  5000.00 |   800.00 |
+----------+----------+
```

## Example 5: Multiple Group Functions

```sql
SELECT COUNT(empno) AS total_emp,
       SUM(sal) AS total_salary,
       ROUND(AVG(sal), 2) AS avg_salary,
       MAX(sal) AS max_salary,
       MIN(sal) AS min_salary
FROM emp;
```

Expected output:

```text
+-----------+--------------+------------+------------+------------+
| total_emp | total_salary | avg_salary | max_salary | min_salary |
+-----------+--------------+------------+------------+------------+
|        14 |     29025.00 |    2073.21 |    5000.00 |     800.00 |
+-----------+--------------+------------+------------+------------+
```

---

## 1.2 Group Functions with NULL Values

Most aggregate functions ignore NULL values.

COUNT(*) counts all rows, including rows containing NULL values.

Consider the following commission values:

```text
+--------+---------+
| ename  | comm    |
+--------+---------+
| ALLEN  |  300.00 |
| WARD   |  500.00 |
| MARTIN | 1400.00 |
| TURNER |    0.00 |
| SMITH  |    NULL |
| JONES  |    NULL |
| ...    |    NULL |
+--------+---------+
```

### Diagram

```text
         Commission Column
         =================

              300  ──────┐
                         │
              500  ──────┤
                         │
             1400  ──────┼────► SUM(comm) = 2200
                         │
                0  ──────┘

             NULL  ──────X
             NULL  ──────X
             NULL  ──────X

             NULL values are ignored.
             Zero is a valid numeric value.
```

```sql
SELECT COUNT(*),
       COUNT(comm),
       SUM(comm),
       AVG(comm)
FROM emp;
```

Expected output:

```text
+----------+-------------+-----------+------------+
| COUNT(*) | COUNT(comm) | SUM(comm) | AVG(comm)  |
+----------+-------------+-----------+------------+
|       14 |           4 |   2200.00 | 550.000000 |
+----------+-------------+-----------+------------+
```

## COUNT(*) vs COUNT(column) vs COUNT(DISTINCT column)

| Function | Description |
|---|---|
| COUNT(*) | Counts all rows |
| COUNT(column) | Counts non-NULL values |
| COUNT(DISTINCT column) | Counts unique non-NULL values |

```sql
SELECT COUNT(*) AS total_rows,
       COUNT(comm) AS commission_count,
       COUNT(DISTINCT deptno) AS departments
FROM emp;
```

Expected output:

```text
+------------+------------------+-------------+
| total_rows | commission_count | departments |
+------------+------------------+-------------+
|         14 |                4 |           3 |
+------------+------------------+-------------+
```

## 1.3 Group Functions with IFNULL()

```sql
SELECT COUNT(comm),
       COUNT(IFNULL(comm, 0))
FROM emp;
```

Expected output:

```text
+-------------+------------------------+
| COUNT(comm) | COUNT(IFNULL(comm, 0)) |
+-------------+------------------------+
|           4 |                     14 |
+-------------+------------------------+
```

What it does:

- COUNT(comm) ignores NULL values.
- IFNULL(comm, 0) replaces NULL with zero.
- COUNT(IFNULL(comm, 0)) counts all 14 rows.

```sql
SELECT ROUND(AVG(comm), 2) AS avg1,
       ROUND(AVG(IFNULL(comm, 0)), 2) AS avg2
FROM emp;
```

Expected output:

```text
+--------+--------+
| avg1   | avg2   |
+--------+--------+
| 550.00 | 157.14 |
+--------+--------+
```

Calculation:

```text
AVG(comm)

    2200 / 4 = 550.00


AVG(IFNULL(comm, 0))

    2200 / 14 = 157.14
```

## 1.4 Aggregate Functions on Empty Result

(Added Important Point)

```sql
SELECT COUNT(*), SUM(sal), AVG(sal),
       MAX(sal), MIN(sal)
FROM emp
WHERE deptno = 999;
```

Expected output:

```text
+----------+----------+----------+----------+----------+
| COUNT(*) | SUM(sal) | AVG(sal) | MAX(sal) | MIN(sal) |
+----------+----------+----------+----------+----------+
|        0 |     NULL |     NULL |     NULL |     NULL |
+----------+----------+----------+----------+----------+
```

COUNT() returns zero, while SUM(), AVG(), MIN() and MAX() return NULL when no rows match.

---

# 2. Limitations of Group Functions

## 2.1 Cannot Select an Ungrouped Column with a Group Function

```sql
SELECT ename, SUM(sal)
FROM emp;
```

Result:

```text
ERROR 1140:
In aggregated query without GROUP BY,
the SELECT list contains a nonaggregated column.
```

Reason:

```text
ename       SUM(sal)
=====       ========

SMITH ─┐
ALLEN  │
WARD   ├──────► 29025
JONES  │
...   ─┘

14 names       1 result

Which employee name should MySQL display?
```

Correct query:

```sql
SELECT SUM(sal)
FROM emp;
```

Or use GROUP BY:

```sql
SELECT deptno, SUM(sal)
FROM emp
GROUP BY deptno;
```

Note:

MySQL also permits certain nonaggregated columns when they are functionally dependent on the grouped columns.

## 2.2 Single-Row Functions with Group Functions

Invalid query:

```sql
SELECT LOWER(ename), SUM(sal)
FROM emp;
```

Reason:

LOWER(ename) produces a value for every employee, whereas SUM(sal) produces one aggregate result.

However, single-row functions can be used inside or outside aggregate functions when the expression is valid.

Valid examples:

```sql
SELECT ROUND(AVG(sal), 2)
FROM emp;
```

```sql
SELECT MIN(LEAST(sal, IFNULL(comm, 0)))
FROM emp;
```

Expected output for the second query:

```text
0.00
```

Internal working:

```text
     Employee Rows
           │
           ▼
     IFNULL(comm, 0)
           │
           ▼
     LEAST(sal, comm)
           │
           ▼
     MIN(all results)
           │
           ▼
           0
```

## 2.3 Cannot Use Group Functions in WHERE Clause

Invalid:

```sql
SELECT *
FROM emp
WHERE sal = MAX(sal);
```

Result:

```text
ERROR 1111: Invalid use of group function
```

Correct using a subquery:

```sql
SELECT ename, sal
FROM emp
WHERE sal = (SELECT MAX(sal) FROM emp);
```

Expected output:

```text
+-------+---------+
| ename | sal     |
+-------+---------+
| KING  | 5000.00 |
+-------+---------+
```

## 2.4 Cannot Directly Nest Aggregate Functions

Invalid:

```sql
SELECT MAX(SUM(sal))
FROM emp
GROUP BY deptno;
```

Correct using a derived table:

```sql
SELECT MAX(total_salary)
FROM (
    SELECT SUM(sal) AS total_salary
    FROM emp
    GROUP BY deptno
) AS dept_salary;
```

Expected output:

```text
10875.00
```

---

# 3. MySQL Configuration – ONLY_FULL_GROUP_BY

ONLY_FULL_GROUP_BY is an SQL mode that prevents ambiguous aggregate queries.

It is enabled by default in modern MySQL versions.

## Check Current SQL Mode

```sql
SELECT @@sql_mode;
```

## Check Current User and Database

```sql
SELECT USER(), DATABASE();
```

## Enable ONLY_FULL_GROUP_BY for Current Session

```sql
SET SESSION sql_mode =
CONCAT_WS(',', @@SESSION.sql_mode, 'ONLY_FULL_GROUP_BY');
```

## MySQL Configuration File (Windows)

Default location may be:

```text
C:\ProgramData\MySQL\MySQL Server 8.0\my.ini
```

The sql-mode setting is available under the mysqld section.

```ini
[mysqld]
sql-mode="ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ENGINE_SUBSTITUTION"
```

Restart the MySQL service after changing the configuration.

Important:

- Preserve other required SQL modes when editing my.ini.
- Do not disable ONLY_FULL_GROUP_BY merely to execute an invalid query.
- It helps prevent ambiguous and unreliable results.

---

# 4. GROUP BY Clause

GROUP BY is used to combine rows having the same values into groups.

Aggregate functions can then perform calculations on each group separately.

It is mainly used for:

- Data analysis
- Report generation
- Statistical calculations
- Department-wise reports
- Job-wise reports
- Generating charts and dashboards

## Syntax

```sql
SELECT column_name, aggregate_function(column_name)
FROM table_name
GROUP BY column_name;
```

## Example: Department-Wise Employee Count

```sql
SELECT deptno, COUNT(empno) AS total_emp
FROM emp
GROUP BY deptno
ORDER BY deptno;
```

## Diagram: GROUP BY Working

```text
                   EMP TABLE
                   =========

             +--------+--------+
             | ename  | deptno |
             +--------+--------+
             | SMITH  |   20   |
             | ALLEN  |   30   |
             | WARD   |   30   |
             | JONES  |   20   |
             | MARTIN |   30   |
             | BLAKE  |   30   |
             | CLARK  |   10   |
             | SCOTT  |   20   |
             | KING   |   10   |
             | TURNER |   30   |
             | ADAMS  |   20   |
             | JAMES  |   30   |
             | FORD   |   20   |
             | MILLER |   10   |
             +--------+--------+
                       │
                       ▼
                GROUP BY deptno
                       │
         ┌─────────────┼─────────────┐
         ▼             ▼             ▼

    +----------+  +----------+  +----------+
    | DEPT 10  |  | DEPT 20  |  | DEPT 30  |
    +----------+  +----------+  +----------+
    | CLARK    |  | SMITH    |  | ALLEN    |
    | KING     |  | JONES    |  | WARD     |
    | MILLER   |  | SCOTT    |  | MARTIN   |
    |          |  | ADAMS    |  | BLAKE    |
    |          |  | FORD     |  | TURNER   |
    |          |  |          |  | JAMES    |
    +----------+  +----------+  +----------+
         │             │             │
         ▼             ▼             ▼
      COUNT()       COUNT()       COUNT()
         │             │             │
         ▼             ▼             ▼
         3             5             6
         │             │             │
         └─────────────┼─────────────┘
                       ▼
                 FINAL RESULT

              +--------+-----------+
              | deptno | total_emp |
              +--------+-----------+
              |   10   |     3     |
              |   20   |     5     |
              |   30   |     6     |
              +--------+-----------+

                14 rows → 3 rows
```

## Example: Job-Wise Average Salary

```sql
SELECT job, ROUND(AVG(sal), 2) AS avg_salary
FROM emp
GROUP BY job
ORDER BY job;
```

Expected output:

```text
+-----------+------------+
| job       | avg_salary |
+-----------+------------+
| ANALYST   |    3000.00 |
| CLERK     |    1037.50 |
| MANAGER   |    2758.33 |
| PRESIDENT |    5000.00 |
| SALESMAN  |    1400.00 |
+-----------+------------+
```

## Example: Department-Wise Salary

```sql
SELECT deptno, SUM(sal) AS total_salary
FROM emp
GROUP BY deptno
ORDER BY deptno;
```

Expected output:

```text
+--------+--------------+
| deptno | total_salary |
+--------+--------------+
|     10 |      8750.00 |
|     20 |     10875.00 |
|     30 |      9400.00 |
+--------+--------------+
```

## Important Rules

1. A column used in GROUP BY may or may not appear in SELECT.

Valid:

```sql
SELECT COUNT(empno)
FROM emp
GROUP BY deptno;
```

2. A nonaggregated column in SELECT should normally be present in GROUP BY, unless MySQL can establish functional dependence or another permitted exception.

3. Multiple aggregate functions can be used in one query.

4. GROUP BY does not guarantee sorted output.

5. NULL grouping values are placed in the same group.

6. Use ORDER BY when a specific output order is required.

---

# 5. Internal Working of GROUP BY

When a GROUP BY query is executed, MySQL processes the rows and calculates the aggregate result for each group.

## Diagram: Client-Server Architecture

```text
+----------------------+
|        CLIENT        |
| MySQL CLI / Java App |
+----------------------+
           │
           │ SQL Query
           ▼
+--------------------------------+
|         MySQL SERVER           |
|                                |
|  +--------------------------+  |
|  | Parser and Optimizer     |  |
|  +--------------------------+  |
|               │                |
|               ▼                |
|  +--------------------------+  |
|  | Query Execution Engine   |  |
|  +--------------------------+  |
|               │                |
|               ▼                |
|  +--------------------------+  |
|  | Storage Engine (InnoDB)  |  |
|  +--------------------------+  |
|               │                |
|               ▼                |
|  +--------------------------+  |
|  | Buffer Pool / RAM        |  |
|  +--------------------------+  |
+---------------┬----------------+
                │
                ▼
       +-----------------+
       | Database Files  |
       |      Disk       |
       +-----------------+
```

## GROUP BY Processing

```text
      Receive SQL Query
              │
              ▼
      Parse and Optimize
              │
              ▼
      Read Required Rows
      (Buffer Pool / Disk)
              │
              ▼
      Apply WHERE Filter
              │
              ▼
      Group Matching Rows
              │
              ▼
      Perform Aggregation
      SUM / AVG / COUNT
              │
              ▼
      Apply HAVING Filter
              │
              ▼
      ORDER BY and LIMIT
              │
              ▼
      Return Result to Client
```

MySQL may use indexes, sorting or internal temporary tables for grouping, depending on the execution plan.

It does not necessarily sort every GROUP BY query or load the complete table into RAM.

## Check Execution Plan

(Added Important Point)

```sql
EXPLAIN
SELECT deptno, SUM(sal)
FROM emp
GROUP BY deptno;
```

EXPLAIN helps understand how MySQL accesses and processes table data.

## GROUP BY for Data Visualization

```text
Employee Count by Department

Dept 10 | ███       3

Dept 20 | █████     5

Dept 30 | ██████    6

          1 2 3 4 5 6
          Employee Count
```

Grouping by one column is useful for single-dimension reports.

Grouping by multiple columns is useful for multidimensional reports.

---

# 6. GROUP BY with Multiple Columns

GROUP BY can group records based on a combination of multiple columns.

## Syntax

```sql
SELECT column1, column2, aggregate_function(column)
FROM table_name
GROUP BY column1, column2;
```

## Example

Display the number of employees for each job in each department.

```sql
SELECT deptno, job, COUNT(empno) AS total_emp
FROM emp
GROUP BY deptno, job
ORDER BY deptno, job;
```

## Diagram

```text
                   EMP TABLE
                       │
                       ▼
              GROUP BY deptno, job
                       │
       ┌───────────────┼───────────────┐
       ▼               ▼               ▼

    DEPT 10         DEPT 20         DEPT 30
       │               │               │
       ├─ CLERK (1)    ├─ ANALYST (2)  ├─ CLERK (1)
       │               │               │
       ├─ MANAGER (1)  ├─ CLERK (2)    ├─ MANAGER (1)
       │               │               │
       └─ PRESIDENT(1) └─ MANAGER (1)  └─ SALESMAN (4)


    3 combinations  3 combinations  3 combinations

                  Total = 9 groups
```

Expected output:

```text
+--------+-----------+-----------+
| deptno | job       | total_emp |
+--------+-----------+-----------+
|     10 | CLERK     |         1 |
|     10 | MANAGER   |         1 |
|     10 | PRESIDENT |         1 |
|     20 | ANALYST   |         2 |
|     20 | CLERK     |         2 |
|     20 | MANAGER   |         1 |
|     30 | CLERK     |         1 |
|     30 | MANAGER   |         1 |
|     30 | SALESMAN  |         4 |
+--------+-----------+-----------+
```

## DISTINCT vs GROUP BY

| DISTINCT | GROUP BY |
|---|---|
| Removes duplicate result rows | Combines rows into groups |
| Mainly used to get unique values | Mainly used for aggregation |
| Does not require aggregate functions | Can be used with aggregate functions |
| Does not guarantee sorting | Does not guarantee sorting |

Both queries return unique department and job combinations:

```sql
SELECT DISTINCT deptno, job
FROM emp;
```

```sql
SELECT deptno, job
FROM emp
GROUP BY deptno, job;
```

---

# 7. GROUP BY with WHERE Clause

WHERE filters individual rows before grouping.

GROUP BY groups the remaining rows and performs aggregate operations.

## Syntax

```sql
SELECT column, aggregate_function(column)
FROM table_name
WHERE condition
GROUP BY column;
```

## Example 1

Display total salary for each job, excluding department 10.

```sql
SELECT job, SUM(sal) AS total_salary
FROM emp
WHERE deptno != 10
GROUP BY job
ORDER BY job;
```

Expected output:

```text
+----------+--------------+
| job      | total_salary |
+----------+--------------+
| ANALYST  |      6000.00 |
| CLERK    |      2850.00 |
| MANAGER  |      5825.00 |
| SALESMAN |      5600.00 |
+----------+--------------+
```

## Diagram

```text
          EMP TABLE
           14 rows
              │
              ▼
      WHERE deptno != 10
              │
       ┌──────┴──────┐
       ▼             ▼
    Rejected       Selected
     3 rows         11 rows
                       │
                       ▼
                  GROUP BY job
                       │
                       ▼
                    SUM(sal)
                       │
                       ▼
                    4 groups
```

## Example 2

Calculate the total salary of employees earning at least 1500, job-wise.

```sql
SELECT job, SUM(sal) AS total_salary
FROM emp
WHERE sal >= 1500
GROUP BY job
ORDER BY job;
```

Expected output:

```text
+-----------+--------------+
| job       | total_salary |
+-----------+--------------+
| ANALYST   |      6000.00 |
| MANAGER   |      8275.00 |
| PRESIDENT |      5000.00 |
| SALESMAN  |      3100.00 |
+-----------+--------------+
```

## Example 3

```sql
SELECT job, SUM(sal) AS total_salary
FROM emp
WHERE job IN ('SALESMAN', 'ANALYST', 'MANAGER')
GROUP BY job
ORDER BY job;
```

Expected output:

```text
+----------+--------------+
| job      | total_salary |
+----------+--------------+
| ANALYST  |      6000.00 |
| MANAGER  |      8275.00 |
| SALESMAN |      5600.00 |
+----------+--------------+
```

---

# 8. HAVING Clause

HAVING is used to filter groups based on aggregate results or valid grouped expressions.

WHERE filters rows before grouping.

HAVING filters groups after grouping.

## Syntax

```sql
SELECT column, aggregate_function(column)
FROM table_name
GROUP BY column
HAVING condition;
```

## Example 1

Display jobs whose average salary is greater than 1200.

Incorrect query:

```sql
SELECT job, AVG(sal)
FROM emp
WHERE AVG(sal) > 1200
GROUP BY job;
```

Correct query:

```sql
SELECT job, ROUND(AVG(sal), 2) AS avg_salary
FROM emp
GROUP BY job
HAVING AVG(sal) > 1200
ORDER BY job;
```

Expected output:

```text
+-----------+------------+
| job       | avg_salary |
+-----------+------------+
| ANALYST   |    3000.00 |
| MANAGER   |    2758.33 |
| PRESIDENT |    5000.00 |
| SALESMAN  |    1400.00 |
+-----------+------------+
```

## Diagram

```text
                 EMP TABLE
                     │
                     ▼
                GROUP BY job
                     │
                     ▼
                  AVG(sal)
                     │
                     ▼
          +-----------+---------+
          | Job       | Average |
          +-----------+---------+
          | ANALYST   | 3000.00 |
          | CLERK     | 1037.50 |
          | MANAGER   | 2758.33 |
          | PRESIDENT | 5000.00 |
          | SALESMAN  | 1400.00 |
          +-----------+---------+
                     │
                     ▼
             HAVING AVG(sal) > 1200
                     │
          ┌──────────┴──────────┐
          ▼                     ▼

       REJECTED              SELECTED

    CLERK 1037.50       ANALYST   3000.00
                        MANAGER   2758.33
                        PRESIDENT 5000.00
                        SALESMAN  1400.00
```

## Example 2

Display departments having more than four employees.

```sql
SELECT deptno, COUNT(*) AS total_emp
FROM emp
GROUP BY deptno
HAVING COUNT(*) > 4
ORDER BY deptno;
```

Expected output:

```text
+--------+-----------+
| deptno | total_emp |
+--------+-----------+
|     20 |         5 |
|     30 |         6 |
+--------+-----------+
```

## 8.1 HAVING with Column Alias

(Added Important Point)

MySQL allows SELECT aliases in HAVING.

```sql
SELECT deptno, SUM(sal) AS total_salary
FROM emp
GROUP BY deptno
HAVING total_salary > 9000
ORDER BY deptno;
```

Expected output:

```text
+--------+--------------+
| deptno | total_salary |
+--------+--------------+
|     20 |     10875.00 |
|     30 |      9400.00 |
+--------+--------------+
```

## 8.2 HAVING Without GROUP BY

(Added Important Point)

HAVING can also be used without an explicit GROUP BY.

In an aggregate query, all matching rows are treated as one group.

```sql
SELECT COUNT(*) AS total_emp
FROM emp
HAVING COUNT(*) > 10;
```

Expected output:

```text
+-----------+
| total_emp |
+-----------+
|        14 |
+-----------+
```

---

# 9. WHERE vs HAVING

| WHERE | HAVING |
|---|---|
| Filters individual rows | Filters groups or aggregate results |
| Executed before grouping | Executed after grouping |
| Cannot directly use aggregate functions | Can use aggregate functions |
| Can be used with SELECT, UPDATE and DELETE | Used with SELECT |
| Normally cannot use SELECT aliases | MySQL permits SELECT aliases |
| Reduces rows before aggregation | Reduces groups after aggregation |

## Example: WHERE and HAVING Together

Display departments having more than two employees earning at least 1500.

```sql
SELECT deptno, COUNT(*) AS total_emp
FROM emp
WHERE sal >= 1500
GROUP BY deptno
HAVING COUNT(*) > 2
ORDER BY deptno;
```

Expected output:

```text
+--------+-----------+
| deptno | total_emp |
+--------+-----------+
|     20 |         3 |
|     30 |         3 |
+--------+-----------+
```

## Diagram

```text
           EMP TABLE
            14 rows
               │
               ▼
        WHERE sal >= 1500
               │
             8 rows
               │
               ▼
         GROUP BY deptno
               │
      ┌────────┼────────┐
      ▼        ▼        ▼

    Dept 10  Dept 20  Dept 30
     2 emp    3 emp    3 emp
      │        │        │
      └────────┼────────┘
               ▼
       HAVING COUNT(*) > 2
               │
      ┌────────┴────────┐
      ▼                 ▼

    Dept 20           Dept 30
     3 emp             3 emp
```

Important:

When a condition can be applied to individual rows, prefer WHERE instead of HAVING.

This can reduce the number of rows processed during grouping.

---

# 10. GROUP BY with ORDER BY and LIMIT

GROUP BY creates groups.

ORDER BY sorts the grouped result.

LIMIT restricts the number of result rows.

## Example 1: Job-Wise Average Salary in Descending Order

```sql
SELECT job, ROUND(AVG(sal), 2) AS avg_salary
FROM emp
GROUP BY job
ORDER BY avg_salary DESC;
```

Expected output:

```text
+-----------+------------+
| job       | avg_salary |
+-----------+------------+
| PRESIDENT |    5000.00 |
| ANALYST   |    3000.00 |
| MANAGER   |    2758.33 |
| SALESMAN  |    1400.00 |
| CLERK     |    1037.50 |
+-----------+------------+
```

Other valid ways of sorting:

```sql
ORDER BY AVG(sal) DESC;
```

```sql
ORDER BY 2 DESC;
```

```sql
ORDER BY avg_salary DESC;
```

The last example assumes avg_salary is defined as an alias in SELECT.

## Example 2: Department Spending Maximum on Salaries

```sql
SELECT deptno, SUM(sal) AS total_salary
FROM emp
GROUP BY deptno
ORDER BY total_salary DESC, deptno
LIMIT 1;
```

Expected output:

```text
+--------+--------------+
| deptno | total_salary |
+--------+--------------+
|     20 |     10875.00 |
+--------+--------------+
```

## Example 3: Department Spending Second-Lowest on Total Income

Total income = Salary + Commission

```sql
SELECT deptno,
       SUM(sal + IFNULL(comm, 0)) AS total_income
FROM emp
GROUP BY deptno
ORDER BY total_income ASC, deptno
LIMIT 1, 1;
```

Expected output:

```text
+--------+--------------+
| deptno | total_income |
+--------+--------------+
|     20 |     10875.00 |
+--------+--------------+
```

Internal working:

```text
       GROUP BY deptno
              │
              ▼
       Calculate Total Income
              │
              ▼
       ORDER BY total_income ASC

       +--------+--------------+
       | deptno | total_income |
       +--------+--------------+
       |   10   |      8750.00 |  ← Skip
       |   20   |     10875.00 |  ← Select
       |   30   |     11600.00 |
       +--------+--------------+
              │
              ▼
          LIMIT 1, 1
```

Note:

LIMIT 1, 1 returns the second row, not necessarily the second distinct value when ties exist.

## 10.1 GROUP BY WITH ROLLUP

(Added Important Point)

WITH ROLLUP generates additional summary rows.

```sql
SELECT deptno, SUM(sal) AS total_salary
FROM emp
GROUP BY deptno WITH ROLLUP;
```

Expected output:

```text
+--------+--------------+
| deptno | total_salary |
+--------+--------------+
|     10 |      8750.00 |
|     20 |     10875.00 |
|     30 |      9400.00 |
|   NULL |     29025.00 |
+--------+--------------+
```

The last row represents the grand total.

GROUPING(deptno) can distinguish a generated rollup NULL from an actual NULL grouping value.

---

# 11. SELECT Query Execution Order

## Syntax Order (Writing Order)

```sql
SELECT column, aggregate_function(column)
FROM table_name
WHERE condition
GROUP BY column
HAVING condition
ORDER BY column
LIMIT offset, count;
```

## Logical Execution Order

```text
      +----------------------+
      | 1. FROM / JOIN       |
      | Identify source rows |
      +----------------------+
                 │
                 ▼
      +----------------------+
      | 2. WHERE             |
      | Filter rows          |
      +----------------------+
                 │
                 ▼
      +----------------------+
      | 3. GROUP BY          |
      | Create groups        |
      +----------------------+
                 │
                 ▼
      +----------------------+
      | 4. HAVING            |
      | Filter groups        |
      +----------------------+
                 │
                 ▼
      +----------------------+
      | 5. SELECT            |
      | Select expressions   |
      +----------------------+
                 │
                 ▼
      +----------------------+
      | 6. DISTINCT          |
      | Remove duplicates    |
      +----------------------+
                 │
                 ▼
      +----------------------+
      | 7. ORDER BY          |
      | Sort result          |
      +----------------------+
                 │
                 ▼
      +----------------------+
      | 8. LIMIT             |
      | Restrict result rows |
      +----------------------+
```

This is the logical processing order.

The actual physical execution plan may be different because MySQL optimizes the query.

## Example

```sql
SELECT deptno, SUM(sal) AS total_salary
FROM emp
WHERE sal >= 1000
GROUP BY deptno
HAVING SUM(sal) > 8000
ORDER BY total_salary DESC
LIMIT 1;
```

Expected output:

```text
+--------+--------------+
| deptno | total_salary |
+--------+--------------+
|     20 |     10075.00 |
+--------+--------------+
```

---

# 12. Transactions

A transaction is a set of one or more database operations executed as a single logical unit of work.

A transaction can contain INSERT, UPDATE, DELETE and SELECT statements.

The main purpose of a transaction is to maintain data integrity and consistency.

## Real-Life Example: Banking System

Transfer Rs. 5000 from Account A to Account B.

```text
           BEFORE TRANSACTION

      +-----------+    +-----------+
      | Account A |    | Account B |
      |   50000   |    |    500    |
      +-----------+    +-----------+
            │                ▲
            │                │
            └── Rs. 5000 ────┘


           AFTER TRANSACTION

      +-----------+    +-----------+
      | Account A |    | Account B |
      |   45000   |    |   5500    |
      +-----------+    +-----------+

      Total Before = 50500

      Total After  = 50500
```

SQL operations:

```sql
UPDATE accounts
SET balance = balance - 5000
WHERE accid = 1;

UPDATE accounts
SET balance = balance + 5000
WHERE accid = 2;
```

Problem:

If the first operation succeeds but the second operation fails, money is deducted from Account A but not credited to Account B.

A transaction allows both operations to be committed together or rolled back together.

---

# 13. ACID Properties

A reliable database transaction follows ACID properties.

```text
                 TRANSACTION
                      │
                      ▼
        +---------------------------+
        |           ACID            |
        +---------------------------+
                      │
       ┌────────┬─────┴─────┬────────┐
       ▼        ▼           ▼        ▼

   Atomicity Consistency Isolation Durability

   All or    Valid DB    Concurrent Committed
   nothing   state       operations data saved
```

## 13.1 Atomicity

Atomicity means all or nothing.

All operations of a transaction must be committed together, or the transaction must be rolled back.

Example:

```text
       Debit Account A
              │
           Success
              │
              ▼
       Credit Account B
              │
       ┌──────┴──────┐
       ▼             ▼
    Success        Failure
       │             │
       ▼             ▼
     COMMIT       ROLLBACK
```

Important:

MySQL does not automatically roll back the entire transaction for every SQL error.

The application should explicitly roll back the transaction when an operation fails.

## 13.2 Consistency

A transaction should move the database from one valid state to another valid state.

Example:

```text
Before Transfer:

A = 50000
B =   500

Total = 50500


After Transfer:

A = 45000
B =  5500

Total = 50500
```

Database constraints and correct application logic help maintain consistency.

## 13.3 Isolation

Multiple transactions can execute concurrently without exposing inappropriate intermediate states to each other.

Example:

```text
       Transaction T1           Transaction T2

       UPDATE Account A         SELECT Account A
              │                        │
              ▼                        ▼
       Uncommitted value        Visible value depends
                                on isolation level
              │
              ▼
            COMMIT
```

The exact visibility of changes depends on the transaction isolation level.

## 13.4 Durability

Once a transaction is successfully committed, its changes must survive a system failure under the database's durability guarantees.

```text
        Transaction
             │
             ▼
           COMMIT
             │
             ▼
       Durable Storage
             │
             ▼
        System Crash
             │
             ▼
       Database Recovery
             │
             ▼
       Committed Changes
          Preserved
```

---

# 14. Transaction Control Language (TCL)

TCL commands are used to manage transactions.

| Command | Description |
|---|---|
| START TRANSACTION | Starts a transaction |
| COMMIT | Permanently accepts transaction changes |
| ROLLBACK | Discards uncommitted changes |
| SAVEPOINT | Creates a rollback point |
| ROLLBACK TO SAVEPOINT | Rolls back to a specified savepoint |
| RELEASE SAVEPOINT | Removes a savepoint |
| SET TRANSACTION | Configures transaction characteristics |

## 14.1 Create Sample Accounts Table

Run this setup once in a practice database.

```sql
CREATE TABLE accounts (
    accid INT PRIMARY KEY,
    type VARCHAR(20),
    balance DECIMAL(10,2)
) ENGINE = InnoDB;

INSERT INTO accounts VALUES
(1, 'Saving', 50000),
(2, 'Saving', 500);
```

```sql
SELECT * FROM accounts;
```

Expected output:

```text
+-------+--------+----------+
| accid | type   | balance  |
+-------+--------+----------+
|     1 | Saving | 50000.00 |
|     2 | Saving |   500.00 |
+-------+--------+----------+
```

## 14.2 START TRANSACTION

Starts an explicit transaction.

```sql
START TRANSACTION;
```

Changes remain uncommitted until the transaction is completed.

## 14.3 COMMIT

COMMIT permanently accepts the changes made during the transaction.

```sql
START TRANSACTION;

UPDATE accounts
SET balance = balance - 5000
WHERE accid = 1;

UPDATE accounts
SET balance = balance + 5000
WHERE accid = 2;

COMMIT;
```

```sql
SELECT * FROM accounts;
```

Expected output:

```text
+-------+--------+----------+
| accid | type   | balance  |
+-------+--------+----------+
|     1 | Saving | 45000.00 |
|     2 | Saving |  5500.00 |
+-------+--------+----------+
```

## 14.4 ROLLBACK

ROLLBACK discards uncommitted changes.

Continue from the previous committed balances.

```sql
START TRANSACTION;

UPDATE accounts
SET balance = balance - 2000
WHERE accid = 1;

UPDATE accounts
SET balance = balance + 2000
WHERE accid = 2;

SELECT * FROM accounts;
```

Output before rollback in the same session:

```text
+-------+--------+----------+
| accid | type   | balance  |
+-------+--------+----------+
|     1 | Saving | 43000.00 |
|     2 | Saving |  7500.00 |
+-------+--------+----------+
```

```sql
ROLLBACK;

SELECT * FROM accounts;
```

Output after rollback:

```text
+-------+--------+----------+
| accid | type   | balance  |
+-------+--------+----------+
|     1 | Saving | 45000.00 |
|     2 | Saving |  5500.00 |
+-------+--------+----------+
```

## Transaction Flowchart

```text
        +-------------------+
        | START TRANSACTION |
        +-------------------+
                  │
                  ▼
        +-------------------+
        | Execute SQL       |
        | Operations        |
        +-------------------+
                  │
                  ▼
          /---------------\
         / All operations  \
         \   successful?   /
          \---------------/
             │         │
           YES         NO
             │         │
             ▼         ▼
        +--------+  +----------+
        | COMMIT |  | ROLLBACK |
        +--------+  +----------+
             │         │
             ▼         ▼
         Changes     Changes
         Accepted    Discarded
             │         │
             └────┬────┘
                  ▼
          Transaction Ends
```

Important:

- COMMIT WORK and COMMIT are equivalent.
- ROLLBACK WORK and ROLLBACK are equivalent.
- WORK is an optional keyword.
- Committed changes cannot be undone using a normal ROLLBACK.
- Transactions require a transactional storage engine such as InnoDB.

---

# 15. Autocommit

By default, MySQL has autocommit enabled.

```sql
SELECT @@autocommit;
```

Expected output:

```text
+--------------+
| @@autocommit |
+--------------+
|            1 |
+--------------+
```

## 15.1 Autocommit = 1

Each successful standalone DML statement is automatically committed.

```text
        AUTOCOMMIT = 1

    UPDATE statement 1
             │
             ▼
       Automatic COMMIT

    UPDATE statement 2
             │
             ▼
       Automatic COMMIT

    DELETE statement 3
             │
             ▼
       Automatic COMMIT
```

An explicit START TRANSACTION allows multiple statements to execute within one transaction even when autocommit is enabled.

## 15.2 Autocommit = 0

```sql
SET autocommit = 0;
```

Changes to transactional tables must be committed explicitly.

```text
        AUTOCOMMIT = 0

       Transaction Begins
               │
               ▼
          UPDATE 1
               │
               ▼
          UPDATE 2
               │
               ▼
          DELETE 3
               │
               ▼
       COMMIT / ROLLBACK
               │
               ▼
       Next Transaction
```

Example:

```sql
SET autocommit = 0;

UPDATE accounts
SET balance = balance + 1000
WHERE accid = 1;

ROLLBACK;
```

The update is discarded.

Enable autocommit again:

```sql
SET autocommit = 1;
```

Important:

Changing autocommit from 0 to 1 implicitly commits an active transaction.

## 15.3 Session-Level and Global-Level Settings

Session level:

```sql
SET SESSION autocommit = 0;
```

- Applies to the current connection only.
- Other connections are unaffected.

Global level:

```sql
SET GLOBAL autocommit = 0;
```

- Requires appropriate administrative privileges.
- Changes the default for new connections.
- Existing sessions retain their session setting.

Check settings:

```sql
SELECT @@SESSION.autocommit;
SELECT @@GLOBAL.autocommit;
```

---

# 16. Implicit Commit

Some SQL statements automatically commit the current transaction.

This is called an implicit commit.

Common examples in MySQL:

- CREATE TABLE
- ALTER TABLE
- DROP TABLE
- TRUNCATE TABLE
- RENAME TABLE
- START TRANSACTION when a transaction is already active

## Example

```sql
START TRANSACTION;

UPDATE accounts
SET balance = balance + 1000
WHERE accid = 1;

CREATE TABLE tx_demo (
    id INT
);

ROLLBACK;
```

## Diagram

```text
       START TRANSACTION
               │
               ▼
        UPDATE accounts
               │
        Uncommitted Change
               │
               ▼
         CREATE TABLE
               │
               ▼
         Implicit COMMIT
               │
               ▼
          Change Saved
               │
               ▼
            ROLLBACK
               │
               ▼
       Cannot undo the
       committed UPDATE
```

Important:

Most DDL statements cause an implicit commit.

There are exceptions, such as CREATE TEMPORARY TABLE and DROP TEMPORARY TABLE.

However, these temporary-table DDL operations themselves are not rolled back.

## DELETE vs TRUNCATE vs DROP

| DELETE | TRUNCATE | DROP |
|---|---|---|
| DML command | DDL command | DDL command |
| Removes selected or all rows | Removes all rows | Removes entire table |
| Supports WHERE | Does not support WHERE | Does not support WHERE |
| Can be rolled back before commit with InnoDB | Cannot be undone using normal ROLLBACK | Cannot be undone using normal ROLLBACK |
| Table structure remains | Table structure remains | Table structure removed |

## Connection Failure

If a connection closes with an active uncommitted InnoDB transaction, MySQL rolls it back.

During crash recovery, incomplete transactions are normally rolled back.

Committed transactions are recovered according to durability guarantees.

---

# 17. Transaction Management with Savepoints

A savepoint is a named rollback point created inside a transaction.

It allows partial rollback without cancelling the complete transaction.

## Syntax

```sql
SAVEPOINT savepoint_name;
```

```sql
ROLLBACK TO SAVEPOINT savepoint_name;
```

```sql
RELEASE SAVEPOINT savepoint_name;
```

## Diagram: Savepoint Working

```text
       START TRANSACTION
                │
                ▼
             DML 1     ✓
                │
             DML 2     ✓
                │
                ▼
          SAVEPOINT S1 ◄───────────┐
                │                  │
             DML 3     X           │
                │                  │
             DML 4     X           │
                │                  │
                ▼                  │
          SAVEPOINT S2             │
                │                  │
             DML 5     X           │
                │                  │
             DML 6     X           │
                │                  │
                ▼                  │
          ROLLBACK TO S1 ──────────┘
                │
                ▼
             DML 7     ✓
                │
             DML 8     ✓
                │
                ▼
              COMMIT
                │
                ▼
        Changes Permanently Saved

        Retained  : DML 1, 2, 7, 8
        Discarded : DML 3, 4, 5, 6
```

## Example

Assume initial balances:

```text
Account 1 = 45000
Account 2 =  5500
```

```sql
START TRANSACTION;

UPDATE accounts
SET balance = balance - 1000
WHERE accid = 1;

UPDATE accounts
SET balance = balance + 1000
WHERE accid = 2;

SAVEPOINT s1;

UPDATE accounts
SET balance = balance - 2000
WHERE accid = 1;

UPDATE accounts
SET balance = balance + 2000
WHERE accid = 2;

SAVEPOINT s2;

SELECT * FROM accounts;
```

Expected output:

```text
+-------+----------+
| accid | balance  |
+-------+----------+
|     1 | 42000.00 |
|     2 |  8500.00 |
+-------+----------+
```

Rollback to s1:

```sql
ROLLBACK TO SAVEPOINT s1;

SELECT accid, balance
FROM accounts;
```

Expected output:

```text
+-------+----------+
| accid | balance  |
+-------+----------+
|     1 | 44000.00 |
|     2 |  6500.00 |
+-------+----------+
```

```sql
COMMIT;
```

## Savepoint Rules

- A savepoint exists only within the current transaction.
- ROLLBACK TO SAVEPOINT does not end the transaction.
- COMMIT commits all remaining transaction changes.
- COMMIT and full ROLLBACK remove all savepoints.
- Rolling back to an earlier savepoint removes later savepoints.
- RELEASE SAVEPOINT removes the named savepoint without undoing changes.
- A savepoint is not a permanent database backup.
- Savepoints do not necessarily release all locks acquired after them.

---

# 18. Internal Working of Transactions

InnoDB manages transactions using:

1. Buffer Pool
2. Undo Log
3. Redo Log
4. Transaction Locks
5. MVCC (Multi-Version Concurrency Control)

## Internal Architecture

```text
          +-----------------------+
          |      CLIENT           |
          |    SQL / JDBC         |
          +-----------------------+
                      │
                      ▼
          +-----------------------+
          |     MySQL SERVER      |
          +-----------------------+
                      │
                      ▼
          +-----------------------+
          |  InnoDB Transaction   |
          |       Manager         |
          +-----------------------+
                      │
        ┌─────────────┼─────────────┐
        ▼             ▼             ▼

   +----------+  +----------+  +----------+
   | Undo Log |  |  Buffer  |  | Redo Log |
   |          |  |   Pool   |  |          |
   | Previous |  | Modified |  | Recovery |
   | Versions |  |  Pages   |  | Records  |
   +----------+  +----------+  +----------+
        │             │             │
        ▼             ▼             ▼
    Rollback       Database       Crash
    and MVCC        Files        Recovery
```

## Undo Log

Stores information required to undo changes and reconstruct earlier row versions.

Used for:

- Transaction rollback
- Consistent reads
- MVCC

## Redo Log

Records information required to recover changes after a crash.

Used for:

- Crash recovery
- Durability

## Buffer Pool

An area of memory used by InnoDB to cache table and index pages.

Modified pages can remain in memory and be written to database files later.

## MVCC

MVCC stands for Multi-Version Concurrency Control.

It allows consistent reads using appropriate row versions while other transactions modify data.

```text
        Original Row Version

        balance = 45000
                │
                ▼
       Transaction T1 UPDATE
                │
                ▼
        New Row Version

        balance = 44000
                │
                └────► Undo Information
                        Previous Version
                        balance = 45000
```

Note:

The temporary-table explanation used in the lecture is a conceptual simplification.

InnoDB does not create a separate temporary copy of the complete table for every transaction.

## Transaction States

(Added Important Point)

```text
                ACTIVE
                   │
          ┌────────┴────────┐
          ▼                 ▼

  PARTIALLY COMMITTED     FAILED
          │                 │
          │ Failure         │
          ├────────────────►│
          │                 ▼
          ▼              ABORTED
      COMMITTED             │
          │                 │
          └────────┬────────┘
                   ▼
               TERMINATED
```

| State | Description |
|---|---|
| Active | Transaction is executing |
| Partially Committed | Final operation has executed, but commit is not yet complete |
| Committed | Transaction completed successfully |
| Failed | Transaction cannot continue normally |
| Aborted | Transaction changes have been rolled back |
| Terminated | Transaction has finished |

---

# 19. Row-Level Locking

Locking is used to control concurrent access to database records.

When an InnoDB transaction updates or deletes a row, MySQL automatically acquires the required locks.

Other transactions attempting conflicting modifications must wait until the lock is released or an error occurs.

## Diagram

```text
       TRANSACTION T1             TRANSACTION T2
       ==============             ==============

       START TRANSACTION          START TRANSACTION
               │                          │
               ▼                          │
       UPDATE Account 1                   │
               │                          │
               ▼                          ▼
        +-------------+           UPDATE Account 1
        | Account 1   |                   │
        |   LOCKED    |◄──────────────────┘
        +-------------+                   │
               │                          ▼
               │                       WAITING
               │                          │
               ▼                          │
             COMMIT                       │
               │                          │
               ▼                          │
         LOCK RELEASED ──────────────────►│
                                          ▼
                                   Acquire Lock
                                          │
                                          ▼
                                   Execute UPDATE
                                          │
                                          ▼
                                        COMMIT
```

## Practical Example: Two MySQL Sessions

Open two MySQL command-line windows.

Use the same database in both sessions.

### Session 1

```sql
START TRANSACTION;

UPDATE accounts
SET balance = balance + 1000
WHERE accid = 1;
```

Do not commit yet.

### Session 2

```sql
START TRANSACTION;

UPDATE accounts
SET balance = balance + 500
WHERE accid = 1;
```

Session 2 waits because Session 1 holds a conflicting lock.

### Session 1

```sql
COMMIT;
```

The lock is released.

Session 2 can now continue if its lock wait has not timed out.

### Session 2

```sql
COMMIT;
```

## Important Points

- Locks are normally released after COMMIT or ROLLBACK.
- Other sessions can usually read a committed row version using normal SELECT.
- Conflicting UPDATE, DELETE and locking reads may wait.
- Other nonconflicting rows can generally be modified.
- Indexes affect the number and range of records locked.
- InnoDB can also acquire gap and next-key locks.

## Shared Lock vs Exclusive Lock

(Added Important Point)

| Shared Lock (S) | Exclusive Lock (X) |
|---|---|
| Used for locking reads | Used for modifications |
| Multiple compatible shared locks are allowed | Conflicting locks are blocked |
| Prevents conflicting writes | Prevents conflicting locking reads and writes |
| SELECT ... FOR SHARE | SELECT ... FOR UPDATE, UPDATE, DELETE |

Lock compatibility on the same record:

```text
+----------------+----------+-----------+
| Requested Lock | Existing | Existing  |
|                | S Lock   | X Lock    |
+----------------+----------+-----------+
| Shared (S)     | Allowed  | Wait      |
| Exclusive (X)  | Wait     | Wait      |
+----------------+----------+-----------+
```

Normal MVCC reads do not necessarily require shared row locks.

---

# 20. Optimistic and Pessimistic Locking

## 20.1 Automatic Locking

MySQL automatically acquires required locks when UPDATE or DELETE statements are executed.

```sql
START TRANSACTION;

UPDATE accounts
SET balance = balance + 100
WHERE accid = 1;

COMMIT;
```

The lecture refers to this automatic locking as optimistic locking.

Technically, automatic InnoDB write locking is a form of database locking, not true application-level optimistic locking.

## 20.2 Pessimistic Locking

Pessimistic locking assumes that concurrent modification conflicts may occur.

A record is locked before performing the required operation.

## Syntax

```sql
SELECT *
FROM table_name
WHERE condition
FOR UPDATE;
```

## Example

```sql
START TRANSACTION;

SELECT *
FROM accounts
WHERE accid = 1
FOR UPDATE;

UPDATE accounts
SET balance = balance - 1000
WHERE accid = 1;

COMMIT;
```

## Diagram

```text
         TRANSACTION T1

       START TRANSACTION
                │
                ▼
       SELECT ... FOR UPDATE
                │
                ▼
          ACQUIRE LOCK
                │
                ▼
        Read Current Data
                │
                ▼
         Perform UPDATE
                │
                ▼
              COMMIT
                │
                ▼
           RELEASE LOCK
```

## 20.3 True Optimistic Locking

(Added Important Point)

Optimistic locking assumes conflicts are uncommon.

It does not acquire a long-lived exclusive lock during the initial read.

A version number is checked when updating the record.

Example:

```sql
ALTER TABLE accounts
ADD COLUMN version INT NOT NULL DEFAULT 0;
```

```sql
SELECT accid, balance, version
FROM accounts
WHERE accid = 1;
```

Assume the returned version is 0.

```sql
UPDATE accounts
SET balance = balance + 1000,
    version = version + 1
WHERE accid = 1
AND version = 0;
```

Check affected rows:

```sql
SELECT ROW_COUNT();
```

- 1 means update successful.
- 0 means the expected row/version was not found.
- If another transaction modified the version, reload the record and retry when appropriate.

## Diagram

```text
      TRANSACTION T1             TRANSACTION T2

      Read Account 1             Read Account 1
      Version = 0                Version = 0
             │                          │
             ▼                          │
      UPDATE WHERE                      │
      version = 0                       │
             │                          │
             ▼                          │
      Update Successful                 │
      Version = 1                       │
             │                          ▼
             │                   UPDATE WHERE
             │                   version = 0
             │                          │
             │                          ▼
             │                   Version Mismatch
             │                   0 Rows Updated
             │                          │
             │                          ▼
             │                   Reload / Retry
```

## Optimistic vs Pessimistic Locking

| Optimistic Locking | Pessimistic Locking |
|---|---|
| Assumes conflicts are uncommon | Assumes conflicts may occur |
| Uses version checking | Acquires locks before modification |
| Detects conflicts during update | Prevents conflicting access using locks |
| May require retries | May require waiting |
| Suitable for low contention | Useful when concurrent conflicts are frequent |
| JPA @Version | JPA PESSIMISTIC_WRITE |

---

# 21. Lock Wait Timeout and Deadlock

## 21.1 Lock Wait Timeout

If a transaction waits too long for a lock, MySQL may return a lock wait timeout error.

```text
ERROR 1205 (HY000):
Lock wait timeout exceeded;
try restarting transaction
```

Check timeout:

```sql
SELECT @@innodb_lock_wait_timeout;
```

Set timeout for current session:

```sql
SET SESSION innodb_lock_wait_timeout = 10;
```

By default, an InnoDB lock wait timeout normally rolls back the failed statement, not necessarily the complete transaction.

The application should handle the error and roll back or retry appropriately.

## 21.2 Deadlock

(Added Important Point)

A deadlock occurs when two or more transactions wait for locks held by each other.

## Diagram

```text
        TRANSACTION T1          TRANSACTION T2
        ==============          ==============

        Locks Account 1         Locks Account 2
               │                       │
               ▼                       ▼
        Wants Account 2         Wants Account 1
               │                       │
               │                       │
               └─────────┐   ┌─────────┘
                         ▼   ▼

                     DEADLOCK

             T1 waits for T2
             T2 waits for T1
```

MySQL generally detects the deadlock and rolls back one transaction to allow the other to proceed.

```text
ERROR 1213 (40001):
Deadlock found when trying to get lock;
try restarting transaction
```

## How to Reduce Deadlocks

- Keep transactions short.
- Access records in a consistent order.
- Use suitable indexes.
- Avoid unnecessary locks.
- Retry transactions when appropriate.

Check recent InnoDB deadlock information:

```sql
SHOW ENGINE INNODB STATUS;
```

---

# 22. Transaction Isolation Levels

(Added Important Point)

Transaction isolation levels determine how transactions observe changes made by other concurrent transactions.

MySQL InnoDB supports four standard isolation levels.

## 22.1 Concurrency Problems

### Dirty Read

Reading data modified by another transaction that has not yet committed.

```text
       T1                          T2

       UPDATE balance = 5000
                                   READ balance = 5000
       ROLLBACK

       T2 has read a value
       that was never committed.
```

### Non-Repeatable Read

Reading the same row twice within a transaction and receiving different committed values.

```text
       T1                          T2

       READ balance = 5000

                                   UPDATE balance = 6000
                                   COMMIT

       READ balance = 6000
```

### Phantom Read

Executing the same range query twice and seeing additional or missing matching rows.

```text
       T1                          T2

       SELECT sal > 3000
       Result: 1 row

                                   INSERT matching row
                                   COMMIT

       SELECT sal > 3000
       Result: 2 rows
```

## 22.2 Isolation Levels Comparison

Standard SQL minimum guarantees:

| Isolation Level | Dirty Read | Non-Repeatable Read | Phantom Read |
|---|---|---|---|
| READ UNCOMMITTED | Possible | Possible | Possible |
| READ COMMITTED | Prevented | Possible | Possible |
| REPEATABLE READ | Prevented | Prevented | Possible in SQL standard |
| SERIALIZABLE | Prevented | Prevented | Prevented |

InnoDB's REPEATABLE READ provides stronger protection than the SQL standard in common cases through consistent snapshots and next-key locking.

## Check Isolation Level

```sql
SELECT @@transaction_isolation;
```

Default InnoDB isolation level:

```text
REPEATABLE-READ
```

## Change Isolation Level

```sql
SET SESSION TRANSACTION ISOLATION LEVEL
READ COMMITTED;
```

Other levels:

```sql
SET SESSION TRANSACTION ISOLATION LEVEL
READ UNCOMMITTED;
```

```sql
SET SESSION TRANSACTION ISOLATION LEVEL
REPEATABLE READ;
```

```sql
SET SESSION TRANSACTION ISOLATION LEVEL
SERIALIZABLE;
```

---

# 23. Transaction Management using JDBC

JDBC provides methods to manage database transactions from a Java application.

## Architecture

```text
       +--------------------+
       |  Java Application  |
       +--------------------+
                 │
                 │ JDBC API
                 ▼
       +--------------------+
       |    JDBC Driver     |
       +--------------------+
                 │
                 │ SQL Query
                 ▼
       +--------------------+
       |    MySQL Server    |
       +--------------------+
                 │
                 ▼
       +--------------------+
       |  InnoDB Database   |
       +--------------------+
```

## SQL Commands vs JDBC Methods

| SQL Command | JDBC Method |
|---|---|
| Disable autocommit | con.setAutoCommit(false) |
| COMMIT | con.commit() |
| ROLLBACK | con.rollback() |
| SAVEPOINT | con.setSavepoint() |
| ROLLBACK TO SAVEPOINT | con.rollback(savepoint) |
| RELEASE SAVEPOINT | con.releaseSavepoint(savepoint) |
| SET TRANSACTION ISOLATION LEVEL | con.setTransactionIsolation(level) |

## Important JDBC Methods

```text
setAutoCommit(boolean)
    Argument : true or false
    Returns  : void
    Purpose  : Enable or disable automatic commit.

getAutoCommit()
    Argument : None
    Returns  : boolean
    Purpose  : Check autocommit status.

commit()
    Argument : None
    Returns  : void
    Purpose  : Commit the current transaction.

rollback()
    Argument : None
    Returns  : void
    Purpose  : Roll back the current transaction.

setSavepoint(String name)
    Argument : Savepoint name
    Returns  : Savepoint
    Purpose  : Create a named savepoint.

rollback(Savepoint sp)
    Argument : Savepoint object
    Returns  : void
    Purpose  : Roll back to the specified savepoint.

releaseSavepoint(Savepoint sp)
    Argument : Savepoint object
    Returns  : void
    Purpose  : Remove the specified savepoint.

setTransactionIsolation(int level)
    Argument : Isolation level constant
    Returns  : void
    Purpose  : Configure transaction isolation.
```

## JDBC Example: Money Transfer

Assume con is an open JDBC connection dedicated to this operation.

```java
String debit =
    "UPDATE accounts SET balance = balance - ? " +
    "WHERE accid = ? AND balance >= ?";

String credit =
    "UPDATE accounts SET balance = balance + ? " +
    "WHERE accid = ?";

BigDecimal amount = new BigDecimal("5000.00");

// Disable automatic commit
con.setAutoCommit(false);

try (PreparedStatement ps1 = con.prepareStatement(debit);
     PreparedStatement ps2 = con.prepareStatement(credit)) {

    // Deduct money from account 1
    ps1.setBigDecimal(1, amount);
    ps1.setInt(2, 1);
    ps1.setBigDecimal(3, amount);

    if (ps1.executeUpdate() != 1) {
        throw new SQLException(
            "Invalid account or insufficient balance");
    }

    // Credit money to account 2
    ps2.setBigDecimal(1, amount);
    ps2.setInt(2, 2);

    if (ps2.executeUpdate() != 1) {
        throw new SQLException(
            "Destination account not found");
    }

    // Save both operations
    con.commit();

    System.out.println("Transfer successful");

} catch (SQLException e) {

    // Discard uncommitted operations
    con.rollback();

    throw e;
}
```

Required imports:

```java
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.SQLException;
import java.math.BigDecimal;
```

The connection owner should close the connection or safely restore its original settings after the transaction is completed.

## JDBC Transaction Flowchart

```text
       Get Database Connection
                  │
                  ▼
       con.setAutoCommit(false)
                  │
                  ▼
         Execute Debit Query
                  │
                  ▼
         Execute Credit Query
                  │
                  ▼
          /---------------\
         / Both successful?\
         \                 /
          \---------------/
             │         │
           YES         NO
             │         │
             ▼         ▼
        con.commit()  con.rollback()
             │         │
             ▼         ▼
          Success    Failure
             │         │
             └────┬────┘
                  ▼
        Release JDBC Resources
```

## Spring Boot Transaction Management

(Added Important Point)

Spring provides declarative transaction management using @Transactional.

```java
@Transactional
public void transferMoney() {

    debitAccount();

    creditAccount();
}
```

Spring normally commits the transaction when the method completes successfully and rolls back for unchecked exceptions by default.

Rollback for checked exceptions can be configured:

```java
@Transactional(rollbackFor = Exception.class)
```

---

# 24. Important Interview Questions

## Q1. What is a group function?

A group function operates on multiple rows and returns one aggregate value for each group.

Examples: SUM(), AVG(), COUNT(), MAX() and MIN().

## Q2. What is the difference between single-row and group functions?

Single-row functions return one result for each input row.

Group functions return one result for each group of rows.

## Q3. What is the difference between COUNT(*) and COUNT(column)?

COUNT(*) counts all rows.

COUNT(column) counts only non-NULL values.

## Q4. Does AVG() consider NULL values?

No. AVG() ignores NULL values but includes zero.

## Q5. What is GROUP BY?

GROUP BY combines rows having the same grouping values and allows aggregate calculations for each group.

## Q6. Can GROUP BY be used without aggregate functions?

Yes. It can be used to obtain unique combinations of grouped values.

## Q7. Can aggregate functions be used in WHERE?

No, aggregate functions cannot directly be used in WHERE at the same query level.

Use HAVING or a suitable subquery.

## Q8. What is the difference between WHERE and HAVING?

WHERE filters rows before grouping.

HAVING filters groups after grouping.

## Q9. Can HAVING be used without GROUP BY?

Yes. An aggregate query without GROUP BY treats the matching rows as one group.

## Q10. Does GROUP BY automatically sort the result?

No. Use ORDER BY to guarantee sorting.

## Q11. What is a transaction?

A transaction is a set of database operations executed as a single logical unit of work.

## Q12. What are ACID properties?

Atomicity, Consistency, Isolation and Durability.

## Q13. What is the difference between COMMIT and ROLLBACK?

COMMIT accepts transaction changes permanently.

ROLLBACK discards uncommitted changes.

## Q14. What is autocommit?

Autocommit automatically commits successful standalone statements.

It is enabled by default in MySQL.

## Q15. What is a savepoint?

A savepoint is a named rollback point inside a transaction that supports partial rollback.

## Q16. Can we roll back after COMMIT?

No. A normal ROLLBACK cannot undo already committed changes.

## Q17. What is an implicit commit?

An implicit commit occurs when MySQL automatically commits an active transaction while executing certain statements.

## Q18. Can TRUNCATE be rolled back in MySQL?

No. TRUNCATE TABLE causes an implicit commit.

## Q19. What is row-level locking?

Row-level locking controls conflicting concurrent access to individual database records.

## Q20. What is pessimistic locking?

Pessimistic locking acquires a lock before modifying a record to prevent conflicting concurrent operations.

## Q21. What is optimistic locking?

Optimistic locking checks whether a record has changed since it was read, usually using a version number.

## Q22. What is a deadlock?

A deadlock occurs when transactions wait for each other's locks and cannot proceed.

## Q23. What is MVCC?

Multi-Version Concurrency Control allows transactions to read appropriate versions of data while other transactions modify records.

## Q24. What is the difference between Undo Log and Redo Log?

Undo Log supports rollback and earlier row versions.

Redo Log supports crash recovery and durability.

## Q25. What is the default isolation level of MySQL InnoDB?

REPEATABLE READ.

## Q26. Which JDBC methods are used for transaction management?

setAutoCommit(false), commit(), rollback() and setSavepoint().

## Q27. Which storage engine supports transactions in MySQL?

InnoDB supports transactions, ACID properties, row-level locking and MVCC.

MyISAM does not support transactional rollback.

## Q28. Does every SQL error automatically roll back the entire transaction?

No. Some errors roll back only the failed statement.

The application should explicitly manage rollback when necessary.

---

# Quick Revision

```text
GROUP FUNCTIONS
    SUM()       → Total
    AVG()       → Average
    MAX()       → Maximum
    MIN()       → Minimum
    COUNT()     → Count

SELECT CLAUSES
    WHERE       → Filter rows
    GROUP BY    → Group rows
    HAVING      → Filter groups
    ORDER BY    → Sort result
    LIMIT       → Restrict result

TRANSACTION COMMANDS
    START TRANSACTION → Start transaction
    COMMIT            → Accept changes
    ROLLBACK          → Discard changes
    SAVEPOINT         → Create rollback point

ACID
    A → Atomicity
    C → Consistency
    I → Isolation
    D → Durability

INNODB INTERNALS
    Undo Log    → Rollback and earlier versions
    Redo Log    → Crash recovery
    Buffer Pool → Cache database pages
    MVCC        → Consistent concurrent reads
    Locks       → Control conflicting operations

LOCKING
    Optimistic  → Version checking
    Pessimistic → Acquire lock before modification

JDBC
    setAutoCommit(false) → Manual transaction
    commit()             → Accept changes
    rollback()           → Discard changes
```

---

## References

- Day 6 classroom lecture – Document 37.pdf
- MySQL 8.0 Database Technologies
- Additional MySQL InnoDB, JDBC and Spring transaction concepts
