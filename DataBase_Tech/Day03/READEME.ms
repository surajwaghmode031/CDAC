# Day 3 – Database Technologies (MySQL) –  DISTINCT, LIMIT, ORDER BY and WHERE

## Topics Covered

1. `DISTINCT` – remove duplicate values
2. `LIMIT` – get only some rows
3. `ORDER BY` – sort the rows
4. `ORDER BY` + `LIMIT` – highest, lowest and Nth value
5. `WHERE` – filter rows (relational and logical operators)
6. Operator precedence and assignment discussion
7. `WHERE` vs `WHEN`
8. `NULL` related operators
9. `BETWEEN` operator
10. `IN` operator
11. `LIKE` operator

> **How to read this file:** every point has a simple explanation, then the query, what the query does, and its output.
> The outputs shown are the **expected outputs worked out from your class data** (`classwork-db.sql`, tables `books` and `emp`).
> **Row order:** without `ORDER BY`, MySQL does not promise any order. The outputs show the order in which rows were inserted, which is what you normally see for these small tables. Rows that are equal in the sort column may come in any order.

---

## 1. `DISTINCT` – Remove Duplicate Values

**Simple meaning:** a column can contain the same value many times (for example many books have the subject "Java Programming"). `DISTINCT` shows each different value **only once**.

**Syntax:** `SELECT DISTINCT column FROM table;`

```sql
SELECT subject FROM books;
```

**What it does:** Without `DISTINCT`, the subject of every book is shown, so values repeat.

**Expected output:**

```
+-------------------+
| subject           |
+-------------------+
| C Programming     |
| C Programming     |
| C Programming     |
| C Programming     |
| C++ Programming   |
| C++ Programming   |
| C++ Programming   |
| Java Programming  |
| Java Programming  |
| Java Programming  |
| Operating Systems |
| Operating Systems |
| Operating Systems |
+-------------------+
13 rows in set (0.00 sec)
```

```sql
-- fetch unique subjects from books
SELECT DISTINCT subject FROM books;
```

**What it does:** With `DISTINCT`, each subject appears once. 13 rows became 4.

**Expected output:**

```
+-------------------+
| subject           |
+-------------------+
| C Programming     |
| C++ Programming   |
| Java Programming  |
| Operating Systems |
+-------------------+
4 rows in set (0.00 sec)
```

```sql
-- fetch unique deptno from emp
SELECT DISTINCT deptno FROM emp;
```

**What it does:** The 14 employees work in only 3 departments.

**Expected output:**

```
+--------+
| deptno |
+--------+
|     20 |
|     30 |
|     10 |
+--------+
3 rows in set (0.00 sec)
```

```sql
-- fetch unique job from emp
SELECT DISTINCT job FROM emp;
```

**What it does:** The different jobs in the company.

**Expected output:**

```
+-----------+
| job       |
+-----------+
| CLERK     |
| SALESMAN  |
| MANAGER   |
| ANALYST   |
| PRESIDENT |
+-----------+
5 rows in set (0.00 sec)
```

```sql
-- unique jobs per dept OR unique depts per job OR unique combination of dept & job
SELECT DISTINCT deptno, job FROM emp;
```

**What it does:** With **two columns**, `DISTINCT` removes a row only when **both** values are the same as in an earlier row. So it shows every different (deptno, job) pair.

**Expected output:**

```
+--------+-----------+
| deptno | job       |
+--------+-----------+
|     20 | CLERK     |
|     30 | SALESMAN  |
|     20 | MANAGER   |
|     30 | MANAGER   |
|     10 | MANAGER   |
|     20 | ANALYST   |
|     10 | PRESIDENT |
|     30 | CLERK     |
|     10 | CLERK     |
+--------+-----------+
9 rows in set (0.00 sec)
```

**Points:**

- `DISTINCT` applies to the **whole row of selected columns**, not just the first column.
- The order of `DISTINCT` output is not guaranteed. Use `ORDER BY` if you need an order.

---

## 2. `LIMIT` – Get Only Some Rows

**Simple meaning:** `LIMIT` restricts how many rows come back. Useful when a table has thousands of rows and you only want a few.

| Syntax | Meaning |
|---|---|
| `SELECT cols FROM table LIMIT n;` | Get the first **n** rows |
| `SELECT cols FROM table LIMIT m, n;` | **Skip the first m** rows, then get **n** rows |

```sql
SELECT * FROM books;
```

**What it does:** All 13 books, for comparison.

**Expected output:**

```
+------+---------------------------------+-------------------+-------------------+---------+
| id   | name                            | author            | subject           | price   |
+------+---------------------------------+-------------------+-------------------+---------+
| 1001 | Exploring C                     | Yashwant Kanetkar | C Programming     | 123.456 |
| 1002 | Pointers in C                   | Yashwant Kanetkar | C Programming     | 371.019 |
| 1003 | ANSI C Programming              | E Balaguruswami   | C Programming     | 334.215 |
| 1004 | ANSI C Programming              | Dennis Ritchie    | C Programming     | 140.121 |
| 2001 | C++ Complete Reference          | Herbert Schildt   | C++ Programming   | 417.764 |
| 2002 | C++ Primer                      | Stanley Lippman   | C++ Programming   | 620.665 |
| 2003 | C++ Programming Language        | Bjarne Stroustrup | C++ Programming   | 987.213 |
| 3001 | Java Complete Reference         | Herbert Schildt   | Java Programming  | 525.121 |
| 3002 | Core Java Volume I              | Cay Horstmann     | Java Programming  | 575.651 |
| 3003 | Java Programming Language       | James Gosling     | Java Programming  | 458.238 |
| 4001 | Operating System Concepts       | Peter Galvin      | Operating Systems | 567.391 |
| 4002 | Design of UNIX Operating System | Mauris J Bach     | Operating Systems | 421.938 |
| 4003 | UNIX Internals                  | Uresh Vahalia     | Operating Systems | 352.822 |
+------+---------------------------------+-------------------+-------------------+---------+
13 rows in set (0.00 sec)
```

```sql
-- get first 5 books
SELECT * FROM books LIMIT 5;
```

**What it does:** Only the first 5 rows.

**Expected output:**

```
+------+------------------------+-------------------+-----------------+---------+
| id   | name                   | author            | subject         | price   |
+------+------------------------+-------------------+-----------------+---------+
| 1001 | Exploring C            | Yashwant Kanetkar | C Programming   | 123.456 |
| 1002 | Pointers in C          | Yashwant Kanetkar | C Programming   | 371.019 |
| 1003 | ANSI C Programming     | E Balaguruswami   | C Programming   | 334.215 |
| 1004 | ANSI C Programming     | Dennis Ritchie    | C Programming   | 140.121 |
| 2001 | C++ Complete Reference | Herbert Schildt   | C++ Programming | 417.764 |
+------+------------------------+-------------------+-----------------+---------+
5 rows in set (0.00 sec)
```

```sql
-- skip first 3 books and get next 2 books
SELECT * FROM books LIMIT 3, 2;
```

**What it does:** Skips books 1, 2 and 3, then returns the next 2 books (the 4th and 5th).

**Expected output:**

```
+------+------------------------+-----------------+-----------------+---------+
| id   | name                   | author          | subject         | price   |
+------+------------------------+-----------------+-----------------+---------+
| 1004 | ANSI C Programming     | Dennis Ritchie  | C Programming   | 140.121 |
| 2001 | C++ Complete Reference | Herbert Schildt | C++ Programming | 417.764 |
+------+------------------------+-----------------+-----------------+---------+
2 rows in set (0.00 sec)
```

**Point:** `LIMIT 3, 2` can also be written `LIMIT 2 OFFSET 3` (same meaning). In `LIMIT m, n` the **offset comes first**.

---

## 3. `ORDER BY` – Sort the Rows

**Simple meaning:** rows are stored **scattered on the disk**, so MySQL may not return them in any fixed order. `ORDER BY` sorts the result.

| Syntax | Meaning |
|---|---|
| `SELECT cols FROM table ORDER BY col;` | Sort by `col` in **ascending** order (`ASC` is the default) |
| `SELECT cols FROM table ORDER BY col ASC;` | Ascending (smallest first, A to Z) |
| `SELECT cols FROM table ORDER BY col DESC;` | Descending (largest first, Z to A) |
| `SELECT * FROM table ORDER BY c1 ASC, c2 DESC;` | Sort by **many columns**: sort by `c1` first, and for equal `c1` values sort by `c2` |

`ORDER BY` always comes **after** `WHERE` and **before** `LIMIT`.

```sql
SELECT * FROM books ORDER BY price;
```

**What it does:** Cheapest book first (ascending is the default).

**Expected output:**

