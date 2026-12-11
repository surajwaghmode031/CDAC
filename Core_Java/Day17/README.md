# Day 17 – Core Java (File Handling and Serialization)

## Topics Covered

1. File (I/O) Stream vs Functional Stream
2. File Handling and the `java.io` Package
3. Types of Streams
4. Character Data Streams (classes, constructors, methods)
5. Binary Data Streams (classes, constructors, methods)
6. Buffering Streams and Conversion (Filtering) Streams
7. `java.io.File` Class (validations)
8. Chain of I/O Streams with Code
9. Why `PrintWriter` and not `BufferedWriter`
10. `DataOutputStream` and `DataInputStream`
11. Serialization and Deserialization
12. Interview Questions

---

## 1. File (I/O) Stream vs Functional Stream

The two have **no relation** apart from the word "stream".

| Feature | File / I/O Stream (`java.io`) | Functional Stream (`java.util.stream`) |
|---|---|---|
| Purpose | **Transfer data** between a Java program and a device (file, console, socket, memory) | **Process data** (filter, transform, aggregate) |
| Package | `java.io` | `java.util.stream` |
| Introduced | Java 1.0 | Java 8 |
| Data unit | Byte or character | Objects (elements) |
| Direction | Input or output | No direction; it is a pipeline |
| Source / destination | File, keyboard, network, memory, pipe | Collection, array, `lines()`, `Stream.of()`, `generate()` |
| Exceptions | `IOException` (checked) | Usually none |
| Closing | Must be closed (`try-with-resources`) | Normally not needed (except streams over files/IO such as `Files.lines()`) |
| Reusable | A stream stays open until closed | Can be consumed **once** |
| Example | `FileReader`, `FileOutputStream` | `list.stream().filter(...).map(...)` |

---

## 2. File Handling and the `java.io` Package

**File handling** means reading data from and writing data to **files** (permanent storage) so that data survives after the program ends.

A Java application can exchange data with many types of devices. The `java.io` API supports all of them:

```
                        +----------------------------+
                        | Console I/O                |   read and write on the console device
                        | System.in, System.out      |
                        +-------------+--------------+
                                      ^
 Server side streams                  |                    File streams
 (servlet based / JSP based) <--- Java Application ---> (character oriented or binary)
                                /     |      \
                               /      |       \
                  Socket based    Memory based   Piped streams
                  streams         streams        (pipe between concurrent threads)
```

### What is a Stream?

A **stream** is a **data transfer medium** between the Java application and a data source, or between the Java application and a data sink.

```
Java application  <-----  input stream  -----  Data source (node stream)

Java application  -----  output stream  ----->  Data sink (node stream)
```

- **Input stream:** reads data **from** a source into the program.
- **Output stream:** writes data **from** the program to a destination (sink).
- To **store** data, use an output stream to a file. To **send** data to another machine, use an output stream to a socket.

### Important Points

- All classes are in the `java.io` package.
- Any read/write error throws `java.io.IOException`, which is a **checked exception**. You must handle it or declare it with `throws`.
- All I/O stream classes implement `AutoCloseable`, so they can be used in **try-with-resources** and are closed automatically.
- `System.in` (`InputStream`), `System.out` and `System.err` (`PrintStream`) are the standard console streams.

```java
try (Scanner sc = new Scanner(System.in);
     BufferedReader br = new BufferedReader(new FileReader(sc.nextLine()))) {
    // use the streams
} catch (Exception e) {            // streams are closed automatically before the catch block runs
    e.printStackTrace();
}
```

`try-with-resources` closes the resources in **reverse order** of creation, even when an exception occurs. Closing the outermost stream (the wrapper) also closes the stream inside it.

---

## 3. Types of Streams

Streams can be classified in three ways.

### a. By direction

| Input stream | Output stream |
|---|---|
| Reads data into the program (`InputStream`, `Reader`) | Writes data out of the program (`OutputStream`, `Writer`) |

### b. By data transfer unit

| Binary data stream | Character data stream |
|---|---|
| Transfers **bytes** (8 bits) | Transfers **characters** (16 bits, Unicode) |
| Abstract classes: `InputStream`, `OutputStream` | Abstract classes: `Reader`, `Writer` |
| For images, audio, video, PDF, serialized objects, any file | For **text** files |

### c. By function (what the stream does)

```
                       Streams
                          |
     +--------------------+----------------------+
     |                    |                      |
Node streams        Buffering streams     Conversion / Filtering streams
(device handling)   (processing)          (processing)
```

**1. Node streams (device handling streams)**

A node stream acts as the **direct bridge between your program and a physical device**. It is required to connect to the device. It acts as a **device handler**.

| Device | Node stream classes | Description |
|---|---|---|
| Disk storage | `FileInputStream`, `FileOutputStream`, `FileReader`, `FileWriter` | Interact directly with the operating system's file system to read and write |
| Memory | `ByteArrayInputStream`, `ByteArrayOutputStream`, `CharArrayReader`, `CharArrayWriter`, `StringReader`, `StringWriter` | Treat a block of RAM (a byte array, char array or String) as a **virtual storage device** |
| Network interface | `socket.getInputStream()`, `socket.getOutputStream()` | The underlying stream directly handles the network interface card (NIC) to send and receive raw bytes over a network |
| Pipe | `PipedInputStream`, `PipedOutputStream`, `PipedReader`, `PipedWriter` | A **pipe** is a pair of connected node streams that allows two different threads within the same Java program to pass data directly |

**2. Buffering streams**

A buffering stream is a type of **filter (processing) stream** that **wraps a node stream** and stores data temporarily in an **internal memory array (a buffer)**.

*Why?* Reading and writing one byte or one character at a time directly to a device (using only a node stream) is expensive, because it makes an **operating system call for every single unit**. A buffer reads or writes a **block** of data in one call.

For a very small file, buffering is not required.

| | Input (reading) | Output (writing) |
|---|---|---|
| **Byte** | `BufferedInputStream` | `BufferedOutputStream` |
| **Char** | `BufferedReader` | `BufferedWriter` |

**3. Conversion / Filtering streams**

These streams **convert** data from one form to another. They wrap another stream and cannot connect to a device by themselves.

| Stream | Converts |
|---|---|
| `InputStreamReader` | Raw **byte** stream to **character** stream (bytes to chars) |
| `OutputStreamWriter` | **Character** stream to **byte** stream (chars to bytes) |
| `DataInputStream` / `DataOutputStream` | Primitive types and `String` to / from **binary** |
| `ObjectInputStream` / `ObjectOutputStream` | **Objects** (object graphs) to / from **binary** (serialization) |
| `PrintWriter` / `PrintStream` | Formatted text output (`print`, `println`, `printf`) |

> The notes write `OutputStreamReader` for the second class. The correct name is **`OutputStreamWriter`**.

---

## 4. Character Data Streams

