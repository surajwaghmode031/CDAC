# Day 2 – Database Technologies (MySQL) – Part 1: Data Types, CREATE TABLE, INSERT and SELECT

## Topics Covered

1. Setup: database and sample data
2. MySQL data types
3. CHAR vs VARCHAR vs TEXT
4. DDL – CREATE TABLE
5. DML – INSERT
6. INSERT with SELECT (copy rows from one table to another)
7. DQL – SELECT basics (how SELECT works, columns, alias, computed columns, CASE)

> **How to read this file:** every point has a simple explanation, then the query, what the query does, and its output.
> The outputs shown are the **expected outputs for the sample data** in `classwork-db.sql`. Row order is the order in which rows were inserted, because no `ORDER BY` is used.
> Spacing and some messages may differ slightly between MySQL versions (for example `DESCRIBE` shows `int` in MySQL 8 and `int(11)` in older versions).

---

## 1. Setup: Database and Sample Data

Before the queries, log in as the `edac` user and load the sample data (done on Day 1):

```
mysql -u edac -pedac dacdb
```

```sql
USE dacdb;
SHOW TABLES;
```

**What it does:** `USE` selects the database to work in. `SHOW TABLES` lists the tables that were created by the sample data script.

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

Tables used in this part: `books` (13 rows), `emp` (14 rows), `dept` (4 rows), `salgrade` (5 rows).

---

## 2. MySQL Data Types

**Simple meaning:** a data type tells MySQL *what kind of value* a column can hold (number, text, date, picture...) and *how much space* it needs. Choosing the right type saves space and avoids wrong data.

Every RDBMS has similar data types, but **not the same names**:

| Concept | MySQL | Oracle | Derby |
|---|---|---|---|
| Whole number | `INT` | `NUMBER` | `INTEGER` |
| Exact decimal | `DECIMAL` | `NUMBER` | `DECIMAL` |
| Approximate decimal | `FLOAT` | `NUMBER` | `FLOAT` |

MySQL data types are grouped into six categories:

```mermaid
flowchart TD
    A["MySQL data types"] --> B["Numeric - integers"]
    A --> C["Numeric - floating point"]
    A --> D["Date and time"]
    A --> E["String"]
    A --> F["Binary"]
    A --> G["Miscellaneous"]
    B --> B1["TINYINT 1 byte<br/>SMALLINT 2 bytes<br/>MEDIUMINT 3 bytes<br/>INT 4 bytes<br/>BIGINT 8 bytes<br/>BIT n bits"]
    C --> C1["FLOAT 4 bytes (approximate)<br/>DOUBLE 8 bytes (approximate)<br/>DECIMAL m,n (exact)"]
    D --> D1["DATE, TIME, DATETIME<br/>TIMESTAMP, YEAR"]
    E --> E1["CHAR, VARCHAR<br/>TINYTEXT, TEXT<br/>MEDIUMTEXT, LONGTEXT"]
    F --> F1["BINARY, VARBINARY<br/>TINYBLOB, BLOB<br/>MEDIUMBLOB, LONGBLOB"]
    G --> G1["ENUM, SET"]
```


| Category | Types |
|---|---|
| Numeric – integers | `TINYINT`, `SMALLINT`, `MEDIUMINT`, `INT`, `BIGINT`, `BIT(n)` |
| Numeric – floating point | `FLOAT`, `DOUBLE`, `DECIMAL(m,n)` |
| Date and time | `DATE`, `TIME`, `DATETIME`, `TIMESTAMP`, `YEAR` |
| String (text) | `CHAR`, `VARCHAR`, `TINYTEXT`, `TEXT`, `MEDIUMTEXT`, `LONGTEXT` |
| Binary | `BINARY`, `VARBINARY`, `TINYBLOB`, `BLOB`, `MEDIUMBLOB`, `LONGBLOB` |
| Miscellaneous | `ENUM`, `SET` |

### 2.1 Integer Types

**Simple meaning:** integers store whole numbers (no decimal point). Bigger types use more bytes and hold bigger numbers.

| Type | Size | Signed range (default) | Unsigned range |
|---|---|---|---|
| `TINYINT` | 1 byte | -128 to 127 (±2⁷) | 0 to 255 |
| `SMALLINT` | 2 bytes | -32,768 to 32,767 (±2¹⁵) | 0 to 65,535 (2¹⁶) |
| `MEDIUMINT` | 3 bytes | -8,388,608 to 8,388,607 (±2²³) | 0 to 16,777,215 |
| `INT` | 4 bytes | about -2.1 billion to 2.1 billion (±2³¹) | 0 to 4,294,967,295 (2³²) |
| `BIGINT` | 8 bytes | ±2⁶³ | 0 to 2⁶⁴ - 1 |

- Integer types are **signed by default** (they can hold negative numbers).
- Add the keyword **`UNSIGNED`** to allow only zero and positive numbers. This doubles the maximum value.

**Diagram: range of `TINYINT` (1 byte = 8 bits = 256 different values)**

```
Signed (default):   -128 ───────────────── 0 ───────────────── 127

Unsigned:                                  0 ───────────────────────────────── 255
```

The same 256 values are available in both cases. Signed shifts half of them to negative numbers, and unsigned uses all of them for zero and positive numbers.

```sql
CREATE TABLE t1(c1 SMALLINT UNSIGNED, c2 INT UNSIGNED);
```

**What it does:** Creates a table with two unsigned integer columns.

**Expected output:**

```
Query OK, 0 rows affected (0.00 sec)
```

```sql
INSERT INTO t1 VALUES (65535, 4294967295);
```

**What it does:** Inserts the largest allowed value of each type. This works.

**Expected output:**

```
Query OK, 1 row affected (0.00 sec)
```

```sql
INSERT INTO t1 VALUES (-1, 10);
```

**What it does:** `-1` is negative but `c1` is `UNSIGNED`, so MySQL refuses it.

**Expected output:**

```
ERROR 1264 (22003): Out of range value for column 'c1' at row 1
```

```sql
INSERT INTO t1 VALUES (65536, 10);
```

**What it does:** `65536` is one more than the largest `SMALLINT UNSIGNED` (65535), so it is also refused.

**Expected output:**

```
ERROR 1264 (22003): Out of range value for column 'c1' at row 1
```

```sql
SELECT * FROM t1;
```

**What it does:** Only the first (valid) row was stored.

**Expected output:**

```
+-------+------------+
| c1    | c2         |
+-------+------------+
| 65535 | 4294967295 |
+-------+------------+
1 row in set (0.00 sec)
```

**Note:** `INT(4)` or `INT(2)` (a number in brackets) does **not** limit the value. It is only a display width and is deprecated from MySQL 8.0.17. `INT` is always 4 bytes.