```
+------+---------------------------------+-------------------+-------------------+---------+
| id   | name                            | author            | subject           | price   |
+------+---------------------------------+-------------------+-------------------+---------+
| 1001 | Exploring C                     | Yashwant Kanetkar | C Programming     | 123.456 |
| 1004 | ANSI C Programming              | Dennis Ritchie    | C Programming     | 140.121 |
| 1003 | ANSI C Programming              | E Balaguruswami   | C Programming     | 334.215 |
| 4003 | UNIX Internals                  | Uresh Vahalia     | Operating Systems | 352.822 |
| 1002 | Pointers in C                   | Yashwant Kanetkar | C Programming     | 371.019 |
| 2001 | C++ Complete Reference          | Herbert Schildt   | C++ Programming   | 417.764 |
| 4002 | Design of UNIX Operating System | Mauris J Bach     | Operating Systems | 421.938 |
| 3003 | Java Programming Language       | James Gosling     | Java Programming  | 458.238 |
| 3001 | Java Complete Reference         | Herbert Schildt   | Java Programming  | 525.121 |
| 4001 | Operating System Concepts       | Peter Galvin      | Operating Systems | 567.391 |
| 3002 | Core Java Volume I              | Cay Horstmann     | Java Programming  | 575.651 |
| 2002 | C++ Primer                      | Stanley Lippman   | C++ Programming   | 620.665 |
| 2003 | C++ Programming Language        | Bjarne Stroustrup | C++ Programming   | 987.213 |
+------+---------------------------------+-------------------+-------------------+---------+
13 rows in set (0.00 sec)
```

```sql
SELECT * FROM books ORDER BY price DESC;
```

**What it does:** Most expensive book first.

**Expected output:**

```
+------+---------------------------------+-------------------+-------------------+---------+
| id   | name                            | author            | subject           | price   |
+------+---------------------------------+-------------------+-------------------+---------+
| 2003 | C++ Programming Language        | Bjarne Stroustrup | C++ Programming   | 987.213 |
| 2002 | C++ Primer                      | Stanley Lippman   | C++ Programming   | 620.665 |
| 3002 | Core Java Volume I              | Cay Horstmann     | Java Programming  | 575.651 |
| 4001 | Operating System Concepts       | Peter Galvin      | Operating Systems | 567.391 |
| 3001 | Java Complete Reference         | Herbert Schildt   | Java Programming  | 525.121 |
| 3003 | Java Programming Language       | James Gosling     | Java Programming  | 458.238 |
| 4002 | Design of UNIX Operating System | Mauris J Bach     | Operating Systems | 421.938 |
| 2001 | C++ Complete Reference          | Herbert Schildt   | C++ Programming   | 417.764 |
| 1002 | Pointers in C                   | Yashwant Kanetkar | C Programming     | 371.019 |
| 4003 | UNIX Internals                  | Uresh Vahalia     | Operating Systems | 352.822 |
| 1003 | ANSI C Programming              | E Balaguruswami   | C Programming     | 334.215 |
| 1004 | ANSI C Programming              | Dennis Ritchie    | C Programming     | 140.121 |
| 1001 | Exploring C                     | Yashwant Kanetkar | C Programming     | 123.456 |
+------+---------------------------------+-------------------+-------------------+---------+
13 rows in set (0.00 sec)
```

```sql
SELECT * FROM books ORDER BY author;
```

**What it does:** Sorts text alphabetically. The two books by Yashwant Kanetkar and the two by Herbert Schildt can appear in any order among themselves.

**Expected output:**

```
+------+---------------------------------+-------------------+-------------------+---------+
| id   | name                            | author            | subject           | price   |
+------+---------------------------------+-------------------+-------------------+---------+
| 2003 | C++ Programming Language        | Bjarne Stroustrup | C++ Programming   | 987.213 |
| 3002 | Core Java Volume I              | Cay Horstmann     | Java Programming  | 575.651 |
| 1004 | ANSI C Programming              | Dennis Ritchie    | C Programming     | 140.121 |
| 1003 | ANSI C Programming              | E Balaguruswami   | C Programming     | 334.215 |
| 2001 | C++ Complete Reference          | Herbert Schildt   | C++ Programming   | 417.764 |
| 3001 | Java Complete Reference         | Herbert Schildt   | Java Programming  | 525.121 |
| 3003 | Java Programming Language       | James Gosling     | Java Programming  | 458.238 |
| 4002 | Design of UNIX Operating System | Mauris J Bach     | Operating Systems | 421.938 |
| 4001 | Operating System Concepts       | Peter Galvin      | Operating Systems | 567.391 |
| 2002 | C++ Primer                      | Stanley Lippman   | C++ Programming   | 620.665 |
| 4003 | UNIX Internals                  | Uresh Vahalia     | Operating Systems | 352.822 |
| 1001 | Exploring C                     | Yashwant Kanetkar | C Programming     | 123.456 |
| 1002 | Pointers in C                   | Yashwant Kanetkar | C Programming     | 371.019 |
+------+---------------------------------+-------------------+-------------------+---------+
13 rows in set (0.00 sec)
```

```sql
SELECT * FROM emp ORDER BY hire;
```

**What it does:** Sorts dates. The employee hired earliest comes first.

**Expected output:**

```
+-------+--------+-----------+------+------------+---------+---------+--------+
| empno | ename  | job       | mgr  | hire       | sal     | comm    | deptno |
+-------+--------+-----------+------+------------+---------+---------+--------+
|  7369 | SMITH  | CLERK     | 7902 | 1980-12-17 |  800.00 |    NULL |     20 |
|  7499 | ALLEN  | SALESMAN  | 7698 | 1981-02-20 | 1600.00 |  300.00 |     30 |
|  7521 | WARD   | SALESMAN  | 7698 | 1981-02-22 | 1250.00 |  500.00 |     30 |
|  7566 | JONES  | MANAGER   | 7839 | 1981-04-02 | 2975.00 |    NULL |     20 |
|  7698 | BLAKE  | MANAGER   | 7839 | 1981-05-01 | 2850.00 |    NULL |     30 |
|  7782 | CLARK  | MANAGER   | 7839 | 1981-06-09 | 2450.00 |    NULL |     10 |
|  7844 | TURNER | SALESMAN  | 7698 | 1981-09-08 | 1500.00 |    0.00 |     30 |
|  7654 | MARTIN | SALESMAN  | 7698 | 1981-09-28 | 1250.00 | 1400.00 |     30 |
|  7839 | KING   | PRESIDENT | NULL | 1981-11-17 | 5000.00 |    NULL |     10 |
|  7900 | JAMES  | CLERK     | 7698 | 1981-12-03 |  950.00 |    NULL |     30 |
|  7902 | FORD   | ANALYST   | 7566 | 1981-12-03 | 3000.00 |    NULL |     20 |
|  7934 | MILLER | CLERK     | 7782 | 1982-01-23 | 1300.00 |    NULL |     10 |
|  7788 | SCOTT  | ANALYST   | 7566 | 1982-12-09 | 3000.00 |    NULL |     20 |
|  7876 | ADAMS  | CLERK     | 7788 | 1983-01-12 | 1100.00 |    NULL |     20 |
+-------+--------+-----------+------+------------+---------+---------+--------+
14 rows in set (0.00 sec)
```

```sql
SELECT empno, ename, deptno, job FROM emp ORDER BY deptno, job;
```

**What it does:** Sorts by department first. Within the same department, sorts by job.

**Expected output:**

```
+-------+--------+--------+-----------+
| empno | ename  | deptno | job       |
+-------+--------+--------+-----------+
|  7934 | MILLER |     10 | CLERK     |
|  7782 | CLARK  |     10 | MANAGER   |
|  7839 | KING   |     10 | PRESIDENT |
|  7788 | SCOTT  |     20 | ANALYST   |
|  7902 | FORD   |     20 | ANALYST   |
|  7369 | SMITH  |     20 | CLERK     |
|  7876 | ADAMS  |     20 | CLERK     |
|  7566 | JONES  |     20 | MANAGER   |
|  7900 | JAMES  |     30 | CLERK     |
|  7698 | BLAKE  |     30 | MANAGER   |
|  7499 | ALLEN  |     30 | SALESMAN  |
|  7521 | WARD   |     30 | SALESMAN  |
|  7654 | MARTIN |     30 | SALESMAN  |
|  7844 | TURNER |     30 | SALESMAN  |
+-------+--------+--------+-----------+
14 rows in set (0.00 sec)
```

```sql
SELECT empno, ename, deptno, job FROM emp ORDER BY job, deptno;
```

**What it does:** The sort columns are swapped, so the result is sorted by job first and then by department. **The order of columns in `ORDER BY` matters.**

**Expected output:**

```
+-------+--------+--------+-----------+
| empno | ename  | deptno | job       |
+-------+--------+--------+-----------+
|  7788 | SCOTT  |     20 | ANALYST   |
|  7902 | FORD   |     20 | ANALYST   |
|  7934 | MILLER |     10 | CLERK     |
|  7369 | SMITH  |     20 | CLERK     |
|  7876 | ADAMS  |     20 | CLERK     |
|  7900 | JAMES  |     30 | CLERK     |
|  7782 | CLARK  |     10 | MANAGER   |
|  7566 | JONES  |     20 | MANAGER   |
|  7698 | BLAKE  |     30 | MANAGER   |
|  7839 | KING   |     10 | PRESIDENT |
|  7499 | ALLEN  |     30 | SALESMAN  |
|  7521 | WARD   |     30 | SALESMAN  |
|  7654 | MARTIN |     30 | SALESMAN  |
|  7844 | TURNER |     30 | SALESMAN  |
+-------+--------+--------+-----------+
14 rows in set (0.00 sec)
```

```sql
SELECT deptno, job FROM emp ORDER BY deptno, job;
```

**What it does:** You can sort by columns that you also show (or even by columns you do not show).

**Expected output:**