Data transfer unit is **char**. Abstract base classes: `java.io.Reader` and `java.io.Writer`. Used for **text** files.

| Device / role | Char Input Stream | Char Output Stream |
|---|---|---|
| File | `FileReader` | `FileWriter` |
| Pipe | `PipedReader` | `PipedWriter` |
| Buffer | `BufferedReader` | `BufferedWriter`, `PrintWriter` |
| Memory | `CharArrayReader`, `StringReader` | `CharArrayWriter`, `StringWriter` |
| Byte to char conversion | `InputStreamReader` | `OutputStreamWriter` |

### a. Constructors

| Class | Constructors |
|---|---|
| `FileReader` | `FileReader(String fileName) throws FileNotFoundException`, `FileReader(File file)` |
| `FileWriter` | `FileWriter(String fileName) throws IOException` (**overwrites** existing data), `FileWriter(String fileName, boolean append) throws IOException` (**appends** when `true`) |
| `BufferedReader` | `BufferedReader(Reader r)`, `BufferedReader(Reader r, int size)`. It reads char data from **any** device, because the argument is a `Reader` (for example a `FileReader`) |
| `BufferedWriter` | `BufferedWriter(Writer w)`, `BufferedWriter(Writer w, int size)` |
| `PrintWriter` | `PrintWriter(Writer w)`, `PrintWriter(Writer w, boolean autoFlush)`, `PrintWriter(OutputStream o)`, `PrintWriter(OutputStream o, boolean autoFlush)`, `PrintWriter(String fileName)`, `PrintWriter(File file)` |
| `InputStreamReader` | `InputStreamReader(InputStream in)`, `InputStreamReader(InputStream in, Charset cs)` |
| `OutputStreamWriter` | `OutputStreamWriter(OutputStream out)`, `OutputStreamWriter(OutputStream out, Charset cs)` |

### b. Important methods

**`Reader` / `BufferedReader`**

| Method | Description |
|---|---|
| `int read()` | Reads one character (as an int). Returns -1 at the end of the file |
| `int read(char[] cbuf)` | Reads characters into an array |
| `String readLine()` | Reads data **line by line**. Returns **`null`** when the end of the file is reached. (The line terminator is not included in the returned string) |
| `Stream<String> lines()` | Returns a **stream** whose elements are the **lines read** from the `BufferedReader` (Java 8) |
| `void close()` | Closes the stream |

**`Writer` / `PrintWriter`**

| Method | Description |
|---|---|
| `void write(String s)`, `write(int c)`, `write(char[] c)` | Writes data without a line terminator |
| `void print(...)` | Writes any primitive, String or object as text (no new line) |
| `void println(...)` | Writes the value and a line terminator |
| `PrintWriter printf(String format, Object... args)` | Formatted output |
| `void flush()` | Pushes buffered data to the destination |
| `boolean checkError()` | `PrintWriter` does **not** throw `IOException`. Call this to check whether an error occurred |

`BufferedWriter` also has `void newLine()` for the platform-specific line separator.

### c. Overwrite vs append

```java
new FileWriter("dest.txt");          // creates the file, or ERASES the existing content
new FileWriter("dest.txt", true);    // keeps the existing content and adds at the end
```

If the file does not exist, both forms create it.

### d. `read()` returns an `int`

```java
try (FileInputStream fis = new FileInputStream("src.txt")) {
    int b;
    StringBuilder sb = new StringBuilder();
    while ((b = fis.read()) != -1)       // -1 : end of file
        sb.append((char) b);
    System.out.println(sb);
}
```

`read()` returns an `int` so that it can return -1 as the end-of-file marker, which a `byte` could not distinguish from a valid byte.

---

## 5. Binary Data Streams

Data transfer unit is **binary** (bytes). Abstract base classes: `java.io.InputStream` and `java.io.OutputStream`.

| Device / role | Binary Input Stream | Binary Output Stream |
|---|---|---|
| File | `FileInputStream` | `FileOutputStream` |
| Pipe | `PipedInputStream` | `PipedOutputStream` |
| Buffer | `BufferedInputStream` | `BufferedOutputStream` |
| Memory | `ByteArrayInputStream` | `ByteArrayOutputStream` |
| Primitive / String conversion | `DataInputStream` | `DataOutputStream` |
| Object conversion | `ObjectInputStream` | `ObjectOutputStream` |

### a. Constructors

| Class | Constructors |
|---|---|
| `FileInputStream` | `FileInputStream(String fileName)`, `FileInputStream(File file)`. Throws `FileNotFoundException` |
| `FileOutputStream` | `FileOutputStream(String fileName)` (**overwrites** the file), `FileOutputStream(String fileName, boolean append)` (**appends** when `true`), `FileOutputStream(File file)`. Throws `FileNotFoundException` |
| `BufferedInputStream` | `BufferedInputStream(InputStream in)`, `BufferedInputStream(InputStream in, int size)` |
| `BufferedOutputStream` | `BufferedOutputStream(OutputStream out)`, `BufferedOutputStream(OutputStream out, int size)` |
| `DataInputStream` | `DataInputStream(InputStream in)` |
| `DataOutputStream` | `DataOutputStream(OutputStream out)` |
| `ObjectInputStream` | `ObjectInputStream(InputStream in)` |
| `ObjectOutputStream` | `ObjectOutputStream(OutputStream out)` |

The default buffer size of the buffered classes is **8192** (8 KB).

### b. Important methods

**`InputStream`**

| Method | Description |
|---|---|
| `int read()` | Reads **one byte** (0 to 255). Returns **-1** at the end of the file |
| `int read(byte[] b)` | Reads up to `b.length` bytes into the array. Returns the number of bytes read, or -1 |
| `int read(byte[] b, int off, int len)` | Reads up to `len` bytes into the array starting at index `off` |
| `int available()` | Number of bytes that can be read without blocking |
| `long skip(long n)` | Skips `n` bytes |
| `void close()` | Closes the stream and releases resources |

**`OutputStream` (also `BufferedOutputStream`)**

| Method | Description |
|---|---|
| `void write(int b)` | Writes the specified **byte** to the stream (accepts an int, writes the lowest 8 bits) |
| `void write(byte[] b)` | Writes all bytes of the array |
| `void write(byte[] b, int off, int len)` | Writes `len` bytes from the byte array `b`, starting at offset `off`, to this buffered output stream |
| `void flush()` | Forces buffered data to be written to the destination |
| `void close()` | Flushes and closes the stream |

### c. Example: copying a binary file with buffering

```java
try (BufferedInputStream in = new BufferedInputStream(new FileInputStream("products.bin"));
     BufferedOutputStream out = new BufferedOutputStream(new FileOutputStream("copy.bin"))) {

    byte[] buf = new byte[1024];
    int n;
    while ((n = in.read(buf)) != -1)        // -1 means end of file
        out.write(buf, 0, n);               // write only the bytes actually read
} catch (IOException e) {
    e.printStackTrace();
}
```

