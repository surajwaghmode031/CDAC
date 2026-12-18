# Day 4 – Database Technologies (MySQL) – LIKE, UPDATE, DELETE, TRUNCATE, DROP and SQL Functions

## Topics Covered

1. `LIKE` – more pattern examples (`%`)
2. `UPDATE` – change the data of a table (DML)
3. Removing data again: `DELETE` vs `TRUNCATE` vs `DROP` (`DROP TABLE`, `DROP DATABASE`) and restoring the tables
4. `HELP` – the built-in help of the MySQL client
5. `DUAL` table
6. SQL functions – overview
7. Information functions (`USER()`, `DATABASE()`, `NOW()`, `SYSDATE()`, `VERSION()`)
8. String functions (`ASCII`, `CHAR`, `LENGTH`, `CONCAT`, `SUBSTRING`, `LEFT`, `RIGHT`, `MID`, `REPLACE`, `UPPER`, `LOWER`, `INSTR` ...)
9. Date and time functions (`NOW`, `SYSDATE`, `CURRENT_DATE`, `DATE_ADD`, `DATEDIFF`, `TIMESTAMPDIFF` ...)
10. Quiz with answers

> **How to read this file:** every point has a simple explanation, then the query, what the query does, and its output.
> The outputs shown are the **expected outputs for the sample data** in `classwork-db.sql` (tables `books`, `emp`, ...).
> Functions that read the clock or the server (`NOW()`, `USER()`, `VERSION()` ...) give a **different value on every machine**, so their outputs are **sample values**. They are marked "Sample output". For date examples the sample server time is **2020-10-27 16:51:19**.
> **Login used for the examples:** `mysql -u edac -pedac dacdb`

---

## 1. `LIKE` – More Pattern Examples

**Simple meaning:** `LIKE` searches **text by a pattern**. The wildcard `%` means **0 or more occurrences of any character**. (The other wildcard `_` means exactly one character.)

**Diagram: how `%` stretches**

```
 pattern  '%I%'      →   [anything] I [anything]        name contains I (at any place)
 pattern  '%LL%'     →   [anything] L L [anything]      two L's side by side
 pattern  '%A%A%'    →   [anything] A [anything] A [anything]   A comes at least twice (not necessarily side by side)
```

```sql
-- find all emps whose name contains I
SELECT empno, ename, sal FROM emp WHERE ename LIKE '%I%';
```

**What it does:** `%I%` means: any characters, then `I`, then any characters. So every name that has an `I` anywhere is returned. Matching ignores upper/lower case with the default collation.

**Expected output:**

```
+-------+--------+---------+
| empno | ename  | sal     |
+-------+--------+---------+
|  7369 | SMITH  |  800.00 |
|  7654 | MARTIN | 1250.00 |
|  7839 | KING   | 5000.00 |
|  7934 | MILLER | 1300.00 |
+-------+--------+---------+
4 rows in set (0.00 sec)
```

```sql
-- find all emps whose name contains L twice (consecutive)
SELECT empno, ename, sal FROM emp WHERE ename LIKE '%LL%';
```

**What it does:** `LL` written together in the pattern means two L's **next to each other**.

**Expected output:**

```
+-------+--------+---------+
| empno | ename  | sal     |
+-------+--------+---------+
|  7499 | ALLEN  | 1600.00 |
|  7934 | MILLER | 1300.00 |
+-------+--------+---------+
2 rows in set (0.00 sec)
```

```sql
-- find all emps whose name contains A twice
SELECT empno, ename, sal FROM emp WHERE ename LIKE '%A%A%';
```

**What it does:** The two `A`'s can be anywhere in the name (not necessarily together). Only ADAMS has two A's.

**Expected output:**

```
+-------+-------+---------+
| empno | ename | sal     |
+-------+-------+---------+
|  7876 | ADAMS | 1100.00 |
+-------+-------+---------+
1 row in set (0.00 sec)
```

---

## 2. `UPDATE` – Change Existing Data (DML)

**Simple meaning:** `UPDATE` **changes the values of one or more rows** that are already in the table. It does not add or remove rows.

**Syntax:**

```sql
UPDATE tablename SET colname = new-value WHERE colname = value;
```

| What you want | Syntax |
|---|---|
| Change one column of some rows | `UPDATE table SET c2 = new-value WHERE c1 = some-value;` |
| Change many columns of some rows | `UPDATE table SET c2 = new-value, c3 = new-value WHERE c1 = some-value;` |
| Change one column of **all** rows | `UPDATE table SET c2 = new-value;` (no `WHERE`) |

**Diagram: what `UPDATE ... WHERE id = 1001` does**

```mermaid
flowchart LR
    A["All rows of books"] --> B{"WHERE id = 1001<br/>is true for the row?"}
    B -- yes --> C["SET price = 223.450<br/>row is changed"]
    B -- no --> D["row is left as it is"]
    C --> E["Table with the changed row"]
    D --> E
```

**Caution:** without `WHERE`, **every row** is updated. Always check the `WHERE` clause before pressing Enter.

```sql
SELECT * FROM books;
```

