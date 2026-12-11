
# Day 17 – Core Java

## Topics Covered

1. Functional Stream
2. File Handling
3. Difference Between File Stream and Functional Stream
4. Types of I/O Streams
   - Node Streams (Device Handlers)
   - Buffering Streams
   - Conversion / Filtering Streams
5. What is a Pipe?
6. java.io Package
7. Binary Data Streams
   - Classes, Constructors and Methods
8. Character Data Streams
   - Classes, Constructors and Methods
9. Chaining of I/O Streams
10. Reading Data from a Text File
11. Copying a Text File
12. Why PrintWriter Instead of BufferedWriter?
13. Try-With-Resources
14. Reading and Writing Binary Data
15. DataOutputStream
16. DataInputStream
17. File Class and File Validation
18. Storing and Restoring Product Details
19. Need for Object Streams and Persistence
20. Serialization and Deserialization
21. ObjectOutputStream
22. ObjectInputStream
23. Serializable Interface
24. Product Serialization and Deserialization
25. Object Graph
26. transient Keyword
27. Serialization and Inheritance
28. serialVersionUID
29. ClassNotFoundException During Deserialization
30. JAR File Creation and Usage
31. Data Streams vs Object Streams
32. Additional Important I/O Concepts
33. Important Interview Questions
34. Quick Revision
35. Learning Outcomes


---

## 1. Functional Stream

A functional stream is a sequence of elements that supports
functional-style operations for processing data.

- Introduced in Java 8.
- Available in java.util.stream package.
- Does not store data.
- Supports lambda expressions and method references.
- Supports internal iteration.
- Supports sequential and parallel processing.
- Cannot be reused after a terminal operation.
- Intermediate operations are lazy.


### a. Sources of Functional Streams

- Collection
- Array
- File
- Generator functions

```java
list.stream();

list.parallelStream();

Arrays.stream(array);

Stream.of(10, 20, 30);

br.lines();
```


### b. Functional Stream Pipeline

```
          Data Source
      (Collection / Array)
                |
                v
            stream()
                |
                v
            filter()
                |
                v
              map()
                |
                v
            sorted()
                |
                v
            collect()
                |
                v
              Result
```


### c. Important Functional Stream Methods

| Intermediate Operations | Terminal Operations |
|---|---|
| filter() | forEach() |
| map() | collect() |
| flatMap() | reduce() |
| sorted() | count() |
| distinct() | min() |
| limit() | max() |
| skip() | findFirst() |
| peek() | anyMatch() |
| mapToInt() | allMatch() |
| mapToDouble() | noneMatch() |

Primitive streams such as IntStream and DoubleStream
also provide sum() and average() methods.


### d. Example

```java
import java.util.Arrays;
import java.util.List;
import java.util.stream.Collectors;

public class FunctionalStreamDemo {

    public static void main(String[] args) {

        List<Integer> list =
                Arrays.asList(10, 15, 20, 25, 30);

        List<Integer> result = list.stream()
                .filter(n -> n % 2 == 0)
                .map(n -> n * n)
                .collect(Collectors.toList());

        System.out.println(result);
    }
}
```

Output:

```
[100, 400, 900]
```


### e. Internal Working

```
Original Collection

[10, 15, 20, 25, 30]

          |
          | filter(n -> n % 2 == 0)
          v

[10, 20, 30]

          |
          | map(n -> n * n)
          v

[100, 400, 900]

          |
          | collect(Collectors.toList())
          v

New Collection
```

This diagram represents the logical transformation.

Internally, stream operations can process elements
one by one without creating intermediate collections.


### f. Example Using sum() and average()

```java
List<Integer> list = Arrays.asList(10, 20, 30, 40);

int sum = list.stream()
              .mapToInt(Integer::intValue)
              .sum();

double average = list.stream()
                     .mapToInt(Integer::intValue)
                     .average()
                     .orElse(0.0);

System.out.println(sum);

System.out.println(average);
```

Output:

```
100
25.0
```


---

## 2. File Handling

File handling is the process of creating, reading,
writing, updating, deleting and managing files
using a Java application.

Java provides:

- java.io
- java.nio
- java.nio.file


### a. Which Types of I/O Are Supported by Java?

```
                       Console I/O
                   System.in / System.out
                             |
                             |
  Server-Side Streams        |         File Streams
     Servlet / JSP           |       Binary / Character
              \              |              /
               \             |             /
                +-------------------------+
                |    Java Application     |
                +-------------------------+
               /             |             \
              /              |              \
       Socket-Based      Memory-Based     Piped Streams
          Streams           Streams       Between Threads
```


### b. What Is a Stream in Java I/O?

A stream is a data transfer medium between a Java
application and a data source or data destination.

It represents a sequence of data flowing in a direction.


### c. Data Source

A data source is the location from which a Java
application reads or receives data.

Examples:

- File
- Keyboard
- Memory
- Network connection
- Another thread

```
     Data Source
          |
          | Input Stream
          v
    Java Application
```


### d. Data Sink

A data sink is the destination where a Java
application writes or sends data.

Examples:

- File
- Console
- Memory
- Network connection

```
    Java Application
          |
          | Output Stream
          v
       Data Sink
```


### e. Input Stream vs Output Stream

| Input Stream | Output Stream |
|---|---|
| Reads data | Writes data |
| Source to application | Application to destination |
| Uses read() | Uses write() |
| InputStream / Reader | OutputStream / Writer |


---

## 3. Difference Between File Stream and Functional Stream

| Feature | File Stream | Functional Stream |
|---|---|---|
| Package | java.io | java.util.stream |
| Purpose | Data transfer | Data processing |
| Introduced | Java 1.0 onwards | Java 8 |
| Data | Bytes or characters | Elements or primitive values |
| Operations | read(), write() | filter(), map(), reduce() |
| Source | File or I/O device | Collection, array, file, etc. |
| Lambda support | Not its primary purpose | Yes |
| Lazy processing | Not a general feature | Supported |
| Parallel processing | Not directly supported | Supported |
| Exceptions | IOException | Depends on operation |
| Closing | Usually required | Required for resource-backed streams |
| Examples | FileReader, FileInputStream | Stream, IntStream |


### Memory Trick

```
File Stream       --> Transfer Data

Functional Stream --> Process Data
```


### Connection Between File Stream and Functional Stream

BufferedReader provides the lines() method, which
returns a functional Stream<String>.

```
        Text File
             |
             v
        FileReader
             |
             v
      BufferedReader
             |
             | lines()
             v
      Stream<String>
             |
             v
 filter() / map() / forEach()
```

Example:

```java
try (BufferedReader br =
        new BufferedReader(new FileReader("data.txt"))) {

    br.lines()
      .filter(line -> !line.isEmpty())
      .forEach(System.out::println);
}
```


---

## 4. Types of I/O Streams

Based on functionality:

```
                         I/O Streams
                              |
              +---------------+---------------+
              |                               |
         Node Streams                 Processing Streams
       (Device Handlers)               (Wrapper Streams)
                                              |
                         +--------------------+----------------+
                         |                    |                |
                  Buffering Streams    Conversion Streams  Other Filters
```


### a. Node Streams (Device Handling Streams)

Node streams are directly connected to a data
source or data destination.

- Act as device handlers.
- Responsible for actual data transfer.
- Can work independently.
- Buffering and conversion streams are optional.


### b. How Do Node Streams Act as Device Handlers?

Node streams handle three important types of devices:

1. Disk Storage Devices
2. Memory as a Device
3. Network Interface


#### 1. Disk Storage Devices

Node streams such as FileInputStream and
FileOutputStream communicate with the operating
system to access files stored on HDDs and SSDs.

```
           Java Application
                   |
                   v
              Node Stream
                   |
                   v
           Operating System
                   |
                   v
              File System
                   |
                   v
          Disk Storage Device
               HDD / SSD
```

| Binary Streams | Character Streams |
|---|---|
| FileInputStream | FileReader |
| FileOutputStream | FileWriter |

Example:

```java
FileInputStream in =
        new FileInputStream("data.bin");

FileOutputStream out =
        new FileOutputStream("output.bin");
```


#### 2. Memory as a Device

Memory-based streams treat blocks of memory
as data sources or destinations.

Instead of accessing physical files, these streams
read and write data using arrays or strings in memory.

```
          Java Application
                  |
                  v
             Node Stream
                  |
                  v
              Heap Memory
                  |
          +-------+-------+
          |               |
       byte[]           char[]
```

| Binary Streams | Character Streams |
|---|---|
| ByteArrayInputStream | CharArrayReader |
| ByteArrayOutputStream | CharArrayWriter |

Example:

```java
import java.io.ByteArrayInputStream;

public class MemoryStreamDemo {

    public static void main(String[] args) {

        byte[] data = {65, 66, 67};

        ByteArrayInputStream in =
                new ByteArrayInputStream(data);

        int value;

        while ((value = in.read()) != -1) {

            System.out.print((char) value);
        }
    }
}
```

Output:

```
ABC
```


#### 3. Network Interface

Socket-based streams communicate through the
operating system's networking stack and network
interface to transfer data over a network.

```java
socket.getInputStream();

socket.getOutputStream();
```

```
         Java Application 1
                  |
                  v
             OutputStream
                  |
                  v
                Socket
                  |
                  v
          OS Networking Stack
                  |
                  v
          Network Interface
                  |
          =================
               Network
          =================
                  |
                  v
          Network Interface
                  |
                  v
          OS Networking Stack
                  |
                  v
                Socket
                  |
                  v
             InputStream
                  |
                  v
         Java Application 2
```


### c. Summary of Device Handling Streams

| Device | Stream |
|---|---|
| Disk Storage Devices | FileInputStream, FileOutputStream |
| Memory as a Device | ByteArrayInputStream, CharArrayWriter |
| Network Interface | Socket input and output streams |


### d. Buffering Streams

Buffering streams temporarily store data in an
internal memory array called a buffer.

- Improve I/O performance.
- Reduce calls to underlying streams.
- Transfer data in larger blocks.
- Wrap another stream.
- Buffering is optional.


### e. Why Do We Need Buffering?

Without buffering:

```
Java Application
       |
       | write(A)
       v
FileOutputStream
       |
       v
      File

Java Application
       |
       | write(B)
       v
FileOutputStream
       |
       v
      File
```

With buffering:

```
Java Application
       |
       | write(A)
       | write(B)
       | write(C)
       | write(D)
       v
+-----------------------+
|        Buffer         |
|    A    B    C    D   |
+-----------------------+
       |
       | Block Transfer
       v
FileOutputStream
       |
       v
      File
```

Buffering reduces repeated calls to the underlying
stream. Actual disk access also depends on OS caching.


### f. Types of Buffering Streams

| Data Type | Input | Output |
|---|---|---|
| Binary | BufferedInputStream | BufferedOutputStream |
| Character | BufferedReader | BufferedWriter |


### g. What Is flush()?

flush() forces pending buffered output to be
passed to the underlying stream.

```java
out.flush();
```

- Does not close the stream.
- Stream can be used again.
- Closing standard buffered output streams also
  flushes pending output.
- Does not necessarily guarantee permanent disk storage.


### h. Conversion / Filtering Streams

Conversion streams convert data from one
representation into another.

| Class | Conversion |
|---|---|
| InputStreamReader | Bytes to characters |
| OutputStreamWriter | Characters to bytes |
| DataOutputStream | Primitive values to binary |
| DataInputStream | Binary to primitive values |
| ObjectOutputStream | Object state to serialized binary |
| ObjectInputStream | Serialized binary to objects |


### i. Byte-to-Character Conversion

```
Binary Input Stream
         |
         v
InputStreamReader
         |
         | Decoding
         v
Character Stream
         |
         v
Java Application
```


### j. Character-to-Byte Conversion

```
Java Application
         |
         v
Character Stream
         |
         v
OutputStreamWriter
         |
         | Encoding
         v
Binary Output Stream
```

Example:

```java
BufferedReader br = new BufferedReader(
        new InputStreamReader(System.in));
```

System.in:

Binary input stream.

InputStreamReader:

Converts bytes into characters.

BufferedReader:

Provides buffering and line-based reading.


### k. Node Stream vs Processing Stream