Output (for a 209 byte file): the copy is an exact 209 byte copy.

Do not write `out.write(buf)` in the loop. The last read may fill only part of the array, and the old bytes left in the array would also be written.

### d. Example: memory as a device (`ByteArray` streams)

```java
ByteArrayOutputStream bos = new ByteArrayOutputStream();
try (DataOutputStream dos = new DataOutputStream(bos)) {
    dos.writeInt(100);
    dos.writeUTF("hi");
    dos.writeDouble(2.5);
}
byte[] bytes = bos.toByteArray();
System.out.println("bytes " + bytes.length);

try (DataInputStream dis = new DataInputStream(new ByteArrayInputStream(bytes))) {
    System.out.println(dis.readInt() + " " + dis.readUTF() + " " + dis.readDouble());
}
```

Output:

```
bytes 16
100 hi 2.5
```

`int` takes 4 bytes, `writeUTF("hi")` takes 2 (length) + 2 (characters) = 4 bytes, and `double` takes 8 bytes.

---

## 6. Buffering Streams and Conversion Streams (summary)

### Buffering

```
Without buffer:  program --> OS call per byte/char --> file          (slow)
With buffer:     program --> [ buffer array (8 KB) ] --> one OS call --> file   (fast)
```

- On **output**, data is first written into the buffer. When the buffer becomes **full**, it is **flushed** (written) to the wrapped stream. In `Java App -> BOS -> FOS -> Binary file`, the app first writes data into the buffer of `BufferedOutputStream`. Then BOS flushes the data into `FileOutputStream`, which writes it into the binary file.
- `close()` flushes automatically. If you forget to close or flush, **the last part of the data may never reach the file**.
- On **input**, a whole block is read into the buffer and the program then reads from the buffer.

### Conversion: need of a conversion stream

If a program wants to store product details (`id`, `name`, `price` ...) in a binary file, the programmer would otherwise have to convert every value into bytes by hand. A **conversion stream** (`DataOutputStream`) does this automatically:

```
Java app ---> DOS ---> bytes ---> BOS ---> FOS ---> Binary file
```

Reading the console (conversion stream `InputStreamReader`):

```java
BufferedReader br = new BufferedReader(new InputStreamReader(System.in));   // byte -> char -> buffered
String line = br.readLine();
```

```
System.in (bytes) --> InputStreamReader (bytes -> chars) --> BufferedReader (buffer, readLine())
```

---

## 7. `java.io.File` Class

`File` is an **abstract representation of file and directory pathnames**. It does **not** read or write data. It is used to **validate** a file or directory **before** attaching I/O streams.

Constructor: `File(String pathname)`.

| Method | Description |
|---|---|
| `boolean exists()` | Does the file or directory exist? |
| `boolean isFile()` | Is it a regular file? |
| `boolean isDirectory()` | Is it a directory? |
| `boolean canRead()` | Does the program have read permission? |
| `boolean canWrite()` | Does the program have write permission? |
| `long length()` | Size in bytes |
| `String getName()` | File name |
| `String getAbsolutePath()` | Full path |
| `String[] list()` | Names of the files in a directory |
| `boolean createNewFile() throws IOException` | Creates an empty file |
| `boolean mkdir()`, `mkdirs()` | Creates a directory (or directories) |
| `boolean delete()` | Deletes the file or empty directory |

```java
File f = new File("src.txt");
System.out.println(f.exists() + " " + f.isFile() + " " + f.isDirectory() + " " + f.canRead());
```

Output:

```
true true false true
```

**Validation before reading a file**

```java
File file = new File(fileName);
if (file.exists() && file.isFile() && file.canRead()) {
    // valid : attach the I/O streams and read the data
} else {
    // invalid file name : return an empty map / show a message
}
```

`File` also implements `Serializable` and `Comparable<File>`.

A missing file passed to `FileReader` or `FileInputStream` throws `FileNotFoundException`:

```
FNF: nope.txt (No such file or directory)
```

---

## 8. Chain of I/O Streams with Code

A **chain of I/O streams** connects several streams one after another. Each stream wraps the previous one and adds a feature.

### Example 1: Read a text file using a buffer until EOF and display it

```
Text file --> FileReader (node stream) --> BufferedReader --> Java App
                 char, unbuffered data        buffered, readLine()
```

- `FileReader(String fileName)` throws `FileNotFoundException`. It supplies unbuffered chars from the text file.
- `BufferedReader(Reader r)` / `BufferedReader(Reader r, int size)` wraps it and supplies buffered data.

File: `ReadTextFile.java`

```java
import java.io.*;
import java.util.Scanner;

public class ReadTextFile {
    public static void main(String[] args) {
        try (Scanner sc = new Scanner(System.in);
             BufferedReader br = new BufferedReader(new FileReader(sc.nextLine()))) {   // input : file name

            String line = null;
            while ((line = br.readLine()) != null)     // null is returned at the end of the file
                System.out.println(line);
            System.out.println("data read over");

        } catch (Exception e) {
            e.printStackTrace();
        }
        System.out.println("main over..!");
    }
}
```

Input file `src.txt`:

```
Java
File Handling
Streams
```

Output:

```
Java
File Handling
Streams
data read over
main over..!
```

Functional style (the loop can be written in one line):

```java
br.lines().forEach(System.out::println);
```

### Example 2: Copy a text file using a buffer (append mode)

```
Java App <--- BR <--- FR <--- source text file
Java App ---> PW ---> FW ---> destination text file
```

```
Text file
   |
FileReader(String fileName)                      throws FileNotFoundException
   |  char, unbuffered data
BufferedReader(Reader r)
   |
Java App
   |
PrintWriter(Writer w)                            supports buffering of data
   |
FileWriter(String fileName)                      throws IOException    (overwrite data)
FileWriter(String fileName, boolean append)      throws IOException    (append data)
   |
Destination text file
```

File: `CopyTextFile.java`

```java
import java.io.*;
import java.util.Scanner;

public class CopyTextFile {
    public static void main(String[] args) {
        try (Scanner sc = new Scanner(System.in);

             // Java App <--- BR <--- FR <--- source text file
             BufferedReader br = new BufferedReader(new FileReader(sc.nextLine()));

             // Java App ---> PW ---> FW ---> destination file ('true' = append)
             PrintWriter pw = new PrintWriter(new FileWriter(sc.nextLine(), true))) {

            br.lines().forEach(line -> pw.println(line));     // or pw::println
            System.out.println("data copy over");

        } catch (Exception e) {
            e.printStackTrace();
        }
    }
}
```

Sample input (source file, then destination file):

```
src.txt
dest.txt
```

Output:

```
data copy over
```

If the program is run **twice** with `true` (append), `dest.txt` contains the 3 lines two times (6 lines). With `new FileWriter(name)` (no `true`), the second run would **overwrite** the file and leave 3 lines.

