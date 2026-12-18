# Day 1 – Database Technologies (MySQL)

## Topics Covered

1. DBMS (Database Management System)
2. RDBMS (Relational DBMS)
3. SQL and its categories
4. Database logical layout
5. MySQL physical layout
6. Connecting to MySQL (command line client)
7. Creating tables and inserting data
8. Importing data with the `SOURCE` command
9. Lab assignment: `dacdb`, `northwind` and `sales` databases

---

## 1. DBMS (Database Management System)

Every enterprise application needs to manage data. A DBMS is software that stores, retrieves and protects that data, so developers can focus on business logic instead of file handling.

**Why DBMS came into existence:**

- In the early days, programmers stored data in **files** and wrote their own code to operate on it.
- That data was **highly application specific**. Each application used its own custom format.
- Even today, some software keeps its data in custom formats, for example Tally and Address Book.
- As data management became common, DBMS products were developed to handle the data. Examples are FoxPro, dBase and Excel.

**CRUD operations:** every database supports at least these four.

| Letter | Operation | SQL Statement |
|---|---|---|
| C | Create | `INSERT` |
| R | Retrieve | `SELECT` |
| U | Update | `UPDATE` |
| D | Delete | `DELETE` |

**Features of traditional (file based) databases:**

- File based and less secure
- Single user and non-distributed
- Manage a small amount of data (MB)
- Complicated relation management
- File locking
- Need many lines of code to use in applications

---

## 2. RDBMS (Relational DBMS)

An RDBMS organizes data into **tables, rows and columns**. The tables are **related to each other**.

**Features of an RDBMS:**

- Table structure
- More secure
- Multi-user
- Server-client architecture
- Server side processing
- Clustering support
- Manages huge data (TB)
- Built-in relational capabilities
- Table locking or row locking
- Easy integration with applications

**Examples:** DB2, Oracle, MS-SQL, MySQL, MS-Access, SQLite.

**Design basis:** the relational model proposed by **E. F. Codd at IBM (1970)**.

**Client-server flow:**

```mermaid
flowchart LR
    C1["Client 1"] -->|SQL query| S[("RDBMS server<br/>holds the tables")]
    C2["Client 2"] -->|SQL query| S
    C3["Client 3"] -->|SQL query| S
    S -->|result| C1
    S -->|result| C2
    S -->|result| C3
```

Many clients (users) connect to one server. Each client sends an SQL query, the server does the work (server side processing) and sends back only the result.

**Security in an RDBMS:**

- OS authentication plus database authentication
- Object level privileges on the database, table and operations

```mermaid
flowchart LR
    U["User"] --> A["1. OS authentication"]
    A --> B["2. Database authentication<br/>(user name and password)"]
    B --> C["3. Object level privileges<br/>database, table, operations"]
    C --> D[("Data")]
```

### a. DBMS vs RDBMS

| DBMS (Traditional) | RDBMS |
|---|---|
| File based | Table based, with relations between tables |
| Less secure | More secure (authentication plus privileges) |
| Single user | Multi-user |
| Non-distributed | Clustering support |
| Small data (MB) | Huge data (TB) |
| File locking | Table locking or row locking |
| Complicated relation management | Built-in relational capabilities |
| More code needed in the application | Easily integrated with applications |

---

## 3. SQL (Structured Query Language)

- Clients send SQL queries to the RDBMS server, and the server performs the operations and returns the result.
- SQL was standardised by ANSI in 1987 and revised several times. Later revisions include SQL:2016 and SQL:2023.
- SQL keywords are **case insensitive**.

### a. Five Categories of SQL

| Category | Full Form | Statements |
|---|---|---|
| DDL | Data Definition Language | `CREATE`, `ALTER`, `DROP`, `RENAME` |
| DML | Data Manipulation Language | `INSERT`, `UPDATE`, `DELETE` |
| DQL | Data Query Language | `SELECT` |
| DCL | Data Control Language | `GRANT`, `REVOKE` |
| TCL | Transaction Control Language | `SAVEPOINT`, `COMMIT`, `ROLLBACK` |

### b. Naming Rules for Tables and Columns

- Names can contain alphabets, digits and a few special symbols.
- If a name contains special symbols, enclose it in **back-quotes**.
- Examples: `Tbl1`, `` `T1#` ``, `` `T2$` ``