**What it does:** Shows the table before any change. `*` means all columns.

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
UPDATE books SET price=223.450 WHERE id=1001;
```

**What it does:** Changes the price of the book with `id` 1001 (Exploring C). `id` is the primary key, so exactly one row matches.

**Expected output:**

```
Query OK, 1 row affected (0.00 sec)
Rows matched: 1  Changed: 1  Warnings: 0
```

```sql
SELECT * FROM books;
```

**What it does:** Only the price of the first row has changed (123.456 became 223.450).

**Expected output:**

```
+------+---------------------------------+-------------------+-------------------+---------+
| id   | name                            | author            | subject           | price   |
+------+---------------------------------+-------------------+-------------------+---------+
| 1001 | Exploring C                     | Yashwant Kanetkar | C Programming     | 223.450 |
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
UPDATE books SET author='Yashwant P Kanetkar', price=323.450 WHERE id=1001;
```

**What it does:** Changes **two columns together** (author and price). The columns are separated by a comma, and `WHERE` is written only once.

**Expected output:**

```
Query OK, 1 row affected (0.00 sec)
Rows matched: 1  Changed: 1  Warnings: 0
```

```sql
SELECT * FROM books;
```

**What it does:** Both author and price of book 1001 are changed.

**Expected output:**

```
+------+---------------------------------+---------------------+-------------------+---------+
| id   | name                            | author              | subject           | price   |
+------+---------------------------------+---------------------+-------------------+---------+
| 1001 | Exploring C                     | Yashwant P Kanetkar | C Programming     | 323.450 |
| 1002 | Pointers in C                   | Yashwant Kanetkar   | C Programming     | 371.019 |
| 1003 | ANSI C Programming              | E Balaguruswami     | C Programming     | 334.215 |
| 1004 | ANSI C Programming              | Dennis Ritchie      | C Programming     | 140.121 |
| 2001 | C++ Complete Reference          | Herbert Schildt     | C++ Programming   | 417.764 |
| 2002 | C++ Primer                      | Stanley Lippman     | C++ Programming   | 620.665 |
| 2003 | C++ Programming Language        | Bjarne Stroustrup   | C++ Programming   | 987.213 |
| 3001 | Java Complete Reference         | Herbert Schildt     | Java Programming  | 525.121 |
| 3002 | Core Java Volume I              | Cay Horstmann       | Java Programming  | 575.651 |
| 3003 | Java Programming Language       | James Gosling       | Java Programming  | 458.238 |
| 4001 | Operating System Concepts       | Peter Galvin        | Operating Systems | 567.391 |
| 4002 | Design of UNIX Operating System | Mauris J Bach       | Operating Systems | 421.938 |
| 4003 | UNIX Internals                  | Uresh Vahalia       | Operating Systems | 352.822 |
+------+---------------------------------+---------------------+-------------------+---------+
13 rows in set (0.00 sec)
```

```sql
-- increase price of all 'C Programming' books by 10%.
UPDATE books SET price = price + price * 0.10 WHERE subject = 'C Programming';
```

**What it does:** The **old value is used in the calculation**: new price = old price + 10% of old price. `WHERE` limits the change to the 4 C Programming books.

**Expected output:**

```
Query OK, 4 rows affected (0.00 sec)
Rows matched: 4  Changed: 4  Warnings: 0
```

```sql
SELECT * FROM books;
```

**What it does:** Prices of the 4 C Programming books are now 10% higher (for example 323.450 became 355.795). Other books are unchanged.

**Expected output:**

```
+------+---------------------------------+---------------------+-------------------+---------+
| id   | name                            | author              | subject           | price   |
+------+---------------------------------+---------------------+-------------------+---------+
| 1001 | Exploring C                     | Yashwant P Kanetkar | C Programming     | 355.795 |
| 1002 | Pointers in C                   | Yashwant Kanetkar   | C Programming     | 408.121 |
| 1003 | ANSI C Programming              | E Balaguruswami     | C Programming     | 367.636 |
| 1004 | ANSI C Programming              | Dennis Ritchie      | C Programming     | 154.133 |
| 2001 | C++ Complete Reference          | Herbert Schildt     | C++ Programming   | 417.764 |
| 2002 | C++ Primer                      | Stanley Lippman     | C++ Programming   | 620.665 |
| 2003 | C++ Programming Language        | Bjarne Stroustrup   | C++ Programming   | 987.213 |
| 3001 | Java Complete Reference         | Herbert Schildt     | Java Programming  | 525.121 |
| 3002 | Core Java Volume I              | Cay Horstmann       | Java Programming  | 575.651 |
| 3003 | Java Programming Language       | James Gosling       | Java Programming  | 458.238 |
| 4001 | Operating System Concepts       | Peter Galvin        | Operating Systems | 567.391 |
| 4002 | Design of UNIX Operating System | Mauris J Bach       | Operating Systems | 421.938 |
| 4003 | UNIX Internals                  | Uresh Vahalia       | Operating Systems | 352.822 |
+------+---------------------------------+---------------------+-------------------+---------+
13 rows in set (0.00 sec)
```

```sql
-- increase price of all books by 5%.
UPDATE books SET price = price + price * 0.05;
```

**What it does:** No `WHERE`, so **all 13 rows** are updated.

**Expected output:**

```
Query OK, 13 rows affected (0.00 sec)
Rows matched: 13  Changed: 13  Warnings: 0
```

```sql
SELECT * FROM books;
```

**What it does:** Every price is now 5% higher than before.

**Expected output:**

```
+------+---------------------------------+---------------------+-------------------+----------+
| id   | name                            | author              | subject           | price    |
+------+---------------------------------+---------------------+-------------------+----------+
| 1001 | Exploring C                     | Yashwant P Kanetkar | C Programming     |  373.585 |
| 1002 | Pointers in C                   | Yashwant Kanetkar   | C Programming     |  428.527 |
| 1003 | ANSI C Programming              | E Balaguruswami     | C Programming     |  386.018 |
| 1004 | ANSI C Programming              | Dennis Ritchie      | C Programming     |  161.840 |
| 2001 | C++ Complete Reference          | Herbert Schildt     | C++ Programming   |  438.652 |
| 2002 | C++ Primer                      | Stanley Lippman     | C++ Programming   |  651.698 |
| 2003 | C++ Programming Language        | Bjarne Stroustrup   | C++ Programming   | 1036.574 |
| 3001 | Java Complete Reference         | Herbert Schildt     | Java Programming  |  551.377 |
| 3002 | Core Java Volume I              | Cay Horstmann       | Java Programming  |  604.434 |
| 3003 | Java Programming Language       | James Gosling       | Java Programming  |  481.150 |
| 4001 | Operating System Concepts       | Peter Galvin        | Operating Systems |  595.761 |
| 4002 | Design of UNIX Operating System | Mauris J Bach       | Operating Systems |  443.035 |
| 4003 | UNIX Internals                  | Uresh Vahalia       | Operating Systems |  370.463 |
+------+---------------------------------+---------------------+-------------------+----------+
13 rows in set (0.00 sec)
```

> **Note:** `price` is a `FLOAT(7,3)` column, so MySQL rounds every result to 3 decimals. In rare cases the last digit on your machine can differ by 0.001.

---

## 3. Removing Data Again: `DELETE`, `TRUNCATE` and `DROP`

**Simple meaning:** all three remove data, but they work very differently **inside the disk**. MySQL keeps each table in a **table file** (data + metadata) inside the **database directory (db dir)**, which is inside the **data directory (data dir)**. The metadata is the table structure.

**Diagram: the three commands on the table file**

```
        DELETE FROM table                TRUNCATE TABLE table              DROP TABLE table
 ┌─ data dir ───────────────────┐  ┌─ data dir ───────────────────┐  ┌─ data dir ───────────────────┐
 │ ┌─ db dir ────────────────┐  │  │ ┌─ db dir ────────────────┐  │  │ ┌─ db dir ────────────────┐  │
 │ │  table file (data+meta) │  │  │ │  table file (data+meta) │  │  │ │  ✗ table file deleted   │  │
 │ │ ┌─────────────────────┐ │  │  │ │ ┌─────────────────────┐ │  │  │ │  (structure + data      │  │
 │ │ │ ▒▒▒▒ metadata ▒▒▒▒▒ │ │  │  │ │ │ ▒▒▒▒ metadata ▒▒▒▒▒ │ │  │  │ │   both gone)            │  │
 │ │ │ row ✗ marked deleted│ │  │  │ │ └─────────────────────┘ │  │  │ └─────────────────────────┘  │
 │ │ │ row ✗ marked deleted│ │  │  │ │  ✗ all row space freed  │  │  └──────────────────────────────┘
 │ │ │ row ✗ marked deleted│ │  │  │ └─────────────────────────┘  │
 │ │ └─────────────────────┘ │  │  └──────────────────────────────┘
 │ └─────────────────────────┘  │
 └──────────────────────────────┘
