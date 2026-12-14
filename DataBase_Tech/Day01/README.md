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
9. Lab assignment: `hr`, `northwind` and `sales` databases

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

```
Client 1 ──┐
Client 2 ──┼── SQL query ──►  RDBMS Server  ── result ──► back to the client
Client 3 ──┘
```

**Security in an RDBMS:**

- OS authentication plus database authentication
- Object level privileges on the database, table and operations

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
- SQL was standardised by ANSI in 1987 and revised several times. The recent revision shown in class is 2016.
- SQL keywords are **case insensitive**.

### a. Five Categories of SQL

| Category | Full Form | Statements |
|---|---|---|
| DDL | Data Definition Language | `CREATE`, `ALTER`, `DROP`, `RENAME` |
| DML | Data Manipulation Language | `INSERT`, `UPDATE`, `DELETE` |
| DQL | Data Query Language | `SELECT` |
| DCL | Data Control Language | `GRANT`, `REVOKE` (and `CREATE USER` in class notes) |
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

```
Database / Schema (iacsd0925)
 ├── EMP
 │    ├── Columns – EMPNO, ENAME, JOB, MGR, HIREDATE, SAL, COMM, DEPTNO
 │    └── Rows – 14 employee records
 ├── DEPT – 4 department records
 └── SALGRADE – 5 salary grade records
```

Example of the `EMP` table (selected columns):

| EMPNO | ENAME | SAL |
|---|---|---|
| 7369 | SMITH | 800.00 |
| 7499 | ALLEN | 1600.00 |
| 7521 | WARD | 1250.00 |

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
mysql -u edac -pedac iacsd0925
```

- Logs in as `edac` with password `edac` on the current machine and **activates the database `iacsd0925`**.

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

`DATABASE()` is `NULL` because no database is selected. If you log in with `iacsd0925`, it shows `iacsd0925`.

---

## 7. Creating Tables and Inserting Data

### a. Create the Table

```sql
CREATE DATABASE IF NOT EXISTS iacsd0925;
USE iacsd0925;

CREATE TABLE EMP (
    EMPNO INT(4) PRIMARY KEY,
    ENAME VARCHAR(10),
    JOB VARCHAR(9),
    MGR INT(4),
    HIREDATE DATE,
    SAL DECIMAL(7,2),
    COMM DECIMAL(7,2),
    DEPTNO INT(2)
);
```

### b. Insert Rows

```sql
-- Insert one row
INSERT INTO EMP VALUES
    (7369, 'SMITH', 'CLERK', 7902, STR_TO_DATE('17-DEC-1980', '%d-%b-%Y'), 800, NULL, 20);

-- Insert multiple rows
INSERT INTO EMP VALUES
    (7499, 'ALLEN', 'SALESMAN', 7698, STR_TO_DATE('20-FEB-1981', '%d-%b-%Y'), 1600, 300, 30),
    (7521, 'WARD', 'SALESMAN', 7698, STR_TO_DATE('22-FEB-1981', '%d-%b-%Y'), 1250, 500, 30),
    (7566, 'JONES', 'MANAGER', 7839, STR_TO_DATE('2-APR-1981', '%d-%b-%Y'), 2975, NULL, 20),
    (7654, 'MARTIN', 'SALESMAN', 7698, STR_TO_DATE('28-SEP-1981', '%d-%b-%Y'), 1250, 1400, 30),
    (7782, 'CLARK', 'MANAGER', 7839, STR_TO_DATE('9-JUN-1981', '%d-%b-%Y'), 2450, NULL, 10),
    (7698, 'BLAKE', 'MANAGER', 7839, STR_TO_DATE('1-MAY-1981', '%d-%b-%Y'), 2850, NULL, 30),
    (7788, 'SCOTT', 'ANALYST', 7566, STR_TO_DATE('09-DEC-1982', '%d-%b-%Y'), 3000, NULL, 20),
    (7839, 'KING', 'PRESIDENT', NULL, STR_TO_DATE('17-NOV-1981', '%d-%b-%Y'), 5000, NULL, 10),
    (7844, 'TURNER', 'SALESMAN', 7698, STR_TO_DATE('8-SEP-1981', '%d-%b-%Y'), 1500, 0, 30),
    (7876, 'ADAMS', 'CLERK', 7788, STR_TO_DATE('12-JAN-1983', '%d-%b-%Y'), 1100, NULL, 20),
    (7900, 'JAMES', 'CLERK', 7698, STR_TO_DATE('3-DEC-1981', '%d-%b-%Y'), 950, NULL, 30),
    (7902, 'FORD', 'ANALYST', 7566, STR_TO_DATE('3-DEC-1981', '%d-%b-%Y'), 3000, NULL, 20),
    (7934, 'MILLER', 'CLERK', 7782, STR_TO_DATE('23-JAN-1982', '%d-%b-%Y'), 1300, NULL, 10);