### 2.2 Floating Point and Decimal Types

**Simple meaning:** these store numbers with a decimal point.

| Type | Size | Precision | Use for |
|---|---|---|---|
| `FLOAT` | 4 bytes | Approximate | Scientific values where tiny errors are fine |
| `DOUBLE` | 8 bytes | Approximate (more digits than `FLOAT`) | Same, with more precision |
| `DECIMAL(m,n)` | Depends on digits | **Exact** | Money and anything that must be exact |

- `FLOAT` and `DOUBLE` follow the **IEEE-754** format, so some decimal values (like 0.1) cannot be stored exactly.
- **`DECIMAL(m,n)`**: `m` is the **total number of digits** and `n` is the digits **after the decimal point**. So `DECIMAL(8,3)` means 8 digits in total: 5 before the point and 3 after it.

**Diagram: `DECIMAL(8,3)`**

```
        1 2 3 4 5 . 6 7 8
        └───┬───┘   └─┬─┘
       5 digits      3 digits
     before the point  after the point
        └────── 8 digits in total ──────┘

12345.678   fits           (5 digits before, 3 after)
123456.789  out of range   (6 digits before the point)
```

```sql
CREATE TABLE t2(col DECIMAL(8,3));
```

**What it does:** Creates a column that holds up to 5 digits before the point and 3 digits after it.

**Expected output:**

```
Query OK, 0 rows affected (0.00 sec)
```

```sql
INSERT INTO t2 VALUES (12345.678);
```

**What it does:** 5 digits before the point and 3 after: fits exactly.

**Expected output:**

```
Query OK, 1 row affected (0.00 sec)
```

```sql
INSERT INTO t2 VALUES (123456.789);
```

**What it does:** 6 digits before the point: too big for `DECIMAL(8,3)`.

**Expected output:**

```
ERROR 1264 (22003): Out of range value for column 'col' at row 1
```

```sql
INSERT INTO t2 VALUES (1.5);
```

**What it does:** A shorter value is allowed. MySQL pads it with zeros to 3 decimal places.

**Expected output:**

```
Query OK, 1 row affected (0.00 sec)
```

```sql
SELECT * FROM t2;
```

**What it does:** Shows the stored values. `1.5` was stored as `1.500`.

**Expected output:**

```
+-----------+
| col       |
+-----------+
| 12345.678 |
|     1.500 |
+-----------+
2 rows in set (0.00 sec)
```

**Why `FLOAT`/`DOUBLE` can be wrong:** the next example adds 0.1 and 0.2 using an approximate type and an exact type.

```sql
CREATE TABLE t3(a DOUBLE, b DECIMAL(10,2));
```

**What it does:** One approximate column (`a`) and one exact column (`b`).

**Expected output:**

```
Query OK, 0 rows affected (0.00 sec)
```

```sql
INSERT INTO t3 VALUES (0.1, 0.10), (0.2, 0.20);
```

**What it does:** Inserts two rows in one statement.

**Expected output:**

```
Query OK, 2 rows affected (0.00 sec)
Records: 2  Duplicates: 0  Warnings: 0
```

```sql
SELECT SUM(a), SUM(b) FROM t3;
```

**What it does:** `SUM()` adds all values of a column.

**Expected output:**

```
+---------------------+--------+
| SUM(a)              | SUM(b) |
+---------------------+--------+
| 0.30000000000000004 |   0.30 |
+---------------------+--------+
1 row in set (0.00 sec)
```

The `DOUBLE` total is `0.30000000000000004` while the `DECIMAL` total is exactly `0.30`. **Use `DECIMAL` for money.**

### 2.3 Date and Time Types

**Simple meaning:** these store dates and times, so MySQL can compare them and calculate with them.

| Type | Format | Example |
|---|---|---|
| `DATE` | `YYYY-MM-DD` | `2026-12-16` |
| `TIME` | `HH:MM:SS` | `16:53:00` |
| `DATETIME` | `YYYY-MM-DD HH:MM:SS` | `2026-12-16 16:53:00` |
| `TIMESTAMP` | Same as `DATETIME`, stored as seconds since 1970 (limited range, follows the time zone) | `2026-12-16 16:53:00` |
| `YEAR` | `YYYY` | `2026` |

- Date and time values are written **inside single quotes**.

```sql
CREATE TABLE t4(d DATE, t TIME, dt DATETIME, ts TIMESTAMP NULL, y YEAR);
```

**What it does:** One column for each date and time type.

**Expected output:**

```
Query OK, 0 rows affected (0.00 sec)
```

```sql
INSERT INTO t4 VALUES ('2026-12-16', '16:53:00', '2026-12-16 16:53:00', '2026-12-16 16:53:00', 2026);
```

**What it does:** Date and time values are quoted. `YEAR` is a plain number.

**Expected output:**

```
Query OK, 1 row affected (0.00 sec)
```

```sql
SELECT * FROM t4;
```

**What it does:** Shows the values as stored.

**Expected output:**

```
+------------+----------+---------------------+---------------------+------+
| d          | t        | dt                  | ts                  | y    |
+------------+----------+---------------------+---------------------+------+
| 2026-12-16 | 16:53:00 | 2026-12-16 16:53:00 | 2026-12-16 16:53:00 | 2026 |
+------------+----------+---------------------+---------------------+------+
1 row in set (0.00 sec)
```

### 2.4 String Types

**Simple meaning:** these store text. For string types the **size = number of characters x size of one character**, and the size of one character depends on the **character set (charset)**.

| Type | Maximum size | Kind |
|---|---|---|
| `CHAR(n)` | 1 to 255 characters | Fixed length, very fast access |
| `VARCHAR(n)` | 1 to 65,535 (shared by the whole row) | Variable length, stores length plus characters |
| `TINYTEXT` | 255 characters | Variable length, slower access |
| `TEXT` | 64 KB | Variable length, slower access |
| `MEDIUMTEXT` | 16 MB | Variable length, slower access |
| `LONGTEXT` | 4 GB | Variable length, slower access |

**Size of a character depends on the charset:**

| Character set | Bytes per character |
|---|---|
| ASCII / `latin1` | 1 byte |
| Unicode in fixed 2-byte form (UCS-2 / UTF-16) | 2 bytes |
| Multi-byte character set (MBCS), for example `utf8mb4` | 1 to 4 bytes |

```
VARCHAR(10) column                        Maximum space for the text
  latin1   (1 byte per character)   ──►   10 characters x 1 = 10 bytes
  utf8mb4  (up to 4 bytes per char) ──►   10 characters x 4 = 40 bytes
```

`utf8mb4` is the default in MySQL 8. English letters take 1 byte, most Indian-language letters take 3 bytes, and emoji take 4 bytes.

### 2.5 Binary Types