```sql
CREATE TABLE `T1#` (id INT);
```

---

## 4. Database Logical Layout

A **database (schema)** is like a namespace or container that stores all the database objects related to a project.

**A database contains:** tables, constraints, relations, stored procedures, functions, triggers and more.

**System databases** hold the internal information of MySQL:

| System Database | Purpose |
|---|---|
| `mysql` | Users, privileges and other server information |
| `performance_schema` | Server performance monitoring |
| `information_schema` | Metadata about all databases, tables and columns |
| `sys` | Easy to read views over `performance_schema` |

```sql
SELECT user, host FROM mysql.user;
```

**Structure:**

```mermaid
flowchart TD
    DB["Database / schema (example: dacdb)"] --> T["Tables (example: students)"]
    DB --> O["Other objects<br/>constraints, relations, stored procedures,<br/>functions, triggers"]
    T --> C["Columns<br/>each column has a data type<br/>and zero or more constraints"]
    T --> R["Rows<br/>each row has one value per column"]
```

A database contains one or more tables. A table has many columns and many rows. Every row has one value for each column.

Example of the `students` table:

| id | name | marks |
|---|---|---|
| 1 | Nitin | 98 |
| 2 | Sarang | 99 |
| 3 | Nilesh | 77 |

---

## 5. MySQL Physical Layout

On disk, MySQL keeps the data in a **data directory**. Windows default:

```
C:\ProgramData\MySQL\MySQL Server 8.0\Data
```

Each database becomes a sub-folder inside the data directory.

You can check the location from SQL:

```sql
SELECT @@datadir;
```

---

## 6. Connecting to MySQL (Command Line Client)

### a. Command Options

```
mysql -h localhost -u edac -p
```

| Option | Meaning | Notes |
|---|---|---|
| `-h` | Server IP address or name | Default is `localhost` (the current computer) |
| `-u` | MySQL user name | Admin user is `root`, created user is `edac` |
| `-p` | Password | Prompts for the password |

The `edac` user was created by the admin with:

```sql
CREATE USER edac@localhost IDENTIFIED BY 'edac';
```

### b. Variations

```
mysql -u edac -pedac
```

- `-ppassword`: the password must come **immediately after `-p` with no space**.
- By default, **no database is selected**.

```
mysql -u edac -pedac dacdb
```

- Logs in as `edac` with password `edac` on the current machine and **activates the database `dacdb`**.

### c. First Commands

```sql
SELECT USER(), DATABASE();
SHOW TABLES;
EXIT;
```

**Expected output after `mysql -u edac -pedac`:**

```
+----------------+------------+
| USER()         | DATABASE() |
+----------------+------------+
| edac@localhost | NULL       |
+----------------+------------+
```

`DATABASE()` is `NULL` because no database is selected. If you log in with `dacdb`, it shows `dacdb`.

---

## 7. Creating Tables and Inserting Data

### a. Create the Table

```sql
SHOW TABLES;

CREATE TABLE students(id INT, name CHAR(20), marks DOUBLE);

SHOW TABLES;
```

### b. Insert Rows

```sql
-- one row at a time
INSERT INTO students VALUES (1, 'Nitin', 98.00);
INSERT INTO students VALUES (2, 'Sarang', 99.00);

-- many rows in one statement
INSERT INTO students VALUES (3, 'Nilesh', 77.00), (4, 'Sandeep', 88.00), (5, 'Amit', 90.00);
```

### c. Show the Structure and Data

```sql
DESCRIBE students;
SELECT * FROM students;
```

**Expected output of `DESCRIBE students;`:**

```
+-------+----------+------+-----+---------+-------+
| Field | Type     | Null | Key | Default | Extra |
+-------+----------+------+-----+---------+-------+
| id    | int      | YES  |     | NULL    |       |
| name  | char(20) | YES  |     | NULL    |       |
| marks | double   | YES  |     | NULL    |       |
+-------+----------+------+-----+---------+-------+
```

**Expected output of `SELECT * FROM students;`:**

```
+------+---------+-------+
| id   | name    | marks |
+------+---------+-------+
|    1 | Nitin   |    98 |
|    2 | Sarang  |    99 |
|    3 | Nilesh  |    77 |
|    4 | Sandeep |    88 |
|    5 | Amit    |    90 |
+------+---------+-------+
```

---

## 8. Importing Data into a Database (`SOURCE`)

The `SOURCE` command runs a `.sql` script file from the MySQL client. The class script `classwork-db.sql` creates the tables `books`, `dept`, `emp`, `bonus`, `salgrade` and `dummy` in the **current database**. (It does not create a database, so log in with a database name, for example `mysql -u edac -pedac dacdb`, or select one with `USE dacdb;` first.)

```sql
-- SOURCE /path/to/the/sql/file
SOURCE D:\pgdiploma\edac-dbt\data\classwork-db.sql