Note on the handwritten notes: `pw.print(s)` writes the lines **without line breaks**, so all the text lands on one line. Use `pw.println(s)` to keep the lines separate.

```java
pw.print("a"); pw.print("b"); pw.printf("%d-%s%n", 5, "z");
// file content : ab5-z
```

### Example 3: Store product details (map) in a binary file in a buffered manner

See Part 10 (`DataOutputStream`).

### Chain patterns to remember

| Job | Chain |
|---|---|
| Read text file | `BufferedReader(new FileReader(name))` |
| Write text file | `PrintWriter(new FileWriter(name))` |
| Read console text | `BufferedReader(new InputStreamReader(System.in))` |
| Copy binary file | `BufferedInputStream(new FileInputStream(...))` and `BufferedOutputStream(new FileOutputStream(...))` |
| Write primitives / Strings to a binary file (buffered) | `DataOutputStream(new BufferedOutputStream(new FileOutputStream(name)))` |
| Read primitives / Strings from a binary file (buffered) | `DataInputStream(new BufferedInputStream(new FileInputStream(name)))` |
| Write objects to a binary file | `ObjectOutputStream(new FileOutputStream(name))` |
| Read objects from a binary file | `ObjectInputStream(new FileInputStream(name))` |

---

## 9. Why `PrintWriter` and not `BufferedWriter`

| # | `BufferedWriter` (`BufferedWriter(Writer w, int size)`) | `PrintWriter` (`PrintWriter(Writer w)`) |
|---|---|---|
| 1 | Can specify the buffer size | Cannot specify the buffer size |
| 2 | **Limited write API** only (`write()`, `newLine()`) | Rich API: `write()` plus `print()`, `println()`, `printf()` |
| 3 | Can only wrap **char** output streams (a `Writer`). Does not support conversion from char to binary | Can wrap **char or binary** streams: `PrintWriter(Writer w)` and `PrintWriter(OutputStream o)` |
| 4 | Does **not** support **auto flushing** | Supports auto flushing: `PrintWriter(Writer w, boolean autoFlush)`, `PrintWriter(OutputStream o, boolean autoFlush)` |

More points:

- `PrintWriter` methods **never throw `IOException`**. They set an internal error flag. Call `checkError()` to test it. `BufferedWriter` methods throw `IOException`.
- Auto-flush happens only on `println()`, `printf()` and `format()`, **not** on `print()`.
- `PrintWriter(Writer w)` does not add a buffer of its own, because `FileWriter` already has an internal encoder buffer. `PrintWriter(OutputStream o)` and `PrintWriter(String fileName)` do wrap a `BufferedWriter` internally. For explicit buffering with a size, use `new PrintWriter(new BufferedWriter(new FileWriter(name), size))`.
- `System.out` is itself a `PrintStream`, which is why `println()` works there too.

---

## 10. `DataOutputStream` and `DataInputStream`

### a. Why are they needed?

A `FileOutputStream` writes only **bytes**. To store an `int`, a `double` or a `String`, the programmer would need to convert each value into bytes by hand. The **data streams** are **conversion streams** that do this for you:

| Class | Role |
|---|---|
| `java.io.DataOutputStream` | Implements the `DataOutput` interface. Converts **primitives / String** to **binary** and writes them |
| `java.io.DataInputStream` | Implements the `DataInput` interface. Reads binary data and converts it back into **primitives / String** |

Constructors:

```java
DataOutputStream(OutputStream out)
DataInputStream(InputStream in)
```

### b. API

**`DataOutputStream`**

| Method | Writes |
|---|---|
| `void writeInt(int i)` | 4 bytes |
| `void writeDouble(double d)` | 8 bytes |
| `void writeChar(int c)` | 2 bytes |
| `void writeFloat(float f)` | 4 bytes |
| `void writeLong(long l)`, `writeShort`, `writeByte`, `writeBoolean(boolean b)` | 8 / 2 / 1 / 1 bytes |
| `void writeUTF(String s)` | A String in **modified UTF-8** (2 byte length, then the characters). The String must be under 65,535 bytes |
| `void writeChars(String s)` | Each character of the String as 2 bytes (no length is written, so it is hard to read back) |

**`DataInputStream`**

| Method | Reads |
|---|---|
| `int readInt()`, `double readDouble()`, `char readChar()`, `float readFloat()`, `long readLong()`, `boolean readBoolean()` | The matching primitive |
| `String readUTF()` | A String written by `writeUTF()` |

All of them throw `IOException`. At the end of the stream, they throw **`EOFException`** (a subclass of `IOException`).

> **Rule:** the data must be read **in the same order and with the same types** as it was written. Reading in a different order gives garbage, for example `readDouble()` on the bytes of an `int` and a `String` returned `2.121996570606E-312`.

### c. Project design steps

```
Design Steps
1. core classes                  (Category, Product)
2. CollectionUtils               (populateData(), populateMapFromList())
3. IOUtils
   3.1  static void storeProductDetails(Map<Integer,Product> map, String fileName) throws IOException
   3.2  static Map<Integer,Product> restoreProductDetails(String fileName) throws IOException
4. Tester
   4.1  Scanner : prompt the user for the data file name
   4.2  sample data
   4.3  call storeProductDetails to write the product details
```

### d. Core classes

File: `com/app/core/Category.java`

```java
package com.app.core;

public enum Category {
    GROCERY, STATIONERY, ELECTRONICS, FRUITS
}
```

File: `com/app/core/Product.java`

```java
package com.app.core;

import java.io.Serializable;
import java.time.LocalDate;

public class Product implements Serializable {

    private static final long serialVersionUID = 1L;

    private int id;
    private String name;
    private Category productCategory;
    private transient LocalDate manufactureDate;   // skipped during serialization (see Part 11)
    private double price;

    public Product(int id, String name, Category productCategory,
                   LocalDate manufactureDate, double price) {
        super();
        this.id = id;
        this.name = name;
        this.productCategory = productCategory;
        this.manufactureDate = manufactureDate;
        this.price = price;
    }

    public int getId() { return id; }
    public String getName() { return name; }
    public Category getProductCategory() { return productCategory; }
    public LocalDate getManufactureDate() { return manufactureDate; }
    public double getPrice() { return price; }

    @Override
    public String toString() {
        return "Product [id=" + id + ", name=" + name + ", category=" + productCategory
                + ", manufactureDate=" + manufactureDate + ", price=" + price + "]";
    }
}
```

### e. `CollectionUtils` (sample data)

File: `utils/CollectionUtils.java`