```

| | `DELETE` | `TRUNCATE` | `DROP` |
|---|---|---|---|
| On disk | ① All rows are only **marked as deleted**. ② Their space can be **overwritten (reused) by new records**. ③ **File size is not changed** (much). | ① File size is **truncated so that only the structure is kept**. ② **All rows' space is released**. ③ **Much faster for a huge table**. | ① **Table file is deleted** (structure and data). |
| Category | **DML** query – can be **rolled back** | **DDL** query – can **never be rolled back** | **DDL** query – **no rollback** |

(The full explanation of the three commands with rollback and `AUTO_INCREMENT` demos is in the Day 3 README. This section shows the commands as used in this class.)

### 3.1 `DELETE` (DML) – delete one or more rows

**Syntax:** `DELETE FROM tablename WHERE condition;` (without `WHERE`, all rows are deleted)

```sql
-- delete single row
DELETE FROM books WHERE id=1001;
```

**What it does:** `id` is the primary key, so only one row (id 1001) matches and is removed.

**Expected output:**

```
Query OK, 1 row affected (0.00 sec)
```

```sql
SELECT * FROM books;
```

**What it does:** 12 rows remain.

**Expected output:**

```
+------+---------------------------------+-------------------+-------------------+----------+
| id   | name                            | author            | subject           | price    |
+------+---------------------------------+-------------------+-------------------+----------+
| 1002 | Pointers in C                   | Yashwant Kanetkar | C Programming     |  428.527 |
| 1003 | ANSI C Programming              | E Balaguruswami   | C Programming     |  386.018 |
| 1004 | ANSI C Programming              | Dennis Ritchie    | C Programming     |  161.840 |
| 2001 | C++ Complete Reference          | Herbert Schildt   | C++ Programming   |  438.652 |
| 2002 | C++ Primer                      | Stanley Lippman   | C++ Programming   |  651.698 |
| 2003 | C++ Programming Language        | Bjarne Stroustrup | C++ Programming   | 1036.574 |
| 3001 | Java Complete Reference         | Herbert Schildt   | Java Programming  |  551.377 |
| 3002 | Core Java Volume I              | Cay Horstmann     | Java Programming  |  604.434 |
| 3003 | Java Programming Language       | James Gosling     | Java Programming  |  481.150 |
| 4001 | Operating System Concepts       | Peter Galvin      | Operating Systems |  595.761 |
| 4002 | Design of UNIX Operating System | Mauris J Bach     | Operating Systems |  443.035 |
| 4003 | UNIX Internals                  | Uresh Vahalia     | Operating Systems |  370.463 |
+------+---------------------------------+-------------------+-------------------+----------+
12 rows in set (0.00 sec)
```

```sql
-- delete multiple rows
DELETE FROM books WHERE subject='C++ Programming';
```

**What it does:** `WHERE` matches **3 rows** with the same subject, so all of them are removed by one statement.

**Expected output:**

```
Query OK, 3 rows affected (0.00 sec)
```

```sql
SELECT * FROM books;
```

**What it does:** 9 rows remain.

**Expected output:**

```
+------+---------------------------------+-------------------+-------------------+---------+
| id   | name                            | author            | subject           | price   |
+------+---------------------------------+-------------------+-------------------+---------+
| 1002 | Pointers in C                   | Yashwant Kanetkar | C Programming     | 428.527 |
| 1003 | ANSI C Programming              | E Balaguruswami   | C Programming     | 386.018 |
| 1004 | ANSI C Programming              | Dennis Ritchie    | C Programming     | 161.840 |
| 3001 | Java Complete Reference         | Herbert Schildt   | Java Programming  | 551.377 |
| 3002 | Core Java Volume I              | Cay Horstmann     | Java Programming  | 604.434 |
| 3003 | Java Programming Language       | James Gosling     | Java Programming  | 481.150 |
| 4001 | Operating System Concepts       | Peter Galvin      | Operating Systems | 595.761 |
| 4002 | Design of UNIX Operating System | Mauris J Bach     | Operating Systems | 443.035 |
| 4003 | UNIX Internals                  | Uresh Vahalia     | Operating Systems | 370.463 |
+------+---------------------------------+-------------------+-------------------+---------+
9 rows in set (0.00 sec)
```

```sql
-- delete all rows
DELETE FROM books;
```

**What it does:** No `WHERE` clause, so **every row** is deleted. The table itself stays.

**Expected output:**

```
Query OK, 9 rows affected (0.00 sec)
```

```sql
DESCRIBE books;
```

**What it does:** `DESCRIBE` shows the structure. It is still there, because `DELETE` removes only the rows.

**Expected output:**

```
+---------+-------------+------+-----+---------+-------+
| Field   | Type        | Null | Key | Default | Extra |
+---------+-------------+------+-----+---------+-------+
| id      | int         | NO   | PRI | NULL    |       |
| name    | varchar(50) | YES  |     | NULL    |       |
| author  | varchar(50) | YES  |     | NULL    |       |
| subject | varchar(50) | YES  |     | NULL    |       |
| price   | float(7,3)  | YES  |     | NULL    |       |
+---------+-------------+------+-----+---------+-------+
5 rows in set (0.00 sec)
```

```sql
SELECT * FROM books;
```

**What it does:** The table is empty.

**Expected output:**

```
Empty set (0.00 sec)
```

### 3.2 `TRUNCATE` (DDL) – delete all rows, fast

**Syntax:** `TRUNCATE TABLE tablename;` There is no `WHERE`. It is **faster than `DELETE`**, because it does not mark rows one by one.

```sql
-- delete all rows
TRUNCATE TABLE emp;
```

**What it does:** Removes all 14 rows of `emp` at once and cuts the table file down to the structure.

**Expected output:**

```
Query OK, 0 rows affected (0.00 sec)
```

```sql
DESCRIBE emp;
```

**What it does:** The structure of `emp` is still there.

**Expected output:**

```
+--------+--------------+------+-----+---------+-------+
| Field  | Type         | Null | Key | Default | Extra |
+--------+--------------+------+-----+---------+-------+
| empno  | int          | YES  |     | NULL    |       |
| ename  | varchar(40)  | YES  |     | NULL    |       |
| job    | varchar(40)  | YES  |     | NULL    |       |
| mgr    | int          | YES  |     | NULL    |       |
| hire   | date         | YES  |     | NULL    |       |
| sal    | decimal(8,2) | YES  |     | NULL    |       |
| comm   | decimal(8,2) | YES  |     | NULL    |       |
| deptno | int          | YES  |     | NULL    |       |
+--------+--------------+------+-----+---------+-------+
8 rows in set (0.00 sec)
```

```sql
SELECT * FROM emp;
```

**What it does:** No rows are left.

**Expected output:**

```
Empty set (0.00 sec)
```

### 3.3 `DROP TABLE` (DDL) – delete rows and the structure

**Simple meaning:** `DROP TABLE` deletes the **table structure as well as the table data**. The table does not exist after that.

**Syntax:**

```sql
DROP TABLE tablename;
DROP TABLE IF EXISTS tablename;   -- no error if the table is already missing
```

```sql
SELECT * FROM dept;
```

**What it does:** Shows the 4 departments before dropping the table.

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
DROP TABLE dept;
```

**What it does:** Deletes the whole `dept` table (structure and rows).

**Expected output:**

```
Query OK, 0 rows affected (0.01 sec)
```

```sql
DESCRIBE dept;
```

**What it does:** The table no longer exists, so MySQL gives an error.

**Expected output:**

```
ERROR 1146 (42S02): Table 'dacdb.dept' doesn't exist
```

```sql
SELECT * FROM dept;
```

**What it does:** Same error, because the table is gone.

**Expected output:**

```
ERROR 1146 (42S02): Table 'dacdb.dept' doesn't exist
```

```sql
SHOW TABLES;
```

**What it does:** Lists the tables of the current database. `dept` is no longer in the list.

**Expected output:**

```
+-----------------+
| Tables_in_dacdb |
+-----------------+
| bonus           |
| books           |
| dummy           |
| emp             |
| salgrade        |
+-----------------+
5 rows in set (0.00 sec)
```

```sql
DROP TABLE items;
```

**What it does:** Dropping a table that does not exist gives an error. (This database has no table named `items`.)

**Expected output:**

```
ERROR 1051 (42S02): Unknown table 'dacdb.items'
```

```sql
DROP TABLE IF EXISTS items;
```

**What it does:** With `IF EXISTS` there is **no error**, only a warning. This is useful in scripts that must run again and again. (The `classwork-db.sql` script starts with `DROP TABLE IF EXISTS` lines for this reason.)

**Expected output:**

```
Query OK, 0 rows affected, 1 warning (0.00 sec)
```

```sql
DROP TABLE IF EXISTS salgrade;
```

**What it does:** `salgrade` exists, so it is dropped normally.

**Expected output:**

```
Query OK, 0 rows affected (0.01 sec)
```

```sql
SHOW TABLES;
```

**What it does:** `salgrade` is gone too.

**Expected output:**

```
+-----------------+
| Tables_in_dacdb |
+-----------------+
| bonus           |
| books           |
| dummy           |
| emp             |
+-----------------+
4 rows in set (0.00 sec)
```

### 3.4 `DROP DATABASE` – delete a whole database (schema)

**Syntax:** `DROP DATABASE dbname;` In MySQL, *database* and *schema* mean the same thing. This deletes the database folder and **all tables in it**.

**Diagram: DROP TABLE vs DROP DATABASE**

```
 data dir
 ├── dacdb            ← DROP DATABASE dacdb;  removes this whole folder
 │    ├── books.ibd   ← DROP TABLE books;      removes only this file
 │    ├── emp.ibd
 │    └── ...
 └── otherdb
```

```sql
CREATE DATABASE testdb;
DROP DATABASE testdb;
```

**What it does:** Creates a practice database and then deletes it. Never run `DROP DATABASE` on a database you need.

**Expected output:**

```
Query OK, 1 row affected (0.00 sec)

Query OK, 0 rows affected (0.01 sec)
```

### 3.5 Restore all tables back

After practising `DELETE`, `TRUNCATE` and `DROP`, run the SQL script again. The script drops the old tables with `DROP TABLE IF EXISTS`, creates them again and inserts the sample rows.

```sql
SOURCE D:/pgdiploma/edac-dbt/data/classwork-db.sql
```

**What it does:** `SOURCE` is a **client command** that reads the file and runs every statement in it. Change the path to where your file is.

**Expected output:** a long list of `Query OK` lines, one for each statement in the script.

```
Query OK, 0 rows affected (0.01 sec)
...
Query OK, 1 row affected (0.00 sec)
```

---

## 4. `HELP` – Built-in Help of the MySQL Client

**Simple meaning:** `HELP` is a **client command** (it is handled by the `mysql` program, not by the server) to seek help about a statement or a function. It shows the syntax and a short description, so you need not leave the terminal.

| Command | Shows |
|---|---|
| `HELP SELECT;` | Syntax of the `SELECT` statement |
| `HELP Functions;` | Categories of functions (use `HELP String Functions;` for one category) |
| `HELP SIGN;` | Help of one function (here `SIGN()`) |

```
diagram: where HELP runs

 You type ──► mysql client ──► HELP?  yes ─► shows the help text itself
                    │
                    └─ no (normal SQL) ─► sent to the server ─► result comes back
```

```sql
HELP SELECT;
```

**What it does:** Shows the full syntax of `SELECT`. Part of the output:

**Expected output (first lines):**