```
+--------+-----------+
| deptno | job       |
+--------+-----------+
|     10 | CLERK     |
|     10 | MANAGER   |
|     10 | PRESIDENT |
|     20 | ANALYST   |
|     20 | ANALYST   |
|     20 | CLERK     |
|     20 | CLERK     |
|     20 | MANAGER   |
|     30 | CLERK     |
|     30 | MANAGER   |
|     30 | SALESMAN  |
|     30 | SALESMAN  |
|     30 | SALESMAN  |
|     30 | SALESMAN  |
+--------+-----------+
14 rows in set (0.00 sec)
```

```sql
-- sort all emp deptwise (asc), for same depts sort salwise in desc order.
SELECT * FROM emp ORDER BY deptno ASC, sal DESC;
```

**What it does:** Departments in ascending order. Inside each department, the highest salary comes first. Each column has its own `ASC` or `DESC`.

**Expected output:**

```
+-------+--------+-----------+------+------------+---------+---------+--------+
| empno | ename  | job       | mgr  | hire       | sal     | comm    | deptno |
+-------+--------+-----------+------+------------+---------+---------+--------+
|  7839 | KING   | PRESIDENT | NULL | 1981-11-17 | 5000.00 |    NULL |     10 |
|  7782 | CLARK  | MANAGER   | 7839 | 1981-06-09 | 2450.00 |    NULL |     10 |
|  7934 | MILLER | CLERK     | 7782 | 1982-01-23 | 1300.00 |    NULL |     10 |
|  7788 | SCOTT  | ANALYST   | 7566 | 1982-12-09 | 3000.00 |    NULL |     20 |
|  7902 | FORD   | ANALYST   | 7566 | 1981-12-03 | 3000.00 |    NULL |     20 |
|  7566 | JONES  | MANAGER   | 7839 | 1981-04-02 | 2975.00 |    NULL |     20 |
|  7876 | ADAMS  | CLERK     | 7788 | 1983-01-12 | 1100.00 |    NULL |     20 |
|  7369 | SMITH  | CLERK     | 7902 | 1980-12-17 |  800.00 |    NULL |     20 |
|  7698 | BLAKE  | MANAGER   | 7839 | 1981-05-01 | 2850.00 |    NULL |     30 |
|  7499 | ALLEN  | SALESMAN  | 7698 | 1981-02-20 | 1600.00 |  300.00 |     30 |
|  7844 | TURNER | SALESMAN  | 7698 | 1981-09-08 | 1500.00 |    0.00 |     30 |
|  7521 | WARD   | SALESMAN  | 7698 | 1981-02-22 | 1250.00 |  500.00 |     30 |
|  7654 | MARTIN | SALESMAN  | 7698 | 1981-09-28 | 1250.00 | 1400.00 |     30 |
|  7900 | JAMES  | CLERK     | 7698 | 1981-12-03 |  950.00 |    NULL |     30 |
+-------+--------+-----------+------+------------+---------+---------+--------+
14 rows in set (0.00 sec)
```

### 3.1 `ORDER BY` an Alias and a Column Number (MySQL)

- In MySQL, `ORDER BY` can use a **column alias** (the name given with `AS`).
- It can also use the **column number** in the select list (1 for the first column, 2 for the second...).

```sql
-- in mysql, ORDER BY can be done by alias name.
SELECT empno, ename, sal,
CASE
WHEN sal <= 1500 THEN 'Poor'
WHEN sal > 1500 AND sal <= 2500 THEN 'Middle'
ELSE 'Rich'
END AS category
FROM emp
ORDER BY category;
```

**What it does:** Sorts by the computed column `category` using its alias. The words are sorted alphabetically: Middle, Poor, Rich.

**Expected output:**

```
+-------+--------+---------+----------+
| empno | ename  | sal     | category |
+-------+--------+---------+----------+
|  7499 | ALLEN  | 1600.00 | Middle   |
|  7782 | CLARK  | 2450.00 | Middle   |
|  7369 | SMITH  |  800.00 | Poor     |
|  7521 | WARD   | 1250.00 | Poor     |
|  7654 | MARTIN | 1250.00 | Poor     |
|  7844 | TURNER | 1500.00 | Poor     |
|  7876 | ADAMS  | 1100.00 | Poor     |
|  7900 | JAMES  |  950.00 | Poor     |
|  7934 | MILLER | 1300.00 | Poor     |
|  7566 | JONES  | 2975.00 | Rich     |
|  7698 | BLAKE  | 2850.00 | Rich     |
|  7788 | SCOTT  | 3000.00 | Rich     |
|  7839 | KING   | 5000.00 | Rich     |
|  7902 | FORD   | 3000.00 | Rich     |
+-------+--------+---------+----------+
14 rows in set (0.00 sec)
```

```sql
-- in mysql, ORDER BY can be done by column number.
SELECT empno, ename, sal,
CASE
WHEN sal <= 1500 THEN 'Poor'
WHEN sal > 1500 AND sal <= 2500 THEN 'Middle'
ELSE 'Rich'
END AS category
FROM emp
ORDER BY 4 DESC;
```

**What it does:** `ORDER BY 4` means the 4th column of the select list, which is `category`. `DESC` gives Rich, Poor, Middle.

**Expected output:**

```
+-------+--------+---------+----------+
| empno | ename  | sal     | category |
+-------+--------+---------+----------+
|  7566 | JONES  | 2975.00 | Rich     |
|  7698 | BLAKE  | 2850.00 | Rich     |
|  7788 | SCOTT  | 3000.00 | Rich     |
|  7839 | KING   | 5000.00 | Rich     |
|  7902 | FORD   | 3000.00 | Rich     |
|  7369 | SMITH  |  800.00 | Poor     |
|  7521 | WARD   | 1250.00 | Poor     |
|  7654 | MARTIN | 1250.00 | Poor     |
|  7844 | TURNER | 1500.00 | Poor     |
|  7876 | ADAMS  | 1100.00 | Poor     |
|  7900 | JAMES  |  950.00 | Poor     |
|  7934 | MILLER | 1300.00 | Poor     |
|  7499 | ALLEN  | 1600.00 | Middle   |
|  7782 | CLARK  | 2450.00 | Middle   |
+-------+--------+---------+----------+
14 rows in set (0.00 sec)
```

### 3.2 `ORDER BY` with `NULL` Values (Added Point)

`NULL` is treated as the **smallest** value. So in ascending order `NULL`s come **first**, and in descending order they come **last**.

```sql
SELECT ename, comm FROM emp ORDER BY comm;
```

**What it does:** Employees with no commission (`NULL`) are first, then 0.00, then the others in ascending order.

**Expected output:**

```
+--------+---------+
| ename  | comm    |
+--------+---------+
| SMITH  |    NULL |
| JONES  |    NULL |
| BLAKE  |    NULL |
| CLARK  |    NULL |
| SCOTT  |    NULL |
| KING   |    NULL |
| ADAMS  |    NULL |
| JAMES  |    NULL |
| FORD   |    NULL |
| MILLER |    NULL |
| TURNER |    0.00 |
| ALLEN  |  300.00 |
| WARD   |  500.00 |
| MARTIN | 1400.00 |
+--------+---------+
14 rows in set (0.00 sec)
```

---

## 4. `ORDER BY` + `LIMIT` – Highest, Lowest and Nth Value

**Simple meaning:** first **sort**, then **take the first rows**. This is how you find the top or bottom records.

```sql
-- print book with highest price
SELECT * FROM books ORDER BY price DESC LIMIT 1;
```

**What it does:** Sorts from the highest price and keeps only the first row.

**Expected output:**

```
+------+--------------------------+-------------------+-----------------+---------+
| id   | name                     | author            | subject         | price   |
+------+--------------------------+-------------------+-----------------+---------+
| 2003 | C++ Programming Language | Bjarne Stroustrup | C++ Programming | 987.213 |
+------+--------------------------+-------------------+-----------------+---------+
1 row in set (0.00 sec)
```

```sql
-- print book with lowest price
SELECT * FROM books ORDER BY price ASC LIMIT 1;
```

**What it does:** Sorts from the lowest price and keeps only the first row.

**Expected output:**

```
+------+-------------+-------------------+---------------+---------+
| id   | name        | author            | subject       | price   |
+------+-------------+-------------------+---------------+---------+
| 1001 | Exploring C | Yashwant Kanetkar | C Programming | 123.456 |
+------+-------------+-------------------+---------------+---------+
1 row in set (0.00 sec)
```

```sql
-- print book with third highest price
SELECT * FROM books ORDER BY price DESC;
```

**What it does:** First look at the full list in descending order. The third row is the third highest.

**Expected output:**

```
+------+---------------------------------+-------------------+-------------------+---------+
| id   | name                            | author            | subject           | price   |
+------+---------------------------------+-------------------+-------------------+---------+
| 2003 | C++ Programming Language        | Bjarne Stroustrup | C++ Programming   | 987.213 |
| 2002 | C++ Primer                      | Stanley Lippman   | C++ Programming   | 620.665 |
| 3002 | Core Java Volume I              | Cay Horstmann     | Java Programming  | 575.651 |
| 4001 | Operating System Concepts       | Peter Galvin      | Operating Systems | 567.391 |
| 3001 | Java Complete Reference         | Herbert Schildt   | Java Programming  | 525.121 |
| 3003 | Java Programming Language       | James Gosling     | Java Programming  | 458.238 |
| 4002 | Design of UNIX Operating System | Mauris J Bach     | Operating Systems | 421.938 |
| 2001 | C++ Complete Reference          | Herbert Schildt   | C++ Programming   | 417.764 |
| 1002 | Pointers in C                   | Yashwant Kanetkar | C Programming     | 371.019 |
| 4003 | UNIX Internals                  | Uresh Vahalia     | Operating Systems | 352.822 |
| 1003 | ANSI C Programming              | E Balaguruswami   | C Programming     | 334.215 |
| 1004 | ANSI C Programming              | Dennis Ritchie    | C Programming     | 140.121 |
| 1001 | Exploring C                     | Yashwant Kanetkar | C Programming     | 123.456 |
+------+---------------------------------+-------------------+-------------------+---------+
13 rows in set (0.00 sec)
```