| Node Stream | Processing Stream |
|---|---|
| Directly connected to source or destination | Wraps another stream |
| Device handling | Additional functionality |
| Can work independently | Requires underlying stream |
| Transfers data | Buffers or converts data |
| FileInputStream | BufferedInputStream |
| FileWriter | BufferedWriter |


---

## 5. What Is a Pipe?

A pipe is a communication channel formed by
connecting an input stream and an output stream.

In Java, piped streams allow two threads within
the same application to exchange data.

- Used for inter-thread communication.
- One thread writes data.
- Another thread reads data.
- Uses an internal buffer.
- No physical file is required.
- Data is transferred in FIFO order.


### a. Internal Working of Pipe

```
          Thread 1
          Producer
              |
              | write()
              v
      PipedOutputStream
              |
              v
     +-------------------+
     |    Pipe Buffer    |
     |   A   B   C   D   |
     +-------------------+
              |
              v
       PipedInputStream
              |
              | read()
              v
          Thread 2
          Consumer
```

If the buffer is empty, the reader may wait.

If the buffer is full, the writer may wait.

Reading and writing should normally be performed
by separate threads to avoid deadlock.


### b. Types of Piped Streams

| Data Type | Input | Output |
|---|---|---|
| Binary | PipedInputStream | PipedOutputStream |
| Character | PipedReader | PipedWriter |


### c. Important Constructors

```java
PipedInputStream();

PipedInputStream(PipedOutputStream src);

PipedInputStream(PipedOutputStream src, int pipeSize);

PipedOutputStream();

PipedOutputStream(PipedInputStream snk);

PipedReader();

PipedReader(PipedWriter src);

PipedWriter();

PipedWriter(PipedReader snk);
```


### d. Connecting Piped Streams

Using constructor:

```java
PipedOutputStream out = new PipedOutputStream();

PipedInputStream in = new PipedInputStream(out);
```

Using connect():

```java
PipedOutputStream out = new PipedOutputStream();

PipedInputStream in = new PipedInputStream();

in.connect(out);
```


### e. Example Using Character Pipe

```java
import java.io.*;

public class PipeDemo {

    public static void main(String[] args)
            throws IOException, InterruptedException {

        PipedWriter pw = new PipedWriter();

        PipedReader pr = new PipedReader(pw);

        Thread producer = new Thread(() -> {

            try (PipedWriter writer = pw) {

                writer.write("Hello Java");

            } catch (IOException e) {

                e.printStackTrace();
            }
        });

        Thread consumer = new Thread(() -> {

            try (PipedReader reader = pr) {

                int data;

                while ((data = reader.read()) != -1) {

                    System.out.print((char) data);
                }

            } catch (IOException e) {

                e.printStackTrace();
            }
        });

        producer.start();

        consumer.start();

        producer.join();

        consumer.join();
    }
}
```

Output:

```
Hello Java
```


---

## 6. java.io Package

The java.io package provides classes and interfaces
for input and output operations.

Most traditional I/O operations can throw IOException.

IOException is a checked exception.


### Classification Based on Data Type

```
                           java.io
                              |
              +---------------+---------------+
              |                               |
       Binary Data Streams            Character Data Streams
          (Byte Streams)                  (Char Streams)
              |                               |
       +------+------+                 +------+------+
       |             |                 |             |
  InputStream   OutputStream         Reader        Writer
```


---

## 7. Binary Data Streams

Binary data streams transfer data in the form of bytes.

- One byte contains 8 bits.
- Used for images, audio, video, PDF and binary files.
- Used for serialized objects.
- Can also transfer raw bytes of text files.


### a. Binary Input Stream Hierarchy

```
InputStream (Abstract Class)
    |
    +-- FileInputStream
    |
    +-- ByteArrayInputStream
    |
    +-- PipedInputStream
    |
    +-- ObjectInputStream
    |
    +-- SequenceInputStream
    |
    +-- FilterInputStream
            |
            +-- BufferedInputStream
            |
            +-- DataInputStream
            |
            +-- PushbackInputStream
```


### b. Binary Output Stream Hierarchy

```
OutputStream (Abstract Class)
    |
    +-- FileOutputStream
    |
    +-- ByteArrayOutputStream
    |
    +-- PipedOutputStream
    |
    +-- ObjectOutputStream
    |
    +-- FilterOutputStream
            |
            +-- BufferedOutputStream
            |
            +-- DataOutputStream
            |
            +-- PrintStream
```

These diagrams show the important classes,
not every class in java.io.


### c. Important Binary Stream Classes

| Purpose | Input | Output |
|---|---|---|
| File | FileInputStream | FileOutputStream |
| Memory | ByteArrayInputStream | ByteArrayOutputStream |
| Pipe | PipedInputStream | PipedOutputStream |
| Buffering | BufferedInputStream | BufferedOutputStream |
| Primitive data | DataInputStream | DataOutputStream |
| Object | ObjectInputStream | ObjectOutputStream |


### d. InputStream Class

InputStream is the abstract superclass of
binary input streams.

Important methods:

| Method | Description |
|---|---|
| int read() | Reads one byte or returns -1 |
| int read(byte[] b) | Reads bytes into an array |
| int read(byte[] b, int off, int len) | Reads up to len bytes |
| long skip(long n) | Attempts to skip bytes |
| int available() | Estimates bytes readable without blocking |
| void close() | Closes stream |
| void mark(int limit) | Marks current position if supported |
| void reset() | Returns to marked position if supported |
| boolean markSupported() | Checks mark/reset support |


### e. Why Does read() Return int Instead of byte?

Java byte range:

-128 to 127

InputStream.read() must represent:

- All 256 possible byte values (0 to 255).
- -1 to indicate EOF.

Therefore, read() returns int.


### f. OutputStream Class

OutputStream is the abstract superclass of
binary output streams.

| Method | Description |
|---|---|
| void write(int b) | Writes lowest 8 bits |
| void write(byte[] b) | Writes entire byte array |
| void write(byte[] b, int off, int len) | Writes part of array |
| void flush() | Flushes pending output |
| void close() | Closes stream |


### g. FileInputStream (FIS)

Used to read binary data from a file.

Constructors:

```java
FileInputStream(String fileName);

FileInputStream(File file);

FileInputStream(FileDescriptor fdObj);
```

Important methods:

```java
int read();

int read(byte[] b);

int read(byte[] b, int off, int len);

long skip(long n);

int available();

void close();
```


### h. FileOutputStream (FOS)

Used to write binary data into a file.

Constructors:

```java
FileOutputStream(String fileName);

FileOutputStream(String fileName, boolean append);

FileOutputStream(File file);

FileOutputStream(File file, boolean append);

FileOutputStream(FileDescriptor fdObj);
```

Important methods:

```java
void write(int b);

void write(byte[] b);

void write(byte[] b, int off, int len);

void close();
```

Overwrite mode:

```java
FileOutputStream out =
        new FileOutputStream("data.bin");
```

Append mode:

```java
FileOutputStream out =
        new FileOutputStream("data.bin", true);
```

Both can create the file if it does not exist.


### i. BufferedInputStream (BIS)

Used to read binary data in a buffered manner.

Constructors:

```java
BufferedInputStream(InputStream in);

BufferedInputStream(InputStream in, int size);
```

Important methods:

```java
int read();

int read(byte[] b, int off, int len);

int available();

long skip(long n);

void mark(int readlimit);

void reset();

void close();
```


### j. BufferedOutputStream (BOS)

Used to write binary data in a buffered manner.

Constructors:

```java
BufferedOutputStream(OutputStream out);

BufferedOutputStream(OutputStream out, int size);
```

Important methods:

```java
void write(int b);

void write(byte[] b, int off, int len);

void flush();

void close();
```


### k. Memory-Based Binary Streams

| Class | Constructor | Important Methods |
|---|---|---|
| ByteArrayInputStream | ByteArrayInputStream(byte[] b) | read(), reset(), available() |
| ByteArrayInputStream | ByteArrayInputStream(byte[] b, int off, int len) | read(), skip() |
| ByteArrayOutputStream | ByteArrayOutputStream() | write(), toByteArray(), size() |
| ByteArrayOutputStream | ByteArrayOutputStream(int size) | reset(), writeTo(), toString() |


### l. Example: Copying a Binary File

Chain of I/O streams:

```
          Source Binary File
                   |
                   v
           FileInputStream
                   |
                   v
         BufferedInputStream
                   |
                   v
           Java Application
                   |
                   v
         BufferedOutputStream
                   |
                   v
           FileOutputStream
                   |
                   v
        Destination Binary File
```

Program:

```java
import java.io.*;
import java.util.Scanner;

public class CopyBinaryFile {

    public static void main(String[] args) {

        try (Scanner sc = new Scanner(System.in)) {

            System.out.println("Enter source file name");

            String srcFile = sc.nextLine();

            System.out.println("Enter destination file name");

            String destFile = sc.nextLine();

            try (BufferedInputStream in =
                    new BufferedInputStream(
                        new FileInputStream(srcFile));

                 BufferedOutputStream out =
                    new BufferedOutputStream(
                        new FileOutputStream(destFile))) {

                byte[] buffer = new byte[4096];

                int count;

                while ((count = in.read(buffer)) != -1) {

                    out.write(buffer, 0, count);
                }
            }

            System.out.println("Binary file copied successfully");

        } catch (IOException e) {

            e.printStackTrace();
        }
    }
}
```

Always use different source and destination files.


### m. Why Use write(buffer, 0, count)?

The last read operation may fill only part of
the byte array.

```
Buffer Capacity = 4096 bytes

Last Read = 100 bytes
```

Correct:

```java
out.write(buffer, 0, count);
```

Incorrect:

```java
out.write(buffer);
```

The incorrect approach may write unused or
previously stored bytes from the buffer.


---

## 8. Character Data Streams

Character streams transfer data in the form of
characters.

- Used for text files.
- Support character encoding and decoding.
- Suitable for TXT, CSV, JSON and XML files.
- Java char represents a 16-bit UTF-16 code unit.
- Some Unicode characters require two char values.


### a. Character Input Stream Hierarchy

```
Reader (Abstract Class)
    |
    +-- InputStreamReader
    |       |
    |       +-- FileReader
    |
    +-- BufferedReader
    |       |
    |       +-- LineNumberReader
    |
    +-- CharArrayReader
    |
    +-- StringReader
    |
    +-- PipedReader
    |
    +-- FilterReader
            |
            +-- PushbackReader
```


### b. Character Output Stream Hierarchy

```
Writer (Abstract Class)
    |
    +-- OutputStreamWriter
    |       |
    |       +-- FileWriter
    |
    +-- BufferedWriter
    |
    +-- PrintWriter
    |
    +-- CharArrayWriter
    |
    +-- StringWriter
    |
    +-- PipedWriter
    |
    +-- FilterWriter
```


### c. Important Character Stream Classes

| Purpose | Input | Output |
|---|---|---|
| File | FileReader | FileWriter |
| Memory | CharArrayReader | CharArrayWriter |
| String | StringReader | StringWriter |
| Pipe | PipedReader | PipedWriter |
| Buffering | BufferedReader | BufferedWriter |
| Formatted output | - | PrintWriter |
| Conversion | InputStreamReader | OutputStreamWriter |


### d. Reader Class

Reader is the abstract superclass of
character input streams.

| Method | Description |
|---|---|
| int read() | Reads one UTF-16 code unit or -1 |
| int read(char[] cbuf) | Reads characters into array |
| int read(char[] cbuf, int off, int len) | Reads part of array |
| boolean ready() | Checks whether reading can proceed without blocking |
| long skip(long n) | Skips characters |
| void close() | Closes reader |
| void mark(int limit) | Marks position if supported |
| void reset() | Resets to marked position if supported |


### e. Writer Class

Writer is the abstract superclass of
character output streams.

| Method | Description |
|---|---|
| void write(int c) | Writes one character |
| void write(char[] cbuf) | Writes character array |
| void write(char[] cbuf, int off, int len) | Writes part of array |
| void write(String str) | Writes string |
| void write(String str, int off, int len) | Writes part of string |
| Writer append(CharSequence csq) | Appends characters |
| void flush() | Flushes pending output |
| void close() | Closes writer |


### f. FileReader (FR)

Used to read character data from a text file.

Constructors:

```java
FileReader(String fileName);

FileReader(File file);

FileReader(FileDescriptor fd);
```

Important methods:

```java
int read();

int read(char[] cbuf);

int read(char[] cbuf, int off, int len);

boolean ready();

void close();
```

FileReader uses the default charset in Java 8.

Java 11 added constructors accepting a Charset.


### g. FileWriter (FW)

Used to write character data into a text file.

Constructors:

```java
FileWriter(String fileName);

FileWriter(String fileName, boolean append);

FileWriter(File file);

FileWriter(File file, boolean append);

FileWriter(FileDescriptor fd);
```

Important methods:

```java
void write(int c);

void write(String str);

void write(char[] cbuf);

void flush();

void close();
```

Overwrite mode:

```java
FileWriter fw = new FileWriter("data.txt");
```

Append mode:

```java
FileWriter fw = new FileWriter("data.txt", true);
```


### h. BufferedReader (BR)

Used to read character data in a buffered manner.

Constructors:

```java
BufferedReader(Reader r);

BufferedReader(Reader r, int size);
```

Important methods:

| Method | Description |
|---|---|
| int read() | Reads one character |
| int read(char[] cbuf, int off, int len) | Reads multiple characters |
| String readLine() | Reads one line |
| Stream<String> lines() | Returns functional stream of lines |
| boolean ready() | Checks readiness |
| void mark(int limit) | Marks current position |
| void reset() | Resets position |
| void close() | Closes reader |


#### readLine()

```java
public String readLine() throws IOException;
```

- Reads one line at a time.
- Does not include line termination characters.
- Returns null when EOF is reached.


#### lines()

```java
public Stream<String> lines();
```

- Introduced in Java 8.
- Returns a functional Stream<String>.
- Supports filter(), map(), forEach(), etc.
- Reads lines lazily.
- BufferedReader must remain open during processing.


### i. BufferedWriter (BW)

Used to write character data in a buffered manner.

Constructors:

```java
BufferedWriter(Writer w);

BufferedWriter(Writer w, int size);
```

Important methods:

```java
void write(int c);

void write(char[] cbuf, int off, int len);

void write(String str, int off, int len);

void newLine();

void flush();

void close();
```

newLine() writes the platform-specific line separator.


### j. PrintWriter (PW)

Used to write character data in a convenient
and formatted manner.

Constructors:

```java
PrintWriter(Writer w);

PrintWriter(Writer w, boolean autoFlush);

PrintWriter(OutputStream out);

PrintWriter(OutputStream out, boolean autoFlush);

PrintWriter(String fileName);

PrintWriter(File file);
```

Important methods:

```java
void print(int i);

void print(double d);

void print(String str);

void print(Object obj);

void println();

void println(String str);

void println(Object obj);

PrintWriter printf(String format, Object... args);

PrintWriter format(String format, Object... args);

void write(String str);

void flush();

boolean checkError();

void close();
```


### k. Character Conversion Streams

Constructors:

```java
InputStreamReader(InputStream in);

InputStreamReader(InputStream in, Charset cs);

InputStreamReader(InputStream in, String charsetName);

OutputStreamWriter(OutputStream out);

OutputStreamWriter(OutputStream out, Charset cs);

OutputStreamWriter(OutputStream out, String charsetName);
```

Example using UTF-8:

```java
BufferedReader br = new BufferedReader(
        new InputStreamReader(
            new FileInputStream("data.txt"),
            StandardCharsets.UTF_8));
```

Required import:

```java
import java.nio.charset.StandardCharsets;
```


### l. Binary Stream vs Character Stream

| Feature | Binary Stream | Character Stream |
|---|---|---|
| Data unit | Byte | UTF-16 code unit |
| Size | 8 bits | 16 bits per char |
| Input superclass | InputStream | Reader |
| Output superclass | OutputStream | Writer |
| File type | Any raw file | Text files |
| Encoding | No automatic text conversion | Encoding and decoding |
| EOF using read() | -1 | -1 |
| Examples | FileInputStream | FileReader |


---

## 9. Chaining of I/O Streams

Chaining means connecting multiple I/O streams
to provide additional functionality.

A processing stream wraps another stream.

This is an example of the Decorator Design Pattern.


### a. General Structure

```
      Data Source
           |
           v
       Node Stream
           |
           v
    Processing Stream
           |
           v
    Java Application
```


### b. Example

```java
BufferedReader br =
        new BufferedReader(
            new FileReader("data.txt"));
```


### c. Internal Object Creation

```
STACK                         HEAP

br --------------------> BufferedReader Object
                                  |
                                  | Reader reference
                                  v
                           FileReader Object
                                  |
                                  v
                              Text File
```

FileReader:

Responsible for accessing and decoding the file.

BufferedReader:

Provides buffering and line-based reading.


### d. Advantages of Chaining

- Improved performance.
- Data conversion.
- Formatted output.
- Primitive data storage.
- Object serialization.
- Reusable combinations of streams.


---

## 10. Reading Data from a Text File

### Objective

Read data from a text file in a buffered manner
until EOF and display the data.


### a. Chain of I/O Streams

```
                  Text File
                      |
                      v
          FileReader(String fileName)
                      |
                      | Node Stream
                      v
            Character Data
                      |
                      v
          BufferedReader(Reader r)
                      |
                      | Buffering Stream
                      v
              Java Application
                      |
                      v
               Console Output
```


### b. Traditional Approach Using readLine()

```java
import java.io.BufferedReader;
import java.io.FileReader;
import java.util.Scanner;

public class ReadTextFile {

    public static void main(String[] args) {

        try (Scanner sc = new Scanner(System.in);

             BufferedReader br =
                 new BufferedReader(
                     new FileReader(sc.nextLine()))) {

            String line = null;

            while ((line = br.readLine()) != null) {

                System.out.println(line);
            }

            System.out.println("Data read over");

        } catch (Exception e) {

            e.printStackTrace();
        }

        System.out.println("Main over...!");
    }
}
```

data.txt:

```
Hello Java
Welcome to File Handling
Java I/O Streams
```

Input:

```
data.txt
```

Output:

```
Hello Java
Welcome to File Handling
Java I/O Streams
Data read over
Main over...!
```


### c. Internal Working of while Loop

```
             Start
               |
               v
      line = br.readLine()
               |
               v
        Is line != null?
           /         \
         Yes          No
          |            |
          v            v
     Print line       EOF
          |            |
          |            v
          |           End
          |
          +----> Read next line
```


### d. Functional Approach Using lines()

```java
import java.io.BufferedReader;
import java.io.FileReader;
import java.util.Scanner;

public class ReadTextFileUsingStream {

    public static void main(String[] args) {

        try (Scanner sc = new Scanner(System.in);

             BufferedReader br =
                 new BufferedReader(
                     new FileReader(sc.nextLine()))) {

            br.lines()
              .forEach(System.out::println);

            System.out.println("Data read over");

        } catch (Exception e) {

            e.printStackTrace();
        }

        System.out.println("Main over...!");
    }
}
```


### e. Traditional vs Functional Approach

Traditional:

```java
String line = null;

while ((line = br.readLine()) != null) {

    System.out.println(line);
}
```

Functional:

```java
br.lines().forEach(System.out::println);
```


---

## 11. Copying a Text File Using Buffering

### Objective

Read data from a source text file and write
it into a destination text file.


### a. Which I/O Streams Are Required?

Reading:

- FileReader
- BufferedReader

Writing:

- FileWriter
- PrintWriter


### b. Chain of I/O Streams

```
                 Source Text File
                         |
                         v
             FileReader(String fileName)
                         |
                         v
             BufferedReader(Reader r)
                         |
                         v
                 Java Application
                         |
                         v
               PrintWriter(Writer w)
                         |
                         v
        FileWriter(String fileName, boolean append)
                         |
                         v
               Destination Text File
```


### c. Functional Style

Classroom example:

```java
br.lines().forEach(line -> pw.println(line));
```

Using method reference:

```java
br.lines().forEach(pw::println);
```


### d. Complete Program

```java
import java.io.BufferedReader;
import java.io.FileReader;
import java.io.FileWriter;
import java.io.PrintWriter;
import java.util.Scanner;

public class CopyTextFile {

    public static void main(String[] args) {

        try (Scanner sc = new Scanner(System.in)) {

            System.out.println("Enter source file name");

            String srcFile = sc.nextLine();

            System.out.println("Enter destination file name");

            String destFile = sc.nextLine();

            try (BufferedReader br =
                    new BufferedReader(
                        new FileReader(srcFile));

                 PrintWriter pw =
                    new PrintWriter(
                        new FileWriter(destFile, true))) {

                br.lines()
                  .forEach(line -> pw.println(line));

                if (pw.checkError()) {

                    throw new java.io.IOException(
                            "Error while writing file");
                }
            }

            System.out.println("Data copy over");

        } catch (Exception e) {

            e.printStackTrace();
        }
    }
}
```

Source file:

```
Hello Java
File Handling
Core Java
```

Input:

```
Enter source file name
source.txt

Enter destination file name
destination.txt
```

Output:

```
Data copy over
```

Destination file:

```
Hello Java
File Handling
Core Java
```

The output assumes the destination file was empty.


### e. Difference Between print() and println()

```java
br.lines().forEach(line -> pw.print(line));
```

Output:

```
Hello JavaFile HandlingCore Java
```

Using println():

```java
br.lines().forEach(line -> pw.println(line));
```

Output:

```
Hello Java
File Handling
Core Java
```

This is a line-based text copy, not necessarily
an exact byte-for-byte copy.


---

## 12. Why PrintWriter Instead of BufferedWriter?

PrintWriter provides convenient methods to write
primitive values, strings and objects.


### a. BufferedWriter vs PrintWriter

| Feature | BufferedWriter | PrintWriter |
|---|---|---|
| write() | Yes | Yes |
| print() | No | Yes |
| println() | No | Yes |
| printf() | No | Yes |
| newLine() | Yes | No |
| Custom buffer size | Yes | Not directly |
| Auto-flushing option | No | Yes |
| IOException during writing | Propagates exception | Records error internally |
| Error checking | try-catch | checkError() |
| Main purpose | Buffering | Convenient formatted output |


### b. Writing Primitive Values

Using BufferedWriter:

```java
try (BufferedWriter bw =
        new BufferedWriter(new FileWriter("data.txt"))) {

    bw.write(String.valueOf(100));

    bw.newLine();

    bw.write(String.valueOf(99.50));
}
```

Using PrintWriter:

```java
try (PrintWriter pw =
        new PrintWriter(new FileWriter("data.txt"))) {

    pw.println(100);

    pw.println(99.50);
}
```

PrintWriter automatically converts primitive
values into their string representations.


### c. Difference Between write() and print()

```java
pw.write(65);
```

Writes character A.

```java
pw.print(65);
```

Writes string 65.

```
write(65) --> A

print(65) --> 65
```


### d. Formatted Output

```java
try (PrintWriter pw =
        new PrintWriter("product.txt")) {

    pw.printf("Product ID : %d%n", 101);

    pw.printf("Name       : %s%n", "Laptop");

    pw.printf("Price      : %.2f%n", 55000.00);
}
```

File content:

```
Product ID : 101
Name       : Laptop
Price      : 55000.00
```


### e. Auto-Flushing

```java
PrintWriter pw = new PrintWriter(writer, true);
```

When autoFlush is true, flushing occurs when:

- println()
- printf()
- format()

Calling print() or write() does not automatically
trigger auto-flushing.


### f. Can We Use Both Together?

Yes.

```java
PrintWriter pw = new PrintWriter(
        new BufferedWriter(
            new FileWriter("data.txt")));
```

```
Java Application
        |
        v
   PrintWriter
        |
        v
  BufferedWriter
        |
        v
    FileWriter
        |
        v
     Text File
```

PrintWriter provides convenient formatted output.

BufferedWriter provides explicit buffering.


---

## 13. Try-With-Resources

Try-with-resources was introduced in Java 7.

It automatically closes resources after execution
of the try block, even if an exception occurs.

Most standard Java I/O streams implement Closeable.

Closeable extends AutoCloseable.


### a. Hierarchy

```
             AutoCloseable
                   |
                   v
               Closeable
                   |
       +-----------+-----------+-----------+
       |           |           |           |
  InputStream  OutputStream  Reader      Writer
```


### b. Example