```
Name: 'SELECT'
Description:
Syntax:
SELECT
    [ALL | DISTINCT | DISTINCTROW ]
    [HIGH_PRIORITY]
    [STRAIGHT_JOIN]
    [SQL_SMALL_RESULT] [SQL_BIG_RESULT] [SQL_BUFFER_RESULT]
    [SQL_NO_CACHE] [SQL_CALC_FOUND_ROWS]
    select_expr [, select_expr ...]
    [FROM table_references
      [PARTITION partition_list]
    [WHERE where_condition]
    [GROUP BY {col_name | expr | position}, ... [WITH ROLLUP]]
    [HAVING where_condition]
    [WINDOW window_name AS (window_spec) ...]
    [ORDER BY {col_name | expr | position} [ASC | DESC], ... [WITH ROLLUP]]
    [LIMIT {[offset,] row_count | row_count OFFSET offset}]
    ...
```

Square brackets `[ ]` mean the part is **optional**. The order of the clauses in this syntax is also the order in which you must write them.

```sql
HELP Functions;
```

**What it does:** Lists the function categories (for example String Functions, Date and Time Functions, Numeric Functions). Use these names with `HELP` to see the functions inside.

```sql
HELP SIGN;
```

**What it does:** Shows help of the `SIGN()` function, which returns -1, 0 or 1 according to the sign of a number.

---

## 5. `DUAL` Table

**Simple meaning:** sometimes you want to run a calculation or a function **without reading any table**. Some databases (for example Oracle) always need a `FROM` table, so they give a **dummy table named `DUAL`** with one row. MySQL allows `DUAL` only for **compatibility**, and also allows **leaving out the `FROM` clause**.

> ANSI optional keywords: `AS`, `ASC`, `DUAL`.

**Diagram: with and without `DUAL`**

```mermaid
flowchart LR
    A["SELECT 2 + 3 * 4 FROM DUAL;"] --> C["MySQL calculates 14"]
    B["SELECT 2 + 3 * 4;"] --> C
    C --> D["Result: 14"]
```

```sql
SHOW TABLES;
```

**What it does:** `DUAL` is **not listed**. It is not a real table. MySQL only accepts the word.

**Expected output:**

```
+-----------------+
| Tables_in_dacdb |
+-----------------+
| bonus           |
| books           |
| dept            |
| dummy           |
| emp             |
| salgrade        |
+-----------------+
6 rows in set (0.00 sec)
```

```sql
SELECT 2 + 3 * 4 FROM DUAL;
```

**What it does:** Calculates the expression without any table. `*` is done before `+`, so 2 + 12 = 14.

**Expected output:**

```
+-----------+
| 2 + 3 * 4 |
+-----------+
|        14 |
+-----------+
1 row in set (0.00 sec)
```

```sql
SELECT 2 + 3 * 4;
```

**What it does:** The same result **without** `FROM DUAL`. Use this form in MySQL.

**Expected output:**

```
+-----------+
| 2 + 3 * 4 |
+-----------+
|        14 |
+-----------+
1 row in set (0.00 sec)
```

```sql
DESCRIBE DUAL;
```

**What it does:** `DUAL` is not a real table, so it cannot be described.

**Expected output:**

```
ERROR 1064 (42000): You have an error in your SQL syntax; check the manual that corresponds to your MySQL server version for the right syntax to use near 'DUAL' at line 1
```

```sql
SELECT * FROM DUAL;
```

**What it does:** `*` means all columns **of a table**, but `DUAL` has no columns.

**Expected output:**

```
ERROR 1096 (HY000): No tables used
```

---

## 6. SQL Functions – Overview

**Simple meaning:** a function takes some **input values** (arguments) and **returns one value**. Functions are used to **perform some operations on table data**. They can also be used **without any table data**, with arbitrary values, using the optional `DUAL` table.

**Diagram: a function**

```
 arguments ───►  ┌───────────────┐  ───► one result
 'Sunbeam', 3    │ LEFT(str, n)  │       'Sun'
                 └───────────────┘
```

**Diagram: types of functions used in this class**

```mermaid
flowchart TD
    F["SQL functions"] --> I["Information functions<br/>USER, DATABASE, NOW, SYSDATE, VERSION"]
    F --> S["String functions<br/>ASCII, CHAR, LENGTH, CONCAT, SUBSTRING,<br/>LEFT, RIGHT, MID, REPLACE, UPPER, LOWER, INSTR"]
    F --> D["Date and Time functions<br/>NOW, CURRENT_DATE, DATE_ADD,<br/>DATEDIFF, TIMESTAMPDIFF"]
    F --> O["Others (later)<br/>Numeric, Control flow, Aggregate"]
```

**Two ways to use a function:**

- In the **column list**: `SELECT UPPER(name) FROM books;` – the function runs for **every row**.
- In **`WHERE`**: `WHERE LENGTH(ename) = 4` – the function decides which rows are selected.

---

## 7. Information Functions

**Simple meaning:** they give information about the **server, the user and the time**. They need no arguments.

| Function | Returns |
|---|---|
| `USER()` | Current user name (with host) |
| `DATABASE()` | Current database / schema |
| `NOW()` | Current server date and time |
| `SYSDATE()` | Current server date and time (see difference below) |
| `VERSION()` | Server version |

```sql
-- get current user name
SELECT USER() FROM DUAL;
```

**What it does:** The user and the host you logged in from.

**Expected output:**

```
+----------------+
| USER()         |
+----------------+
| edac@localhost |
+----------------+
1 row in set (0.00 sec)

(Sample output: it shows your user name)
```

```sql
-- get current database/schema
SELECT DATABASE() FROM DUAL;
```

**What it does:** The database selected by the `USE` command or by the login (`dacdb`).

**Expected output:**

```
+------------+
| DATABASE() |
+------------+
| dacdb      |
+------------+
1 row in set (0.00 sec)
```

```sql
-- get current server date & time
SELECT NOW() FROM DUAL;
```

**What it does:** Date and time of the server.

**Expected output:**

```
+---------------------+
| NOW()               |
+---------------------+
| 2020-10-27 16:51:19 |
+---------------------+
1 row in set (0.00 sec)

(Sample output)
```

```sql
-- get current server date & time
SELECT SYSDATE() FROM DUAL;
```

**What it does:** Also the date and time of the server. The small difference from `NOW()` is explained in section 9.

**Expected output:**

```
+---------------------+
| SYSDATE()           |
+---------------------+
| 2020-10-27 16:51:19 |
+---------------------+
1 row in set (0.00 sec)

(Sample output)
```

```sql
-- get server version
SELECT VERSION() FROM DUAL;
```

**What it does:** The MySQL server version.

**Expected output:**

```
+-----------+
| VERSION() |
+-----------+
| 8.0.19    |
+-----------+
1 row in set (0.00 sec)

(Sample output: your version may be different)
```

---

## 8. String Functions

**Simple meaning:** they work on **text**: find its length, join pieces, cut a part, change case and so on. Use `HELP String Functions;` to see all of them.

### 8.1 `ASCII()` and `CHAR()`

Every character has a number (its ASCII code). `ASCII(ch)` gives the code of the first character. `CHAR(n USING ASCII)` does the opposite.

**Diagram: a few ASCII codes**

```
 ' '  →  32      '0' → 48      'A' → 65      'a' → 97
 (space)         (digit)       (capital)     (small, = capital + 32)
```

```sql
HELP ASCII;
SELECT ASCII('A'), ASCII('a'), ASCII('0'), ASCII(' ');
```

**What it does:** `ASCII()` returns the code of a character. A capital and the small letter differ by 32.

**Expected output:**

```
+------------+------------+------------+------------+
| ASCII('A') | ASCII('a') | ASCII('0') | ASCII(' ') |
+------------+------------+------------+------------+
|         65 |         97 |         48 |         32 |
+------------+------------+------------+------------+
1 row in set (0.00 sec)
```

```sql
SELECT CHAR(65 USING ASCII);
```

**What it does:** `CHAR()` converts the code 65 back to its character.

**Expected output:**

```
+----------------------+
| CHAR(65 USING ASCII) |
+----------------------+
| A                    |
+----------------------+
1 row in set (0.00 sec)
```

### 8.2 `LENGTH()`

`LENGTH(str)` returns the **number of bytes** of the text. For English letters, 1 byte = 1 character. (Use `CHAR_LENGTH()` to count characters of any language.)

```sql
SELECT LENGTH('Sunbeam'), LENGTH('Infotech');
```

**What it does:** Sunbeam has 7 letters and Infotech has 8.

**Expected output:**

```
+-------------------+--------------------+
| LENGTH('Sunbeam') | LENGTH('Infotech') |
+-------------------+--------------------+
|                 7 |                  8 |
+-------------------+--------------------+
1 row in set (0.00 sec)
```

```sql
-- find all names which contains 4 characters
SELECT ename FROM emp WHERE ename LIKE '____';
```

**What it does:** Four underscores `____` mean exactly 4 characters (`_` = one character).