```

### c. Create DEPT and SALGRADE Tables

```sql
CREATE TABLE DEPT (
    DEPTNO INT(2) PRIMARY KEY,
    DNAME VARCHAR(14),
    LOC VARCHAR(13)
);

INSERT INTO DEPT VALUES
    (10, 'ACCOUNTING', 'NEW YORK'),
    (20, 'RESEARCH', 'DALLAS'),
    (30, 'SALES', 'CHICAGO'),
    (40, 'OPERATIONS', 'BOSTON');

CREATE TABLE SALGRADE (
    GRADE INT PRIMARY KEY,
    LOSAL INT,
    HISAL INT
);

INSERT INTO SALGRADE VALUES
    (1, 700, 1200),
    (2, 1201, 1400),
    (3, 1401, 2000),
    (4, 2001, 3000),
    (5, 3001, 9999);

COMMIT;
```

### d. Show the Structure and Data

```sql
SHOW TABLES;
DESCRIBE EMP;
SELECT * FROM EMP;
DESCRIBE DEPT;
SELECT * FROM DEPT;
DESCRIBE SALGRADE;
SELECT * FROM SALGRADE;
```

**Expected output of `DESCRIBE EMP;` (MySQL 8.0):**

| Field | Type | Null | Key | Default | Extra |
|---|---|---|---|---|---|---|
| EMPNO | int | NO | PRI | NULL | |
| ENAME | varchar(10) | YES | | NULL | |
| JOB | varchar(9) | YES | | NULL | |
| MGR | int | YES | | NULL | |
| HIREDATE | date | YES | | NULL | |
| SAL | decimal(7,2) | YES | | NULL | |
| COMM | decimal(7,2) | YES | | NULL | |
| DEPTNO | int | YES | | NULL | |

**Expected data of `SELECT * FROM EMP;` (row order is not guaranteed without ORDER BY):**

| EMPNO | ENAME | JOB | MGR | HIREDATE | SAL | COMM | DEPTNO |
|---|---|---|---|---|---|---|---|
| 7369 | SMITH | CLERK | 7902 | 1980-12-17 | 800.00 | NULL | 20 |
| 7499 | ALLEN | SALESMAN | 7698 | 1981-02-20 | 1600.00 | 300.00 | 30 |
| 7521 | WARD | SALESMAN | 7698 | 1981-02-22 | 1250.00 | 500.00 | 30 |
| 7566 | JONES | MANAGER | 7839 | 1981-04-02 | 2975.00 | NULL | 20 |
| 7654 | MARTIN | SALESMAN | 7698 | 1981-09-28 | 1250.00 | 1400.00 | 30 |
| 7782 | CLARK | MANAGER | 7839 | 1981-06-09 | 2450.00 | NULL | 10 |
| 7698 | BLAKE | MANAGER | 7839 | 1981-05-01 | 2850.00 | NULL | 30 |
| 7788 | SCOTT | ANALYST | 7566 | 1982-12-09 | 3000.00 | NULL | 20 |
| 7839 | KING | PRESIDENT | NULL | 1981-11-17 | 5000.00 | NULL | 10 |
| 7844 | TURNER | SALESMAN | 7698 | 1981-09-08 | 1500.00 | 0.00 | 30 |
| 7876 | ADAMS | CLERK | 7788 | 1983-01-12 | 1100.00 | NULL | 20 |
| 7900 | JAMES | CLERK | 7698 | 1981-12-03 | 950.00 | NULL | 30 |
| 7902 | FORD | ANALYST | 7566 | 1981-12-03 | 3000.00 | NULL | 20 |
| 7934 | MILLER | CLERK | 7782 | 1982-01-23 | 1300.00 | NULL | 10 |

---

## 8. Importing Data into a Database (`SOURCE`)

The `SOURCE` command runs a `.sql` script file from the MySQL client.

```sql
-- SOURCE /path/to/the/sql/file
SOURCE D:/path/to/iacsd0925.sql

SHOW TABLES;