```sql
SELECT * FROM books ORDER BY price DESC LIMIT 2, 1;
```

**What it does:** `LIMIT 2, 1` skips 2 rows and takes 1 row, which is the **third** row. For the Nth highest use `LIMIT N-1, 1`.

**Expected output:**

```
+------+--------------------+---------------+------------------+---------+
| id   | name               | author        | subject          | price   |
+------+--------------------+---------------+------------------+---------+
| 3002 | Core Java Volume I | Cay Horstmann | Java Programming | 575.651 |
+------+--------------------+---------------+------------------+---------+
1 row in set (0.00 sec)
```

**Caution (added point): the Nth highest when values repeat.** Two employees (SCOTT and FORD) have a salary of 3000. A plain `LIMIT 2, 1` on salary would show the *third row*, not the *third different salary*. Use `DISTINCT` to count each salary once:

```sql
SELECT DISTINCT sal FROM emp ORDER BY sal DESC LIMIT 2, 1;
```

**What it does:** Lists each different salary once, highest first, and takes the third one.

**Expected output:**

```
+---------+
| sal     |
+---------+
| 2975.00 |
+---------+
1 row in set (0.00 sec)
```

---

## 5. `WHERE` – Filter Rows

**Simple meaning:** `WHERE` keeps **only the rows for which the condition is true**. All other rows are left out.

**Syntax:** `SELECT cols FROM tablename WHERE condition;`

**Relational (comparison) operators:**

| Operator | Meaning |
|---|---|
| `<` | less than |
| `>` | greater than |
| `<=` | less than or equal to |
| `>=` | greater than or equal to |
| `=` | equal to (a **single** `=`, not `==`) |
| `!=` or `<>` | not equal to |

**Logical operators:**

| Operator | Meaning |
|---|---|
| `AND` | true when **both** conditions are true |
| `OR` | true when **at least one** condition is true |
| `NOT` | reverses the result (true becomes false) |

```sql
SELECT * FROM emp WHERE deptno = 20;
```

**What it does:** Only the employees of department 20.

**Expected output:**

```
+-------+-------+---------+------+------------+---------+------+--------+
| empno | ename | job     | mgr  | hire       | sal     | comm | deptno |
+-------+-------+---------+------+------------+---------+------+--------+
|  7369 | SMITH | CLERK   | 7902 | 1980-12-17 |  800.00 | NULL |     20 |
|  7566 | JONES | MANAGER | 7839 | 1981-04-02 | 2975.00 | NULL |     20 |
|  7788 | SCOTT | ANALYST | 7566 | 1982-12-09 | 3000.00 | NULL |     20 |
|  7876 | ADAMS | CLERK   | 7788 | 1983-01-12 | 1100.00 | NULL |     20 |
|  7902 | FORD  | ANALYST | 7566 | 1981-12-03 | 3000.00 | NULL |     20 |
+-------+-------+---------+------+------------+---------+------+--------+
5 rows in set (0.00 sec)
```

```sql
SELECT * FROM emp WHERE sal > 2500;
```

**What it does:** Only the employees whose salary is more than 2500.

**Expected output:**

```
+-------+-------+-----------+------+------------+---------+------+--------+
| empno | ename | job       | mgr  | hire       | sal     | comm | deptno |
+-------+-------+-----------+------+------------+---------+------+--------+
|  7566 | JONES | MANAGER   | 7839 | 1981-04-02 | 2975.00 | NULL |     20 |
|  7698 | BLAKE | MANAGER   | 7839 | 1981-05-01 | 2850.00 | NULL |     30 |
|  7788 | SCOTT | ANALYST   | 7566 | 1982-12-09 | 3000.00 | NULL |     20 |
|  7839 | KING  | PRESIDENT | NULL | 1981-11-17 | 5000.00 | NULL |     10 |
|  7902 | FORD  | ANALYST   | 7566 | 1981-12-03 | 3000.00 | NULL |     20 |
+-------+-------+-----------+------+------------+---------+------+--------+
5 rows in set (0.00 sec)
```

```sql
SELECT * FROM emp WHERE job = 'SALESMAN';
```

**What it does:** Text values are written in single quotes. Only salesmen are shown.

**Expected output:**

```
+-------+--------+----------+------+------------+---------+---------+--------+
| empno | ename  | job      | mgr  | hire       | sal     | comm    | deptno |
+-------+--------+----------+------+------------+---------+---------+--------+
|  7499 | ALLEN  | SALESMAN | 7698 | 1981-02-20 | 1600.00 |  300.00 |     30 |
|  7521 | WARD   | SALESMAN | 7698 | 1981-02-22 | 1250.00 |  500.00 |     30 |
|  7654 | MARTIN | SALESMAN | 7698 | 1981-09-28 | 1250.00 | 1400.00 |     30 |
|  7844 | TURNER | SALESMAN | 7698 | 1981-09-08 | 1500.00 |    0.00 |     30 |
+-------+--------+----------+------+------------+---------+---------+--------+
4 rows in set (0.00 sec)
```

```sql
-- AND: both conditions must be true
SELECT empno, ename, sal, deptno FROM emp WHERE deptno = 30 AND sal > 1250;
```

**What it does:** Employees who are in department 30 **and** earn more than 1250.

**Expected output:**

```
+-------+--------+---------+--------+
| empno | ename  | sal     | deptno |
+-------+--------+---------+--------+
|  7499 | ALLEN  | 1600.00 |     30 |
|  7698 | BLAKE  | 2850.00 |     30 |
|  7844 | TURNER | 1500.00 |     30 |
+-------+--------+---------+--------+
3 rows in set (0.00 sec)
```

```sql
-- OR: any one condition is enough
SELECT empno, ename, job FROM emp WHERE job = 'CLERK' OR job = 'MANAGER';
```

**What it does:** Employees who are clerks **or** managers.

**Expected output:**

```
+-------+--------+---------+
| empno | ename  | job     |
+-------+--------+---------+
|  7369 | SMITH  | CLERK   |
|  7566 | JONES  | MANAGER |
|  7698 | BLAKE  | MANAGER |
|  7782 | CLARK  | MANAGER |
|  7876 | ADAMS  | CLERK   |
|  7900 | JAMES  | CLERK   |
|  7934 | MILLER | CLERK   |
+-------+--------+---------+
7 rows in set (0.00 sec)
```

---

## 6. Operator Precedence and Assignment Discussion

**Simple meaning:** when a condition has several operators, MySQL decides the order using precedence (priority), like `*` before `+` in maths.

| Priority | C programming | SQL |
|---|---|---|
| Highest | `!` | `NOT` |
| Higher | `&&` | `AND` |
| Low | `\|\|` | `OR` |

So `NOT` is done first, then `AND`, and `OR` last. **Use brackets `( )` to be clear.**

**Example: brackets change the answer.**

```sql
SELECT empno, ename, job, deptno FROM emp WHERE job = 'CLERK' OR job = 'MANAGER' AND deptno = 30;
```

**What it does:** `AND` is done first: (MANAGER and dept 30) = BLAKE. Then `OR` adds all clerks. So all clerks **plus** BLAKE.

**Expected output:**

```
+-------+--------+---------+--------+
| empno | ename  | job     | deptno |
+-------+--------+---------+--------+
|  7369 | SMITH  | CLERK   |     20 |
|  7698 | BLAKE  | MANAGER |     30 |
|  7876 | ADAMS  | CLERK   |     20 |
|  7900 | JAMES  | CLERK   |     30 |
|  7934 | MILLER | CLERK   |     10 |
+-------+--------+---------+--------+
5 rows in set (0.00 sec)
```

```sql
SELECT empno, ename, job, deptno FROM emp WHERE (job = 'CLERK' OR job = 'MANAGER') AND deptno = 30;
```

**What it does:** The brackets force the `OR` first. Now only clerks or managers **who are in department 30**.

**Expected output:**

```
+-------+-------+---------+--------+
| empno | ename | job     | deptno |
+-------+-------+---------+--------+
|  7698 | BLAKE | MANAGER |     30 |
|  7900 | JAMES | CLERK   |     30 |
+-------+-------+---------+--------+
2 rows in set (0.00 sec)
```

### 6.1 Assignment Discussion 1: "Exclude ... unless ..."

**Slide question (on the `Customers` table of the `sales` database):** *write a query whose output excludes all customers with a rating <= 100, unless they are located in Rome.* The slide's solution is:

```sql
SELECT * FROM customers WHERE NOT (rating <= 100 AND city != 'Rome');
```

The `sales` database is not part of your given data, so here is the **same idea on the `emp` table**: *exclude all employees with salary <= 1500, unless they are in department 30.*

**Step 1:** find the people we want to **exclude** (low salary and not in dept 30).