**Expected output:**

```
+-------+
| ename |
+-------+
| WARD  |
| KING  |
| FORD  |
+-------+
3 rows in set (0.00 sec)
```

```sql
SELECT ename FROM emp WHERE LENGTH(ename) = 4;
```

**What it does:** The same result using a function in `WHERE`.

**Expected output:**

```
+-------+
| ename |
+-------+
| WARD  |
| KING  |
| FORD  |
+-------+
3 rows in set (0.00 sec)
```

### 8.3 `CONCAT()`

`CONCAT(a, b, c, ...)` **joins** the values into one text. Numbers are converted to text automatically.

**Warning:** if **any** argument is `NULL`, the result is `NULL`.

```sql
SELECT CONCAT('Hello', ' ', 'World');
```

**What it does:** Joins three pieces. The middle piece is a space.

**Expected output:**

```
+-------------------------------+
| CONCAT('Hello', ' ', 'World') |
+-------------------------------+
| Hello World                   |
+-------------------------------+
1 row in set (0.00 sec)
```

```sql
SELECT CONCAT('Hello', ' ', 12345);
```

**What it does:** The number 12345 is converted to text.

**Expected output:**

```
+-----------------------------+
| CONCAT('Hello', ' ', 12345) |
+-----------------------------+
| Hello 12345                 |
+-----------------------------+
1 row in set (0.00 sec)
```

```sql
-- show message: XYZ employee is working as ABC on salary PQR in department 10.
SELECT CONCAT(ename, ' employee is working as ', job, ' on salary ', sal, ' in department ', deptno) AS msg FROM emp;
```

**What it does:** Builds one sentence for each employee from several columns. `AS msg` gives a readable column name.

**Expected output:**

```
+---------------------------------------------------------------------------+
| msg                                                                       |
+---------------------------------------------------------------------------+
| SMITH employee is working as CLERK on salary 800.00 in department 20      |
| ALLEN employee is working as SALESMAN on salary 1600.00 in department 30  |
| WARD employee is working as SALESMAN on salary 1250.00 in department 30   |
| JONES employee is working as MANAGER on salary 2975.00 in department 20   |
| MARTIN employee is working as SALESMAN on salary 1250.00 in department 30 |
| BLAKE employee is working as MANAGER on salary 2850.00 in department 30   |
| CLARK employee is working as MANAGER on salary 2450.00 in department 10   |
| SCOTT employee is working as ANALYST on salary 3000.00 in department 20   |
| KING employee is working as PRESIDENT on salary 5000.00 in department 10  |
| TURNER employee is working as SALESMAN on salary 1500.00 in department 30 |
| ADAMS employee is working as CLERK on salary 1100.00 in department 20     |
| JAMES employee is working as CLERK on salary 950.00 in department 30      |
| FORD employee is working as ANALYST on salary 3000.00 in department 20    |
| MILLER employee is working as CLERK on salary 1300.00 in department 10    |
+---------------------------------------------------------------------------+
14 rows in set (0.00 sec)
```

### 8.4 `SUBSTRING()`

`SUBSTRING(string, position, length)` cuts a **part** of the text.

- **position** starts from **1**. A **positive** position counts from the **start**; a **negative** position counts from the **end**.
- **length** is optional. If it is not given, the part runs **till the end** of the string. A positive length is the number of characters from the given position. **0 or a negative length has no meaning and gives an empty string.**
- MySQL specific: `SUBSTRING(str FROM pos FOR len)` is also allowed. It is not allowed in all other RDBMS and is not commonly used.

**Diagram: positions of `'Sunbeam'`**

```
   character :   S    u    n    b    e    a    m
   from start:   1    2    3    4    5    6    7      (positive position)
   from end  :  -7   -6   -5   -4   -3   -2   -1      (negative position)

   SUBSTRING('Sunbeam', 1, 3)  →  S u n          = 'Sun'
   SUBSTRING('Sunbeam', 4)     →  b e a m        = 'beam'   (till the end)
   SUBSTRING('Sunbeam', -4)    →  b e a m        = 'beam'   (start 4th from the end)
   SUBSTRING('Sunbeam', 4, -2) →  (negative length)  = ''     (empty)
```

```sql
-- print all book names
SELECT name FROM books;
```

**What it does:** Names of all 13 books (the table is restored from the script).

**Expected output:**

```
+---------------------------------+
| name                            |
+---------------------------------+
| Exploring C                     |
| Pointers in C                   |
| ANSI C Programming              |
| ANSI C Programming              |
| C++ Complete Reference          |
| C++ Primer                      |
| C++ Programming Language        |
| Java Complete Reference         |
| Core Java Volume I              |
| Java Programming Language       |
| Operating System Concepts       |
| Design of UNIX Operating System |
| UNIX Internals                  |
+---------------------------------+
13 rows in set (0.00 sec)
```

```sql
-- print first 4 letters of name.
SELECT name, SUBSTRING(name, 1, 4) FROM books;
```

**What it does:** Starts at position 1 and takes 4 characters.

**Expected output:**

```
+---------------------------------+-----------------------+
| name                            | SUBSTRING(name, 1, 4) |
+---------------------------------+-----------------------+
| Exploring C                     | Expl                  |
| Pointers in C                   | Poin                  |
| ANSI C Programming              | ANSI                  |
| ANSI C Programming              | ANSI                  |
| C++ Complete Reference          | C++                   |
| C++ Primer                      | C++                   |
| C++ Programming Language        | C++                   |
| Java Complete Reference         | Java                  |
| Core Java Volume I              | Core                  |
| Java Programming Language       | Java                  |
| Operating System Concepts       | Oper                  |
| Design of UNIX Operating System | Desi                  |
| UNIX Internals                  | UNIX                  |
+---------------------------------+-----------------------+
13 rows in set (0.00 sec)
```

```sql
-- print book name 4th letter onwards.
SELECT name, SUBSTRING(name, 4) FROM books;
```

**What it does:** No length is given, so everything from the 4th letter to the end is shown. (A name shorter than 4 characters would give an empty string.)

**Expected output:**

```
+---------------------------------+------------------------------+
| name                            | SUBSTRING(name, 4)           |
+---------------------------------+------------------------------+
| Exploring C                     | loring C                     |
| Pointers in C                   | nters in C                   |
| ANSI C Programming              | I C Programming              |
| ANSI C Programming              | I C Programming              |
| C++ Complete Reference          |  Complete Reference          |
| C++ Primer                      |  Primer                      |
| C++ Programming Language        |  Programming Language        |
| Java Complete Reference         | a Complete Reference         |
| Core Java Volume I              | e Java Volume I              |
| Java Programming Language       | a Programming Language       |
| Operating System Concepts       | rating System Concepts       |
| Design of UNIX Operating System | ign of UNIX Operating System |
| UNIX Internals                  | X Internals                  |
+---------------------------------+------------------------------+
13 rows in set (0.00 sec)
```

```sql
-- print last 4 letters of name
SELECT name, SUBSTRING(name, -4) FROM books;
```

**What it does:** A **negative position** starts counting from the end, so the last 4 letters are shown.

**Expected output:**

```
+---------------------------------+---------------------+
| name                            | SUBSTRING(name, -4) |
+---------------------------------+---------------------+
| Exploring C                     | ng C                |
| Pointers in C                   | in C                |
| ANSI C Programming              | ming                |
| ANSI C Programming              | ming                |
| C++ Complete Reference          | ence                |
| C++ Primer                      | imer                |
| C++ Programming Language        | uage                |
| Java Complete Reference         | ence                |
| Core Java Volume I              | me I                |
| Java Programming Language       | uage                |
| Operating System Concepts       | epts                |
| Design of UNIX Operating System | stem                |
| UNIX Internals                  | nals                |
+---------------------------------+---------------------+
13 rows in set (0.00 sec)
```

```sql
SELECT SUBSTRING('Sunbeam', 4, -2);
```

**What it does:** A negative length has no meaning, so the result is an **empty string** (not an error).

**Expected output:**

```
+-----------------------------+
| SUBSTRING('Sunbeam', 4, -2) |
+-----------------------------+
|                             |
+-----------------------------+
1 row in set (0.00 sec)
```

```sql
SELECT SUBSTRING(ename, 1, 1), ename FROM emp;
```

**What it does:** Takes the **first letter** of every name.

**Expected output:**