```java
try (BufferedReader br =
        new BufferedReader(new FileReader("data.txt"))) {

    System.out.println(br.readLine());

} catch (IOException e) {

    e.printStackTrace();
}
```

No separate finally block is required.

Closing BufferedReader also closes the underlying
FileReader.


### c. Important Points

- Multiple resources are closed in reverse order
  of initialization.
- Resources must implement AutoCloseable.
- Helps prevent resource leaks.
- Closing Scanner wrapping System.in also closes
  System.in.
- Avoid closing System.in if it is required again.


---

## 14. Reading and Writing Binary Data

### Objective

Write a Java application to store product details
(Map<Integer, Product>) in a binary file in a
buffered manner.


### a. Which Node Streams Are Required?

- FileInputStream (FIS)
- FileOutputStream (FOS)


### b. Which Buffering Streams Are Required?

- BufferedInputStream (BIS)
- BufferedOutputStream (BOS)


### c. Initial Chain of I/O Streams

```
Java Application
        |
        v
BufferedOutputStream
        |
        v
FileOutputStream
        |
        v
    Binary File
```

Code:

```java
BufferedOutputStream out =
        new BufferedOutputStream(
            new FileOutputStream(fileName));
```


### d. Product Class Structure

```
Product
    |
    +-- int id
    |
    +-- String name
    |
    +-- Category productCategory
    |
    +-- LocalDate manufactureDate
    |
    +-- double price
```


### e. Need for Filtering / Conversion Streams

BufferedOutputStream accepts binary data.

However, Product contains different data types:

- int
- String
- Category
- LocalDate
- double

BufferedOutputStream does not provide:

```java
writeInt();

writeDouble();

writeUTF();
```

Without conversion streams, the programmer must
manually convert every field into binary data.

Solution:

Use DataOutputStream.


### f. Updated Chain of I/O Streams

```
            Java Application
                    |
                    | Product Details
                    v
            DataOutputStream
                    |
                    | Conversion
                    v
            BufferedOutputStream
                    |
                    | Buffering
                    v
             FileOutputStream
                    |
                    | Device Handling
                    v
                Binary File
```

Memory trick:

```
DOS --> Conversion

BOS --> Buffering

FOS --> Device Handling
```


---

## 15. DataOutputStream (DOS)

DataOutputStream is a binary processing stream.

Used to write primitive values and strings into
a machine-independent binary representation.


### a. Hierarchy

```
OutputStream
      |
FilterOutputStream
      |
DataOutputStream
      |
      +-- implements DataOutput
```


### b. Constructor

```java
DataOutputStream(OutputStream out);
```

out represents the destination binary output stream.


### c. Important Methods

| Method | Description | Size |
|---|---|---|
| writeBoolean(boolean v) | Writes boolean | 1 byte |
| writeByte(int v) | Writes byte | 1 byte |
| writeShort(int v) | Writes short | 2 bytes |
| writeChar(int v) | Writes char | 2 bytes |
| writeInt(int v) | Writes integer | 4 bytes |
| writeLong(long v) | Writes long | 8 bytes |
| writeFloat(float v) | Writes float | 4 bytes |
| writeDouble(double v) | Writes double | 8 bytes |
| writeUTF(String s) | Writes modified UTF-8 string | Variable |
| writeChars(String s) | Writes UTF-16 code units | 2 bytes per char |
| writeBytes(String s) | Writes low 8 bits of each char | 1 byte per char |
| size() | Number of bytes written, capped at Integer.MAX_VALUE | - |
| flush() | Flushes output | - |
| close() | Closes stream | - |


### d. writeUTF() vs writeChars() vs writeBytes()

| Method | Description |
|---|---|
| writeUTF() | Writes length followed by modified UTF-8 data |
| writeChars() | Writes each char using two bytes |
| writeBytes() | Writes lowest eight bits of each char |

writeUTF() supports readUTF() for restoration.

The encoded string length must not exceed
65,535 bytes.

writeBytes() may lose information for non-ASCII text.


### e. Internal Binary Representation

```java
out.writeInt(101);
```

101 is stored using four bytes in big-endian order.

```
00000000  00000000  00000000  01100101

 Byte 1    Byte 2    Byte 3    Byte 4
```

This is different from writing the text "101".


### f. Simple Example

```java
import java.io.*;

public class WriteBinaryData {

    public static void main(String[] args)
            throws IOException {

        try (DataOutputStream out =
                new DataOutputStream(
                    new BufferedOutputStream(
                        new FileOutputStream("data.bin")))) {

            out.writeInt(101);

            out.writeUTF("Laptop");

            out.writeDouble(55000);

            out.writeBoolean(true);
        }

        System.out.println("Data stored");
    }
}
```

Output:

```
Data stored
```


---

## 16. DataInputStream (DIS)

DataInputStream is a binary processing stream.

Used to read primitive values and strings from
a compatible binary representation.


### a. Hierarchy

```
InputStream
      |
FilterInputStream
      |
DataInputStream
      |
      +-- implements DataInput
```


### b. Constructor

```java
DataInputStream(InputStream in);
```


### c. Important Methods

| Method | Return Type |
|---|---|
| readBoolean() | boolean |
| readByte() | byte |
| readUnsignedByte() | int |
| readShort() | short |
| readUnsignedShort() | int |
| readChar() | char |
| readInt() | int |
| readLong() | long |
| readFloat() | float |
| readDouble() | double |
| readUTF() | String |
| readFully(byte[] b) | void |
| skipBytes(int n) | int |
| close() | void |


### d. Chain of I/O Streams

```
                Binary File
                     |
                     v
              FileInputStream
                     |
                     v
            BufferedInputStream
                     |
                     v
              DataInputStream
                     |
                     | Binary to Java Values
                     v
             Java Application
```


### e. Important Rule

Data must be read in the same order and
compatible data types in which it was written.

Writing:

```java
out.writeInt(101);

out.writeUTF("Laptop");

out.writeDouble(55000);
```

Reading:

```java
int id = in.readInt();

String name = in.readUTF();

double price = in.readDouble();
```

Changing the order may produce incorrect data
or exceptions.


### f. Simple Example

```java
import java.io.*;

public class ReadBinaryData {

    public static void main(String[] args)
            throws IOException {

        try (DataInputStream in =
                new DataInputStream(
                    new BufferedInputStream(
                        new FileInputStream("data.bin")))) {

            System.out.println(in.readInt());

            System.out.println(in.readUTF());

            System.out.println(in.readDouble());

            System.out.println(in.readBoolean());
        }
    }
}
```

Output:

```
101
Laptop
55000.0
true
```


### g. EOFException

EOFException occurs when the input stream ends
before a required value can be completely read.

```
Exception
    |
IOException
    |
EOFException
```

It is a checked exception.

DataInputStream methods such as readInt(),
readDouble() and readUTF() can throw EOFException.

Do not use available() as a general EOF test.


---

## 17. File Class and File Validation

Before attaching input streams to a file,
we should validate:

1. Whether the file exists.
2. Whether it is a regular file.
3. Whether it has read permission.

Java provides java.io.File for these operations.


### a. File Class

File is an abstract representation of file
and directory pathnames.

```java
public class File extends Object
        implements Serializable, Comparable<File>
```

File does not directly read or write file contents.


### b. Constructors

```java
File(String pathname);

File(String parent, String child);

File(File parent, String child);

File(URI uri);
```


### c. Important Methods

| Method | Description |
|---|---|
| exists() | Checks path existence |
| isFile() | Checks whether it is a regular file |
| isDirectory() | Checks whether it is a directory |
| canRead() | Checks read permission |
| canWrite() | Checks write permission |
| getName() | Returns file name |
| getPath() | Returns pathname |
| getAbsolutePath() | Returns absolute pathname |
| length() | Returns file size in bytes |
| createNewFile() | Creates empty file if absent |
| mkdir() | Creates one directory |
| mkdirs() | Creates missing parent directories |
| delete() | Deletes file or empty directory |
| list() | Returns directory entry names |
| listFiles() | Returns directory entries as File objects |
| renameTo(File dest) | Attempts to rename or move file |


### d. Classroom Example: File Validation

```java
File file = new File(fileName);

if (file.exists() && file.isFile() && file.canRead()) {

    // Valid file

    // Continue to attach data streams

} else {

    // Invalid file name

    return new HashMap<>();
}
```

This validation is used in restoreProductDetails().

File validation does not eliminate the possibility
of IOException when opening the file.


---

## 18. Complete Example: Storing and Restoring Product Details

### Objective

1. Store product details in a binary file.
2. Restore product details from a binary file.
3. Use DataOutputStream and DataInputStream.
4. Use buffering streams.
5. Store products in Map<Integer, Product>.


### a. Design Steps

```
1. Core Classes
       |
       +-- Category.java
       |
       +-- Product.java

2. CollectionUtils
       |
       +-- populateData()
       |
       +-- populateMapFromList()

3. IOUtils
       |
       +-- storeProductDetails()
       |
       +-- restoreProductDetails()

4. Tester Classes
       |
       +-- StoreDetails.java
       |
       +-- RestoreDetails.java
```


### b. Project Structure

```
ProductManagement/
    |
    +-- src/
          |
          +-- com.app.core/
          |       |
          |       +-- Category.java
          |       |
          |       +-- Product.java
          |
          +-- utils/
          |       |
          |       +-- CollectionUtils.java
          |       |
          |       +-- IOUtils.java
          |
          +-- tester/
                  |
                  +-- StoreDetails.java
                  |
                  +-- RestoreDetails.java
```


### c. Category.java

```java
package com.app.core;

public enum Category {

    ELECTRONICS,
    CLOTHING,
    FOOD,
    STATIONERY
}
```


### d. Product.java

```java
package com.app.core;

import java.time.LocalDate;

public class Product {

    private int id;

    private String name;

    private Category productCategory;

    private LocalDate manufactureDate;

    private double price;


    public Product(int id, String name,
                   Category productCategory,
                   LocalDate manufactureDate,
                   double price) {

        super();

        this.id = id;

        this.name = name;

        this.productCategory = productCategory;

        this.manufactureDate = manufactureDate;

        this.price = price;
    }


    public int getId() {

        return id;
    }


    public String getName() {

        return name;
    }


    public Category getProductCategory() {

        return productCategory;
    }


    public LocalDate getManufactureDate() {

        return manufactureDate;
    }


    public double getPrice() {

        return price;
    }


    @Override
    public String toString() {

        return "Product [id=" + id
                + ", name=" + name
                + ", productCategory=" + productCategory
                + ", manufactureDate=" + manufactureDate
                + ", price=" + price + "]";
    }
}
```


### e. CollectionUtils.java

```java
package utils;

import java.time.LocalDate;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

import com.app.core.Category;
import com.app.core.Product;

public interface CollectionUtils {

    static List<Product> populateData() {

        List<Product> list = new ArrayList<>();

        list.add(new Product(
                101,
                "Laptop",
                Category.ELECTRONICS,
                LocalDate.parse("2025-01-10"),
                55000));

        list.add(new Product(
                102,
                "Shirt",
                Category.CLOTHING,
                LocalDate.parse("2025-02-15"),
                1500));

        list.add(new Product(
                103,
                "Notebook",
                Category.STATIONERY,
                LocalDate.parse("2025-03-20"),
                100));

        return list;
    }


    static Map<Integer, Product> populateMapFromList(
            List<Product> list) {

        Map<Integer, Product> map = new HashMap<>();

        list.forEach(p -> map.put(p.getId(), p));

        return map;
    }
}
```

Category constants and sample product values
are added to complete the classroom example.


### f. IOUtils.java

Classroom example using static methods inside
an interface.