```java
package utils;

import java.time.LocalDate;
import java.util.*;

import com.app.core.Category;
import com.app.core.Product;

public interface CollectionUtils {

    static List<Product> populateData() {
        return Arrays.asList(
            new Product(1, "Rice",     Category.GROCERY,     LocalDate.parse("2026-01-10"), 60),
            new Product(2, "Notebook", Category.STATIONERY,  LocalDate.parse("2026-02-15"), 45.5),
            new Product(3, "Mouse",    Category.ELECTRONICS, LocalDate.parse("2025-12-01"), 550),
            new Product(4, "Apple",    Category.FRUITS,      LocalDate.parse("2026-03-05"), 180),
            new Product(5, "Pen",      Category.STATIONERY,  LocalDate.parse("2026-03-20"), 10));
    }

    static Map<Integer, Product> populateMapFromList(List<Product> list) {
        Map<Integer, Product> map = new HashMap<>();
        list.forEach(p -> map.put(p.getId(), p));
        return map;
    }
}
```

### f. Store product details in a binary file (buffered)

**Objective:** write a Java app to store product details (map) in a binary file in a buffered manner.

```
Java App ---> DOS ---> BOS ---> FOS ---> Binary file
```

- The app first writes the data into the buffer (BOS).
- When the buffer is flushed, BOS hands the data to FOS.
- FOS wraps the binary file and writes the data into it.

File: `utils/IOUtils.java` (store method)

```java
// Java App ---> DOS ---> BOS ---> FOS ---> bin file
static void storeProductDetails(Map<Integer, Product> map, String fileName) throws IOException {
    try (DataOutputStream out = new DataOutputStream(
            new BufferedOutputStream(new FileOutputStream(fileName)))) {

        map.forEach((k, v) -> {
            try {
                // int id, String name, Category productCategory, LocalDate manufactureDate, double price
                out.writeInt(v.getId());
                out.writeUTF(v.getName());
                out.writeUTF(v.getProductCategory().toString());
                out.writeUTF(v.getManufactureDate().toString());
                out.writeDouble(v.getPrice());
            } catch (IOException e) {
                System.out.println("err in writing " + e);
            }
        });
    }      // close() flushes the buffer to the file
}
```

Points about this code:

- `forEach` takes a lambda (`BiConsumer`), and a lambda **cannot throw a checked exception**. So the `IOException` has to be handled **inside** the lambda with a local `try-catch`. (Alternative: use a normal `for (Product v : map.values())` loop and let the method declare `throws IOException`.)
- `Category` (an enum) and `LocalDate` are written as Strings: `toString()`, and read back with `Category.valueOf(String)` and `LocalDate.parse(String)`.
- Because the `try-with-resources` closes the `DataOutputStream`, which closes the chain and **flushes** the buffer, no data is lost.

File: `tester/StoreDetails.java`

```java
package tester;

import java.util.Scanner;
import static utils.CollectionUtils.*;
import static utils.IOUtils.storeProductDetails;

public class StoreDetails {
    public static void main(String[] args) {
        try (Scanner sc = new Scanner(System.in)) {
            System.out.println("Enter bin file name to store product details");
            storeProductDetails(populateMapFromList(populateData()), sc.nextLine());
            System.out.println("products stored...");
        } catch (Exception e) {
            e.printStackTrace();
        }
    }
}
```

Output (input: `products.bin`):

```
Enter bin file name to store product details
products stored...
```

### g. Restore product details from a binary file

**Objective:** write a Java app to retrieve product details from the bin file and display them.

Which conversion stream? `DataInputStream` (implements `DataInput`).

```
Java App <--- DIS <--- BIS <--- FIS <--- bin file
```

Steps:

1. Create a `File` instance and **validate**: `exists()`, `isFile()`, `canRead()`.
2. If valid, attach the I/O streams and read the data.
3. If invalid, return an empty map.
4. Read until the end of the file: **a binary file has no "null at the end" marker**, so `readInt()` throws **`EOFException`** after the last record. This exception is used to detect the end of the data.

File: `utils/IOUtils.java` (restore method)

```java
// Java App <--- DIS <--- BIS <--- FIS <--- bin file
static Map<Integer, Product> restoreProductDetails(String fileName) throws IOException {
    File file = new File(fileName);
    if (file.exists() && file.isFile() && file.canRead()) {

        Map<Integer, Product> map = new HashMap<>();                 // create an empty map
        try (DataInputStream in = new DataInputStream(
                new BufferedInputStream(new FileInputStream(file)))) {

            while (true) {
                int id = in.readInt();
                // int id, String name, Category productCategory, LocalDate manufactureDate, double price
                map.put(id, new Product(id, in.readUTF(),
                        Category.valueOf(in.readUTF()),
                        LocalDate.parse(in.readUTF()),
                        in.readDouble()));
            }
        } catch (EOFException e) {                                   // end of file reached
            System.out.println("data read complete....");
            return map;                                              // the populated map restored from the bin file
        }
    } else
        return new HashMap<>();                                      // invalid file name : return an empty map
}
```

The class notes show the first (incomplete) version of this method, which has the `while (true)` loop but **no** `catch (EOFException)`. That version ends with an `EOFException` stack trace after the last record and never returns the map. The `catch` block above is the completion: it handles the end of the data and returns the map.

File: `tester/RestoreDetails.java`

```java
package tester;

import java.util.Map;
import java.util.Scanner;
import com.app.core.Product;
import static utils.IOUtils.restoreProductDetails;

public class RestoreDetails {
    public static void main(String[] args) {
        try (Scanner sc = new Scanner(System.in)) {
            System.out.println("Enter file name");
            Map<Integer, Product> map = restoreProductDetails(sc.nextLine());
            System.out.println("Restored product details");
            map.forEach((k, v) -> System.out.println(v));
        } catch (Exception e) {
            e.printStackTrace();
        }
    }
}
```

Output (input: `products.bin`):

```
Enter file name
data read complete....
Restored product details
Product [id=1, name=Rice, category=GROCERY, manufactureDate=2026-01-10, price=60.0]
Product [id=2, name=Notebook, category=STATIONERY, manufactureDate=2026-02-15, price=45.5]
Product [id=3, name=Mouse, category=ELECTRONICS, manufactureDate=2025-12-01, price=550.0]
Product [id=4, name=Apple, category=FRUITS, manufactureDate=2026-03-05, price=180.0]
Product [id=5, name=Pen, category=STATIONERY, manufactureDate=2026-03-20, price=10.0]
```

If an invalid file name is entered (missing file, directory, no permission), the restored map is empty and nothing is printed after `Restored product details`.

### h. Problems with the Data stream approach

| Problem | Explanation |
|---|---|
| Every field must be written and read **manually** | The programmer writes `writeInt`, `writeUTF`, `writeDouble` ... for each field of each object |
| Order must match | A change in `Product` needs a change in both the store and the restore code |
| Loops are needed | `map.forEach(...)` to write and `while (true)` to read |
| Enum / date / nested objects need manual conversion | Done through `toString()` and `valueOf()` / `parse()` |
| End of file | Detected by catching `EOFException` |

The **object streams** (`ObjectOutputStream`, `ObjectInputStream`) remove all of this. The whole map can be written and read back in **one line**, without loops. This is called **serialization** and **deserialization**.