```
+------------------------+--------+
| SUBSTRING(ename, 1, 1) | ename  |
+------------------------+--------+
| S                      | SMITH  |
| A                      | ALLEN  |
| W                      | WARD   |
| J                      | JONES  |
| M                      | MARTIN |
| B                      | BLAKE  |
| C                      | CLARK  |
| S                      | SCOTT  |
| K                      | KING   |
| T                      | TURNER |
| A                      | ADAMS  |
| J                      | JAMES  |
| F                      | FORD   |
| M                      | MILLER |
+------------------------+--------+
14 rows in set (0.00 sec)
```

```sql
-- find all names starting from 'F' to 'K'
SELECT empno, ename, sal FROM emp WHERE SUBSTRING(ename, 1, 1) BETWEEN 'F' AND 'K';
```

**What it does:** The first letter of the name must be between F and K (both included), so JONES, KING, JAMES and FORD are selected.

**Expected output:**

```
+-------+-------+---------+
| empno | ename | sal     |
+-------+-------+---------+
|  7566 | JONES | 2975.00 |
|  7839 | KING  | 5000.00 |
|  7900 | JAMES |  950.00 |
|  7902 | FORD  | 3000.00 |
+-------+-------+---------+
4 rows in set (0.00 sec)
```

### 8.5 `LEFT()`, `RIGHT()`, `MID()` and `SUBSTR()`

| Function | Meaning | Same as |
|---|---|---|
| `LEFT(str, n)` | first `n` characters | `SUBSTRING(str, 1, n)` |
| `RIGHT(str, n)` | last `n` characters | `SUBSTRING(str, -n)` |
| `MID(str, pos, len)` | part of a string | synonym of `SUBSTRING()` |
| `SUBSTR(str, pos, len)` | part of a string | synonym of `SUBSTRING()` |

```sql
SELECT LEFT('Sunbeam', 3), RIGHT('Sunbeam', 2), MID('Sunbeam', 2, 3), SUBSTR('Sunbeam', 5);
```

**What it does:** `LEFT` gives Sun, `RIGHT` gives am, `MID` starts at position 2 and takes 3 letters (unb), `SUBSTR` takes everything from position 5 (eam).

**Expected output:**

```
+--------------------+---------------------+----------------------+----------------------+
| LEFT('Sunbeam', 3) | RIGHT('Sunbeam', 2) | MID('Sunbeam', 2, 3) | SUBSTR('Sunbeam', 5) |
+--------------------+---------------------+----------------------+----------------------+
| Sun                | am                  | unb                  | eam                  |
+--------------------+---------------------+----------------------+----------------------+
1 row in set (0.00 sec)
```

```sql
SELECT RIGHT('foobarbar', 4);
```

**What it does:** The example given in `HELP RIGHT`.

**Expected output:**

```
+-----------------------+
| RIGHT('foobarbar', 4) |
+-----------------------+
| rbar                  |
+-----------------------+
1 row in set (0.00 sec)
```

### 8.6 `REPLACE()`, `UPPER()` and `LOWER()`

- `REPLACE(str, old, new)` replaces **every** occurrence of `old` with `new`.
- `UPPER(str)` converts to capital letters. `LOWER(str)` converts to small letters.

```sql
SELECT REPLACE('this is a string', ' ', '-');
```

**What it does:** Every space is replaced by a hyphen.

**Expected output:**

```
+---------------------------------------+
| REPLACE('this is a string', ' ', '-') |
+---------------------------------------+
| this-is-a-string                      |
+---------------------------------------+
1 row in set (0.00 sec)
```

```sql
-- UPPER(), LOWER()
SELECT name, UPPER(name), LOWER(name) FROM books;
```

**What it does:** Shows each name as it is stored, in capitals and in small letters.

**Expected output:**

```
+---------------------------------+---------------------------------+---------------------------------+
| name                            | UPPER(name)                     | LOWER(name)                     |
+---------------------------------+---------------------------------+---------------------------------+
| Exploring C                     | EXPLORING C                     | exploring c                     |
| Pointers in C                   | POINTERS IN C                   | pointers in c                   |
| ANSI C Programming              | ANSI C PROGRAMMING              | ansi c programming              |
| ANSI C Programming              | ANSI C PROGRAMMING              | ansi c programming              |
| C++ Complete Reference          | C++ COMPLETE REFERENCE          | c++ complete reference          |
| C++ Primer                      | C++ PRIMER                      | c++ primer                      |
| C++ Programming Language        | C++ PROGRAMMING LANGUAGE        | c++ programming language        |
| Java Complete Reference         | JAVA COMPLETE REFERENCE         | java complete reference         |
| Core Java Volume I              | CORE JAVA VOLUME I              | core java volume i              |
| Java Programming Language       | JAVA PROGRAMMING LANGUAGE       | java programming language       |
| Operating System Concepts       | OPERATING SYSTEM CONCEPTS       | operating system concepts       |
| Design of UNIX Operating System | DESIGN OF UNIX OPERATING SYSTEM | design of unix operating system |
| UNIX Internals                  | UNIX INTERNALS                  | unix internals                  |
+---------------------------------+---------------------------------+---------------------------------+
13 rows in set (0.00 sec)
```

### 8.7 `INSTR()` and other useful string functions (added)

- `INSTR(str, sub)` gives the **position of the first occurrence** of `sub` in `str`. It gives **0** if `sub` is not found.
- `TRIM(str)` removes spaces from both ends. `REVERSE(str)` reverses the text. `LPAD(str, n, pad)` fills on the left up to `n` characters. `CHAR_LENGTH(str)` counts characters.

```sql
SELECT INSTR('Sunbeam', 'e'), INSTR('Sunbeam', 'z'), TRIM('   Sunbeam   '), REVERSE('Sunbeam'), LPAD('7', 3, '0'), CHAR_LENGTH('Sunbeam');
```

**What it does:** `e` is the 5th letter. `z` is not found (0). `TRIM` removes the spaces. `LPAD` makes the number 3 characters wide with zeros.

**Expected output:**

```
+-----------------------+-----------------------+-----------------------+--------------------+-------------------+------------------------+
| INSTR('Sunbeam', 'e') | INSTR('Sunbeam', 'z') | TRIM('   Sunbeam   ') | REVERSE('Sunbeam') | LPAD('7', 3, '0') | CHAR_LENGTH('Sunbeam') |
+-----------------------+-----------------------+-----------------------+--------------------+-------------------+------------------------+
|                     5 |                     0 | Sunbeam               | maebnuS            | 007               | 7                      |
+-----------------------+-----------------------+-----------------------+--------------------+-------------------+------------------------+
1 row in set (0.00 sec)
```

---

## 9. Date and Time Functions

**Simple meaning:** they give the current date and time, take out a part of a date (year, month, day), add to or subtract from a date, and find the gap between two dates. Use `HELP Date and Time Functions;` to see all of them.

> All outputs in this section use the **sample server time 2020-10-27 16:51:19**. Your output will show your own date and time.

### 9.1 Current date and time: `NOW()`, `SYSDATE()`, `SLEEP()`

- `NOW()` and `SYSDATE()` both return the **current date and time**.
- `SLEEP(n)` **holds the query execution for `n` seconds** and returns 0 (no visible result).
- **Difference:** `NOW()` gives the time when the **statement started** (it is the same everywhere in one statement). `SYSDATE()` gives the **exact time at the moment it is called**.

**Diagram: `SELECT NOW(), SLEEP(5), SYSDATE();`**

```
 time  16:51:19 ────────────────────────────► 16:51:24
          │                                       │
       statement starts                      SYSDATE() is called
       NOW() = 16:51:19    SLEEP(5) waits 5 s    SYSDATE() = 16:51:24
```

```sql
SELECT NOW(), SLEEP(5), SYSDATE();
```

**What it does:** `SLEEP(5)` waits 5 seconds. Because of this wait, `SYSDATE()` shows a time 5 seconds later than `NOW()`.

**Expected output:**

```
+---------------------+----------+---------------------+
| NOW()               | SLEEP(5) | SYSDATE()           |
+---------------------+----------+---------------------+
| 2020-10-27 16:51:19 |        0 | 2020-10-27 16:51:24 |
+---------------------+----------+---------------------+
1 row in set (5.00 sec)

(Sample output)
```

### 9.2 `CURRENT_DATE`, `CURRENT_TIME`, `CURRENT_TIMESTAMP`

They return the server **date**, **time** and **date-time** respectively. They can be written with or without `()`. `CURRENT_TIMESTAMP()` is similar to `NOW()` / `SYSDATE()`.

```sql
SELECT CURRENT_DATE(), CURRENT_TIME(), CURRENT_TIMESTAMP();
SELECT CURRENT_DATE, CURRENT_TIME, CURRENT_TIMESTAMP;
```

**What it does:** Both forms give the same values: the date, the time and the date-time.

**Expected output:**