SHOW TABLES;

SELECT * FROM emp;
```

**Expected output of `SHOW TABLES;`:**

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

### a. Full Script

```sql
-- ============================================
-- DROP EXISTING TABLES
-- ============================================

DROP TABLE IF EXISTS books;
DROP TABLE IF EXISTS dept;
DROP TABLE IF EXISTS emp;
DROP TABLE IF EXISTS bonus;
DROP TABLE IF EXISTS salgrade;
DROP TABLE IF EXISTS dummy;

-- ============================================
-- 1. BOOKS TABLE
-- ============================================

CREATE TABLE books (
    id INT(4) PRIMARY KEY,
    name VARCHAR(50),
    author VARCHAR(50),
    subject VARCHAR(50),
    price FLOAT(7,3)
);

INSERT INTO books VALUES (1001,'Exploring C','Yashwant Kanetkar','C Programming',123.456);

INSERT INTO books VALUES (1002,'Pointers in C','Yashwant Kanetkar','C Programming',371.019);

INSERT INTO books VALUES (1003,'ANSI C Programming','E Balaguruswami','C Programming',334.215);

INSERT INTO books VALUES (1004,'ANSI C Programming','Dennis Ritchie','C Programming',140.121);

INSERT INTO books VALUES (2001,'C++ Complete Reference','Herbert Schildt','C++ Programming',417.764);

INSERT INTO books VALUES (2002,'C++ Primer','Stanley Lippman','C++ Programming',620.665);

INSERT INTO books VALUES (2003,'C++ Programming Language','Bjarne Stroustrup','C++ Programming',987.213);

INSERT INTO books VALUES (3001,'Java Complete Reference','Herbert Schildt','Java Programming',525.121);

INSERT INTO books VALUES (3002,'Core Java Volume I','Cay Horstmann','Java Programming',575.651);

INSERT INTO books VALUES (3003,'Java Programming Language','James Gosling','Java Programming',458.238);

INSERT INTO books VALUES (4001,'Operating System Concepts','Peter Galvin','Operating Systems',567.391);

INSERT INTO books VALUES (4002,'Design of UNIX Operating System','Mauris J Bach','Operating Systems',421.938);

INSERT INTO books VALUES (4003,'UNIX Internals','Uresh Vahalia','Operating Systems',352.822);

-- ============================================
-- 2. DEPARTMENT TABLE
-- ============================================

CREATE TABLE dept (
    deptno INT(4),
    dname VARCHAR(40),
    loc VARCHAR(40)
);

INSERT INTO dept VALUES (10,'ACCOUNTING','NEW YORK');

INSERT INTO dept VALUES (20,'RESEARCH','DALLAS');

INSERT INTO dept VALUES (30,'SALES','CHICAGO');

INSERT INTO dept VALUES (40,'OPERATIONS','BOSTON');

-- ============================================
-- 3. EMPLOYEE TABLE
-- ============================================

CREATE TABLE emp (
    empno INT(4),
    ename VARCHAR(40),
    job VARCHAR(40),
    mgr INT(4),
    hire DATE,
    sal DECIMAL(8,2),
    comm DECIMAL(8,2),
    deptno INT(4)
);

INSERT INTO emp VALUES (7369,'SMITH','CLERK',7902,'1980-12-17',800.00,NULL,20);

INSERT INTO emp VALUES (7499,'ALLEN','SALESMAN',7698,'1981-02-20',1600.00,300.00,30);

INSERT INTO emp VALUES (7521,'WARD','SALESMAN',7698,'1981-02-22',1250.00,500.00,30);

INSERT INTO emp VALUES (7566,'JONES','MANAGER',7839,'1981-04-02',2975.00,NULL,20);

INSERT INTO emp VALUES (7654,'MARTIN','SALESMAN',7698,'1981-09-28',1250.00,1400.00,30);

INSERT INTO emp VALUES (7698,'BLAKE','MANAGER',7839,'1981-05-01',2850.00,NULL,30);

INSERT INTO emp VALUES (7782,'CLARK','MANAGER',7839,'1981-06-09',2450.00,NULL,10);