```java
package utils;

import java.io.*;
import java.time.LocalDate;
import java.util.HashMap;
import java.util.Map;

import com.app.core.Category;
import com.app.core.Product;

public interface IOUtils {

    // Add a static method to store product details
    // in a binary file

    static void storeProductDetails(
            Map<Integer, Product> map,
            String fileName) throws IOException {

        // Java App --> DOS --> BOS --> FOS --> File

        try (DataOutputStream out =
                new DataOutputStream(
                    new BufferedOutputStream(
                        new FileOutputStream(fileName)))) {

            // Write product details

            map.forEach((k, v) -> {

                try {

                    // int id, String name,
                    // Category productCategory,
                    // LocalDate manufactureDate,
                    // double price

                    out.writeInt(v.getId());

                    out.writeUTF(v.getName());

                    out.writeUTF(
                        v.getProductCategory().toString());

                    out.writeUTF(
                        v.getManufactureDate().toString());

                    out.writeDouble(v.getPrice());

                } catch (IOException e) {

                    System.out.println("err in writing " + e);
                }
            });
        }
    }


    // Add a static method to restore map of
    // products from a binary file

    static Map<Integer, Product> restoreProductDetails(
            String fileName) throws IOException {

        // Validations

        // Create File class instance for validation

        File file = new File(fileName);

        if (file.exists() && file.isFile() && file.canRead()) {

            // Valid file
            // Continue to attach data streams

            // Java App <-- DIS <-- BIS <-- FIS <-- File

            HashMap<Integer, Product> map = new HashMap<>();

            try (DataInputStream in =
                    new DataInputStream(
                        new BufferedInputStream(
                            new FileInputStream(file)))) {

                while (true) {

                    int id = in.readInt();

                    map.put(id, new Product(
                            id,
                            in.readUTF(),
                            Category.valueOf(in.readUTF()),
                            LocalDate.parse(in.readUTF()),
                            in.readDouble()));
                }

            } catch (EOFException e) {

                System.out.println("Data read complete...");

                return map;
            }

        } else {

            // Invalid file name: return empty Map

            return new HashMap<>();
        }
    }
}
```

The above implementation follows the classroom code.

For production applications, writing errors should
be propagated instead of only printing them.

Catching EOFException around the complete reading
loop can hide a partially written final record.


### g. Why Use an Interface for IOUtils?

Java 8 introduced static methods in interfaces.

Therefore, utility methods can be defined inside
an interface without creating an object.

```java
IOUtils.storeProductDetails(map, fileName);
```

Using static import:

```java
import static utils.IOUtils.storeProductDetails;
```

Then directly call:

```java
storeProductDetails(map, fileName);
```

A utility class is also a valid alternative.


### h. Why Is try-catch Required Inside Lambda?

Map.forEach() accepts BiConsumer.

SAM of BiConsumer:

```java
void accept(T t, U u);
```

BiConsumer.accept() does not declare IOException.

However, DataOutputStream methods can throw
IOException.

```
Map.forEach()
      |
      v
BiConsumer<K, V>
      |
      v
accept(K k, V v)
      |
      | Does not declare IOException
      |
      v
DataOutputStream.writeInt()
      |
      | Throws IOException
      |
      v
Handle Exception Inside Lambda
```

Therefore, IOException must be handled inside
the lambda or converted into an unchecked exception.


### i. StoreDetails.java

```java
package tester;

import java.util.Scanner;

import static utils.CollectionUtils.*;
import static utils.IOUtils.storeProductDetails;

public class StoreDetails {

    public static void main(String[] args) {

        try (Scanner sc = new Scanner(System.in)) {

            System.out.println(
                "Enter bin file name to store product details");

            storeProductDetails(
                    populateMapFromList(populateData()),
                    sc.nextLine());

            System.out.println("Products stored...");

        } catch (Exception e) {

            e.printStackTrace();
        }
    }
}
```

Input:

```
Enter bin file name to store product details
products.bin
```

Output:

```
Products stored...
```


### j. Internal Working of Product Storage

```
Map<Integer, Product>
          |
          | map.forEach()
          v
      Product Object
          |
          +-- id
          |     |
          |     +-- writeInt()
          |
          +-- name
          |     |
          |     +-- writeUTF()
          |
          +-- productCategory
          |     |
          |     +-- toString() --> writeUTF()
          |
          +-- manufactureDate
          |     |
          |     +-- toString() --> writeUTF()
          |
          +-- price
                |
                +-- writeDouble()
                         |
                         v
                  DataOutputStream
                         |
                         v
                 BufferedOutputStream
                         |
                         v
                  FileOutputStream
                         |
                         v
                     products.bin
```


### k. Binary File Record Structure

```
Product 1

+------+--------+----------+----------+--------+
|  ID  |  Name  | Category |   Date   | Price  |
+------+--------+----------+----------+--------+

Product 2

+------+--------+----------+----------+--------+
|  ID  |  Name  | Category |   Date   | Price  |
+------+--------+----------+----------+--------+

Product 3

+------+--------+----------+----------+--------+
|  ID  |  Name  | Category |   Date   | Price  |
+------+--------+----------+----------+--------+
```

The string fields have variable lengths.

The binary file contains individual product fields,
not serialized Product objects.


### l. RestoreDetails.java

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

            Map<Integer, Product> map =
                    restoreProductDetails(sc.nextLine());

            System.out.println("Restored product details");

            map.forEach((k, v) -> System.out.println(v));

        } catch (Exception e) {

            e.printStackTrace();
        }
    }
}
```

Input:

```
Enter file name
products.bin
```

Possible output:

```
Data read complete...

Restored product details

Product [id=101, name=Laptop, productCategory=ELECTRONICS, manufactureDate=2025-01-10, price=55000.0]

Product [id=102, name=Shirt, productCategory=CLOTHING, manufactureDate=2025-02-15, price=1500.0]

Product [id=103, name=Notebook, productCategory=STATIONERY, manufactureDate=2025-03-20, price=100.0]
```

HashMap does not guarantee iteration order.


### m. Internal Working of Product Restoration

```
            products.bin
                  |
                  v
          FileInputStream
                  |
                  v
        BufferedInputStream
                  |
                  v
          DataInputStream
                  |
                  +-- readInt()
                  |
                  +-- readUTF()
                  |
                  +-- readUTF()
                  |      |
                  |      +-- Category.valueOf()
                  |
                  +-- readUTF()
                  |      |
                  |      +-- LocalDate.parse()
                  |
                  +-- readDouble()
                  |
                  v
            Product Object
                  |
                  v
        map.put(id, product)
                  |
                  v
      Map<Integer, Product>
```


### n. Improved Approach Using Record Count

Instead of depending on EOFException for normal
termination, store the number of records first.

Writing:

```java
out.writeInt(map.size());

for (Product v : map.values()) {

    out.writeInt(v.getId());

    out.writeUTF(v.getName());

    out.writeUTF(v.getProductCategory().name());

    out.writeUTF(v.getManufactureDate().toString());

    out.writeDouble(v.getPrice());
}
```

Reading:

```java
int count = in.readInt();

if (count < 0) {

    throw new IOException("Invalid record count");
}

for (int i = 0; i < count; i++) {

    int id = in.readInt();

    map.put(id, new Product(
            id,
            in.readUTF(),
            Category.valueOf(in.readUTF()),
            LocalDate.parse(in.readUTF()),
            in.readDouble()));
}
```

Advantages:

- Number of records is known.
- No need to catch EOFException for normal termination.
- Incomplete records can be detected.
- Easier to validate the file structure.

Both methods must use the same file format.


---

## 19. Need for ObjectInputStream and ObjectOutputStream

### a. What Is Persistence?

Persistence means saving the state of a Java
object in a permanent manner so that it can
be restored later.

```
Java Application Running
           |
           v
       Java Object
           |
           | Save State
           v
     Permanent Storage
           |
           | Application Terminates
           |
           | Application Restarts
           v
     Restore Object State
```


### b. Without Object Streams

The programmer must manually convert every
field into binary data.

```java
out.writeInt(v.getId());

out.writeUTF(v.getName());

out.writeUTF(v.getProductCategory().toString());

out.writeUTF(v.getManufactureDate().toString());

out.writeDouble(v.getPrice());
```

During restoration:

```java
new Product(
        id,
        in.readUTF(),
        Category.valueOf(in.readUTF()),
        LocalDate.parse(in.readUTF()),
        in.readDouble());
```


### c. Limitations of Data Streams

- Manual conversion of every field.
- Reading and writing order must match.
- Manual object reconstruction.
- More code is required.
- Complex object relationships are difficult to manage.
- Adding new fields requires updating both methods.


### d. Solution: Object Streams

Object streams provide ready-made functionality
for storing and restoring Java objects.

Writing:

```java
out.writeObject(map);
```

Reading:

```java
in.readObject();
```

Object streams can handle supported object graphs
without manually converting every field.


---

## 20. Serialization and Deserialization

### a. Serialization

Serialization is the process of extracting the
serializable state of a Java object and converting
it into an equivalent binary representation.

```
Java Object
     |
     | Serialization
     v
Binary Stream
     |
     v
File / Memory / Network
```

The serialized stream contains object state and
metadata required for reconstruction.


### b. Deserialization

Deserialization is the process of reconstructing
a Java object from its serialized binary representation.

```
File / Memory / Network
          |
          v
     Binary Stream
          |
          | Deserialization
          v
      Java Object
```


### c. Complete Diagram

```
                    Java Object
                         |
            +------------+------------+
            |                         |
       Serialization            Deserialization
            |                         ^
            v                         |
     ObjectOutputStream        ObjectInputStream
            |                         ^
            v                         |
        Binary Data ------------------+
            |
    +-------+-------+---------+
    |       |       |         |
   File   Memory  Database  Network
```


### d. What Is the State of an Object?

Object state is represented by its instance fields.

By default, Java serialization stores fields
that are both:

- Non-static.
- Non-transient.

Referenced objects included in the serializable
state are also processed.


### e. Example

```java
class Product implements Serializable {

    private int id;

    private String name;

    private double price;

    private static int count;

    private transient String temporaryData;
}
```

| Field | Serialized by Default? |
|---|---|
| id | Yes |
| name | Yes |
| price | Yes |
| count | No |
| temporaryData | No |


---

## 21. ObjectOutputStream (OOS)

ObjectOutputStream performs serialization.

It acts as a serializer.

Package:

java.io


### a. Hierarchy

```
OutputStream
      |
ObjectOutputStream
      |
      +-- implements ObjectOutput
                           |
                           +-- extends DataOutput
```


### b. Constructor

```java
ObjectOutputStream(OutputStream out);
```

out represents the destination binary output
stream where serialized data is sent.


### c. Important Methods

| Method | Description |
|---|---|
| writeObject(Object obj) | Serializes an object |
| writeInt(int i) | Writes integer |
| writeChar(int i) | Writes character |
| writeFloat(float f) | Writes float |
| writeDouble(double d) | Writes double |
| writeBoolean(boolean b) | Writes boolean |
| writeUTF(String s) | Writes modified UTF-8 string |
| reset() | Resets object reference tracking |
| flush() | Flushes output |
| close() | Closes stream |


### d. Chain of I/O Streams

```
+------------------+
| Java Application |
+------------------+
         |
         | Primitive Types
         | String
         | Object
         | Graph of Java Objects
         v
+--------------------+
| ObjectOutputStream |
| (OutputStream out) |
+--------------------+
         |
         | Serialized Binary Stream
         v
+--------------------+
|  FileOutputStream  |
| (String fileName)  |
+--------------------+
         |
         v
+--------------------+
|    Binary File     |
+--------------------+
```


### e. Classroom Example

```java
ObjectOutputStream out =
        new ObjectOutputStream(
            new FileOutputStream(fileName));

out.writeObject(map);
```


### f. Adding Buffering

```java
ObjectOutputStream out =
        new ObjectOutputStream(
            new BufferedOutputStream(
                new FileOutputStream(fileName)));
```

```
Java Application
        |
        v
ObjectOutputStream
        |
        v
BufferedOutputStream
        |
        v
FileOutputStream
        |
        v
    Binary File
```

Buffering is optional.


---

## 22. ObjectInputStream (OIS)

ObjectInputStream performs deserialization.

It acts as a deserializer.


### a. Hierarchy

```
InputStream
      |
ObjectInputStream
      |
      +-- implements ObjectInput
                           |
                           +-- extends DataInput
```


### b. Constructor

```java
ObjectInputStream(InputStream in);
```


### c. Important Methods

| Method | Return Type |
|---|---|
| readObject() | Object |
| readInt() | int |
| readChar() | char |
| readDouble() | double |
| readFloat() | float |
| readUTF() | String |
| readBoolean() | boolean |
| close() | void |


### d. readObject() Method Signature

```java
public final Object readObject()
        throws IOException, ClassNotFoundException;
```

Return type is Object.

Type casting is required when assigning the
result to a more specific reference type.


### e. Chain of I/O Streams

```
       Binary File
            |
            v
     FileInputStream
            |
            | Serialized Binary Stream
            v
    ObjectInputStream
            |
            | Deserialization
            v
     Java Application
            |
            v
        Java Object