**Simple meaning:** these store raw bytes, not text. The size is the **number of bytes**. Use them for **images, PDFs and documents**.

- Fixed or variable bytes: `BINARY`, `VARBINARY`.
- Large objects: `TINYBLOB`, `BLOB`, `MEDIUMBLOB`, `LONGBLOB`. A `BLOB` is like `TEXT`, but for binary data.

### 2.6 Miscellaneous Types: `ENUM` and `SET`

- **`ENUM`**: the column can hold **exactly one** value from a fixed list.
- **`SET`**: the column can hold **zero or more** values from a fixed list.

```sql
CREATE TABLE t5(size ENUM('S','M','L'), hobbies SET('read','game','music'));
```

**What it does:** `size` accepts one of S, M or L. `hobbies` accepts any combination of the three words.

**Expected output:**

```
Query OK, 0 rows affected (0.00 sec)
```

```sql
INSERT INTO t5 VALUES ('M', 'read,music');
```

**What it does:** `M` is in the list. `read,music` is a valid combination (comma-separated, no spaces).

**Expected output:**

```
Query OK, 1 row affected (0.00 sec)
```

```sql
INSERT INTO t5 VALUES ('XL', 'read');
```

**What it does:** `XL` is not in the `ENUM` list, so the row is refused.

**Expected output:**

```
ERROR 1265 (01000): Data truncated for column 'size' at row 1
```

```sql
SELECT * FROM t5;
```

**What it does:** Only the valid row exists.

**Expected output:**

```
+------+------------+
| size | hobbies    |
+------+------------+
| M    | read,music |
+------+------------+
1 row in set (0.00 sec)
```

---

## 3. CHAR vs VARCHAR vs TEXT

**Simple meaning:** all three store text, but they store it differently inside the table file.

| Point | `CHAR(n)` | `VARCHAR(n)` | `TEXT` |
|---|---|---|---|
| Storage | **Fixed**, inline (inside the row) | **Variable**, inline | **Variable**, **external** (outside the row, the row keeps a pointer) |
| If data is smaller than `n` | The rest of the space is **unused (wasted)** | Only the needed space is used | Only the needed space is used |
| What is stored | The characters | **Length + characters** | A pointer to the characters |
| Speed | **Very fast** | Slower than `CHAR` | **Very slow** |
| Indexing | Good | Good | **Not ideal** |

**Diagram: how one row is stored.** Table `test(c1 CHAR(10), c2 VARCHAR(10), c3 TEXT(10))` with the value `ABCD` stored in every column:

```
 Inside the row (inline storage)                                             Outside the row
 ┌───────────────────────────────┬─────────────────────┬─────────────┐
 │ c1  CHAR(10)                  │ c2  VARCHAR(10)     │ c3  TEXT    │
 ├───────────────────────────────┼─────────────────────┼─────────────┤
 │ A  B  C  D  _  _  _  _  _  _  │ 4 | A  B  C  D      │ pointer     │ ───►  ┌────────────┐
 └───────────────────────────────┴─────────────────────┴─────────────┘       │ A  B  C  D │
   10 slots always reserved      length + characters                         └────────────┘
   (6 slots unused)              (5 slots used)                              external storage
```

- `c1` (`CHAR`) always reserves all 10 slots. The unused slots are wasted, but access is very fast because the size is fixed.
- `c2` (`VARCHAR`) keeps the length (4) and the 4 characters. It uses less space but is slightly slower than `CHAR`.
- `c3` (`TEXT`) keeps only a pointer inside the row. The characters live in external storage, so access is slow.
- `TEXT(10)` is converted by MySQL to **`TINYTEXT`** (up to 255 characters), the smallest `TEXT` type that can hold 10 characters.

- `c1` always reserves 10 characters.
- `c2` keeps the length (4) and the 4 characters.
- `c3` keeps only a pointer. The characters live in external storage.
- `TEXT(10)` is converted by MySQL to **`TINYTEXT`** (up to 255 characters), the smallest TEXT type that can hold 10 characters.

**Example:**

```sql
CREATE TABLE temp(c1 CHAR(4), c2 VARCHAR(4), c3 TEXT(4));
```

**What it does:** Creates the three kinds of text columns, each with size 4.

**Expected output:**

```
Query OK, 0 rows affected (0.00 sec)
```

```sql
DESC temp;
```

**What it does:** `DESC` is short for `DESCRIBE`. It shows the column names and types. Notice `TEXT(4)` became `tinytext`.

**Expected output:**

```
+-------+------------+------+-----+---------+-------+
| Field | Type       | Null | Key | Default | Extra |
+-------+------------+------+-----+---------+-------+
| c1    | char(4)    | YES  |     | NULL    |       |
| c2    | varchar(4) | YES  |     | NULL    |       |
| c3    | tinytext   | YES  |     | NULL    |       |
+-------+------------+------+-----+---------+-------+
3 rows in set (0.00 sec)
```

```sql
INSERT INTO temp VALUES ('abcd', 'abcd', 'abcdef');
```

**What it does:** `c3` accepts 6 characters because a `TINYTEXT` holds up to 255. `c1` and `c2` get exactly 4 characters, which fits.

**Expected output:**

```
Query OK, 1 row affected (0.00 sec)
```

**Example with errors:**

```sql
CREATE TABLE test(c1 CHAR(10), c2 VARCHAR(10), c3 TEXT(10));
```

**What it does:** Same three column types, size 10.

**Expected output:**

```
Query OK, 0 rows affected (0.00 sec)
```

```sql
INSERT INTO test VALUES ('ABCD', 'ABCD', 'ABCD');
```

**What it does:** Short values fit in all three columns.

**Expected output:**

```
Query OK, 1 row affected (0.00 sec)
```

```sql
INSERT INTO test VALUES ('abcdefghijk', 'abcdefghijk', 'abcdefghijk');
```

**What it does:** The value has 11 characters. `c1` is `CHAR(10)`, so it is too long.

**Expected output:**

```
ERROR 1406 (22001): Data too long for column 'c1' at row 1
```

```sql
INSERT INTO test VALUES ('abcdefghij', 'abcdefghijk', 'abcdefghijk');
```

**What it does:** `c1` now fits (10 characters) but `c2` (`VARCHAR(10)`) gets 11 characters.

**Expected output:**

```
ERROR 1406 (22001): Data too long for column 'c2' at row 1
```

```sql
INSERT INTO test VALUES ('abcdefghij', 'abcdefghij', 'abcdefghijk');
```

**What it does:** `c1` and `c2` fit. `c3` is a `TINYTEXT` and accepts up to 255 characters, so no error.

**Expected output:**

```
Query OK, 1 row affected (0.00 sec)
```

```sql
SELECT * FROM test;
```