```sql
SELECT ename, sal, deptno FROM emp WHERE sal <= 1500 AND deptno != 30;
```

**What it does:** These 3 employees must be excluded.

**Expected output:**

```
+--------+---------+--------+
| ename  | sal     | deptno |
+--------+---------+--------+
| SMITH  |  800.00 |     20 |
| ADAMS  | 1100.00 |     20 |
| MILLER | 1300.00 |     10 |
+--------+---------+--------+
3 rows in set (0.00 sec)
```

**Step 2:** put `NOT` in front of that condition to get everyone else.

```sql
SELECT ename, sal, deptno FROM emp WHERE NOT (sal <= 1500 AND deptno != 30);
```

**What it does:** 11 employees remain. WARD, MARTIN, TURNER and JAMES have low salaries but are kept because they are in department 30.

**Expected output:**

```
+--------+---------+--------+
| ename  | sal     | deptno |
+--------+---------+--------+
| ALLEN  | 1600.00 |     30 |
| WARD   | 1250.00 |     30 |
| JONES  | 2975.00 |     20 |
| MARTIN | 1250.00 |     30 |
| BLAKE  | 2850.00 |     30 |
| CLARK  | 2450.00 |     10 |
| SCOTT  | 3000.00 |     20 |
| KING   | 5000.00 |     10 |
| TURNER | 1500.00 |     30 |
| JAMES  |  950.00 |     30 |
| FORD   | 3000.00 |     20 |
+--------+---------+--------+
11 rows in set (0.00 sec)
```

**Same result without `NOT`** (turn the condition around: `NOT (A AND B)` is the same as `(NOT A) OR (NOT B)`):

```sql
SELECT ename, sal, deptno FROM emp WHERE sal > 1500 OR deptno = 30;
```

### 6.2 Assignment Discussion 2: Operators in One Condition

**Slide query (on the `orders` table of the `sales` database):**

```sql
select * from orders
where (amt < 1000 OR NOT (odate = '1990-10-03' AND cnum > 2003));
```

How MySQL reads it, from the inside out:

1. `odate = '1990-10-03' AND cnum > 2003` : the order is on 3 Oct 1990 **and** the customer number is above 2003.
2. `NOT (...)` : the opposite of step 1.
3. `amt < 1000 OR (...)` : the order amount is below 1000, **or** step 2 is true.

### 6.3 Assignment Discussion 3: Simplify a Query with `OR`

**Slide question:** *what is a simpler way to write* `... WHERE (comm >= .12 OR comm <= .14)`?

With `OR`, every number satisfies at least one side (a number is either >= .12 or <= .14, and many are both), so this condition is **always true** for non-null values. It almost certainly should be `AND`, which means "between .12 and .14", and that can be written with `BETWEEN`:

```sql
WHERE comm BETWEEN .12 AND .14
```

**Same idea on `emp`:** compare `OR` and `AND` on the salary range 1000 to 2000.

```sql
SELECT COUNT(*) FROM emp WHERE sal >= 1000 OR sal <= 2000;
```

**What it does:** `COUNT(*)` counts the rows. With `OR`, **all 14** employees match.

**Expected output:**

```
+----------+
| COUNT(*) |
+----------+
|       14 |
+----------+
1 row in set (0.00 sec)
```

```sql
SELECT COUNT(*) FROM emp WHERE sal >= 1000 AND sal <= 2000;
```

**What it does:** With `AND`, only the 6 employees with salary from 1000 to 2000 match (ALLEN, WARD, MARTIN, TURNER, ADAMS, MILLER).

**Expected output:**

```
+----------+
| COUNT(*) |
+----------+
|        6 |
+----------+
1 row in set (0.00 sec)
```

---

## 7. `WHERE` vs `WHEN`

They look similar but do **different jobs**:

| `WHERE` | `WHEN` |
|---|---|
| Used to **fetch selected rows** for which the condition is true | Part of **`CASE ... WHEN`**, used to make a **computed column** |
| Written **after `FROM tablename`** | Written **before `FROM tablename`**, inside the column list |
| Decides **which rows** appear | Decides **which value** appears in a column |

They are **not interchangeable**. They can be used in the same query:

```sql
SELECT empno, ename, sal,
CASE
WHEN sal <= 1500 THEN 'Poor'
WHEN sal > 1500 AND sal <= 2500 THEN 'Middle'
ELSE 'Rich'
END AS category
FROM emp
WHERE job = 'SALESMAN';
```

**What it does:** `WHERE` first keeps only the salesmen (4 rows). `CASE ... WHEN` then calculates the category for those rows.

**Expected output:**

```
+-------+--------+---------+----------+
| empno | ename  | sal     | category |
+-------+--------+---------+----------+
|  7499 | ALLEN  | 1600.00 | Middle   |
|  7521 | WARD   | 1250.00 | Poor     |
|  7654 | MARTIN | 1250.00 | Poor     |
|  7844 | TURNER | 1500.00 | Poor     |
+-------+--------+---------+----------+
4 rows in set (0.00 sec)
```

---

## 8. `NULL` Related Operators

**Simple meaning:** `NULL` means "no value / unknown". It is not equal to anything, **not even to another `NULL`**. So `NULL` does **not work with the normal relational and logical operators**. Special operators are needed:

| Operator | Meaning |
|---|---|
| `IS NULL` | the value is `NULL` |
| `<=>` | null-safe equal (works even when a value is `NULL`) |
| `IS NOT NULL` | the value is not `NULL` |

```sql
SELECT * FROM emp;
```

**What it does:** The `comm` column has many `NULL` values (the full table, for reference).

**Expected output:**

```
+-------+--------+-----------+------+------------+---------+---------+--------+
| empno | ename  | job       | mgr  | hire       | sal     | comm    | deptno |
+-------+--------+-----------+------+------------+---------+---------+--------+
|  7369 | SMITH  | CLERK     | 7902 | 1980-12-17 |  800.00 |    NULL |     20 |
|  7499 | ALLEN  | SALESMAN  | 7698 | 1981-02-20 | 1600.00 |  300.00 |     30 |
|  7521 | WARD   | SALESMAN  | 7698 | 1981-02-22 | 1250.00 |  500.00 |     30 |
|  7566 | JONES  | MANAGER   | 7839 | 1981-04-02 | 2975.00 |    NULL |     20 |
|  7654 | MARTIN | SALESMAN  | 7698 | 1981-09-28 | 1250.00 | 1400.00 |     30 |
|  7698 | BLAKE  | MANAGER   | 7839 | 1981-05-01 | 2850.00 |    NULL |     30 |
|  7782 | CLARK  | MANAGER   | 7839 | 1981-06-09 | 2450.00 |    NULL |     10 |
|  7788 | SCOTT  | ANALYST   | 7566 | 1982-12-09 | 3000.00 |    NULL |     20 |
|  7839 | KING   | PRESIDENT | NULL | 1981-11-17 | 5000.00 |    NULL |     10 |
|  7844 | TURNER | SALESMAN  | 7698 | 1981-09-08 | 1500.00 |    0.00 |     30 |
|  7876 | ADAMS  | CLERK     | 7788 | 1983-01-12 | 1100.00 |    NULL |     20 |
|  7900 | JAMES  | CLERK     | 7698 | 1981-12-03 |  950.00 |    NULL |     30 |
|  7902 | FORD   | ANALYST   | 7566 | 1981-12-03 | 3000.00 |    NULL |     20 |
|  7934 | MILLER | CLERK     | 7782 | 1982-01-23 | 1300.00 |    NULL |     10 |
+-------+--------+-----------+------+------------+---------+---------+--------+
14 rows in set (0.00 sec)
```

```sql
-- find all emps whose comm is null.
SELECT * FROM emp WHERE comm = NULL;
```

**What it does:** **Wrong way.** `comm = NULL` is never true, so no rows are returned.

**Expected output:**

```
Empty set (0.00 sec)
```

```sql
SELECT * FROM emp WHERE comm IS NULL;
```

**What it does:** **Correct way.** 10 employees have no commission.

**Expected output:**

```
+-------+--------+-----------+------+------------+---------+------+--------+
| empno | ename  | job       | mgr  | hire       | sal     | comm | deptno |
+-------+--------+-----------+------+------------+---------+------+--------+
|  7369 | SMITH  | CLERK     | 7902 | 1980-12-17 |  800.00 | NULL |     20 |
|  7566 | JONES  | MANAGER   | 7839 | 1981-04-02 | 2975.00 | NULL |     20 |
|  7698 | BLAKE  | MANAGER   | 7839 | 1981-05-01 | 2850.00 | NULL |     30 |
|  7782 | CLARK  | MANAGER   | 7839 | 1981-06-09 | 2450.00 | NULL |     10 |
|  7788 | SCOTT  | ANALYST   | 7566 | 1982-12-09 | 3000.00 | NULL |     20 |
|  7839 | KING   | PRESIDENT | NULL | 1981-11-17 | 5000.00 | NULL |     10 |
|  7876 | ADAMS  | CLERK     | 7788 | 1983-01-12 | 1100.00 | NULL |     20 |
|  7900 | JAMES  | CLERK     | 7698 | 1981-12-03 |  950.00 | NULL |     30 |
|  7902 | FORD   | ANALYST   | 7566 | 1981-12-03 | 3000.00 | NULL |     20 |
|  7934 | MILLER | CLERK     | 7782 | 1982-01-23 | 1300.00 | NULL |     10 |
+-------+--------+-----------+------+------------+---------+------+--------+
10 rows in set (0.00 sec)
```