```


---

## 23. Serializable Interface

Serializable is a marker interface available
in the java.io package.

```java
public interface Serializable {
}
```

- Does not contain any methods.
- Marks a class as eligible for serialization.
- Provides type information to the serialization mechanism.
- No interface methods need to be overridden.


### a. Why Do We Need Serializable?

During serialization, Java checks whether the
object supports serialization.

```
           out.writeObject(obj)
                    |
                    v
      Is object Serializable?
             /             \
           Yes              No
            |                |
            v                v
     Serialize Object   NotSerializableException
            |
            v
    Process Referenced Objects
            |
            v
      Write Binary Data
```


### b. Common Serializable Classes

- String
- Integer
- Double
- Boolean
- LocalDate
- LocalDateTime
- ArrayList
- LinkedList
- HashSet
- HashMap
- TreeMap
- Enum types

A serializable collection can still fail
serialization if it contains non-serializable objects.


### c. Why Is Object Class Not Serializable?

If Object implemented Serializable, all Java
classes would automatically inherit that capability.

However, not every object is suitable for serialization.

Examples:

- Thread
- Socket
- Open file handles
- Database connections
- Runtime-specific resources

Therefore, classes explicitly opt in to serialization.


---

## 24. Product Serialization and Deserialization

### Objective

Store and restore the complete Map<Integer, Product>
using object streams.

Reuse the previous Product, Category and
CollectionUtils classes.

Create a separate utility interface named SerIOUtils.


### a. Updated Project Structure

```
ProductManagement/
    |
    +-- src/
          |
          +-- com.app.core/
          |       |
          |       +-- Category.java
          |       |
          |       +-- Product.java
          |
          +-- utils/
          |       |
          |       +-- CollectionUtils.java
          |       |
          |       +-- IOUtils.java
          |       |
          |       +-- SerIOUtils.java
          |
          +-- tester/
                  |
                  +-- StoreDetails.java
                  |
                  +-- RestoreDetails.java
                  |
                  +-- StoreProductDetails.java
                  |
                  +-- RestoreProductDetails.java
```


### b. SerIOUtils.java

Classroom example:

```java
package utils;

import java.io.*;
import java.util.Map;

import com.app.core.Product;

public interface SerIOUtils {

    // Add a static method to store map of products
    // in a binary file using serialization

    static void storeProductDetails(
            Map<Integer, Product> map,
            String fileName) throws IOException {

        // Java App --> OOS --> Binary Stream
        //          --> FOS --> Binary File

        try (ObjectOutputStream out =
                new ObjectOutputStream(
                    new FileOutputStream(fileName))) {

            // Serialization:
            // Object state + metadata --> Binary stream

            out.writeObject(map);
        }
    }


    // Add a static method for deserialization
    // Restoring Java objects from binary stream

    static Object restoreProductDetails(String fileName)
            throws IOException, ClassNotFoundException {

        // Validations

        // Create File class instance

        File file = new File(fileName);

        if (file.exists() && file.isFile() && file.canRead()) {

            // Attach data streams for deserialization

            // Java App <-- OIS <-- FIS <-- Binary File

            try (ObjectInputStream in =
                    new ObjectInputStream(
                        new FileInputStream(file))) {

                return in.readObject();
            }

        } else {

            return null;
        }
    }
}
```

Unlike IOUtils.restoreProductDetails(), the
classroom SerIOUtils method returns Object.

It returns null if file validation fails.


### c. StoreProductDetails.java

```java
package tester;

import java.util.Scanner;

import static utils.CollectionUtils.*;
import static utils.SerIOUtils.storeProductDetails;

public class StoreProductDetails {

    public static void main(String[] args) {

        try (Scanner sc = new Scanner(System.in)) {

            System.out.println("Enter file name");

            storeProductDetails(
                    populateMapFromList(populateData()),
                    sc.nextLine());

            System.out.println("Products stored...");

        } catch (Exception e) {

            e.printStackTrace();
        }
    }
}
```


### d. First Execution Without Serializable

Input:

```
Enter file name
products.ser
```

Exception:

```
java.io.NotSerializableException: com.app.core.Product
```

Why?

HashMap implements Serializable.

Integer implements Serializable.

However, Product does not implement Serializable.


### e. Internal Working of Exception

```
ObjectOutputStream
        |
        | writeObject(map)
        v
      HashMap
        |
        | Serializable
        v
     Map Entries
        |
        +-- Integer Keys
        |       |
        |       +-- Serializable
        |
        +-- Product Values
                |
                +-- Not Serializable
                         |
                         v
              NotSerializableException
```

The serialization operation fails.


### f. Solution: Implement Serializable

Updated Product.java:

```java
package com.app.core;

import java.io.Serializable;
import java.time.LocalDate;

public class Product implements Serializable {

    private static final long serialVersionUID = 1L;

    private int id;

    private String name;

    private Category productCategory;

    private LocalDate manufactureDate;

    private double price;


    public Product(int id, String name,
                   Category productCategory,
                   LocalDate manufactureDate,
                   double price) {

        super();

        this.id = id;

        this.name = name;

        this.productCategory = productCategory;

        this.manufactureDate = manufactureDate;

        this.price = price;
    }


    public int getId() {

        return id;
    }


    public String getName() {

        return name;
    }


    public Category getProductCategory() {

        return productCategory;
    }


    public LocalDate getManufactureDate() {

        return manufactureDate;
    }


    public double getPrice() {

        return price;
    }


    @Override
    public String toString() {

        return "Product [id=" + id
                + ", name=" + name
                + ", productCategory=" + productCategory
                + ", manufactureDate=" + manufactureDate
                + ", price=" + price + "]";
    }
}
```

Execute StoreProductDetails.java again.

Output:

```
Enter file name
products.ser

Products stored...
```


### g. RestoreProductDetails.java

```java
package tester;

import java.util.Scanner;

import static utils.SerIOUtils.restoreProductDetails;

public class RestoreProductDetails {

    public static void main(String[] args) {

        try (Scanner sc = new Scanner(System.in)) {

            System.out.println(
                    "Enter file name to restore products");

            System.out.println(
                    restoreProductDetails(sc.nextLine()));

        } catch (Exception e) {

            e.printStackTrace();
        }
    }
}
```

Input:

```
Enter file name to restore products
products.ser
```

Possible output:

```
{101=Product [id=101, name=Laptop, productCategory=ELECTRONICS, manufactureDate=2025-01-10, price=55000.0], 102=Product [id=102, name=Shirt, productCategory=CLOTHING, manufactureDate=2025-02-15, price=1500.0], 103=Product [id=103, name=Notebook, productCategory=STATIONERY, manufactureDate=2025-03-20, price=100.0]}
```


### h. Alternative: Restore a Typed Map

```java
@SuppressWarnings("unchecked")
Map<Integer, Product> map =
        (Map<Integer, Product>)
                restoreProductDetails(fileName);
```

The cast does not validate all generic key and
value types at runtime.

Only deserialize files from trusted sources.


### i. Internal Working of Serialization

```
Map<Integer, Product>
          |
          | out.writeObject(map)
          v
ObjectOutputStream
          |
          +-- Processes HashMap
          |
          +-- Processes Integer keys
          |
          +-- Processes Product objects
          |
          +-- Processes referenced objects
          |
          +-- Tracks object references
          |
          +-- Writes metadata
          |
          v
Serialized Binary Representation
          |
          v
FileOutputStream
          |
          v
products.ser
```


### j. Internal Working of Deserialization

```
products.ser
      |
      v
FileInputStream
      |
      v
ObjectInputStream
      |
      | readObject()
      |
      +-- Reads serialization metadata
      |
      +-- Resolves required Java classes
      |
      +-- Checks class compatibility
      |
      +-- Reconstructs objects
      |
      +-- Restores object state
      |
      +-- Restores object relationships
      |
      v
Map<Integer, Product>
      |
      v
Java Application
```


---

## 25. Object Graph

An object graph represents an object and all
objects referenced directly or indirectly by it.

Example:

```java
Map<Integer, Product> map =
        populateMapFromList(populateData());

out.writeObject(map);
```


### a. Internal Memory Representation

```
STACK                           HEAP

map -----------------------> HashMap Object
                                   |
                    +--------------+--------------+
                    |              |              |
                  Entry          Entry          Entry
                    |              |              |
               Integer Key    Integer Key    Integer Key
                    |              |              |
               Product        Product        Product
                    |              |              |
                    v              v              v
              +-----------+  +-----------+  +-----------+
              | id        |  | id        |  | id        |
              | name      |  | name      |  | name      |
              | category  |  | category  |  | category  |
              | date      |  | date      |  | date      |
              | price     |  | price     |  | price     |
              +-----------+  +-----------+  +-----------+
```

String, Category and LocalDate fields can reference
additional objects in heap memory.


### b. Object Graph Serialization

```
writeObject(map)
       |
       v
HashMap
       |
       +-- Integer Keys
       |
       +-- Product Objects
                 |
                 +-- int id
                 |
                 +-- String name
                 |
                 +-- Category productCategory
                 |
                 +-- LocalDate manufactureDate
                 |
                 +-- double price
                 |
                 +-- Other Referenced Objects
       |
       v
Serialized Binary Stream
```


### c. What If an Object Graph Contains a
Non-Serializable Object?

Consider a Product class containing an additional
ShippingDetails reference.

```java
class ShippingDetails {

    private String address;
}

class Product implements Serializable {

    private ShippingDetails shippingDetails;
}
```

If shippingDetails contains a non-null reference
to a non-serializable object, default serialization
normally fails.

```
HashMap
   |
Product (Serializable)
   |
ShippingDetails (Not Serializable)
   |
NotSerializableException
```


### d. Solutions

Solution 1:

Make ShippingDetails serializable.

```java
class ShippingDetails implements Serializable {

    private String address;
}
```

Solution 2:

Mark the reference as transient if its state
does not need to be persisted.

```java
private transient ShippingDetails shippingDetails;
```


### e. Shared References and Cyclic Objects

ObjectOutputStream tracks object references.

If multiple objects refer to the same object,
Java serialization can preserve that relationship.

It can also handle cyclic references.

```
Object A --------> Object B
    ^                  |
    |                  |
    +------------------+
```

Java does not endlessly serialize the same object.


---

## 26. transient Keyword

transient is a Java keyword used to exclude
an instance data member from default serialization.

- Can be applied to primitive fields.
- Can be applied to reference fields.
- Used to persist partial state of an object.
- Transient fields receive default values during
  ordinary default deserialization.


### a. Classroom Example Using Product

Original field:

```java
private LocalDate manufactureDate;
```

Updated field:

```java
private transient LocalDate manufactureDate;
```


### b. Updated Product Fields

```java
public class Product implements Serializable {

    private static final long serialVersionUID = 1L;

    private int id;

    private String name;

    private Category productCategory;

    private transient LocalDate manufactureDate;

    private double price;

    // Existing constructor, getters and toString()
}
```


### c. Before Serialization

```
Product
   |
   +-- id              = 101
   |
   +-- name            = Laptop
   |
   +-- productCategory = ELECTRONICS
   |
   +-- manufactureDate = 2025-01-10
   |
   +-- price           = 55000.0
```


### d. During Serialization

```
Product Object
      |
      +-- id               --> Serialize
      |
      +-- name             --> Serialize
      |
      +-- productCategory  --> Serialize
      |
      +-- manufactureDate  --> Skip
      |
      +-- price            --> Serialize
      |
      v
Serialized Binary File
```


### e. After Deserialization

```
Product
   |
   +-- id              = 101
   |
   +-- name            = Laptop
   |
   +-- productCategory = ELECTRONICS
   |
   +-- manufactureDate = null
   |
   +-- price           = 55000.0
```

manufactureDate becomes null because it is a
transient reference variable.

To demonstrate this, update Product, serialize
the populated map again and then deserialize it.

LocalDate itself implements Serializable.

It is marked transient here only to demonstrate
partial object persistence.


### f. Default Values of Transient Fields

| Data Type | Default Value |
|---|---|
| byte | 0 |
| short | 0 |
| int | 0 |
| long | 0L |
| float | 0.0f |
| double | 0.0 |
| boolean | false |
| char | Unicode null character |
| Reference | null |


### g. static vs transient

| static | transient |
|---|---|
| Belongs to class | Excludes instance field from serialization |
| Not part of serialized instance state | Not part of default serialized state |
| Retains current class-level value | Receives default value during deserialization |


### h. Example Demonstrating static and transient

```java
import java.io.*;