**What it does:** Two valid rows were stored.

**Expected output:**

```
+------------+------------+-------------+
| c1         | c2         | c3          |
+------------+------------+-------------+
| ABCD       | ABCD       | ABCD        |
| abcdefghij | abcdefghij | abcdefghijk |
+------------+------------+-------------+
2 rows in set (0.00 sec)
```

```sql
DESCRIBE test;
```

**What it does:** `c3` is shown as `tinytext`.

**Expected output:**

```
+-------+-------------+------+-----+---------+-------+
| Field | Type        | Null | Key | Default | Extra |
+-------+-------------+------+-----+---------+-------+
| c1    | char(10)    | YES  |     | NULL    |       |
| c2    | varchar(10) | YES  |     | NULL    |       |
| c3    | tinytext    | YES  |     | NULL    |       |
+-------+-------------+------+-----+---------+-------+
3 rows in set (0.00 sec)
```

---

## 4. DDL – CREATE TABLE

**Simple meaning:** `CREATE TABLE` builds a new, empty table. You give the table name, and for each column its name and data type. Optionally you add constraints (rules) for a column.

**Syntax:**

```sql
CREATE TABLE tablename(col1 COL-TYPE, col2 COL-TYPE, ...);
CREATE TABLE tablename(col1 COL-TYPE constraint, col2 COL-TYPE constraint, ...);
```

We create the `students` table that the next sections use:

```sql
CREATE TABLE students(id INT, name CHAR(20), marks DOUBLE);
```

**What it does:** A table with a whole number, a name of up to 20 characters, and a decimal number for marks.

**Expected output:**

```
Query OK, 0 rows affected (0.00 sec)
```

```sql
INSERT INTO students VALUES (1, 'Nitin', 98.00), (2, 'Sarang', 99.00), (3, 'Nilesh', 77.00), (4, 'Sandeep', 88.00), (5, 'Amit', 90.00);
```

**What it does:** Adds the five students from Day 1.

**Expected output:**

```
Query OK, 5 rows affected (0.00 sec)
Records: 5  Duplicates: 0  Warnings: 0
```

```sql
DESCRIBE students;
```

**What it does:** Shows the table structure.

**Expected output:**

```
+-------+----------+------+-----+---------+-------+
| Field | Type     | Null | Key | Default | Extra |
+-------+----------+------+-----+---------+-------+
| id    | int      | YES  |     | NULL    |       |
| name  | char(20) | YES  |     | NULL    |       |
| marks | double   | YES  |     | NULL    |       |
+-------+----------+------+-----+---------+-------+
3 rows in set (0.00 sec)
```

---

## 5. DML – INSERT

**Simple meaning:** `INSERT` adds a new row to a table.

**Syntax:**

```sql
INSERT INTO tablename VALUES (v1, v2, v3, ...);
INSERT INTO tablename(col1, col2) VALUES (v1, v2);
```

**Rules:**

- **Strings and Date/Time values** must be inside **single quotes**.
- **Other values** (numbers) are written **without quotes**.
- Without a column list, the **order of the values must be the same as the column order** used when the table was created.

### 5.1 Insert a full row

```sql
INSERT INTO students VALUES (6, 'yogesh', 90);
```

**What it does:** Values are in the same order as the columns: id, name, marks.

**Expected output:**

```
Query OK, 1 row affected (0.00 sec)
```

### 5.2 Wrong order of values

```sql
INSERT INTO students VALUES (90, 7, 'digvijay');
```

**What it does:** The values are in the wrong order. MySQL tries `90` for `id` (fine), `7` for `name` (a number can be turned into text, fine), but `'digvijay'` for `marks` (a number column). Text cannot become a number, so the row is refused.

**Expected output:**

```
ERROR 1366 (HY000): Incorrect double value: 'digvijay' for column 'marks' at row 1
```

(The exact wording of this message differs between MySQL versions.)

### 5.3 Give the column names to change the order

```sql
INSERT INTO students(marks, id, name) VALUES (90, 7, 'digvijay');
```

**What it does:** When you list the columns, the values must follow **the listed order**, so the order of values no longer has to match the table.

**Expected output:**

```
Query OK, 1 row affected (0.00 sec)
```

```sql
SELECT * FROM students;
```

**What it does:** Shows all rows so far.

**Expected output:**

```
+----+----------+-------+
| id | name     | marks |
+----+----------+-------+
|  1 | Nitin    |    98 |
|  2 | Sarang   |    99 |
|  3 | Nilesh   |    77 |
|  4 | Sandeep  |    88 |
|  5 | Amit     |    90 |
|  6 | yogesh   |    90 |
|  7 | digvijay |    90 |
+----+----------+-------+
7 rows in set (0.00 sec)
```

### 5.4 Insert only some columns

```sql
INSERT INTO students(id, name) VALUES (8, 'pooja');
```

**What it does:** `marks` is not given, so MySQL stores `NULL` (no value) in it.

**Expected output:**

```
Query OK, 1 row affected (0.00 sec)
```

### 5.5 Insert many rows in one statement

```sql
INSERT INTO students(id, name) VALUES (9, 'sameer'), (10, 'shekhar'), (11, 'rahul');
```

**What it does:** Separate each row with a comma. This is faster than three separate statements.

**Expected output:**

```
Query OK, 3 rows affected (0.00 sec)
Records: 3  Duplicates: 0  Warnings: 0
```

### 5.6 Insert `NULL` explicitly

```sql
INSERT INTO students(id, name, marks) VALUES (12, NULL, NULL);
```

**What it does:** You can write `NULL` (without quotes) to say "no value".

**Expected output:**

```
Query OK, 1 row affected (0.00 sec)
```

```sql
SELECT * FROM students;
```

**What it does:** The final table has 12 rows.

**Expected output:**

```
+----+----------+-------+
| id | name     | marks |
+----+----------+-------+
|  1 | Nitin    |    98 |
|  2 | Sarang   |    99 |
|  3 | Nilesh   |    77 |
|  4 | Sandeep  |    88 |
|  5 | Amit     |    90 |
|  6 | yogesh   |    90 |
|  7 | digvijay |    90 |
|  8 | pooja    |  NULL |
|  9 | sameer   |  NULL |
| 10 | shekhar  |  NULL |
| 11 | rahul    |  NULL |
| 12 | NULL     |  NULL |
+----+----------+-------+
12 rows in set (0.00 sec)
```

---

## 6. INSERT with SELECT (Copy Rows Between Tables)

**Simple meaning:** instead of typing values, you can take rows **from one table** with `SELECT` and insert them **into another table**.

**Syntax:**

```sql
INSERT INTO newtablename SELECT * FROM oldtablename;
INSERT INTO newtablename(c1, c2) SELECT c1, c2 FROM oldtablename;
```