INSERT INTO emp VALUES (7788,'SCOTT','ANALYST',7566,'1982-12-09',3000.00,NULL,20);

INSERT INTO emp VALUES (7839,'KING','PRESIDENT',NULL,'1981-11-17',5000.00,NULL,10);

INSERT INTO emp VALUES (7844,'TURNER','SALESMAN',7698,'1981-09-08',1500.00,0.00,30);

INSERT INTO emp VALUES (7876,'ADAMS','CLERK',7788,'1983-01-12',1100.00,NULL,20);

INSERT INTO emp VALUES (7900,'JAMES','CLERK',7698,'1981-12-03',950.00,NULL,30);

INSERT INTO emp VALUES (7902,'FORD','ANALYST',7566,'1981-12-03',3000.00,NULL,20);

INSERT INTO emp VALUES (7934,'MILLER','CLERK',7782,'1982-01-23',1300.00,NULL,10);

-- ============================================
-- 4. BONUS TABLE
-- ============================================

CREATE TABLE bonus (
    ename VARCHAR(40),
    job VARCHAR(40),
    sal INT,
    comm INT
);

-- ============================================
-- 5. SALARY GRADE TABLE
-- ============================================

CREATE TABLE salgrade (
    grade INT,
    losal INT,
    hisal INT
);

INSERT INTO salgrade VALUES (1, 700, 1200);

INSERT INTO salgrade VALUES (2, 1201, 1400);

INSERT INTO salgrade VALUES (3, 1401, 2000);

INSERT INTO salgrade VALUES (4, 2001, 3000);

INSERT INTO salgrade VALUES (5, 3001, 9999);

-- ============================================
-- 6. DUMMY TABLE
-- ============================================

CREATE TABLE dummy (
    dummy INT
);