```
+----------------+----------------+---------------------+
| CURRENT_DATE() | CURRENT_TIME() | CURRENT_TIMESTAMP() |
+----------------+----------------+---------------------+
| 2020-10-27     | 16:51:19       | 2020-10-27 16:51:19 |
+----------------+----------------+---------------------+
1 row in set (0.00 sec)

(Sample output. The second query shows the same values with the headings CURRENT_DATE, CURRENT_TIME, CURRENT_TIMESTAMP)
```

### 9.3 Parts of a date: `DAYOFYEAR()`, `DAYOFMONTH()`, `MONTH()`, `MONTHNAME()`, `YEAR()`, `HOUR()`, `MINUTE()`, `SECOND()`, `DATE()`, `TIME()`

**Diagram: the parts of `2020-10-27 16:51:19`**

```
   2020  -  10  -  27     16  :  51  :  19
    │        │      │      │      │      │
  YEAR()  MONTH() DAYOFMONTH() HOUR() MINUTE() SECOND()
            │
        MONTHNAME() = October            DATE() = 2020-10-27    TIME() = 16:51:19
   DAYOFYEAR() = 301  (27 Oct is the 301st day of 2020, a leap year)
```

```sql
SELECT DAYOFMONTH(NOW()), MONTH(NOW()), MONTHNAME(NOW()), YEAR(NOW()), DAYOFYEAR(NOW());
```

**What it does:** Takes out the day of the month, month number, month name, year and day number in the year.

**Expected output:**

```
+-------------------+--------------+------------------+-------------+------------------+
| DAYOFMONTH(NOW()) | MONTH(NOW()) | MONTHNAME(NOW()) | YEAR(NOW()) | DAYOFYEAR(NOW()) |
+-------------------+--------------+------------------+-------------+------------------+
|                27 |           10 | October          |        2020 |              301 |
+-------------------+--------------+------------------+-------------+------------------+
1 row in set (0.00 sec)
```

```sql
-- DATE() and TIME() component of DATETIME
SELECT DATE(NOW()), TIME(NOW());
```

**What it does:** Splits the date-time into its date part and its time part.

**Expected output:**

```
+-------------+-------------+
| DATE(NOW()) | TIME(NOW()) |
+-------------+-------------+
| 2020-10-27  | 16:51:19    |
+-------------+-------------+
1 row in set (0.00 sec)
```

### 9.4 `DATE_ADD()`

`DATE_ADD(date, INTERVAL n unit)` **adds** a period to a date. `unit` can be `SECOND`, `MINUTE`, `HOUR`, `DAY`, `WEEK`, `MONTH`, `YEAR`. To subtract, use `DATE_SUB()` or a negative `n`. Use `HELP DATE_ADD;` for the syntax.

```sql
SELECT DATE_ADD('2020-10-27', INTERVAL 1 DAY);
```

**What it does:** Adds 1 day to the given date.

**Expected output:**

```
+----------------------------------------+
| DATE_ADD('2020-10-27', INTERVAL 1 DAY) |
+----------------------------------------+
| 2020-10-28                             |
+----------------------------------------+
1 row in set (0.00 sec)
```

```sql
SELECT DATE_ADD(NOW(), INTERVAL 1 DAY);
SELECT DATE_ADD(NOW(), INTERVAL 1 MONTH);
SELECT DATE_ADD(NOW(), INTERVAL 3 MONTH);
SELECT DATE_ADD(NOW(), INTERVAL 1 YEAR);
```

**What it does:** Adds 1 day, 1 month, 3 months and 1 year to the current date-time. Each query gives one value.

**Expected output:**

```
2020-10-28 16:51:19   (1 DAY)
2020-11-27 16:51:19   (1 MONTH)
2021-01-27 16:51:19   (3 MONTH)
2021-10-27 16:51:19   (1 YEAR)

(Sample output)
```

### 9.5 `DATEDIFF()` and `TIMESTAMPDIFF()`

- `DATEDIFF(date1, date2)` gives the **number of days** `date1 - date2`. The **first argument should be the higher (later) date and the second the lower**, so the result is **positive**. If you swap them, the result is negative.
- `TIMESTAMPDIFF(unit, date1, date2)` gives `date2 - date1` in the given **unit** (`YEAR`, `MONTH`, `DAY`, ...). It counts only **completed** units.

**Diagram: argument order**

```
 1983-09-28 ─────────────────────────────────► 2020-10-27
   (older)                                          (later)

 DATEDIFF(later, older)           = +13544 days   (positive)
 DATEDIFF(older, later)           = -13544 days   (negative)
 TIMESTAMPDIFF(YEAR, older, later) = 37 years     (completed years, older comes first)
```

```sql
SELECT DATEDIFF(NOW(), '1983-09-28');
-- first arg should be higher and second should be lower = +ve result
```

**What it does:** Days from 28 Sep 1983 till the sample date 2020-10-27.

**Expected output:**

```
+-------------------------------+
| DATEDIFF(NOW(), '1983-09-28') |
+-------------------------------+
|                         13544 |
+-------------------------------+
1 row in set (0.00 sec)
```

```sql
SELECT DATEDIFF('1983-09-28', NOW());
```

**What it does:** Arguments swapped, so the result is **negative**.

**Expected output:**

```
+-------------------------------+
| DATEDIFF('1983-09-28', NOW()) |
+-------------------------------+
|                        -13544 |
+-------------------------------+
1 row in set (0.00 sec)
```

```sql
SELECT TIMESTAMPDIFF(YEAR, '1983-09-28', NOW());
```

**What it does:** Completed years between the two dates, which is the **age** of someone born on 28 Sep 1983.

**Expected output:**

```
+------------------------------------------+
| TIMESTAMPDIFF(YEAR, '1983-09-28', NOW()) |
+------------------------------------------+
|                                       37 |
+------------------------------------------+
1 row in set (0.00 sec)
```

```sql
-- completed years of service on 2020-10-27 (added example)
SELECT ename, hire, TIMESTAMPDIFF(YEAR, hire, '2020-10-27') AS years FROM emp;
```

**What it does:** Uses a date **column** (`hire`) as the first date. A good practical use of the function.

**Expected output:**

```
+--------+------------+-------+
| ename  | hire       | years |
+--------+------------+-------+
| SMITH  | 1980-12-17 |    39 |
| ALLEN  | 1981-02-20 |    39 |
| WARD   | 1981-02-22 |    39 |
| JONES  | 1981-04-02 |    39 |
| MARTIN | 1981-09-28 |    39 |
| BLAKE  | 1981-05-01 |    39 |
| CLARK  | 1981-06-09 |    39 |
| SCOTT  | 1982-12-09 |    37 |
| KING   | 1981-11-17 |    38 |
| TURNER | 1981-09-08 |    39 |
| ADAMS  | 1983-01-12 |    37 |
| JAMES  | 1981-12-03 |    38 |
| FORD   | 1981-12-03 |    38 |
| MILLER | 1982-01-23 |    38 |
+--------+------------+-------+
14 rows in set (0.00 sec)
```

### 9.6 More useful date functions (added)

- `DATE_SUB(date, INTERVAL n unit)` subtracts a period. `LAST_DAY(date)` gives the last day of that month. `DAYNAME(date)` gives the weekday name.
- `DATE_FORMAT(date, format)` shows a date in your own format: `%d` day, `%m` month number, `%Y` 4-digit year, `%b` short month name, `%H:%i:%s` time.

```sql
SELECT DATE_SUB(NOW(), INTERVAL 7 DAY), LAST_DAY('2020-02-10'), DAYNAME('2020-10-27'), DATE_FORMAT(NOW(), '%d-%m-%Y');
```

**What it does:** 7 days back from now, the last day of February 2020 (a leap year, so 29), the weekday of the date, and the date shown as day-month-year.

**Expected output:**

```
+---------------------------------+------------------------+-----------------------+--------------------------------+
| DATE_SUB(NOW(), INTERVAL 7 DAY) | LAST_DAY('2020-02-10') | DAYNAME('2020-10-27') | DATE_FORMAT(NOW(), '%d-%m-%Y') |
+---------------------------------+------------------------+-----------------------+--------------------------------+
| 2020-10-20 16:51:19             | 2020-02-29             | Tuesday               | 27-10-2020                     |
+---------------------------------+------------------------+-----------------------+--------------------------------+
1 row in set (0.00 sec)
```

---

## 10. Quiz (with Answers)

Try to answer each query before reading the output.

```sql
SELECT 'Sunbeam', 'Sunbeam'='Sunbeam', 'Sunbeam'='Sunday' FROM DUAL;
```