- **First form:** the **count and order of columns** in the new table must be the same as in the old table.
- **Second form:** only columns `c1` and `c2` of the old table are copied into columns `c1` and `c2` of the new table.

**Diagram: `INSERT INTO newstudents(roll, name) SELECT id, name FROM students;`**

```mermaid
flowchart LR
    subgraph OLD["students (12 rows)"]
        A1["id"]
        A2["name"]
        A3["marks"]
    end
    subgraph NEW["newstudents"]
        B1["roll"]
        B2["name"]
    end
    A1 -->|copied| B1
    A2 -->|copied| B2
    A3 -.->|not selected, so not copied| X(("-"))
```

```sql
CREATE TABLE newstudents(roll INT, name CHAR(20));
```

**What it does:** A new table with different column names.

**Expected output:**

```
Query OK, 0 rows affected (0.00 sec)
```

```sql
INSERT INTO newstudents(roll, name) SELECT id, name FROM students;
```

**What it does:** Reads `id` and `name` of every student and stores them in `roll` and `name` of `newstudents`. `marks` is not copied.

**Expected output:**

```
Query OK, 12 rows affected (0.00 sec)
Records: 12  Duplicates: 0  Warnings: 0
```

```sql
SELECT * FROM newstudents;
```

**What it does:** Shows the copied rows.

**Expected output:**

```
+------+----------+
| roll | name     |
+------+----------+
|    1 | Nitin    |
|    2 | Sarang   |
|    3 | Nilesh   |
|    4 | Sandeep  |
|    5 | Amit     |
|    6 | yogesh   |
|    7 | digvijay |
|    8 | pooja    |
|    9 | sameer   |
|   10 | shekhar  |
|   11 | rahul    |
|   12 | NULL     |
+------+----------+
12 rows in set (0.00 sec)
```

---

## 7. DQL – SELECT Basics

**Simple meaning:** `SELECT` reads data from a table and shows it. It **never changes** the data (no insert, update or delete).

### 7.1 How SELECT Works

```mermaid
sequenceDiagram
    participant C as Client (mysql)
    participant S as Server (mysqld)
    participant D as Disk (table files)
    C->>S: 1. SELECT query (SQL)
    S->>D: 2. read the required rows
    D-->>S: rows
    Note over S: builds the result set in memory
    S-->>C: 3. result set
    Note over C: 4. shows the rows as a table
    Note over D: rows are only read, never inserted, updated or deleted
```

1. The client sends the `SELECT` query to the server.
2. The server reads the needed records from the disk and builds a result table in memory.
3. The server sends the result back.
4. The client shows it on the screen.

The data on the disk is **not changed**.

### 7.2 Select All Columns

`SELECT * FROM table;` shows **all columns** in the **fixed order** in which the columns were added when the table was created. The `*` means "all columns".

```sql
SELECT * FROM books;
```

**What it does:** Shows every column of every book.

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

### 7.3 Select Specific Columns (in any order)

`SELECT c1, c2, c3 FROM table;` shows only the columns you name, in the **order you write them**.

```sql
SELECT id, subject, price, author, name FROM books;
```

**What it does:** Only five columns, and in a different order than the table.

**Expected output:**

```
+------+-------------------+---------+-------------------+---------------------------------+
| id   | subject           | price   | author            | name                            |
+------+-------------------+---------+-------------------+---------------------------------+
| 1001 | C Programming     | 123.456 | Yashwant Kanetkar | Exploring C                     |
| 1002 | C Programming     | 371.019 | Yashwant Kanetkar | Pointers in C                   |
| 1003 | C Programming     | 334.215 |   E Balaguruswami | ANSI C Programming              |
| 1004 | C Programming     | 140.121 |    Dennis Ritchie | ANSI C Programming              |
| 2001 | C++ Programming   | 417.764 |   Herbert Schildt | C++ Complete Reference          |
| 2002 | C++ Programming   | 620.665 |   Stanley Lippman | C++ Primer                      |
| 2003 | C++ Programming   | 987.213 | Bjarne Stroustrup | C++ Programming Language        |
| 3001 | Java Programming  | 525.121 |   Herbert Schildt | Java Complete Reference         |
| 3002 | Java Programming  | 575.651 |     Cay Horstmann | Core Java Volume I              |
| 3003 | Java Programming  | 458.238 |     James Gosling | Java Programming Language       |
| 4001 | Operating Systems | 567.391 |      Peter Galvin | Operating System Concepts       |
| 4002 | Operating Systems | 421.938 |     Mauris J Bach | Design of UNIX Operating System |
| 4003 | Operating Systems | 352.822 |     Uresh Vahalia | UNIX Internals                  |
+------+-------------------+---------+-------------------+---------------------------------+
13 rows in set (0.00 sec)
```

```sql
SELECT id, name, price FROM books;
```

**What it does:** Only the id, name and price of each book.

**Expected output:**

```
+------+---------------------------------+---------+
| id   | name                            | price   |
+------+---------------------------------+---------+
| 1001 | Exploring C                     | 123.456 |
| 1002 | Pointers in C                   | 371.019 |
| 1003 | ANSI C Programming              | 334.215 |
| 1004 | ANSI C Programming              | 140.121 |
| 2001 | C++ Complete Reference          | 417.764 |
| 2002 | C++ Primer                      | 620.665 |
| 2003 | C++ Programming Language        | 987.213 |
| 3001 | Java Complete Reference         | 525.121 |
| 3002 | Core Java Volume I              | 575.651 |
| 3003 | Java Programming Language       | 458.238 |
| 4001 | Operating System Concepts       | 567.391 |
| 4002 | Design of UNIX Operating System | 421.938 |
| 4003 | UNIX Internals                  | 352.822 |
+------+---------------------------------+---------+
13 rows in set (0.00 sec)
```

```sql
SELECT * FROM emp;
```