---

## 11. Serialization and Deserialization

```
                       Java Object
                            ^
                            |
   File  <----->  Serialization / Deserialization (byte stream)  <----->  Memory
                            |
                            v
                        Database
```

| Term | Meaning |
|---|---|
| **Serialization** | Conversion of a Java object (its **state**) into the equivalent **binary stream** |
| **Deserialization** | Conversion of the binary stream back into a Java **object** |
| **Persistence** | Saving the state of a Java object in a **permanent** manner |

The word *serialization* literally means arranging something in a **sequence**. The state of an object is transformed into a stream of bits, and the transformation maintains a sequence according to the **metadata** supplied.

### a. What is the need of `ObjectInputStream` and `ObjectOutputStream`?

**To achieve persistence.**

Without the object streams, to persist the state of objects or application data in a binary manner, the program has to convert **all** the data into binary and only then write it to a stream. The data streams (`DataOutputStream` / `DataInputStream`) require a **separate conversion for every field**.

**Object streams supply the ready-made functionality** to do the same for a whole object or object graph.

### b. `ObjectOutputStream` (serializer)

- `java.io.ObjectOutputStream` implements `DataOutput` and `ObjectOutput`.
- It performs **serialization**: extracting the **state of the object** and converting it into binary form.
- **State of an object = non-static and non-transient data members.**

| Item | Details |
|---|---|
| Constructor | `ObjectOutputStream(OutputStream out)`. `out` is the destination binary output stream where the serialized data stream has to be sent (for example a `FileOutputStream`) |
| Methods from `DataOutput` | `writeInt(int i)`, `writeDouble(double d)`, `writeChar(int c)`, `writeFloat(float f)`, `writeUTF(String s)` ... |
| Method from `ObjectOutput` | `void writeObject(Object o)`. Serializes the object |

```
Java App ---> ObjectOutputStream(OutputStream out) ---> serialized binary stream ---> FileOutputStream(String fileName) ---> Binary file

   OOS : serializer  =>  serialization (conversion of the state of the object + metadata to binary)
```

We can give a **primitive type, a String, an object, or a graph of Java objects** to the object stream.

### c. `ObjectInputStream` (deserializer)

| Item | Details |
|---|---|
| Constructor | `ObjectInputStream(InputStream in)` |
| Methods | `readInt()`, `readDouble()`, `readUTF()` ..., and `Object readObject() throws IOException, ClassNotFoundException` |

```
Java App <--- OIS <--- FIS <--- Bin file          (de-serialization)
```

`readObject()` returns `Object`, so it must be **cast** to the original type.

### d. Store the map using serialization

File: `utils/SerIOUtils.java`

```java
package utils;

import java.io.*;
import java.util.HashMap;
import java.util.Map;

import com.app.core.Product;

public interface SerIOUtils {

    // Java App ---> OOS ---> binary stream ---> FOS ---> bin file
    static void storeProductDetails(Map<Integer, Product> map, String fileName) throws IOException {
        try (ObjectOutputStream out = new ObjectOutputStream(new FileOutputStream(fileName))) {
            out.writeObject(map);      // serialization = state of the object + metadata ---> binary stream
        }
    }

    // Java App <--- OIS <--- FIS <--- bin file
    @SuppressWarnings("unchecked")
    static Map<Integer, Product> restoreProductDetails(String fileName)
            throws IOException, ClassNotFoundException {

        // validations
        File file = new File(fileName);
        if (file.exists() && file.isFile() && file.canRead()) {
            try (ObjectInputStream in = new ObjectInputStream(new FileInputStream(file))) {
                return (Map<Integer, Product>) in.readObject();     // de-serialization
            }
        }
        return new HashMap<>();
    }
}
```

The class example declares the return type as `Object`. Returning `Map<Integer, Product>` with a cast, as above, is more convenient. The cast is **unchecked** because the generic type is erased at run time, so the compiler gives a warning that `@SuppressWarnings("unchecked")` hides.

File: `tester/StoreProductDetails.java`

```java
package tester;

import java.util.Scanner;
import static utils.CollectionUtils.*;
import static utils.SerIOUtils.storeProductDetails;

public class StoreProductDetails {
    public static void main(String[] args) {
        try (Scanner sc = new Scanner(System.in)) {
            System.out.println("Enter file name");
            storeProductDetails(populateMapFromList(populateData()), sc.nextLine());
            System.out.println("products stored...");
        } catch (Exception e) {
            e.printStackTrace();
        }
    }
}
```

Output (input: `products.ser`):

```
Enter file name
products stored...
```

File: `tester/RestoreProductDetails.java`

```java
package tester;

import java.util.Scanner;
import static utils.SerIOUtils.restoreProductDetails;

public class RestoreProductDetails {
    public static void main(String[] args) {
        try (Scanner sc = new Scanner(System.in)) {
            System.out.println("Enter file name to restore products");
            System.out.println(restoreProductDetails(sc.nextLine()));
        } catch (Exception e) {
            e.printStackTrace();
        }
    }
}
```

Output (input: `products.ser`):

```
Enter file name to restore products
{1=Product [id=1, name=Rice, category=GROCERY, manufactureDate=null, price=60.0], 2=Product [id=2, name=Notebook, category=STATIONERY, manufactureDate=null, price=45.5], 3=Product [id=3, name=Mouse, category=ELECTRONICS, manufactureDate=null, price=550.0], 4=Product [id=4, name=Apple, category=FRUITS, manufactureDate=null, price=180.0], 5=Product [id=5, name=Pen, category=STATIONERY, manufactureDate=null, price=10.0]}
```

`manufactureDate` is `null` because that field is **`transient`** (see below).

The whole map, with all the `Product` objects inside, is stored by a single line `out.writeObject(map)` and restored by a single line `in.readObject()`. No loops, no field-by-field conversion.

### e. How does the JVM decide? The `Serializable` interface

At the time of serialization (`writeObject`) or deserialization (`readObject`), the JVM **checks whether the object is serializable**, that is, whether its class has implemented the `Serializable` interface.

- If **yes**, the process continues.
- Otherwise it throws an exception (`NotSerializableException`).

`java.io.Serializable` is a **marker interface** (no methods). It only gives permission. We need not check the serializability of Java classes by hand: `readObject`/`writeObject` do it.

Facts:

- All **wrapper classes**, **String**, **date-time classes** (`LocalDate`...), **collection classes** (`ArrayList`, `HashMap`, `HashSet`, `TreeMap` ...) are serializable (they implement `Serializable`).
- A class that is serializable has **subtypes that are also serializable**.
- To use our class, **implement `Serializable` in the `Product` class**.
- `Object` is **not** serializable: for **security** reasons, not every object should automatically be serializable.

### f. Error 1: `NotSerializableException`

When `Product` does not implement `Serializable`, the map cannot be stored:

```
Enter file name
products.ser
java.io.NotSerializableException: com.app.core.Product
	at java.base/java.io.ObjectOutputStream.writeObject0(ObjectOutputStream.java:1185)
	at java.base/java.io.ObjectOutputStream.writeObject(ObjectOutputStream.java:349)
	at java.base/java.util.HashMap.internalWriteEntries(HashMap.java:1840)
	at java.base/java.util.HashMap.writeObject(HashMap.java:1411)
	...
	at utils.SerIOUtils.storeProductDetails(SerIOUtils.java:17)
	at tester.StoreProductDetails.main(StoreProductDetails.java:12)
```

`HashMap` itself is serializable, but while writing its entries it meets a `Product`, which is not. **One non-serializable element in the object graph makes the whole serialization fail.**

**Fix:** `public class Product implements Serializable`.

### g. Error 2: `ClassNotFoundException` while restoring

If the restore program is in another project (for example, `day19.3`) that does **not contain the `com.app.core.Product` class**, deserialization fails:

```
Enter file name to restore products
products.ser
java.lang.ClassNotFoundException: com.app.core.Product
	at java.base/java.io.ObjectInputStream.resolveClass(ObjectInputStream.java:727)
	...
```

The serialized file stores the **class name (metadata)** and the data. To rebuild the object, the JVM must **load the same class** (same package and name) from the class path. If the class is missing, it throws `ClassNotFoundException`.

**Fix:** package the dependent classes into a **JAR** and add it to the build path of the restoring project.

```
1. Right click on the project's  com.app.core package  ->  Export
2. Java -> JAR file   (the class demo used "Runnable JAR file"; no main class is needed)
3. Select only the resource to export :  com.app.core
   Export generated class files and resources   [x]
   JAR file :  d:\product_dep.jar
   Compress the contents of the JAR file        [x]
4. Next -> JAR Manifest Specification : Generate the manifest file -> Finish
5. In the restoring project : Build Path -> Configure Build Path -> Libraries -> Add External JARs -> product_dep.jar
```

Now `Product` is on the class path and `readObject()` works.

### h. The `transient` keyword

If an object graph contains a **non-serializable object reference**, the object can **still be serialized if that reference is marked `transient`**.

| Point | Details |
|---|---|
| What is it? | `transient` is a **Java keyword** |
| Applies to | **Data members** (primitive as well as reference types) |
| Meaning | **Skip from serialization** (a hint meant for the JVM) |
| After deserialization | `transient` members get **default values** (`null`, `0`, `false`). **Static** members are not part of the object state either |
| Usage | To persist only the **partial state** of a serializable object. Typical uses: passwords, caches, non-serializable references, derived values |

```java
private transient LocalDate manufactureDate;     // not persisted : null after restore
```

Output after restore: `manufactureDate=null`. (If the `transient` keyword is removed, the date is stored and restored too, because `LocalDate` is serializable.)

Verified behaviour of `transient` and `static`:

```java
class Counter implements Serializable { static int count = 10; transient int t = 4; int n = 2; }

// cn.n = 99, cn.t = 88, Counter.count = 500 ... serialize ... then Counter.count = 1234 ... deserialize
// Result : n=99  t=0  static count=1234
```

- `n` (normal field) is restored: **99**.
- `t` (transient) is **not** restored: it becomes the default **0** (the constructor is not run).
- `count` (static) was never stored in the stream. It belongs to the **class**, so it shows the current value of the class. In a brand-new JVM it would show the class's initial value (10).

### i. Object graph

The tree of object data, including the sub-objects, constitutes an **object graph**.

```java
HashMap<String, Product> hm = ...;
out.writeObject(hm);
// HashMap -- String key -- Product (id, name, price, qty, category + shippingDetails)
```

`writeObject(hm)` serializes the **whole graph**: the map, every key, every `Product`, and every object that a `Product` refers to. Every object in the graph must be serializable (or its reference must be `transient`).

- If the **same object** is referenced twice in the graph, it is written **once**, and the references are preserved on restore (`back.get(0) == back.get(1)` is `true`).
- You can mix several writes on one stream: `writeInt(5); writeUTF("s"); writeObject(list)`, and then read them back **in the same order**.

### j. Inheritance rules

| Case | Result |
|---|---|
| Super class is serializable | The sub class is **automatically serializable** |
| Super class is **not** serializable | The super class **must have a default (no-arg) constructor**. Otherwise `InvalidClassException: ...; no valid constructor` is thrown during deserialization |
| Fields of a non-serializable super class | **Not** serialized. At restore time they are initialized by running the super class's no-arg constructor |

```java
class Parent2 { int p = 7; Parent2() { p = 77; } }
class Child2 extends Parent2 implements Serializable { int c = 3; }

// before serializing : p = 1, c = 50
// after restore      : p = 77 (set by the Parent2 constructor), c = 50
```

```java
class Parent { int p; Parent(int p) { this.p = p; } }        // no no-arg constructor
class Child extends Parent implements Serializable { Child() { super(9); } }
// deserialization : InvalidClassException: Child; no valid constructor
```

### k. `serialVersionUID`

```java
private static final long serialVersionUID = 1L;
```

- A version number of the class, stored in the serialized data.
- During deserialization the JVM compares the stored value with the class's current value. If they differ, it throws `InvalidClassException` (**class incompatible**).
- If you do not declare it, the JVM **computes** one from the class structure, so a small change (adding a method) can make old files unreadable.
- **Always declare it** for serializable classes.

### l. Data streams vs Object streams

| Feature | `DataOutputStream` / `DataInputStream` | `ObjectOutputStream` / `ObjectInputStream` |
|---|---|---|
| Data handled | Primitives and `String` | Primitives, `String`, objects, **object graphs**, collections |
| Code needed | Field by field, loops, same order | One `writeObject()` and one `readObject()` |
| Class requirement | None | Must implement `Serializable` |
| Metadata stored | No | Yes (class name, `serialVersionUID`, field info) |
| Control over format | Full | Limited (use `transient`, or `Externalizable`) |
| End of data | `EOFException` | `readObject()` reads what was written |
| Exceptions | `IOException`, `EOFException` | `IOException`, `ClassNotFoundException`, `NotSerializableException`, `InvalidClassException` |
| File readable by other languages | Yes (a defined binary layout) | No (a Java-specific format) |

### m. Other important points

- **Static** and **transient** members are never serialized.
- Serialized files should be treated as **untrusted input** when they come from outside. Deserializing data from an unknown source is a known security risk.
- `Externalizable` (extends `Serializable`) gives the programmer full control through `writeExternal()` and `readExternal()`, and needs a public no-arg constructor.
- A class can customize serialization with private methods `writeObject(ObjectOutputStream)` and `readObject(ObjectInputStream)`.
- `ObjectOutputStream` does not have to use a file: it can write to a `ByteArrayOutputStream` (memory), a socket (network), and so on.
- Serialization is also used to **deep copy** an object and to send objects between JVMs (RMI).