class User implements Serializable {

    private static final long serialVersionUID = 1L;

    String username;

    transient String password;

    static String company = "ABC";

    User(String username, String password) {

        this.username = username;

        this.password = password;
    }
}

public class TransientDemo {

    public static void main(String[] args)
            throws IOException, ClassNotFoundException {

        User user = new User("Suraj", "demo123");

        try (ObjectOutputStream out =
                new ObjectOutputStream(
                    new FileOutputStream("user.ser"))) {

            out.writeObject(user);
        }

        User.company = "XYZ";

        try (ObjectInputStream in =
                new ObjectInputStream(
                    new FileInputStream("user.ser"))) {

            User restoredUser = (User) in.readObject();

            System.out.println(restoredUser.username);

            System.out.println(restoredUser.password);

            System.out.println(User.company);
        }
    }
}
```

Output:

```
Suraj
null
XYZ
```

Important:

Static fields are not reset to their default values
by deserialization.

They retain the current value associated with
the loaded class.

transient is not a substitute for encryption
or secure password management.


---

## 27. Serialization and Inheritance

### a. If Superclass Is Serializable

If a superclass implements Serializable,
its subclasses automatically inherit Serializable.

```java
class Parent implements Serializable {

    int a = 10;
}

class Child extends Parent {

    int b = 20;
}
```

```
Serializable
      |
      | implements
      v
    Parent
      |
      | extends
      v
    Child
```

Child does not need to explicitly implement
Serializable again.

All included object references must still
support serialization.


### b. If Superclass Is Not Serializable

```java
class Parent {

    int a = 10;

    Parent() {

        System.out.println("Parent constructor");
    }
}

class Child extends Parent implements Serializable {

    int b = 20;
}
```

Child can be serialized.

During deserialization:

- Child's serializable fields are restored.
- Child's constructor is not executed.
- The accessible no-argument constructor of the
  first non-serializable superclass is executed.
- Parent's fields are initialized through normal
  superclass construction.


### c. Complete Example

```java
import java.io.*;

class Parent {

    int a = 10;

    Parent() {

        System.out.println("Parent constructor");
    }
}

class Child extends Parent implements Serializable {

    private static final long serialVersionUID = 1L;

    int b = 20;

    Child() {

        System.out.println("Child constructor");
    }
}

public class InheritanceSerializationDemo {

    public static void main(String[] args)
            throws IOException, ClassNotFoundException {

        Child obj = new Child();

        obj.a = 100;

        obj.b = 200;

        try (ObjectOutputStream out =
                new ObjectOutputStream(
                    new FileOutputStream("child.ser"))) {

            out.writeObject(obj);
        }

        System.out.println("Deserialization:");

        try (ObjectInputStream in =
                new ObjectInputStream(
                    new FileInputStream("child.ser"))) {

            Child restored = (Child) in.readObject();

            System.out.println(restored.a);

            System.out.println(restored.b);
        }
    }
}
```

Output:

```
Parent constructor
Child constructor
Deserialization:
Parent constructor
10
200
```

Parent's field was not serialized.

Child's field was serialized and restored.


### d. What If the Non-Serializable Superclass
Does Not Have an Accessible No-Argument Constructor?

Deserialization can fail with:

```
java.io.InvalidClassException
```


---

## 28. serialVersionUID

serialVersionUID is a version identifier associated
with a serializable class.

```java
private static final long serialVersionUID = 1L;
```

It is used to check class compatibility during
deserialization.


### a. Internal Working

```
Serialized Object
        |
        | serialVersionUID = 1
        v
Deserialization
        |
        v
Current Product Class
        |
        | serialVersionUID = 2
        v
InvalidClassException
```

If the serialVersionUID values do not match,
InvalidClassException is thrown.


### b. Important Points

- If not explicitly declared, Java computes a value.
- Explicit declaration is recommended.
- Helps manage class version compatibility.
- Matching serialVersionUID values alone do not
  guarantee that all class changes are compatible.


---

## 29. ClassNotFoundException During Deserialization

### a. Classroom Scenario

One Java project serializes Product objects.

Another Java project attempts to deserialize them.

However, the second project does not contain
the required Product class.

Exception:

```
java.lang.ClassNotFoundException: com.app.core.Product
```


### b. Why Does This Exception Occur?

Serialization stores object state and metadata.

It does not normally store the complete executable
Java class definition.

During deserialization, the JVM must be able to
load the required compatible classes.


### c. Internal Working

```
Project 1
    |
    +-- Product.class
    |
    +-- Category.class
    |
    +-- StoreProductDetails
              |
              v
         products.ser
              |
              v
Project 2
    |
    +-- RestoreProductDetails
    |
    +-- Product.class NOT AVAILABLE
              |
              v
     ObjectInputStream.readObject()
              |
              v
     ClassNotFoundException
```


### d. Solution

Make the required compatible classes available
on the runtime classpath.

One solution is to export the core classes
into a JAR file and add it to the second project.


---

## 30. JAR File Creation and Usage

JAR stands for Java Archive.

A JAR file packages compiled Java classes,
resources and metadata into a single file.

Extension:

.jar


### a. Why Do We Need a JAR File?

- Reusability of Java classes.
- Sharing compiled classes between projects.
- Managing dependencies.
- Distributing Java libraries.
- Making classes available during deserialization.


### b. Creating a JAR File Using Eclipse / STS

Step 1:

Right-click on the source project or package.

Step 2:

Select Export.

Step 3:

Select Java --> JAR file.

Step 4:

Click Next.

Step 5:

Select the required package.

```
com.app.core
     |
     +-- Product.java
     |
     +-- Category.java
```

Step 6:

Select Export generated class files and resources.

Step 7:

Specify the destination JAR file.

Example:

```
D:\product.jar
```

Step 8:

Click Finish.

A library JAR does not require a Main-Class entry.


### c. Internal Structure of product.jar

```
product.jar
     |
     +-- META-INF/
     |       |
     |       +-- MANIFEST.MF
     |
     +-- com/
           |
           +-- app/
                 |
                 +-- core/
                       |
                       +-- Product.class
                       |
                       +-- Category.class
```


### d. Adding JAR File to Another Project

1. Right-click on destination project.
2. Select Build Path.
3. Select Configure Build Path.
4. Open Libraries tab.
5. Select Classpath for a conventional Java project.
6. Click Add External JARs.
7. Select product.jar.
8. Click Apply and Close.


### e. Deserialization After Adding JAR

```
Project 1
    |
    +-- Product.class
    |
    +-- Category.class
    |
    +-- Serialization
              |
              v
         products.ser

Project 2
    |
    +-- product.jar
    |       |
    |       +-- Product.class
    |       |
    |       +-- Category.class
    |
    +-- Deserialization
              |
              v
     ObjectInputStream.readObject()
              |
              v
     Required Classes Available
              |
              v
     Restored Product Map
```

The classes must have compatible serialization
definitions.


### f. JAR File vs Serialized File

| JAR File | Serialized File |
|---|---|
| Extension .jar | Common extension .ser |
| Contains compiled classes | Contains serialized object state |
| Used for code sharing | Used for object persistence |
| Contains class definitions | Does not normally contain executable class definitions |
| Added to classpath | Read using ObjectInputStream |


---

## 31. Data Streams vs Object Streams

| Feature | Data Streams | Object Streams |
|---|---|---|
| Utility interface | IOUtils | SerIOUtils |
| Writing class | DataOutputStream | ObjectOutputStream |
| Reading class | DataInputStream | ObjectInputStream |
| Store tester | StoreDetails | StoreProductDetails |
| Restore tester | RestoreDetails | RestoreProductDetails |
| Primitive data | Supported | Supported |
| Strings | Supported | Supported |
| Complete objects | Not directly | Supported |
| Collections | Manual processing | Supported if serializable |
| Writing approach | Field by field | Object graph |
| Reading approach | Manual reconstruction | Automatic reconstruction |
| Serializable required | No | Yes for ordinary objects |
| Return type in example | Map<Integer, Product> | Object |
| Invalid file result | Empty Map | null |
| Metadata | Application-defined format | Serialization metadata |
| File size | Often smaller | Often larger |
| Example file | products.bin | products.ser |


### a. DataOutputStream Approach

```java
out.writeInt(v.getId());

out.writeUTF(v.getName());

out.writeUTF(v.getProductCategory().toString());

out.writeUTF(v.getManufactureDate().toString());

out.writeDouble(v.getPrice());
```


### b. ObjectOutputStream Approach

```java
out.writeObject(map);
```


### c. DataInputStream Approach

```java
int id = in.readInt();

Product product = new Product(
        id,
        in.readUTF(),
        Category.valueOf(in.readUTF()),
        LocalDate.parse(in.readUTF()),
        in.readDouble());

map.put(id, product);
```


### d. ObjectInputStream Approach

```java
Map<Integer, Product> map =
        (Map<Integer, Product>) in.readObject();
```

Object streams reduce manual conversion
and object reconstruction.


---

## 32. Additional Important I/O Concepts

### a. Standard I/O Streams

| Stream | Type | Purpose |
|---|---|---|
| System.in | InputStream | Standard input |
| System.out | PrintStream | Standard output |
| System.err | PrintStream | Standard error output |

Example:

```java
System.out.println("Normal output");

System.err.println("Error output");
```


### b. PrintStream vs PrintWriter

| PrintStream | PrintWriter |
|---|---|
| Extends FilterOutputStream | Extends Writer |
| Byte-oriented output API | Character-oriented output API |
| Used by System.out | Commonly used for text output |
| Supports print(), println(), printf() | Supports print(), println(), printf() |
| Records I/O errors internally | Records I/O errors internally |
| Supports checkError() | Supports checkError() |


### c. RandomAccessFile

RandomAccessFile allows reading and writing
data at specific positions within a file.

It implements DataInput and DataOutput.

Constructors:

```java
RandomAccessFile(String name, String mode);

RandomAccessFile(File file, String mode);
```

Modes:

| Mode | Description |
|---|---|
| r | Read only |
| rw | Read and write |
| rws | Synchronous content and metadata updates |
| rwd | Synchronous content updates |

Important methods:

```java
seek(long pos);

getFilePointer();

length();

setLength(long newLength);

readInt();

writeInt();

close();
```

Example:

```java
try (RandomAccessFile file =
        new RandomAccessFile("numbers.bin", "rw")) {

    file.setLength(0);

    file.writeInt(10);

    file.writeInt(20);

    file.writeInt(30);

    file.seek(4);

    System.out.println(file.readInt());
}
```

Output:

```
20
```


### d. Modern File Handling Using NIO.2

Introduced in Java 7.

Important classes and interfaces:

- Path
- Paths
- Files

Important Files methods:

| Method | Purpose |
|---|---|
| exists() | Check path existence |
| isRegularFile() | Check regular file |
| isDirectory() | Check directory |
| createFile() | Create file |
| createDirectories() | Create directories |
| copy() | Copy file |
| move() | Move file |
| delete() | Delete file |
| deleteIfExists() | Delete if present |
| readAllBytes() | Read entire file as bytes |
| readAllLines() | Read all lines into List |
| lines() | Return functional stream of lines |
| write() | Write data |

Example:

```java
import java.nio.file.*;
import java.nio.charset.StandardCharsets;
import java.io.IOException;
import java.util.stream.Stream;

public class NIODemo {

    public static void main(String[] args)
            throws IOException {

        Path path = Paths.get("data.txt");

        Files.write(path,
                "Hello Java".getBytes(StandardCharsets.UTF_8));

        try (Stream<String> lines =
                Files.lines(path, StandardCharsets.UTF_8)) {

            lines.forEach(System.out::println);
        }
    }
}
```

Files.lines() returns a resource-backed stream.

It should be closed using try-with-resources.


### e. Can We Append Serialized Objects?

Simply creating a new ObjectOutputStream
in append mode may write an additional stream header.

```java
new FileOutputStream("products.ser", true);
```

This can cause StreamCorruptedException.

For simple applications:

1. Restore existing collection.
2. Modify collection.
3. Serialize updated collection again.

For frequently updated data, consider using a
database or an appropriate structured file format.


### f. Serializable vs Externalizable

| Serializable | Externalizable |
|---|---|
| Marker interface | Extends Serializable |
| No interface methods | Two methods |
| Default serialization supported | Programmer controls serialization |
| writeObject() | writeExternal() callback |
| readObject() | readExternal() callback |
| No public no-arg constructor required for serializable class | Public no-arg constructor required |

Externalizable methods:

```java
void writeExternal(ObjectOutput out)
        throws IOException;