**What it does:** All columns of the 14 employees.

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
-- fetch emp id, name and sal from emp table.
SELECT empno, ename, sal FROM emp;
```

**What it does:** Only three columns of `emp`. A line starting with `--` is a comment and is ignored.

**Expected output:**

```
+-------+--------+---------+
| empno | ename  | sal     |
+-------+--------+---------+
|  7369 | SMITH  |  800.00 |
|  7499 | ALLEN  | 1600.00 |
|  7521 | WARD   | 1250.00 |
|  7566 | JONES  | 2975.00 |
|  7654 | MARTIN | 1250.00 |
|  7698 | BLAKE  | 2850.00 |
|  7782 | CLARK  | 2450.00 |
|  7788 | SCOTT  | 3000.00 |
|  7839 | KING   | 5000.00 |
|  7844 | TURNER | 1500.00 |
|  7876 | ADAMS  | 1100.00 |
|  7900 | JAMES  |  950.00 |
|  7902 | FORD   | 3000.00 |
|  7934 | MILLER | 1300.00 |
+-------+--------+---------+
14 rows in set (0.00 sec)
```

### 7.4 Column Alias (`AS`)

**Simple meaning:** an alias gives a **temporary, friendlier name** to a column in the output. The real column name in the table does not change.

- Use the keyword **`AS`**. The `AS` keyword is **optional**.
- If the alias contains a **space or special characters**, it must be **quoted** (single quotes or back-quotes).
- If the alias has no space or special characters, the quotes are optional.

```sql
SELECT empno AS 'emp id', ename AS 'emp name', sal AS 'salary' FROM emp;
```

**What it does:** Renames the three output columns. The first two aliases contain a space, so they are quoted.

**Expected output:**

```
+--------+----------+---------+
| emp id | emp name | salary  |
+--------+----------+---------+
|   7369 | SMITH    |  800.00 |
|   7499 | ALLEN    | 1600.00 |
|   7521 | WARD     | 1250.00 |
|   7566 | JONES    | 2975.00 |
|   7654 | MARTIN   | 1250.00 |
|   7698 | BLAKE    | 2850.00 |
|   7782 | CLARK    | 2450.00 |
|   7788 | SCOTT    | 3000.00 |
|   7839 | KING     | 5000.00 |
|   7844 | TURNER   | 1500.00 |
|   7876 | ADAMS    | 1100.00 |
|   7900 | JAMES    |  950.00 |
|   7902 | FORD     | 3000.00 |
|   7934 | MILLER   | 1300.00 |
+--------+----------+---------+
14 rows in set (0.00 sec)
```

```sql
SELECT empno 'emp id', ename 'emp name', sal salary FROM emp;
```

**What it does:** The same query without `AS`. The output is identical. `salary` needs no quotes because it has no space.

**Expected output:**

```
+--------+----------+---------+
| emp id | emp name | salary  |
+--------+----------+---------+
|   7369 | SMITH    |  800.00 |
|   7499 | ALLEN    | 1600.00 |
|   7521 | WARD     | 1250.00 |
|   7566 | JONES    | 2975.00 |
|   7654 | MARTIN   | 1250.00 |
|   7698 | BLAKE    | 2850.00 |
|   7782 | CLARK    | 2450.00 |
|   7788 | SCOTT    | 3000.00 |
|   7839 | KING     | 5000.00 |
|   7844 | TURNER   | 1500.00 |
|   7876 | ADAMS    | 1100.00 |
|   7900 | JAMES    |  950.00 |
|   7902 | FORD     | 3000.00 |
|   7934 | MILLER   | 1300.00 |
+--------+----------+---------+
14 rows in set (0.00 sec)
```

### 7.5 Computed Columns

**Simple meaning:** a computed column is a **new column calculated** from other columns using an expression (`+ - * /`). It is created only in the output and is not stored in the table.

**Example:** print the book id, name, price and **GST (5% of price)**.

```sql
SELECT id, name, price, price * 0.05 FROM books;
```

**What it does:** Multiplies each price by 0.05. The new column has no name of its own, so the expression becomes its heading.

**Expected output:**

```
+------+---------------------------------+---------+--------------------+
| id   | name                            | price   | price * 0.05       |
+------+---------------------------------+---------+--------------------+
| 1001 | Exploring C                     | 123.456 |  6.172800064086914 |
| 1002 | Pointers in C                   | 371.019 | 18.550950622558595 |
| 1003 | ANSI C Programming              | 334.215 |  16.71074981689453 |
| 1004 | ANSI C Programming              | 140.121 |  7.006050109863281 |
| 2001 | C++ Complete Reference          | 417.764 |  20.88820037841797 |
| 2002 | C++ Primer                      | 620.665 | 31.033248901367188 |
| 2003 | C++ Programming Language        | 987.213 | 49.360650634765626 |
| 3001 | Java Complete Reference         | 525.121 | 26.256048583984377 |
| 3002 | Core Java Volume I              | 575.651 | 28.782550048828128 |
| 3003 | Java Programming Language       | 458.238 | 22.911900329589844 |
| 4001 | Operating System Concepts       | 567.391 | 28.369549560546876 |
| 4002 | Design of UNIX Operating System | 421.938 | 21.096899414062502 |
| 4003 | UNIX Internals                  | 352.822 | 17.641099548339845 |
+------+---------------------------------+---------+--------------------+
13 rows in set (0.00 sec)
```

**Note:** `price` is a `FLOAT` (approximate), so the result of the multiplication can show extra tiny digits at the end. The last digits may differ slightly between machines. To get a clean value, use `ROUND()` (see below).

```sql
SELECT id, name, price, price * 0.05 gst FROM books;
```

**What it does:** The same, but the computed column is named `gst` using an alias.

**Expected output:**

```
+------+---------------------------------+---------+--------------------+
| id   | name                            | price   | gst                |
+------+---------------------------------+---------+--------------------+
| 1001 | Exploring C                     | 123.456 |  6.172800064086914 |
| 1002 | Pointers in C                   | 371.019 | 18.550950622558595 |
| 1003 | ANSI C Programming              | 334.215 |  16.71074981689453 |
| 1004 | ANSI C Programming              | 140.121 |  7.006050109863281 |
| 2001 | C++ Complete Reference          | 417.764 |  20.88820037841797 |
| 2002 | C++ Primer                      | 620.665 | 31.033248901367188 |
| 2003 | C++ Programming Language        | 987.213 | 49.360650634765626 |
| 3001 | Java Complete Reference         | 525.121 | 26.256048583984377 |
| 3002 | Core Java Volume I              | 575.651 | 28.782550048828128 |
| 3003 | Java Programming Language       | 458.238 | 22.911900329589844 |
| 4001 | Operating System Concepts       | 567.391 | 28.369549560546876 |
| 4002 | Design of UNIX Operating System | 421.938 | 21.096899414062502 |
| 4003 | UNIX Internals                  | 352.822 | 17.641099548339845 |
+------+---------------------------------+---------+--------------------+
13 rows in set (0.00 sec)
```

```sql
SELECT id, name, price, price * 0.05 gst, price + price * 0.05 total FROM books;
```

**What it does:** Adds a second computed column: total = price + gst.

**Expected output:**

```
+------+---------------------------------+---------+--------------------+--------------------+
| id   | name                            | price   | gst                | total              |
+------+---------------------------------+---------+--------------------+--------------------+
| 1001 | Exploring C                     | 123.456 |  6.172800064086914 |  129.6288013458252 |
| 1002 | Pointers in C                   | 371.019 | 18.550950622558595 |  389.5699630737305 |
| 1003 | ANSI C Programming              | 334.215 |  16.71074981689453 | 350.92574615478514 |
| 1004 | ANSI C Programming              | 140.121 |  7.006050109863281 |  147.1270523071289 |
| 2001 | C++ Complete Reference          | 417.764 |  20.88820037841797 | 438.65220794677737 |
| 2002 | C++ Primer                      | 620.665 | 31.033248901367188 |  651.6982269287109 |
| 2003 | C++ Programming Language        | 987.213 | 49.360650634765626 |  1036.573663330078 |
| 3001 | Java Complete Reference         | 525.121 | 26.256048583984377 |  551.3770202636719 |
| 3002 | Core Java Volume I              | 575.651 | 28.782550048828128 |  604.4335510253907 |
| 3003 | Java Programming Language       | 458.238 | 22.911900329589844 | 481.14990692138673 |
| 4001 | Operating System Concepts       | 567.391 | 28.369549560546876 |  595.7605407714843 |
| 4002 | Design of UNIX Operating System | 421.938 | 21.096899414062502 |  443.0348876953125 |
| 4003 | UNIX Internals                  | 352.822 | 17.641099548339845 | 370.46309051513674 |
+------+---------------------------------+---------+--------------------+--------------------+
13 rows in set (0.00 sec)
```

```sql
SELECT id, name, price, ROUND(price * 0.05, 2) gst, ROUND(price + price * 0.05, 2) total FROM books;
```

**What it does:** `ROUND(value, 2)` rounds to 2 decimal places, which is the clean way to show money. **(Added point.)**

**Expected output:**

```
+------+---------------------------------+---------+-------+---------+
| id   | name                            | price   | gst   | total   |
+------+---------------------------------+---------+-------+---------+
| 1001 | Exploring C                     | 123.456 |  6.17 |  129.63 |
| 1002 | Pointers in C                   | 371.019 | 18.55 |  389.57 |
| 1003 | ANSI C Programming              | 334.215 | 16.71 |  350.93 |
| 1004 | ANSI C Programming              | 140.121 |  7.01 |  147.13 |
| 2001 | C++ Complete Reference          | 417.764 | 20.89 |  438.65 |
| 2002 | C++ Primer                      | 620.665 | 31.03 |  651.70 |
| 2003 | C++ Programming Language        | 987.213 | 49.36 | 1036.57 |
| 3001 | Java Complete Reference         | 525.121 | 26.26 |  551.38 |
| 3002 | Core Java Volume I              | 575.651 | 28.78 |  604.43 |
| 3003 | Java Programming Language       | 458.238 | 22.91 |  481.15 |
| 4001 | Operating System Concepts       | 567.391 | 28.37 |  595.76 |
| 4002 | Design of UNIX Operating System | 421.938 | 21.10 |  443.03 |
| 4003 | UNIX Internals                  | 352.822 | 17.64 |  370.46 |
+------+---------------------------------+---------+-------+---------+
13 rows in set (0.00 sec)
```

### 7.6 `CASE ... WHEN` (a Computed Column with Conditions)

**Simple meaning:** `CASE` works like **if / else if / else**. It checks conditions one by one and gives the value of the first condition that is true.

**Syntax:**

```sql
SELECT c1,
  CASE
    WHEN condition1 THEN value1
    WHEN condition2 THEN value2
    ...
    ELSE valuen
  END