INSERT INTO dummy VALUES (0);
```

### b. Tables Created

| Table | Columns | Primary Key | Rows |
|---|---|---|---|
| `books` | `id INT(4)`, `name VARCHAR(50)`, `author VARCHAR(50)`, `subject VARCHAR(50)`, `price FLOAT(7,3)` | `id` | 13 |
| `dept` | `deptno INT(4)`, `dname VARCHAR(40)`, `loc VARCHAR(40)` | none | 4 |
| `emp` | `empno INT(4)`, `ename VARCHAR(40)`, `job VARCHAR(40)`, `mgr INT(4)`, `hire DATE`, `sal DECIMAL(8,2)`, `comm DECIMAL(8,2)`, `deptno INT(4)` | none | 14 |
| `bonus` | `ename VARCHAR(40)`, `job VARCHAR(40)`, `sal INT`, `comm INT` | none | 0 (empty) |
| `salgrade` | `grade INT`, `losal INT`, `hisal INT` | none | 5 |
| `dummy` | `dummy INT` | none | 1 |

### c. Sample Data

**`books`**

| id | name | author | subject | price |
|---|---|---|---|---|
| 1001 | Exploring C | Yashwant Kanetkar | C Programming | 123.456 |
| 1002 | Pointers in C | Yashwant Kanetkar | C Programming | 371.019 |
| 1003 | ANSI C Programming | E Balaguruswami | C Programming | 334.215 |
| 1004 | ANSI C Programming | Dennis Ritchie | C Programming | 140.121 |
| 2001 | C++ Complete Reference | Herbert Schildt | C++ Programming | 417.764 |
| 2002 | C++ Primer | Stanley Lippman | C++ Programming | 620.665 |
| 2003 | C++ Programming Language | Bjarne Stroustrup | C++ Programming | 987.213 |
| 3001 | Java Complete Reference | Herbert Schildt | Java Programming | 525.121 |
| 3002 | Core Java Volume I | Cay Horstmann | Java Programming | 575.651 |
| 3003 | Java Programming Language | James Gosling | Java Programming | 458.238 |
| 4001 | Operating System Concepts | Peter Galvin | Operating Systems | 567.391 |
| 4002 | Design of UNIX Operating System | Mauris J Bach | Operating Systems | 421.938 |
| 4003 | UNIX Internals | Uresh Vahalia | Operating Systems | 352.822 |

**`dept`**

| deptno | dname | loc |
|---|---|---|
| 10 | ACCOUNTING | NEW YORK |
| 20 | RESEARCH | DALLAS |
| 30 | SALES | CHICAGO |
| 40 | OPERATIONS | BOSTON |

**`emp`**

| empno | ename | job | mgr | hire | sal | comm | deptno |
|---|---|---|---|---|---|---|---|
| 7369 | SMITH | CLERK | 7902 | 1980-12-17 | 800.00 | NULL | 20 |
| 7499 | ALLEN | SALESMAN | 7698 | 1981-02-20 | 1600.00 | 300.00 | 30 |
| 7521 | WARD | SALESMAN | 7698 | 1981-02-22 | 1250.00 | 500.00 | 30 |
| 7566 | JONES | MANAGER | 7839 | 1981-04-02 | 2975.00 | NULL | 20 |
| 7654 | MARTIN | SALESMAN | 7698 | 1981-09-28 | 1250.00 | 1400.00 | 30 |
| 7698 | BLAKE | MANAGER | 7839 | 1981-05-01 | 2850.00 | NULL | 30 |
| 7782 | CLARK | MANAGER | 7839 | 1981-06-09 | 2450.00 | NULL | 10 |
| 7788 | SCOTT | ANALYST | 7566 | 1982-12-09 | 3000.00 | NULL | 20 |
| 7839 | KING | PRESIDENT | NULL | 1981-11-17 | 5000.00 | NULL | 10 |
| 7844 | TURNER | SALESMAN | 7698 | 1981-09-08 | 1500.00 | 0.00 | 30 |
| 7876 | ADAMS | CLERK | 7788 | 1983-01-12 | 1100.00 | NULL | 20 |
| 7900 | JAMES | CLERK | 7698 | 1981-12-03 | 950.00 | NULL | 30 |
| 7902 | FORD | ANALYST | 7566 | 1981-12-03 | 3000.00 | NULL | 20 |
| 7934 | MILLER | CLERK | 7782 | 1982-01-23 | 1300.00 | NULL | 10 |

**`salgrade`**

| grade | losal | hisal |
|---|---|---|
| 1 | 700 | 1200 |
| 2 | 1201 | 1400 |
| 3 | 1401 | 2000 |
| 4 | 2001 | 3000 |
| 5 | 3001 | 9999 |

**`dummy`**

| dummy |
|---|
| 0 |

**`bonus`** has no rows. It is created empty.

### d. Points About This Script

- **`DROP TABLE IF EXISTS`** lines at the top delete the old tables (if they exist) before creating them again. So the script can be run again and again, but it **erases the data of those tables each time**. Do not run it on a database that holds data you want to keep.
- The script **does not create a database**. The tables are created in whichever database is selected, so select one first (`USE dacdb;`).
- **`PRIMARY KEY`** is defined only on `books.id` (no duplicates, no `NULL`). Inserting `1001` into `books` twice gives *Duplicate entry*. The tables `dept`, `emp`, `bonus`, `salgrade` and `dummy` have **no key**, so MySQL would accept duplicate rows in them.
- **Dates** in `emp` are written directly as `'YYYY-MM-DD'` text (for example `'1980-12-17'`), which is the format MySQL stores for a `DATE`.
- **`books.price` is `FLOAT(7,3)`** (approximate, 3 decimals), while **`emp.sal` and `emp.comm` are `DECIMAL(8,2)`** (exact, 2 decimals). Use `DECIMAL` for money.
- **`mgr` is `NULL` for KING** because the president has no manager.
- **`comm` is `NULL` for most employees, while TURNER has `0.00`.** `NULL` means no commission value, and `0` means a commission of zero.
- **`deptno` in `emp`** matches `deptno` in `dept`. This link is what relates the two tables, but there is no `FOREIGN KEY` in this script, so MySQL does not enforce it.
- **`salgrade`** gives the salary range (`losal` to `hisal`) of each grade 1 to 5. **`dummy`** has one column and one row (`0`).
- **`INT(4)`:** from MySQL 8.0.17 the number in brackets (display width) is deprecated and has no effect on the range. `INT` is always 4 bytes.

### e. Try These Queries

```sql
DESCRIBE books;
DESCRIBE dept;
DESCRIBE emp;
SELECT * FROM dept;
SELECT ename, sal FROM emp WHERE deptno = 20;
SELECT COUNT(*) FROM books;
SELECT COUNT(*) FROM emp;
```

**Expected output of `DESCRIBE books;`:**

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

**Expected output of `DESCRIBE dept;`:**

```
+--------+-------------+------+-----+---------+-------+
| Field  | Type        | Null | Key | Default | Extra |
+--------+-------------+------+-----+---------+-------+
| deptno | int         | YES  |     | NULL    |       |
| dname  | varchar(40) | YES  |     | NULL    |       |
| loc    | varchar(40) | YES  |     | NULL    |       |
+--------+-------------+------+-----+---------+-------+
3 rows in set (0.00 sec)
```

**Expected output of `DESCRIBE emp;`:**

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

**Expected output of `SELECT ename, sal FROM emp WHERE deptno = 20;`:**

```
+-------+---------+
| ename | sal     |
+-------+---------+
| SMITH |  800.00 |
| JONES | 2975.00 |
| SCOTT | 3000.00 |
| ADAMS | 1100.00 |
| FORD  | 3000.00 |
+-------+---------+
5 rows in set (0.00 sec)
```

**Expected output of `SELECT COUNT(*) FROM books;` and `SELECT COUNT(*) FROM emp;`:**

```
+----------+
| COUNT(*) |
+----------+
|       13 |
+----------+
1 row in set (0.00 sec)