void readExternal(ObjectInput in)
        throws IOException, ClassNotFoundException;
```


### g. Important I/O Exceptions

```
Throwable
    |
    +-- Exception
           |
           +-- IOException
           |      |
           |      +-- FileNotFoundException
           |      |
           |      +-- EOFException
           |      |
           |      +-- ObjectStreamException
           |             |
           |             +-- NotSerializableException
           |             |
           |             +-- InvalidClassException
           |             |
           |             +-- StreamCorruptedException
           |
           +-- ReflectiveOperationException
           |      |
           |      +-- ClassNotFoundException
           |
           +-- RuntimeException
                  |
                  +-- UncheckedIOException
                  |
                  +-- ClassCastException
```

| Exception | Reason |
|---|---|
| IOException | General I/O failure |
| FileNotFoundException | File missing or cannot be opened |
| EOFException | Unexpected end of input |
| NotSerializableException | Object does not support serialization |
| InvalidClassException | Class compatibility or constructor problem |
| StreamCorruptedException | Invalid object stream format |
| ClassNotFoundException | Required class unavailable |
| UncheckedIOException | IOException wrapped as unchecked exception |
| ClassCastException | Invalid object type casting |


### h. Security Considerations

- Serialization does not encrypt data.
- Do not deserialize untrusted files.
- Java deserialization can introduce security risks.
- Use safer structured formats with validation
  when exchanging untrusted external data.
- transient is not a complete security mechanism.


---

## 33. Important Interview Questions

### Q1. What Is a Functional Stream?

A sequence of elements supporting functional-style
data processing.


### Q2. What Is a Stream in Java I/O?

A data transfer medium between a Java application
and a data source or destination.


### Q3. What Are the Types of I/O Streams?

Based on functionality:

- Node streams
- Buffering streams
- Conversion and other processing streams

Based on data type:

- Binary streams
- Character streams


### Q4. What Is a Node Stream?

A stream directly connected to a data source
or destination.


### Q5. How Do Node Streams Act as Device Handlers?

They provide access to:

1. Disk Storage Devices
2. Memory as a Device
3. Network Interface


### Q6. What Is a Buffering Stream?

A processing stream that temporarily stores
data in a buffer to improve I/O performance.


### Q7. What Is a Pipe?

A communication channel allowing threads
to exchange data through connected streams.


### Q8. Why Does InputStream.read() Return int?

To represent all 256 byte values and -1 for EOF.


### Q9. What Is EOF?

End of File or end of the input stream.


### Q10. What Does BufferedReader.readLine() Return at EOF?

null.


### Q11. What Does InputStream.read() Return at EOF?

-1.


### Q12. What Is the Purpose of BufferedReader.lines()?

It returns a functional Stream<String> of file lines.


### Q13. What Is Stream Chaining?

Connecting multiple streams to provide buffering,
conversion or additional functionality.


### Q14. Why Use PrintWriter Instead of BufferedWriter?

PrintWriter supports print(), println(), printf()
and automatic conversion of values into text.


### Q15. Does PrintWriter Throw IOException While Writing?

Normally no.

It records I/O errors internally.

Use checkError() to detect them.


### Q16. What Is the Difference Between flush() and close()?

flush() transfers pending buffered output.

close() releases resources and prevents further
normal use of the stream.


### Q17. What Is DataOutputStream?

A processing stream used to write primitive
values and strings into binary data.


### Q18. What Is DataInputStream?

A processing stream used to read primitive
values and strings from compatible binary data.


### Q19. Why Must Reading and Writing Order Match?

Binary data is interpreted according to the
type and order of read operations.


### Q20. What Is EOFException?

A checked exception indicating that input ended
before a required value could be fully read.


### Q21. Why Is try-catch Required Inside map.forEach()?

BiConsumer.accept() does not declare checked
exceptions, but I/O methods can throw IOException.


### Q22. What Is Persistence?

Saving application data or object state so that
it can be restored later.


### Q23. What Is Serialization?

Converting Java object state into its serialized
binary representation.


### Q24. What Is Deserialization?

Reconstructing Java objects from serialized
binary data.


### Q25. Which Class Performs Serialization?

ObjectOutputStream.


### Q26. Which Class Performs Deserialization?

ObjectInputStream.


### Q27. What Is Serializable?

A marker interface that marks a class as
eligible for serialization.


### Q28. Why Is Serializable a Marker Interface?

It does not contain methods and provides type
information to the serialization mechanism.


### Q29. What Happens If Product Is Not Serializable?

Writing a map containing such Product objects
normally throws NotSerializableException.


### Q30. What Is an Object Graph?

An object and all directly or indirectly
referenced objects form an object graph.


### Q31. Can a HashMap Containing Non-Serializable
Objects Be Serialized?

Normally no.

Serialization fails with NotSerializableException.


### Q32. What Is the Purpose of transient?

To exclude an instance field from default
serialization.


### Q33. What Happens to a Transient Reference
After Deserialization?

It receives null during ordinary default
deserialization.


### Q34. Are Static Fields Serialized?

No. Static fields belong to the class.


### Q35. Are Static Fields Reset During Deserialization?

No. They retain the current class-level value.


### Q36. What Is serialVersionUID?

A version identifier used to check serialization
class compatibility.


### Q37. Why Is Object Class Not Serializable?

Not every Java object is suitable for serialization.


### Q38. Is LocalDate Serializable?

Yes.


### Q39. Does Serialization Store Java Bytecode?

Ordinary serialization stores object state and
metadata, not complete executable class definitions.


### Q40. Why Does ClassNotFoundException Occur
During Deserialization?

Because a required class is unavailable to the
class-loading mechanism.


### Q41. How Can We Resolve ClassNotFoundException?

Make the required compatible classes available
on the runtime classpath, for example using a JAR.


### Q42. What Is a JAR File?

A Java Archive containing compiled classes,
resources and metadata.


### Q43. What Is the Difference Between .jar and .ser?

.jar contains compiled classes and resources.

.ser contains serialized object state and metadata.


### Q44. Can a Subclass Be Serializable If Its
Superclass Is Not Serializable?

Yes.

The first non-serializable superclass must have
an accessible no-argument constructor for ordinary
deserialization.


### Q45. Does Deserialization Execute Constructors?

Constructors of ordinary Serializable classes
are not executed.

The accessible no-argument constructor of the
first non-serializable superclass is executed.


### Q46. Does File Class Read or Write File Contents?

No. It represents file and directory pathnames.


### Q47. Can a Binary File Be Read Using FileReader?

FileReader attempts to decode bytes as text.

It is unsuitable for arbitrary binary data.


### Q48. Can a Functional Stream Be Reused?

No. It cannot be reused after consumption.


### Q49. Is available() Used to Detect EOF?

No. It estimates bytes readable without blocking.


### Q50. Can ObjectOutputStream Write Primitive Data?

Yes. It supports DataOutput methods.


### Q51. What Is the Difference Between writeUTF()
and writeObject()?

writeUTF() writes a string in modified UTF-8 format.

writeObject() writes a serialized object representation.


### Q52. Why Use Separate IOUtils and SerIOUtils?

IOUtils handles manual binary data conversion.

SerIOUtils handles object serialization
and deserialization.


### Q53. What Is the Difference Between Serializable
and Externalizable?

Serializable supports default serialization.

Externalizable allows the programmer to control
the serialization process explicitly.


### Q54. Is Serialization the Same as Encryption?

No. Serialization does not encrypt data.


### Q55. Should We Deserialize Untrusted Files?

No. Deserializing untrusted data can introduce
serious security vulnerabilities.


---

## 34. Quick Revision

### a. Important Classes and Methods

| Requirement | Class / Method |
|---|---|
| Read binary file | FileInputStream |
| Write binary file | FileOutputStream |
| Read text file | FileReader |
| Write text file | FileWriter |
| Buffered binary reading | BufferedInputStream |
| Buffered binary writing | BufferedOutputStream |
| Buffered character reading | BufferedReader |
| Buffered character writing | BufferedWriter |
| Formatted text writing | PrintWriter |
| Read primitive binary data | DataInputStream |
| Write primitive binary data | DataOutputStream |
| Serialization | ObjectOutputStream |
| Deserialization | ObjectInputStream |
| Enable serialization | Serializable |
| Exclude field | transient |
| Serialization version | serialVersionUID |
| File validation | File |
| Byte-to-character conversion | InputStreamReader |
| Character-to-byte conversion | OutputStreamWriter |
| Thread communication | Piped Streams |
| Functional processing of file lines | BufferedReader.lines() |
| Modern file handling | Files and Path |
| Sharing compiled classes | JAR File |


### b. Complete Stream Chaining Summary

Reading Text Data:

```
Text File
    |
    v
FileReader
    |
    v
BufferedReader
    |
    v
Java Application
```

Writing Text Data:

```
Java Application
    |
    v
PrintWriter
    |
    v
FileWriter
    |
    v
Text File
```

Writing Primitive Binary Data:

```
Java Application
    |
    v
DataOutputStream
    |
    v
BufferedOutputStream
    |
    v
FileOutputStream
    |
    v
Binary File
```

Reading Primitive Binary Data:

```
Binary File
    |
    v
FileInputStream
    |
    v
BufferedInputStream
    |
    v
DataInputStream
    |
    v
Java Application
```

Serialization:

```
Java Object
    |
    v
ObjectOutputStream
    |
    v
BufferedOutputStream (Optional)
    |
    v
FileOutputStream
    |
    v
Serialized Binary File
```

Deserialization:

```
Serialized Binary File
    |
    v
FileInputStream
    |
    v
BufferedInputStream (Optional)
    |
    v
ObjectInputStream
    |
    v
Java Object
```


### c. Important Abbreviations

| Abbreviation | Full Form |
|---|---|
| FIS | FileInputStream |
| FOS | FileOutputStream |
| BIS | BufferedInputStream |
| BOS | BufferedOutputStream |
| FR | FileReader |
| FW | FileWriter |
| BR | BufferedReader |
| BW | BufferedWriter |
| PW | PrintWriter |
| DIS | DataInputStream |
| DOS | DataOutputStream |
| OIS | ObjectInputStream |
| OOS | ObjectOutputStream |
| EOF | End of File |
| JAR | Java Archive |


---

## 35. Learning Outcomes

After completing Day 17, we understand:

- Functional streams and stream pipelines.
- Difference between functional streams and I/O streams.
- File handling using java.io.
- Node streams and device handling.
- Disk Storage Devices.
- Memory as a Device.
- Network Interface.
- Buffering and conversion streams.
- Inter-thread communication using pipes.
- Binary and character stream hierarchies.
- Important classes, constructors and methods.
- Chaining of I/O streams.
- Reading and copying text files.
- BufferedReader and functional streams.
- PrintWriter vs BufferedWriter.
- Try-with-resources.
- DataOutputStream and DataInputStream.
- File class and file validation.
- Storing and restoring Product details.
- Static utility methods inside interfaces.
- Persistence and need for object streams.
- Serialization and deserialization.
- Serializable marker interface.
- Object graph serialization.
- transient keyword.
- Serialization and inheritance.
- serialVersionUID.
- NotSerializableException.
- ClassNotFoundException.
- JAR file creation and usage.
- Data streams vs object streams.
- Important I/O exceptions.
- Modern file handling using NIO.2.


---

## Repository Contents

```
Day17/
    |
    +-- README.md
    |
    +-- day17_data/
    |       |
    |       +-- notes/
    |       |
    |       +-- code/
    |               |
    |               +-- FunctionalStream/
    |               |
    |               +-- FileHandling/
    |               |
    |               +-- ProductManagement/
    |               |
    |               +-- Serialization/
    |
    +-- Day17_lab/
```