```sql
SELECT * FROM emp WHERE comm <=> NULL;
```

**What it does:** `<=>` also works. It gives the same 10 rows.

**Expected output:**

```
+-------+--------+-----------+------+------------+---------+------+--------+
| empno | ename  | job       | mgr  | hire       | sal     | comm | deptno |
+-------+--------+-----------+------+------------+---------+------+--------+
|  7369 | SMITH  | CLERK     | 7902 | 1980-12-17 |  800.00 | NULL |     20 |
|  7566 | JONES  | MANAGER   | 7839 | 1981-04-02 | 2975.00 | NULL |     20 |
|  7698 | BLAKE  | MANAGER   | 7839 | 1981-05-01 | 2850.00 | NULL |     30 |
|  7782 | CLARK  | MANAGER   | 7839 | 1981-06-09 | 2450.00 | NULL |     10 |
|  7788 | SCOTT  | ANALYST   | 7566 | 1982-12-09 | 3000.00 | NULL |     20 |
|  7839 | KING   | PRESIDENT | NULL | 1981-11-17 | 5000.00 | NULL |     10 |
|  7876 | ADAMS  | CLERK     | 7788 | 1983-01-12 | 1100.00 | NULL |     20 |
|  7900 | JAMES  | CLERK     | 7698 | 1981-12-03 |  950.00 | NULL |     30 |
|  7902 | FORD   | ANALYST   | 7566 | 1981-12-03 | 3000.00 | NULL |     20 |
|  7934 | MILLER | CLERK     | 7782 | 1982-01-23 | 1300.00 | NULL |     10 |
+-------+--------+-----------+------+------------+---------+------+--------+
10 rows in set (0.00 sec)
```

```sql
-- find all emps whose comm is not null.
SELECT * FROM emp WHERE comm IS NOT NULL;
```

**What it does:** Only the 4 employees that have a commission value. TURNER has `0.00`, which is a value (not `NULL`), so TURNER is included.

**Expected output:**

```
+-------+--------+----------+------+------------+---------+---------+--------+
| empno | ename  | job      | mgr  | hire       | sal     | comm    | deptno |
+-------+--------+----------+------+------------+---------+---------+--------+
|  7499 | ALLEN  | SALESMAN | 7698 | 1981-02-20 | 1600.00 |  300.00 |     30 |
|  7521 | WARD   | SALESMAN | 7698 | 1981-02-22 | 1250.00 |  500.00 |     30 |
|  7654 | MARTIN | SALESMAN | 7698 | 1981-09-28 | 1250.00 | 1400.00 |     30 |
|  7844 | TURNER | SALESMAN | 7698 | 1981-09-08 | 1500.00 |    0.00 |     30 |
+-------+--------+----------+------+------------+---------+---------+--------+
4 rows in set (0.00 sec)
```

(Your slide wrote `IN NOT NULL`. The correct spelling is **`IS NOT NULL`**.)

**Added point: `NULL` in calculations.** Any arithmetic with `NULL` gives `NULL`. Use `IFNULL(value, replacement)` to replace `NULL`.

```sql
SELECT ename, sal, comm, sal + comm, sal + IFNULL(comm, 0) FROM emp WHERE deptno = 30;
```

**What it does:** `sal + comm` is `NULL` when `comm` is `NULL`. `IFNULL(comm, 0)` treats a missing commission as 0, so the total is correct.

**Expected output:**

```
+--------+---------+---------+------------+-----------------------+
| ename  | sal     | comm    | sal + comm | sal + IFNULL(comm, 0) |
+--------+---------+---------+------------+-----------------------+
| ALLEN  | 1600.00 |  300.00 |    1900.00 |               1900.00 |
| WARD   | 1250.00 |  500.00 |    1750.00 |               1750.00 |
| MARTIN | 1250.00 | 1400.00 |    2650.00 |               2650.00 |
| BLAKE  | 2850.00 |    NULL |       NULL |               2850.00 |
| TURNER | 1500.00 |    0.00 |    1500.00 |               1500.00 |
| JAMES  |  950.00 |    NULL |       NULL |                950.00 |
+--------+---------+---------+------------+-----------------------+
6 rows in set (0.00 sec)
```

---

## 9. `BETWEEN` Operator

**Simple meaning:** `BETWEEN a AND b` checks if a value is in a range. **Both ends are included.**

- More **readable** than writing two comparisons with `AND`.
- Can be **faster** than the `AND` form for the same task (as taught in class).
- The opposite is **`NOT BETWEEN`**.

```sql
-- get all emps whose sal is between 1500 and 2000.
SELECT * FROM emp WHERE sal >= 1500 AND sal <= 2000;
```

**What it does:** The long way, using two comparisons.

**Expected output:**

```
+-------+--------+----------+------+------------+---------+--------+--------+
| empno | ename  | job      | mgr  | hire       | sal     | comm   | deptno |
+-------+--------+----------+------+------------+---------+--------+--------+
|  7499 | ALLEN  | SALESMAN | 7698 | 1981-02-20 | 1600.00 | 300.00 |     30 |
|  7844 | TURNER | SALESMAN | 7698 | 1981-09-08 | 1500.00 |   0.00 |     30 |
+-------+--------+----------+------+------------+---------+--------+--------+
2 rows in set (0.00 sec)
```

```sql
SELECT * FROM emp WHERE sal BETWEEN 1500 AND 2000;
```

**What it does:** The short way. Same result. TURNER (exactly 1500) is included because both ends are included.

**Expected output:**

```
+-------+--------+----------+------+------------+---------+--------+--------+
| empno | ename  | job      | mgr  | hire       | sal     | comm   | deptno |
+-------+--------+----------+------+------------+---------+--------+--------+
|  7499 | ALLEN  | SALESMAN | 7698 | 1981-02-20 | 1600.00 | 300.00 |     30 |
|  7844 | TURNER | SALESMAN | 7698 | 1981-09-08 | 1500.00 |   0.00 |     30 |
+-------+--------+----------+------+------------+---------+--------+--------+
2 rows in set (0.00 sec)
```

```sql
-- get all emps hired in year 1982.
SELECT * FROM emp WHERE hire BETWEEN '1982-01-01' AND '1982-12-31';
```

**What it does:** `BETWEEN` works for dates too. Date values are written in single quotes as `'YYYY-MM-DD'`.

**Expected output:**

```
+-------+--------+---------+------+------------+---------+------+--------+
| empno | ename  | job     | mgr  | hire       | sal     | comm | deptno |
+-------+--------+---------+------+------------+---------+------+--------+
|  7788 | SCOTT  | ANALYST | 7566 | 1982-12-09 | 3000.00 | NULL |     20 |
|  7934 | MILLER | CLERK   | 7782 | 1982-01-23 | 1300.00 | NULL |     10 |
+-------+--------+---------+------+------------+---------+------+--------+
2 rows in set (0.00 sec)
```

**`BETWEEN` with text.** For text, `BETWEEN` compares **alphabetical order**. To test this, the class added three test rows to `emp` (only `empno` and `ename` are given, so the other columns are `NULL`). We remove them again at the end.

```sql
INSERT INTO emp(empno, ename) VALUES (1, 'F'), (2, 'K'), (3, 'L');
```

**What it does:** Adds employees named `F`, `K` and `L`.

**Expected output:**

```
Query OK, 3 rows affected (0.00 sec)
Records: 3  Duplicates: 0  Warnings: 0
```

```sql
-- get all emps whose name is between 'F' to 'K'.
SELECT * FROM emp WHERE ename BETWEEN 'F' AND 'K';
```

**What it does:** Names from `F` up to `K`. `KING` is **not** shown, because `KING` comes after `K` alphabetically (a longer word is bigger than its first letter alone).

**Expected output:**

```
+-------+-------+---------+------+------------+---------+------+--------+
| empno | ename | job     | mgr  | hire       | sal     | comm | deptno |
+-------+-------+---------+------+------------+---------+------+--------+
|  7566 | JONES | MANAGER | 7839 | 1981-04-02 | 2975.00 | NULL |     20 |
|  7900 | JAMES | CLERK   | 7698 | 1981-12-03 |  950.00 | NULL |     30 |
|  7902 | FORD  | ANALYST | 7566 | 1981-12-03 | 3000.00 | NULL |     20 |
|     1 | F     | NULL    | NULL | NULL       |    NULL | NULL |   NULL |
|     2 | K     | NULL    | NULL | NULL       |    NULL | NULL |   NULL |
+-------+-------+---------+------+------------+---------+------+--------+
5 rows in set (0.00 sec)
```

```sql
SELECT * FROM emp WHERE ename BETWEEN 'F' AND 'L';
```

**What it does:** The upper limit is now `L`, so `KING` and the test name `L` are both included. This is the query behind your comment "it also includes name L (if any)".

**Expected output:**