SELECT * FROM EMP;
```

### a. Tables Created by `iacsd0925.sql`

| Table | Columns | Rows |
|---|---|---|
| `EMP` | `EMPNO`, `ENAME`, `JOB`, `MGR`, `HIREDATE`, `SAL`, `COMM`, `DEPTNO` | 14 |
| `DEPT` | `DEPTNO`, `DNAME`, `LOC` | 4 |
| `SALGRADE` | `GRADE`, `LOSAL`, `HISAL` | 5 |

The supplied script creates the database if it does not exist. It does not drop existing tables; run it on a fresh database to avoid table-exists or duplicate-key errors.

### b. Sample Data

**`dept`**

| deptno | dname | loc |
|---|---|---|
| 10 | ACCOUNTING | NEW YORK |
| 20 | RESEARCH | DALLAS |
| 30 | SALES | CHICAGO |
| 40 | OPERATIONS | BOSTON |

**`salgrade`**

| grade | losal | hisal |
|---|---|---|
| 1 | 700 | 1200 |
| 2 | 1201 | 1400 |
| 3 | 1401 | 2000 |
| 4 | 2001 | 3000 |
| 5 | 3001 | 9999 |

---

## 9. Lab Assignment

Create three databases and load one script into each:

| Script | Database |
|---|---|
| `hr-db.sql` | `hr` |
| `northwind-db.sql` | `northwind` |
| `sales-db.sql` | `sales` |

```sql
-- using "root" login
CREATE DATABASE hr;

GRANT ALL PRIVILEGES ON hr.* TO edac@localhost;

USE hr;

SOURCE /path/to/hr-db.sql
```

Repeat the same steps for `northwind` and `sales`.

**Why `root` is used:** an account needs the appropriate CREATE and GRANT privileges to create a database and grant privileges. The `edac` user can then work in the database.

---

## Important Points Added (Missing from Your Notes)

### 1. Useful Commands

| Command | Purpose |
|---|---|
| `SHOW DATABASES;` | List all databases you can see |
| `CREATE DATABASE iacsd0925;` | Create a database |
| `USE iacsd0925;` | Select a database to work in |
| `SELECT DATABASE();` | Show the current database |
| `SHOW TABLES;` | List tables in the current database |
| `DESCRIBE tbl;` or `DESC tbl;` | Show table structure |
| `SHOW CREATE TABLE tbl;` | Show the full `CREATE TABLE` statement |
| `DROP DATABASE example_db;` | Delete a database with all its tables (destructive) |
| `SHOW GRANTS FOR edac@localhost;` | Show the privileges of a user |
| `SELECT VERSION();` | Show the server version |

### 2. Common MySQL Data Types

| Type | Use |
|---|---|
| `INT` | Whole numbers |
| `DOUBLE` and `FLOAT` | Approximate decimals (can have rounding errors) |
| `DECIMAL(p,s)` | Exact decimals, best for money (`DECIMAL(7,2)` holds up to 99999.99) |
| `CHAR(n)` | Fixed length text, padded with spaces |
| `VARCHAR(n)` | Variable length text |
| `DATE` | `YYYY-MM-DD` |
| `DATETIME` and `TIMESTAMP` | Date and time |

**`CHAR` vs `VARCHAR`:** `CHAR(20)` always reserves 20 characters. `VARCHAR(20)` stores only the characters entered, plus a small length byte.

### 3. Constraints

| Constraint | Meaning |
|---|---|
| `PRIMARY KEY` | Unique and not `NULL`; identifies each row (used in `EMP.EMPNO`) |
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

### 6. Client and Server

- **`mysqld`** is the server and **`mysql`** is the command line client.
- The server listens on **port 3306** by default.
- You can run a script without opening the client: `mysql -u edac -p iacsd0925 < iacsd0925.sql`.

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

## Points to Check in Your Class Slides

| Slide says | More accurate |
|---|---|
| SQL was originally named **RQBE** (Relational Query By Example) | SQL was first called **SEQUEL** (Structured English Query Language) at IBM. QBE (Query By Example) is a separate language. |
| Names can be a maximum of **30 characters** | 30 is the Oracle limit. In **MySQL**, table, column and database names can be up to **64 characters**. |
| SQL is case insensitive | True for keywords. Table and database names are **case sensitive on Linux** because they map to folder and file names, and case insensitive on Windows. |
| Codd's rules developed at IBM (1970) | Codd proposed the relational model in **1970**. His famous **12 rules** were published in **1985**. |
| ANSI standardised in 1987 | ANSI adopted SQL in **1986**, and ISO followed in **1987**. |
| `CREATE USER` listed under DCL | `CREATE USER` is an account management statement. `GRANT` and `REVOKE` are the core DCL statements. |
| `SELECT` is DQL | Correct as taught in class. Many books place `SELECT` under DML. |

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
 ├── day01.md              – class notes (commands and SQL)
 ├── iacsd0925.sql      – EMP, DEPT and SALGRADE tables
 ├── hr-db.sql             – lab assignment script (hr database)
 ├── northwind-db.sql      – lab assignment script (northwind database)
 └── sales-db.sql          – lab assignment script (sales database)
```