FROM table;
```

- `CASE` goes **before `FROM`**, in the column list.
- It must end with **`END`**. Give it a name with `AS`.

**Diagram: how `CASE` decides the category of one employee** (conditions are checked from top to bottom, and the first true one wins):

```mermaid
flowchart TD
    A["Take the sal of one row"] --> B{"sal <= 1500 ?"}
    B -- yes --> P["category = Poor"]
    B -- no --> C{"sal > 1500 AND sal <= 2500 ?"}
    C -- yes --> M["category = Middle"]
    C -- no --> R["ELSE: category = Rich"]
```

MySQL repeats this for every row of the table.

**Example:** print `empno`, `ename`, `sal` and a category: `sal <= 1500` is **Poor**, above 1500 up to 2500 is **Middle**, above 2500 is **Rich**.

```sql
SELECT empno, ename, sal,
CASE
WHEN sal <= 1500 THEN 'Poor'
WHEN sal > 1500 AND sal <= 2500 THEN 'Middle'
ELSE 'Rich'
END AS category
FROM emp;
```

**What it does:** For each employee, MySQL checks the salary against the conditions in order and writes the matching word in the `category` column.

**Expected output:**

```
+-------+--------+---------+----------+
| empno | ename  | sal     | category |
+-------+--------+---------+----------+
|  7369 | SMITH  |  800.00 | Poor     |
|  7499 | ALLEN  | 1600.00 | Middle   |
|  7521 | WARD   | 1250.00 | Poor     |
|  7566 | JONES  | 2975.00 | Rich     |
|  7654 | MARTIN | 1250.00 | Poor     |
|  7698 | BLAKE  | 2850.00 | Rich     |
|  7782 | CLARK  | 2450.00 | Middle   |
|  7788 | SCOTT  | 3000.00 | Rich     |
|  7839 | KING   | 5000.00 | Rich     |
|  7844 | TURNER | 1500.00 | Poor     |
|  7876 | ADAMS  | 1100.00 | Poor     |
|  7900 | JAMES  |  950.00 | Poor     |
|  7902 | FORD   | 3000.00 | Rich     |
|  7934 | MILLER | 1300.00 | Poor     |
+-------+--------+---------+----------+
14 rows in set (0.00 sec)
```

**Example 2:** also print the department name using `deptno`: 10 = ACCOUNTS, 20 = RESEARCH, 30 = SALES, anything else = OPERATIONS.

```sql
SELECT empno, ename, sal,
CASE
WHEN sal <= 1500 THEN 'Poor'
WHEN sal > 1500 AND sal <= 2500 THEN 'Middle'
ELSE 'Rich'
END AS category,
deptno,
CASE
WHEN deptno = 10 THEN 'ACCOUNTS'
WHEN deptno = 20 THEN 'RESEARCH'
WHEN deptno = 30 THEN 'SALES'
ELSE 'OPERATIONS'
END AS dept
FROM emp;
```

**What it does:** Two `CASE` expressions in one query: one for the salary category and one that turns the department number into a department name.

**Expected output:**

```
+-------+--------+---------+----------+--------+----------+
| empno | ename  | sal     | category | deptno | dept     |
+-------+--------+---------+----------+--------+----------+
|  7369 | SMITH  |  800.00 | Poor     |     20 | RESEARCH |
|  7499 | ALLEN  | 1600.00 | Middle   |     30 | SALES    |
|  7521 | WARD   | 1250.00 | Poor     |     30 | SALES    |
|  7566 | JONES  | 2975.00 | Rich     |     20 | RESEARCH |
|  7654 | MARTIN | 1250.00 | Poor     |     30 | SALES    |
|  7698 | BLAKE  | 2850.00 | Rich     |     30 | SALES    |
|  7782 | CLARK  | 2450.00 | Middle   |     10 | ACCOUNTS |
|  7788 | SCOTT  | 3000.00 | Rich     |     20 | RESEARCH |
|  7839 | KING   | 5000.00 | Rich     |     10 | ACCOUNTS |
|  7844 | TURNER | 1500.00 | Poor     |     30 | SALES    |
|  7876 | ADAMS  | 1100.00 | Poor     |     20 | RESEARCH |
|  7900 | JAMES  |  950.00 | Poor     |     30 | SALES    |
|  7902 | FORD   | 3000.00 | Rich     |     20 | RESEARCH |
|  7934 | MILLER | 1300.00 | Poor     |     10 | ACCOUNTS |
+-------+--------+---------+----------+--------+----------+
14 rows in set (0.00 sec)
```

---

## Additional Important Points

### 1. Choosing a Data Type

| Need | Use | Why |
|---|---|---|
| Id, count, age | `INT` (or `TINYINT UNSIGNED` for age) | Smaller type, less space |
| Money, marks that must be exact | `DECIMAL(10,2)` | Exact, no rounding errors |
| Name, city | `VARCHAR(n)` | Uses only the space needed |
| Fixed code (like `Y`/`N`, country code `IN`) | `CHAR(n)` | Fixed size, fast |
| Long description, comment | `TEXT` | Large and variable |
| Date of birth, hire date | `DATE` | Allows date calculations |
| Photo, PDF | `BLOB` (or store the file path in a `VARCHAR`) | Binary data |
| Fixed choice such as size or status | `ENUM` | Rejects other values |

### 2. Strict Mode

When you insert a value that is too long or out of range, MySQL's **strict mode** (the default in MySQL 8) gives an **error** and refuses the row. In non-strict mode it silently cuts the value and gives only a warning, which can hide mistakes.

### 3. `NULL` vs 0 vs Empty String

- `NULL` = no value / unknown.
- `0` = the number zero. `''` = an empty text.
- In `emp`, `comm` is `NULL` for most employees, but TURNER has `0.00`. They are different.

### 4. `INSERT` Good Practice

- **Always list the column names** in `INSERT`. If someone later adds a column to the table, an `INSERT` without column names will break.
- Use multi-row `INSERT` for many rows. It is faster.

### 5. `DESC` Is Short for `DESCRIBE`

Both give the same output. `SHOW CREATE TABLE tablename;` shows the full statement used to create the table.

### 6. `SELECT` Without a Table

`SELECT 2 + 3;` and `SELECT NOW();` work without `FROM`. They are handy for testing an expression.

### 7. Common Mistakes

| Mistake | Result |
|---|---|
| Forgetting quotes on text: `VALUES (1, Nitin)` | Error: unknown column `Nitin` |
| Quoting numbers: `'98'` | Works (MySQL converts), but avoid it |
| Value order different from column order, no column list | Wrong data or an error |
| Alias with a space and no quotes | Syntax error |
| Forgetting `END` in `CASE` | Syntax error |
| Using `FLOAT` for money | Tiny rounding errors |

---

## Important Clarifications

| Topic | Clarification |
|---|---|
| Size of one character | Depends on the character set: `latin1` = 1 byte, `utf8mb4` (default in MySQL 8) = 1 to 4 bytes. EBCDIC is an old IBM mainframe encoding that uses a single byte per character. |
| `VARCHAR(1-65535)` | 65,535 bytes is the limit for the **whole row**, shared by all columns, and it counts bytes, not characters. With `utf8mb4` the largest single `VARCHAR` is about 16,383 characters. |
| `INT(4)`, `INT(2)` | The number in brackets is only a display width and has no effect on the range. It is deprecated from MySQL 8.0.17. `INT` is always 4 bytes. |
| `TEXT(n)` | MySQL converts it to the smallest `TEXT` type that can hold `n` characters (`TEXT(10)` becomes `TINYTEXT`). |
| Wrong value order in `INSERT` | `INSERT INTO students VALUES (90, 7, 'digvijay');` fails because `'digvijay'` goes into the number column `marks`. |

---

## Interview Questions

**1. What is the difference between `CHAR` and `VARCHAR`?**
`CHAR(n)` is fixed length and fast but wastes space. `VARCHAR(n)` stores only the characters given, plus the length.

**2. What is the difference between `VARCHAR` and `TEXT`?**
`VARCHAR` is stored inside the row. `TEXT` is stored outside the row with a pointer, so it is slower and not good for indexing.

**3. What is the difference between `FLOAT` and `DECIMAL`?**
`FLOAT` is approximate (can have small errors). `DECIMAL` is exact, so it is used for money.

**4. What does `DECIMAL(8,3)` mean?**
8 digits in total, with 3 after the decimal point (5 before it).

**5. What is the difference between signed and unsigned?**
Signed can hold negative numbers. Unsigned holds only zero and positive numbers, with double the maximum.

**6. What is the range of `TINYINT`?**
-128 to 127 signed, 0 to 255 unsigned.

**7. What is a computed column?**
A column calculated from an expression in the `SELECT`. It is not stored in the table.

**8. What is a column alias, and is `AS` needed?**
A temporary name in the output. `AS` is optional, but quotes are needed if the alias has a space.

**9. Can `SELECT` change data?**
No. `SELECT` only reads data.

**10. How do you copy rows from one table to another?**
`INSERT INTO newtable SELECT ... FROM oldtable;`

---

## Learning Outcomes

After Part 1 you can:

- Name the six groups of MySQL data types and choose a suitable type.
- Explain signed and unsigned integers and the meaning of `DECIMAL(m,n)`.
- Explain the difference between `CHAR`, `VARCHAR` and `TEXT`, and why `TEXT(10)` becomes `TINYTEXT`.
- Create a table with `CREATE TABLE`.
- Insert one row, some columns, many rows and `NULL` values with `INSERT`.
- Copy rows between tables with `INSERT ... SELECT`.
- Explain how `SELECT` works between the client and the server.
- Select all columns, chosen columns, aliases and computed columns, and write a `CASE` expression.

---

## Repository Contents

```
Day2/
 ├── README.md          – this file
 ├── day02.md           – notes: data types, CREATE TABLE
 ├── day03.md           – notes: INSERT, INSERT ... SELECT
 ├── day04.md           – notes: SELECT, alias, computed columns, CASE
 └── classwork-db.sql   – books, dept, emp, bonus, salgrade, dummy tables
```