```
+-------+-------+-----------+------+------------+---------+------+--------+
| empno | ename | job       | mgr  | hire       | sal     | comm | deptno |
+-------+-------+-----------+------+------------+---------+------+--------+
|  7566 | JONES | MANAGER   | 7839 | 1981-04-02 | 2975.00 | NULL |     20 |
|  7839 | KING  | PRESIDENT | NULL | 1981-11-17 | 5000.00 | NULL |     10 |
|  7900 | JAMES | CLERK     | 7698 | 1981-12-03 |  950.00 | NULL |     30 |
|  7902 | FORD  | ANALYST   | 7566 | 1981-12-03 | 3000.00 | NULL |     20 |
|     1 | F     | NULL      | NULL | NULL       |    NULL | NULL |   NULL |
|     2 | K     | NULL      | NULL | NULL       |    NULL | NULL |   NULL |
|     3 | L     | NULL      | NULL | NULL       |    NULL | NULL |   NULL |
+-------+-------+-----------+------+------------+---------+------+--------+
7 rows in set (0.00 sec)
```

```sql
SELECT * FROM emp WHERE ename BETWEEN 'F' AND 'L' AND ename != 'L';
```

**What it does:** Same range, but the name `L` is skipped. This gives every name starting with F to K.

**Expected output:**

```
+-------+-------+-----------+------+------------+---------+------+--------+
| empno | ename | job       | mgr  | hire       | sal     | comm | deptno |
+-------+-------+-----------+------+------------+---------+------+--------+
|  7566 | JONES | MANAGER   | 7839 | 1981-04-02 | 2975.00 | NULL |     20 |
|  7839 | KING  | PRESIDENT | NULL | 1981-11-17 | 5000.00 | NULL |     10 |
|  7900 | JAMES | CLERK     | 7698 | 1981-12-03 |  950.00 | NULL |     30 |
|  7902 | FORD  | ANALYST   | 7566 | 1981-12-03 | 3000.00 | NULL |     20 |
|     1 | F     | NULL      | NULL | NULL       |    NULL | NULL |   NULL |
|     2 | K     | NULL      | NULL | NULL       |    NULL | NULL |   NULL |
+-------+-------+-----------+------+------------+---------+------+--------+
6 rows in set (0.00 sec)
```

```sql
-- clean up the test rows
DELETE FROM emp WHERE empno IN (1, 2, 3);
```

**What it does:** Removes the three test rows so `emp` is back to 14 rows. (Section 10 describes `IN`.)

**Expected output:**

```
Query OK, 3 rows affected (0.00 sec)
```

```sql
SELECT ename, sal FROM emp WHERE sal NOT BETWEEN 1000 AND 3000;
```

**What it does:** **(Added point.)** `NOT BETWEEN` gives the values **outside** the range.

**Expected output:**

```
+-------+---------+
| ename | sal     |
+-------+---------+
| SMITH |  800.00 |
| KING  | 5000.00 |
| JAMES |  950.00 |
+-------+---------+
3 rows in set (0.00 sec)
```

---

## 10. `IN` Operator

**Simple meaning:** `IN (v1, v2, v3)` checks if a value matches **any value in a list**.

- More **readable** than many `OR` conditions.
- **Faster** than using `OR` for the same work (as taught in class).
- The opposite is **`NOT IN`**.

```sql
-- find all ANALYST, MANAGER and PRESIDENT.
SELECT * FROM emp WHERE job = 'ANALYST' OR job = 'MANAGER' OR job = 'PRESIDENT';
```

**What it does:** The long way, with three `OR` conditions.

**Expected output:**

```
+-------+-------+-----------+------+------------+---------+------+--------+
| empno | ename | job       | mgr  | hire       | sal     | comm | deptno |
+-------+-------+-----------+------+------------+---------+------+--------+
|  7566 | JONES | MANAGER   | 7839 | 1981-04-02 | 2975.00 | NULL |     20 |
|  7698 | BLAKE | MANAGER   | 7839 | 1981-05-01 | 2850.00 | NULL |     30 |
|  7782 | CLARK | MANAGER   | 7839 | 1981-06-09 | 2450.00 | NULL |     10 |
|  7788 | SCOTT | ANALYST   | 7566 | 1982-12-09 | 3000.00 | NULL |     20 |
|  7839 | KING  | PRESIDENT | NULL | 1981-11-17 | 5000.00 | NULL |     10 |
|  7902 | FORD  | ANALYST   | 7566 | 1981-12-03 | 3000.00 | NULL |     20 |
+-------+-------+-----------+------+------------+---------+------+--------+
6 rows in set (0.00 sec)
```

```sql
SELECT * FROM emp WHERE job IN ('ANALYST', 'MANAGER', 'PRESIDENT');
```

**What it does:** The short way. Same 6 rows.

**Expected output:**

```
+-------+-------+-----------+------+------------+---------+------+--------+
| empno | ename | job       | mgr  | hire       | sal     | comm | deptno |
+-------+-------+-----------+------+------------+---------+------+--------+
|  7566 | JONES | MANAGER   | 7839 | 1981-04-02 | 2975.00 | NULL |     20 |
|  7698 | BLAKE | MANAGER   | 7839 | 1981-05-01 | 2850.00 | NULL |     30 |
|  7782 | CLARK | MANAGER   | 7839 | 1981-06-09 | 2450.00 | NULL |     10 |
|  7788 | SCOTT | ANALYST   | 7566 | 1982-12-09 | 3000.00 | NULL |     20 |
|  7839 | KING  | PRESIDENT | NULL | 1981-11-17 | 5000.00 | NULL |     10 |
|  7902 | FORD  | ANALYST   | 7566 | 1981-12-03 | 3000.00 | NULL |     20 |
+-------+-------+-----------+------+------------+---------+------+--------+
6 rows in set (0.00 sec)
```

```sql
SELECT ename, job FROM emp WHERE job NOT IN ('CLERK', 'SALESMAN');
```

**What it does:** **(Added point.)** `NOT IN` gives everyone whose job is **not** in the list.

**Expected output:**

```
+-------+-----------+
| ename | job       |
+-------+-----------+
| JONES | MANAGER   |
| BLAKE | MANAGER   |
| CLARK | MANAGER   |
| SCOTT | ANALYST   |
| KING  | PRESIDENT |
| FORD  | ANALYST   |
+-------+-----------+
6 rows in set (0.00 sec)
```

```sql
SELECT * FROM emp WHERE mgr NOT IN (7698, NULL);
```

**What it does:** **(Added point: a common trap.)** If the list contains `NULL`, `NOT IN` returns **no rows at all**, because the comparison with `NULL` is never true. Remove `NULL` from the list.

**Expected output:**

```
Empty set (0.00 sec)
```

---

## 11. `LIKE` Operator

**Simple meaning:** `LIKE` finds **similar** text, using a pattern. It is used with the special wildcard characters:

| Wildcard | Meaning |
|---|---|
| `%` | any number of any characters (even zero characters) |
| `_` | exactly **one** character (any character) |

Employee names in `emp`: SMITH, ALLEN, WARD, JONES, MARTIN, BLAKE, CLARK, SCOTT, KING, TURNER, ADAMS, JAMES, FORD, MILLER.

```sql
-- get all emps whose name start with B
SELECT * FROM emp WHERE ename LIKE 'B%';
```

**What it does:** `B%` means: starts with B, followed by anything.

**Expected output:**

```
+-------+-------+---------+------+------------+---------+------+--------+
| empno | ename | job     | mgr  | hire       | sal     | comm | deptno |
+-------+-------+---------+------+------------+---------+------+--------+
|  7698 | BLAKE | MANAGER | 7839 | 1981-05-01 | 2850.00 | NULL |     30 |
+-------+-------+---------+------+------------+---------+------+--------+
1 row in set (0.00 sec)
```

```sql
-- get all emps whose name end with H
SELECT * FROM emp WHERE ename LIKE '%H';
```

**What it does:** `%H` means: anything, then ends with H.

**Expected output:**

```
+-------+-------+-------+------+------------+--------+------+--------+
| empno | ename | job   | mgr  | hire       | sal    | comm | deptno |
+-------+-------+-------+------+------------+--------+------+--------+
|  7369 | SMITH | CLERK | 7902 | 1980-12-17 | 800.00 | NULL |     20 |
+-------+-------+-------+------+------------+--------+------+--------+
1 row in set (0.00 sec)
```

```sql
-- get all emps whose name contains U
SELECT * FROM emp WHERE ename LIKE '%U%';
```

**What it does:** `%U%` means: contains U anywhere.

**Expected output:**

```
+-------+--------+----------+------+------------+---------+------+--------+
| empno | ename  | job      | mgr  | hire       | sal     | comm | deptno |
+-------+--------+----------+------+------------+---------+------+--------+
|  7844 | TURNER | SALESMAN | 7698 | 1981-09-08 | 1500.00 | 0.00 |     30 |
+-------+--------+----------+------+------------+---------+------+--------+
1 row in set (0.00 sec)
```

```sql
-- get all emps whose name contains any 4 letters
SELECT * FROM emp WHERE ename LIKE '____';
```

**What it does:** Four underscores mean exactly 4 characters, so names of exactly 4 letters.

**Expected output:**

```
+-------+-------+-----------+------+------------+---------+--------+--------+
| empno | ename | job       | mgr  | hire       | sal     | comm   | deptno |
+-------+-------+-----------+------+------------+---------+--------+--------+
|  7521 | WARD  | SALESMAN  | 7698 | 1981-02-22 | 1250.00 | 500.00 |     30 |
|  7839 | KING  | PRESIDENT | NULL | 1981-11-17 | 5000.00 |   NULL |     10 |
|  7902 | FORD  | ANALYST   | 7566 | 1981-12-03 | 3000.00 |   NULL |     20 |
+-------+-------+-----------+------+------------+---------+--------+--------+
3 rows in set (0.00 sec)
```