**What it does:** A comparison gives **1 for true** and **0 for false**. The same text is equal, `Sunbeam` and `Sunday` are not.

**Expected output:**

```
+---------+---------------------+--------------------+
| Sunbeam | 'Sunbeam'='Sunbeam' | 'Sunbeam'='Sunday' |
+---------+---------------------+--------------------+
| Sunbeam |                   1 |                  0 |
+---------+---------------------+--------------------+
1 row in set (0.00 sec)
```

```sql
SELECT SUBSTRING('Sunbeam', 1, 3)=LEFT('Sunbeam', 3), SUBSTRING('Sunbeam', -2)=RIGHT('Sunbeam', 2);
```

**What it does:** `SUBSTRING` from position 1 equals `LEFT`, and `SUBSTRING` with a negative position equals `RIGHT`. Both comparisons are true.

**Expected output:**

```
+-----------------------------------------------+----------------------------------------------+
| SUBSTRING('Sunbeam', 1, 3)=LEFT('Sunbeam', 3) | SUBSTRING('Sunbeam', -2)=RIGHT('Sunbeam', 2) |
+-----------------------------------------------+----------------------------------------------+
|                                             1 |                                            1 |
+-----------------------------------------------+----------------------------------------------+
1 row in set (0.00 sec)
```

```sql
SELECT INSTR('Sunbeam', ' ');
```

**What it does:** There is no space in `Sunbeam`, so `INSTR` returns **0** (not found).

**Expected output:**

```
+-----------------------+
| INSTR('Sunbeam', ' ') |
+-----------------------+
|                     0 |
+-----------------------+
1 row in set (0.00 sec)
```

```sql
SELECT INSTR('Sunbeam Infotech', ' ');
```

**What it does:** The space is the 8th character (Sunbeam has 7 letters).

**Expected output:**

```
+--------------------------------+
| INSTR('Sunbeam Infotech', ' ') |
+--------------------------------+
|                              8 |
+--------------------------------+
1 row in set (0.00 sec)
```

```sql
SELECT SUBSTRING('Sunbeam Infotech', 1, INSTR('Sunbeam Infotech', ' '));
```

**What it does:** **Functions inside functions:** `INSTR` gives 8, so `SUBSTRING` takes 8 characters. Result: `Sunbeam` **plus the space** (8 characters, a trailing space).

**Expected output:**

```
+------------------------------------------------------------------+
| SUBSTRING('Sunbeam Infotech', 1, INSTR('Sunbeam Infotech', ' ')) |
+------------------------------------------------------------------+
| Sunbeam                                                          |
+------------------------------------------------------------------+
1 row in set (0.00 sec)
```

**Diagram: how the nested query is solved (inner function first)**

```
 SUBSTRING('Sunbeam Infotech', 1, INSTR('Sunbeam Infotech', ' '))
                                   └──────────────┬──────────────┘
                                       step 1:    8
 SUBSTRING('Sunbeam Infotech', 1, 8)
                                   step 2:  'Sunbeam '   (8 characters, the last one is a space)
```

To get **only the first word**, take one character less:

```sql
SELECT SUBSTRING('Sunbeam Infotech', 1, INSTR('Sunbeam Infotech', ' ') - 1);
```

**Expected output:** `Sunbeam`

---

## Additional Important Points

- **`UPDATE` and `DELETE` without `WHERE` change/remove all rows.** Test the condition with a `SELECT ... WHERE` first. MySQL Workbench has a *safe updates* mode that refuses such statements.
- `UPDATE` can use the old value: `SET price = price + price * 0.10`. The right side is calculated first, then stored.
- `DELETE` and `UPDATE` report **"rows matched"** and **"changed"**. If the new value equals the old value, "changed" is lower than "matched".
- `TRUNCATE` and `DROP` are DDL and commit automatically, so they **cannot be rolled back**. `DELETE` is DML and can be rolled back inside a transaction.
- Always take a backup or keep the `.sql` script (`SOURCE`) before practising `DROP` and `TRUNCATE`.
- Function names are **not case sensitive** (`upper()` = `UPPER()`), but text values and (on Linux) table names may be.
- `CONCAT()` with a `NULL` gives `NULL`. Use `CONCAT_WS(sep, ...)` (skips NULL) or `IFNULL(col, 'x')`.
- The result column of a function is named after the expression. Give it a short name with `AS`.
- `NOW()` is fixed for the whole statement, `SYSDATE()` changes while the statement runs.
- String positions in SQL start from **1** (not 0 as in Java).

---

## Important Clarifications

| Topic | Clarification |
|---|---|
| `DUAL` | A dummy table kept for compatibility. It is not shown by `SHOW TABLES`, cannot be described and `SELECT * FROM DUAL` gives error 1096. In MySQL simply omit `FROM`. |
| `NOW()` vs `SYSDATE()` | Both return date and time. `NOW()` is the statement start time, `SYSDATE()` is the time at the call, so they differ when the statement takes time (for example with `SLEEP()`). |
| `SUBSTRING(str, pos, len)` with `len` 0 or negative | Returns an empty string (no error). `pos` 0 also returns an empty string. |
| `DATEDIFF` argument order | `DATEDIFF(a, b)` = `a - b`. `TIMESTAMPDIFF(unit, a, b)` = `b - a`. The two functions take the dates in opposite order. |
| `LENGTH()` | Counts **bytes**. For text with non-English characters it is larger than `CHAR_LENGTH()`. |
| `INT(4)` in the table definition | The `(4)` is only a display width and is deprecated since MySQL 8.0.17. It does not limit the value. `DESCRIBE` shows plain `int` in 8.0.19. |
| Rounding of prices | `FLOAT` is approximate. After `price + price * 0.10` the last digit can differ by 0.001. Use `DECIMAL` when exact money values are needed. |
| `DROP DATABASE` | *Database* and *schema* are synonyms in MySQL. The statement deletes all tables inside as well. |

---

## Interview Questions

**1. What does `LIKE '%A%A%'` find?**
Texts that contain the letter `A` at least twice, anywhere in the text.

**2. Write the syntax of `UPDATE` for many columns.**
`UPDATE table SET c2 = v2, c3 = v3 WHERE c1 = value;`

**3. What happens if `UPDATE` or `DELETE` has no `WHERE` clause?**
All rows are updated or deleted.

**4. How do you increase the price of all books by 5%?**
`UPDATE books SET price = price + price * 0.05;`

**5. What is the difference between `DELETE`, `TRUNCATE` and `DROP`?**
`DELETE` removes selected or all rows (DML, rollback possible). `TRUNCATE` removes all rows quickly and keeps the structure (DDL, no rollback). `DROP` removes the table itself (DDL, no rollback).

**6. What does `DROP TABLE IF EXISTS` do?**
It drops the table if it is present and gives only a warning (no error) if it is not.

**7. What is `DUAL`?**
A dummy one-row table used in some databases for queries that need no real table. MySQL accepts it only for compatibility.

**8. What is the difference between `NOW()` and `SYSDATE()`?**
`NOW()` is the time at statement start. `SYSDATE()` is the time when the function runs.

**9. What does `SUBSTRING('Sunbeam', -4)` return?**
`beam`: a negative position counts from the end.

**10. What does `DATEDIFF(date1, date2)` return?**
The number of days from `date2` to `date1` (`date1 - date2`).

**11. How do you find names with exactly 4 characters?**
`WHERE ename LIKE '____'` or `WHERE LENGTH(ename) = 4`.

**12. What does `INSTR('Sunbeam', ' ')` return and why?**
0, because there is no space in the text (0 means not found).

---

## Learning Outcomes

After Day 4 you can:

- Search text with `LIKE` using `%` and `_`.
- Change data with `UPDATE` for one column, many columns and all rows, using the old value in a calculation.
- Remove data with `DELETE`, `TRUNCATE`, `DROP TABLE` and `DROP DATABASE`, and explain what each does on the disk and whether it can be rolled back.
- Restore the practice tables with `SOURCE`.
- Use `HELP` to read the syntax of a statement or function.
- Explain `DUAL` and write queries without a table.
- Use information functions, string functions and date and time functions, also inside `WHERE` and inside each other.
- Calculate dates with `DATE_ADD`, `DATEDIFF` and `TIMESTAMPDIFF`.

---

## Repository Contents

```
Day4/
 ├── README.md          – this file
 ├── day06.md           – notes: LIKE, UPDATE, DELETE, TRUNCATE, DROP, HELP
 ├── day07.md           – notes: DUAL, SQL functions (information, string, date and time)
 ├── day08.md           – notes: quiz
 └── classwork-db.sql   – books, dept, emp, bonus, salgrade, dummy tables
```