---

## 12. Interview Questions

1. **What is a stream in Java I/O?** A data transfer medium between a Java application and a data source, or between a Java application and a data sink.
2. **What is the difference between an I/O stream and a functional stream?** An I/O stream (`java.io`) transfers bytes or characters between the program and a device. A functional stream (`java.util.stream`, Java 8) processes a collection of data in a pipeline with lambdas.
3. **What are the types of streams?** By direction: input and output. By unit: binary (byte) and character. By function: node, buffering, and conversion (filtering) streams.
4. **What is a node stream?** A device-handling stream that acts as the direct bridge between the program and a physical device (`FileInputStream`, `FileReader`, `ByteArrayInputStream`, socket streams, piped streams).
5. **What is the difference between `InputStream` and `Reader`?** `InputStream` reads bytes (binary). `Reader` reads characters (text).
6. **Which exception is thrown by I/O classes? Is it checked?** `java.io.IOException`. Yes, it is a checked exception.
7. **What is a buffering stream and why is it used?** It wraps a node stream and holds data in an internal array, so that a block of data is read or written with one operating system call instead of one call per byte or char.
8. **How do you read a text file line by line?** `BufferedReader br = new BufferedReader(new FileReader(name)); while ((line = br.readLine()) != null) ...`, or `br.lines().forEach(...)`.
9. **What does `readLine()` return at the end of the file?** `null`.
10. **What does `read()` return at the end of the file?** `-1`.
11. **What is the difference between `FileWriter(name)` and `FileWriter(name, true)`?** The first overwrites the existing content. The second appends to it.
12. **Why is `PrintWriter` used instead of `BufferedWriter`?** It has the rich API (`print`, `println`, `printf`), can wrap both a `Writer` and an `OutputStream`, and supports auto flush. `BufferedWriter` has only `write()` and `newLine()`, wraps only a `Writer`, and has no auto flush.
13. **What is a conversion stream?** A stream that converts data from one form to another, for example `InputStreamReader` (bytes to chars) and `DataOutputStream` (primitives to binary).
14. **How do you read from the console as characters?** `new BufferedReader(new InputStreamReader(System.in))`.
15. **What is the use of the `File` class?** To represent a file or directory path and validate it (`exists()`, `isFile()`, `canRead()`) before attaching streams. It does not read or write data.
16. **What is try-with-resources? Why do I/O streams work with it?** It closes the resources automatically. I/O stream classes implement `AutoCloseable`.
17. **Why do we call `flush()` / `close()` on a buffered stream?** Data stays in the buffer until it is full or flushed. `close()` flushes it. Without it, the last part of the data can be lost.
18. **What are `DataOutputStream` and `DataInputStream` used for?** To write and read primitives and Strings in binary form. The data must be read in the same order as it was written.
19. **How do you detect the end of data when reading with `DataInputStream`?** The read methods throw `EOFException`, so the loop is placed in a `try` and the exception is caught.
20. **What is serialization?** Converting the state of a Java object into a binary stream, done by `ObjectOutputStream.writeObject()`.
21. **What is deserialization?** Converting the binary stream back into a Java object, done by `ObjectInputStream.readObject()`.
22. **What is persistence?** Saving the state of a Java object in a permanent manner.
23. **What is the state of an object during serialization?** The non-static and non-transient data members.
24. **What is the `Serializable` interface?** A marker interface (no methods). The JVM checks that an object's class implements it before serializing it.
25. **What happens if an object in the graph is not serializable?** `NotSerializableException`, and the whole serialization fails.
26. **What does the `transient` keyword do?** It skips the member from serialization. After deserialization the member holds its default value.
27. **Are static variables serialized?** No. They belong to the class, not to the object.
28. **Why is the `Object` class not serializable?** For security: not every object should be serializable by default.
29. **Are wrapper, date-time and collection classes serializable?** Yes, they all implement `Serializable`.
30. **If a super class is serializable, is the sub class serializable?** Yes, automatically.
31. **If the super class is not serializable, what is required?** It must have a no-arg constructor. Its fields are re-initialized by that constructor.
32. **Why do we get `ClassNotFoundException` while deserializing?** The class of the stored object is not on the class path of the restoring program. Put it in a JAR and add the JAR to the build path.
33. **What is `serialVersionUID`?** A version number of the class, stored in the stream and checked on deserialization. A mismatch gives `InvalidClassException`.
34. **Why use object streams instead of data streams?** One `writeObject()` and `readObject()` replace field-by-field writing and the loops, and a whole object graph is handled.

---

## Quick Revision

| Requirement | Use |
|---|---|
| Read a text file | `BufferedReader(new FileReader(name))` |
| Write a text file | `PrintWriter(new FileWriter(name))` |
| Append to a text file | `new FileWriter(name, true)` |
| Read the console as text | `BufferedReader(new InputStreamReader(System.in))` |
| Copy a binary file | `BufferedInputStream` / `BufferedOutputStream` with a `byte[]` buffer |
| Store primitives and Strings in a binary file | `DataOutputStream` |
| Restore primitives and Strings from a binary file | `DataInputStream` and catch `EOFException` |
| Store a whole object / collection | `ObjectOutputStream.writeObject()` |
| Restore a whole object / collection | `ObjectInputStream.readObject()` |
| Skip a field from serialization | `transient` |
| Check a file before reading | `File.exists()`, `isFile()`, `canRead()` |

---

## Learning Outcomes

- Understood how file (I/O) streams differ from functional streams (Java 8).
- Understood what a stream is, and the types of streams: binary and character, node, buffering and conversion streams.
- Learned the classes, constructors and methods of the binary data streams and the character data streams.
- Used a chain of I/O streams to read a text file, copy a text file (append mode) and store and restore product details in a binary file.
- Understood why `PrintWriter` is preferred over `BufferedWriter`.
- Used `DataOutputStream` and `DataInputStream`, and handled the end of the file with `EOFException`.
- Validated a file with the `File` class before attaching streams.
- Understood serialization, deserialization, persistence and the need of object streams.
- Learned the `Serializable` marker interface, `transient`, object graphs, inheritance rules and `serialVersionUID`.
- Solved `NotSerializableException` and `ClassNotFoundException`.

## Repository Contents

- Text file read and copy programs (`BufferedReader`, `PrintWriter`, `FileWriter` append mode).
- Binary file copy program with `BufferedInputStream` / `BufferedOutputStream`.
- `Product`, `Category`, `CollectionUtils`, `IOUtils` programs using `DataOutputStream` / `DataInputStream`.
- `SerIOUtils` programs using `ObjectOutputStream` / `ObjectInputStream`.
- `transient`, `NotSerializableException` and `ClassNotFoundException` (JAR export) examples.
- Class notes and supporting learning materials.