```sql
-- find all emps whose name contains A twice
SELECT * FROM emp WHERE ename LIKE '%A%A%';
```

**What it does:** The pattern needs an A, then more characters, then another A.

**Expected output:**

```
+-------+-------+-------+------+------------+---------+------+--------+
| empno | ename | job   | mgr  | hire       | sal     | comm | deptno |
+-------+-------+-------+------+------------+---------+------+--------+
|  7876 | ADAMS | CLERK | 7788 | 1983-01-12 | 1100.00 | NULL |     20 |
+-------+-------+-------+------+------------+---------+------+--------+
1 row in set (0.00 sec)
```

**Names that contain A only once.** Your class tried two versions:

**Version 1 (wrong):** `NOT LIKE '%A%A%'` gives everyone who does **not** have two As. That includes names with **no A at all** (like SMITH). Count of rows:

```sql
SELECT COUNT(*) FROM emp WHERE ename NOT LIKE '%A%A%';
```

**What it does:** 13 of the 14 names do not have two As. Not what we want.

**Expected output:**

```
+----------+
| COUNT(*) |
+----------+
|       13 |
+----------+
1 row in set (0.00 sec)
```

**Version 2 (correct):** the name must contain an A **and** must not contain two As.

```sql
-- find all emps whose name contains A only once
SELECT * FROM emp WHERE ename LIKE '%A%' AND ename NOT LIKE '%A%A%';
```

**What it does:** Contains at least one A and does not contain two. Six names match.

**Expected output:**

```
+-------+--------+----------+------+------------+---------+---------+--------+
| empno | ename  | job      | mgr  | hire       | sal     | comm    | deptno |
+-------+--------+----------+------+------------+---------+---------+--------+
|  7499 | ALLEN  | SALESMAN | 7698 | 1981-02-20 | 1600.00 |  300.00 |     30 |
|  7521 | WARD   | SALESMAN | 7698 | 1981-02-22 | 1250.00 |  500.00 |     30 |
|  7654 | MARTIN | SALESMAN | 7698 | 1981-09-28 | 1250.00 | 1400.00 |     30 |
|  7698 | BLAKE  | MANAGER  | 7839 | 1981-05-01 | 2850.00 |    NULL |     30 |
|  7782 | CLARK  | MANAGER  | 7839 | 1981-06-09 | 2450.00 |    NULL |     10 |
|  7900 | JAMES  | CLERK    | 7698 | 1981-12-03 |  950.00 |    NULL |     30 |
+-------+--------+----------+------+------------+---------+---------+--------+
6 rows in set (0.00 sec)
```

```sql
-- (added) second letter is A
SELECT * FROM emp WHERE ename LIKE '_A%';
```

**What it does:** **(Added point.)** `_` is one letter of any kind, so `_A%` means the second letter is A.

**Expected output:**

```
+-------+--------+----------+------+------------+---------+---------+--------+
| empno | ename  | job      | mgr  | hire       | sal     | comm    | deptno |
+-------+--------+----------+------+------------+---------+---------+--------+
|  7521 | WARD   | SALESMAN | 7698 | 1981-02-22 | 1250.00 |  500.00 |     30 |
|  7654 | MARTIN | SALESMAN | 7698 | 1981-09-28 | 1250.00 | 1400.00 |     30 |
|  7900 | JAMES  | CLERK    | 7698 | 1981-12-03 |  950.00 |    NULL |     30 |
+-------+--------+----------+------+------------+---------+---------+--------+
3 rows in set (0.00 sec)
```

**Points about `LIKE`:**

- With the default collation, `LIKE` ignores upper and lower case (`'b%'` also finds BLAKE).
- To search for a real `%` or `_` character, put a backslash before it: `LIKE '10\%'`.
- A pattern that starts with `%` (like `'%H'`) cannot use an index, so it is slower on big tables.

---

## Important Points Added (Missing from Your Notes)

### 1. Order in Which a Query Is Written

```sql
SELECT [DISTINCT] columns
FROM   table
WHERE  condition
ORDER BY columns
LIMIT  m, n;
```

The clauses must be written in this order, or you get a syntax error.

### 2. Order in Which MySQL Runs It (Why Aliases Can Differ)

| Step | Clause | Meaning |
|---|---|---|
| 1 | `FROM` | pick the table |
| 2 | `WHERE` | keep matching rows |
| 3 | `SELECT` | calculate columns and aliases |
| 4 | `DISTINCT` | remove duplicates |
| 5 | `ORDER BY` | sort |
| 6 | `LIMIT` | take the rows |

This is why **`ORDER BY` can use an alias**, but **`WHERE` cannot** (`WHERE` runs before the alias exists).

### 3. Comparison Quick Reference

| Task | Use | Not |
|---|---|---|
| Value is missing | `IS NULL` | `= NULL` |
| Value in a list | `IN (...)` | many `OR` |
| Value in a range | `BETWEEN a AND b` | `>= a AND <= b` (works, but longer) |
| Text pattern | `LIKE 'A%'` | `= 'A%'` |
| Not equal | `!=` or `<>` | `=!` |

### 4. Text Comparison Is Case Insensitive by Default

`WHERE ename = 'smith'` also finds `SMITH` with the default collation.

### 5. Common Mistakes

| Mistake | Problem |
|---|---|
| `WHERE comm = NULL` | Always returns nothing. Use `IS NULL`. |
| `WHERE sal > 1000 sal < 2000` | Missing `AND`. Syntax error. |
| `ORDER BY` placed before `WHERE` | Syntax error |
| `LIMIT n, m` thinking it means "n rows" | In `LIMIT m, n` the first number is the **offset** |
| `NOT IN` with a list that has `NULL` | Returns no rows |
| `ename = 'S%'` | `%` only works with `LIKE` |
| Using `WHERE` on an alias | Unknown column error. Repeat the expression or use `HAVING`/a subquery. |

---

## Points to Check in Your Notes and Slides

| Your note or slide | More accurate |
|---|---|
| `IN NOT NULL` (NULL operators note) | `IS NOT NULL` |
| The comment list under `BETWEEN 'F' AND 'K'` shows F, FORD, JAMES, JONES, K, **KING** | With `'K'` as the upper limit, `KING` is **not** included (`KING` is greater than `K`). `KING` appears only with `BETWEEN 'F' AND 'L'`. |
| `NOT LIKE '%A%A%'` as the answer for "A only once" | It also returns names with no A. The correct version adds `LIKE '%A%' AND`, which your class fixed on the next line. |
| `BETWEEN` is "faster than `AND`" | They give the same result and MySQL treats `BETWEEN` as `>= AND <=`. The real benefit is readability. |
| `IN` is "faster than `OR`" | For a list of constants, MySQL can search the list quickly, so it is never slower, but the main benefit is readability. |
| "In MySQL, `ORDER BY` can be done by alias name and column number" | Correct. Using the column number is **not recommended**, because the query breaks if you change the select list. |

---

## Interview Questions

**1. What does `DISTINCT` do?**
It removes duplicate rows from the result.

**2. How do you get the 3rd highest salary?**
`SELECT DISTINCT sal FROM emp ORDER BY sal DESC LIMIT 2, 1;`

**3. What is the default sort order of `ORDER BY`?**
Ascending (`ASC`).

**4. What is the difference between `WHERE` and `CASE ... WHEN`?**
`WHERE` filters rows (after `FROM`). `CASE ... WHEN` creates a computed column (before `FROM`).

**5. Why does `WHERE comm = NULL` return nothing?**
`NULL` is not equal to anything, even to `NULL`. Use `IS NULL`.

**6. Is `BETWEEN` inclusive or exclusive?**
Inclusive. Both ends are included.

**7. What is the precedence of `NOT`, `AND` and `OR`?**
`NOT` first, then `AND`, then `OR`. Use brackets to be clear.

**8. What do `%` and `_` mean in `LIKE`?**
`%` is any number of characters. `_` is exactly one character.

**9. What does `LIMIT 3, 2` mean?**
Skip the first 3 rows, then return 2 rows.

**10. What is the difference between `IN` and `BETWEEN`?**
`IN` matches a list of separate values. `BETWEEN` matches a continuous range.

---

## Learning Outcomes

After Part 2 you can:

- Remove duplicates with `DISTINCT`, also for a combination of columns.
- Limit the output with `LIMIT n` and `LIMIT m, n`.
- Sort data with `ORDER BY` using `ASC`, `DESC`, many columns, an alias and a column number.
- Find the highest, lowest and Nth value with `ORDER BY` and `LIMIT`.
- Filter rows with `WHERE`, using relational and logical operators.
- Explain operator precedence and the difference between `WHERE` and `WHEN`.
- Test for missing values with `IS NULL`, `IS NOT NULL` and `<=>`.
- Use `BETWEEN`, `IN` and `LIKE` (and their `NOT` forms) correctly.

---

## Repository Contents

```
Day3/
 ├── README.md          – this file
 ├── day04.md           – class notes: DISTINCT, LIMIT, ORDER BY
 ├── day05.md           – class notes: WHERE, NULL, BETWEEN, IN, LIKE
 └── classwork-db.sql   – books, dept, emp, bonus, salgrade, dummy tables
```