+----------+
| COUNT(*) |
+----------+
|       14 |
+----------+
1 row in set (0.00 sec)
```

---

## 9. Lab Assignment

Create three databases and load one script into each:

| Script | Database |
|---|---|
| `classwork-db.sql` | `dacdb` |
| `northwind-db.sql` | `northwind` |
| `sales-db.sql` | `sales` |

```sql
-- using "root" login
CREATE DATABASE dacdb;

GRANT ALL PRIVILEGES ON dacdb.* TO edac@localhost;

USE dacdb;

SOURCE /path/to/classwork-db.sql
```

Repeat the same steps for `northwind` and `sales`.

**Why `root` is used:** only an admin can create a database and grant privileges. The `edac` user can then work in the database.

---

## Additional Important Points

### 1. Useful Commands

| Command | Purpose |
|---|---|
| `SHOW DATABASES;` | List all databases you can see |
| `CREATE DATABASE dacdb;` | Create a database |
| `USE dacdb;` | Select a database to work in |
| `SELECT DATABASE();` | Show the current database |
| `SHOW TABLES;` | List tables in the current database |
| `DESCRIBE tbl;` or `DESC tbl;` | Show table structure |
| `SHOW CREATE TABLE tbl;` | Show the full `CREATE TABLE` statement |
| `DROP DATABASE dacdb;` | Delete a database with all its tables |
| `SHOW GRANTS FOR edac@localhost;` | Show the privileges of a user |
| `SELECT VERSION();` | Show the server version |

### 2. Common MySQL Data Types

| Type | Use |
|---|---|
| `INT` | Whole numbers |
| `DOUBLE` and `FLOAT` | Approximate decimals (can have rounding errors) |
| `DECIMAL(p,s)` | Exact decimals, best for money (`DECIMAL(8,2)` holds up to 999999.99) |
| `CHAR(n)` | Fixed length text, padded with spaces |
| `VARCHAR(n)` | Variable length text |
| `DATE` | `YYYY-MM-DD` |
| `DATETIME` and `TIMESTAMP` | Date and time |

**`CHAR` vs `VARCHAR`:** `CHAR(20)` always reserves 20 characters. `VARCHAR(20)` stores only the characters entered, plus a small length byte.

### 3. Constraints

| Constraint | Meaning |
|---|---|
| `PRIMARY KEY` | Unique and not `NULL`; identifies each row (used in `books.id`) |
| `NOT NULL` | The column cannot be empty |
| `UNIQUE` | No duplicate values |
| `DEFAULT` | Value used when none is given |
| `CHECK` | Condition the value must satisfy (enforced from MySQL 8.0.16) |
| `FOREIGN KEY` | Links a column to the primary key of another table |

### 4. `NULL`

- `NULL` means unknown or missing. It is not zero and not an empty string.
- You cannot compare it with `=`. Use `IS NULL` or `IS NOT NULL`.
- In the `emp` table, `comm` is `NULL` for most employees, while TURNER has `0.00`. These two are different.

### 5. `DELETE` vs `TRUNCATE` vs `DROP`

| | `DELETE` | `TRUNCATE` | `DROP` |
|---|---|---|---|
| Category | DML | DDL | DDL |
| Removes | Selected rows (with `WHERE`) or all rows | All rows | Table structure and data |
| Rollback | Possible inside a transaction | Not possible | Not possible |
| Table structure | Kept | Kept | Removed |

(Detailed explanation with disk diagrams and queries is in the Day 3 README.)

### 6. Client and Server

- **`mysqld`** is the server and **`mysql`** is the command line client.
- The server listens on **port 3306** by default.
- You can run a script without opening the client: `mysql -u edac -p dacdb < classwork-db.sql`.

### 7. ACID Properties of a Transaction

| Letter | Property | Meaning |
|---|---|---|
| A | Atomicity | All steps happen, or none |
| C | Consistency | The database moves from one valid state to another |
| I | Isolation | Concurrent transactions do not disturb each other |
| D | Durability | Committed data survives a crash |

### 8. Common Mistakes

- Putting a space between `-p` and the password on the command line. The client then treats the next word as a database name.
- Forgetting the `;` at the end of a statement in the client.
- Running `SELECT` before selecting a database. This gives *No database selected*.
- Using `FLOAT` or `DOUBLE` for money. Use `DECIMAL`.
- Running a script with `DROP TABLE IF EXISTS` on a database that holds data you want to keep.
- Using Windows `\` in a `SOURCE` path. In some setups `/` is safer.

---

## Important Clarifications

| Topic | Clarification |
|---|---|
| Original name of SQL | SQL was first called **SEQUEL** (Structured English Query Language) at IBM. QBE (Query By Example) is a separate language. |
| Maximum name length | 30 characters is the Oracle limit. In **MySQL**, table, column and database names can be up to **64 characters**. |
| Case sensitivity | SQL keywords are case insensitive. Table and database names are **case sensitive on Linux** (they map to folder and file names) and case insensitive on Windows. |
| Codd's work | Codd proposed the relational model in **1970**. His famous **12 rules** were published in **1985**. |
| Standardisation | ANSI adopted SQL in **1986**, and ISO followed in **1987**. |
| `CREATE USER` | An account management statement. `GRANT` and `REVOKE` are the core DCL statements. |
| `SELECT` | Grouped under DQL here. Many books place `SELECT` under DML. |

---

## Interview Questions

**1. What is the difference between DBMS and RDBMS?**
A DBMS stores data in files or custom formats. An RDBMS stores data in related tables and adds multi-user access, security, constraints and clustering.

**2. What are the types of SQL commands?**
DDL, DML, DQL, DCL and TCL.

**3. What is a primary key?**
A column (or set of columns) that identifies each row uniquely. It cannot be `NULL`.

**4. What is the difference between `CHAR` and `VARCHAR`?**
`CHAR` is fixed length and padded with spaces. `VARCHAR` is variable length.

**5. What is the difference between `DELETE`, `TRUNCATE` and `DROP`?**
`DELETE` removes rows and can be rolled back. `TRUNCATE` removes all rows and keeps the structure. `DROP` removes the table itself.

**6. What is a schema?**
A container (namespace) for tables, views, procedures, functions and triggers. In MySQL, schema and database mean the same thing.

**7. What does `SOURCE` do?**
It executes the SQL statements in a script file from the MySQL client.

**8. Why does `SELECT DATABASE()` return `NULL`?**
Because no database has been selected. Use `USE dbname;` or log in with the database name.

**9. What are the system databases in MySQL?**
`mysql`, `performance_schema`, `information_schema` and `sys`.

**10. What is `NULL`, and how do you test for it?**
`NULL` is a missing or unknown value. Use `IS NULL` or `IS NOT NULL`, not `=`.

---

## Learning Outcomes

After Day 1, you can:

- Explain what a DBMS and an RDBMS are, and how they differ.
- Describe the client-server working of an RDBMS.
- Name the five categories of SQL with example statements.
- Explain the logical layout of a database (database, tables, columns, rows) and the system databases.
- Locate the MySQL data directory and explain the physical layout.
- Log in to MySQL with the `-h`, `-u` and `-p` options.
- Create a table, insert one or many rows, and view the structure with `DESCRIBE`.
- Import a `.sql` script with `SOURCE`.
- Create a database, grant privileges and load data as in the lab assignment.

---

## Repository Contents

```
Day1/
 ├── README.md             – this file
 ├── day01.md              – notes (commands and SQL)
 ├── students.sql          – create and insert statements for the students table
 ├── classwork-db.sql      – books, dept, emp, bonus, salgrade, dummy tables
 ├── northwind-db.sql      – lab assignment script (northwind database)
 └── sales-db.sql          – lab assignment script (sales database)
```
