
# Day 17 – Core Java

## Topics Covered

1. Functional Stream
2. File Handling
3. Difference Between File Stream and Functional Stream
4. Types of I/O Streams
   - Node Streams (Device Handling Streams)
   - Buffering Streams
   - Conversion / Filtering Streams
5. What is a Pipe?
6. java.io Package
   - Binary Data Streams
   - Character Data Streams
   - Classes, Constructors and Methods
7. Chaining of I/O Streams
8. Reading Data from a Text File
9. Copying a Text File Using Buffering
10. Why PrintWriter Instead of BufferedWriter?
11. Reading and Writing Binary Data
12. DataOutputStream and DataInputStream
13. Storing and Restoring Product Details
14. Serialization and Deserialization
15. ObjectOutputStream and ObjectInputStream
16. Serializable Interface
17. Important Interview Questions


---

## 1. Functional Stream

A functional stream is a sequence of elements that supports
functional-style operations for processing data.

- Introduced in Java 8.
- Available in the java.util.stream package.
- Does not store data.
- Processes data from collections, arrays, files, etc.
- Supports lambda expressions and method references.
- Supports internal iteration.
- Supports sequential and parallel processing.
- A stream cannot be reused after a terminal operation.


### a. Functional Stream Pipeline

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


### b. Types of Stream Operations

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

Intermediate operations are lazy.

Terminal operations trigger the processing of the stream pipeline.


### c. Example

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

**Output:**

```
[100, 400, 900]
```


### d. Internal Working

```
Original List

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
New List
```

The original list is not modified by these operations.


---

## 2. File Handling

File handling is the process of creating, reading, writing,
updating, deleting and managing files using a Java application.

Java provides the java.io package for traditional input and
output operations.

Java also provides java.nio and java.nio.file packages for
additional I/O and file management operations.


### a. Which Types of Devices Are Supported by Java I/O?

```
                         Console I/O
                     System.in / System.out
                               |
                               |
   Server-Side Streams         |          File Streams
   Servlet / JSP               |       Character / Binary
              \                |                /
               \               |               /
                +-----------------------------+
                |      Java Application       |
                +-----------------------------+
               /               |               \
              /                |                \
     Socket-Based          Memory-Based       Piped Streams
        Streams               Streams         Between Threads
```


Java applications can communicate with:

- Console devices
- Disk storage devices
- Memory
- Network interfaces
- Other threads using pipes
- Server-side input and output streams


### b. What Is a Stream in Java I/O?

A stream is a data transfer medium between a Java application
and a data source or data destination.

A stream represents a sequence of data flowing in a direction.


### c. Data Source

A data source is the location from which a Java application
receives or reads data.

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

A data sink is the destination where a Java application
writes or sends data.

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
| Source | File or other I/O device | Collection, array, file, etc. |
| Lambda support | Not its primary purpose | Yes |
| Lazy processing | Not a general feature | Intermediate operations are lazy |
| Parallel processing | Not directly supported | Supported |
| Exceptions | Mainly IOException | Depends on operation |
| Resource closing | Usually required | Required for resource-backed streams |
| Examples | FileInputStream, FileReader | Stream, IntStream, LongStream |

**Memory Trick:**

```
File Stream       --> Transfer Data

Functional Stream --> Process Data
```


### Connection Between File Stream and Functional Stream

BufferedReader provides the lines() method, which converts
the lines read from a character stream into a functional
Stream<String>.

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

This example combines traditional Java I/O with Java 8
functional programming.


---

## 4. Types of I/O Streams

Based on functionality, I/O streams can be classified as:

```
                         I/O Streams
                              |
              +---------------+----------------+
              |                                |
         Node Streams                  Processing Streams
      (Device Handlers)                (Wrapper Streams)
                                               |
                         +---------------------+------------------+
                         |                     |                  |
                  Buffering Streams      Conversion Streams   Other Filters
```


### a. Node Streams (Device Handling Streams)

Node streams act as a direct bridge between a Java application
and a data source or destination.

- Directly connected to the source or destination.
- Responsible for transferring data.
- Also called device handling streams.
- A processing stream is not compulsory.
- A node stream is required at the underlying endpoint
  of a traditional I/O stream chain.


### b. How Do Node Streams Act as Device Handlers?

Node streams handle three important types of devices.


#### 1. Disk Storage Devices

Streams such as FileInputStream and FileWriter interact
with the operating system's file system to read and write
data stored on HDDs and SSDs.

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
                (HDD / SSD)
```

| Binary Streams | Character Streams |
|---|---|
| FileInputStream | FileReader |
| FileOutputStream | FileWriter |

Example:

```java
FileInputStream in =
        new FileInputStream("data.bin");

FileWriter out =
        new FileWriter("data.txt");
```

FileInputStream reads bytes from a file.

FileWriter writes characters to a file.


#### 2. Memory as a Device

ByteArrayInputStream and CharArrayWriter treat blocks
of RAM as virtual storage devices.

Instead of storing data in a physical file, data is
read from or written to arrays in memory.

```
             Java Application
                     |
                     v
                Node Stream
                     |
                     v
                Heap Memory
                     |
           +---------+---------+
           |                   |
        byte[]              char[]
```

| Binary Streams | Character Streams |
|---|---|
| ByteArrayInputStream | CharArrayReader |
| ByteArrayOutputStream | CharArrayWriter |

Example:

```java
import java.io.ByteArrayInputStream;
import java.io.CharArrayWriter;

public class MemoryStreamDemo {

    public static void main(String[] args) {

        byte[] data = {65, 66, 67};

        ByteArrayInputStream in =
                new ByteArrayInputStream(data);

        int value;

        while ((value = in.read()) != -1) {

            System.out.print((char) value);
        }

        CharArrayWriter out = new CharArrayWriter();

        out.write('J');
        out.write('A');
        out.write('V');
        out.write('A');

        System.out.println();
        System.out.println(out.toString());
    }
}
```

**Output:**

```
ABC
JAVA
```


#### 3. Network Interface

When working with sockets, the following methods provide
streams connected to the network connection:

```java
socket.getInputStream();

socket.getOutputStream();
```

The underlying socket streams communicate through the
operating system's networking stack and network interface
to send and receive raw bytes over a network.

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

Example:

```java
InputStream in = socket.getInputStream();

OutputStream out = socket.getOutputStream();
```

Here, socket represents an already connected Socket object.


### c. Summary of Node Streams

| Device | Data Source / Destination | Stream |
|---|---|---|
| Disk Storage Devices | HDD / SSD | FileInputStream, FileWriter |
| Memory as a Device | RAM | ByteArrayInputStream, CharArrayWriter |
| Network Interface | Socket connection | Socket input and output streams |


### d. Buffering Streams

Buffering streams are processing streams that wrap another
stream and temporarily store data in an internal memory
array called a buffer.

- Improve I/O performance.
- Reduce calls to the underlying stream.
- Read or write data in larger blocks.
- Particularly useful when processing large files.
- Buffering is optional.


### e. Why Do We Need Buffering Streams?

Without buffering, repeatedly reading or writing one byte
or character at a time can cause unnecessary overhead.

Buffering reduces this overhead by transferring data
in larger blocks.


**Without Buffering:**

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

**With Buffering:**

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
|   A    B    C    D     |
+-----------------------+
       |
       | Block Transfer
       v
FileOutputStream
       |
       v
      File
```

Actual physical disk operations are also affected by
operating system caching.


### f. Classes of Buffering Streams

| Data Type | Input Stream | Output Stream |
|---|---|---|
| Binary | BufferedInputStream | BufferedOutputStream |
| Character | BufferedReader | BufferedWriter |


### g. What Is flush()?

The flush() method forces pending buffered output data
to be passed to the underlying stream.

```java
out.flush();
```

- Does not close the stream.
- The stream can still be used after flush().
- Closing standard buffered output streams also flushes them.
- flush() does not necessarily guarantee that data has
  physically reached permanent disk storage.


### h. Conversion / Filtering Streams

Conversion streams transform data from one representation
into another representation.

For example:

- Bytes to characters
- Characters to bytes
- Primitive values to binary data
- Binary data to primitive values
- Objects to serialized binary data


| Class | Conversion |
|---|---|
| InputStreamReader | Bytes to characters |
| OutputStreamWriter | Characters to bytes |
| DataOutputStream | Primitive values and strings to binary |
| DataInputStream | Binary to primitive values and strings |
| ObjectOutputStream | Objects to serialized binary data |
| ObjectInputStream | Serialized binary data to objects |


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

System.in is a binary input stream.

InputStreamReader converts bytes into characters.

BufferedReader provides buffering and line-based reading.


### k. Node Stream vs Processing Stream

| Node Stream | Processing Stream |
|---|---|
| Directly connected to source or destination | Wraps another stream |
| Device handling | Additional functionality |
| Can work independently | Requires an underlying stream |
| Transfers data | Buffers, converts or processes data |
| FileInputStream | BufferedInputStream |
| FileWriter | BufferedWriter |


---

## 5. What Is a Pipe?

A pipe is a communication channel formed by connecting
an input stream and an output stream.

Java piped streams allow two different threads within
the same Java program to pass data directly.

- Used for inter-thread communication.
- One thread writes data.
- Another thread reads data.
- Data is temporarily stored in an internal buffer.
- No physical file is required.
- Data is transferred in FIFO order.


### a. Internal Working of a Pipe

```
         Thread 1
         Producer
             |
             | write()
             v
     PipedOutputStream
             |
             v
    +--------------------+
    |    Pipe Buffer     |
    |                    |
    |  A   B   C   D     |
    +--------------------+
             |
             v
      PipedInputStream
             |
             | read()
             v
         Thread 2
         Consumer
```

If the pipe buffer is empty, the reader may wait.

If the pipe buffer is full, the writer may wait.

Reading and writing should normally be performed by
different threads to avoid deadlock.


### b. Types of Piped Streams

| Data Type | Input | Output |
|---|---|---|
| Binary | PipedInputStream | PipedOutputStream |
| Character | PipedReader | PipedWriter |


### c. Constructors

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


### e. Example of Pipe Using Character Streams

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

**Output:**

```
Hello Java
```


---

## 6. java.io Package

The java.io package provides classes and interfaces
for input and output operations.

Most I/O operations can throw IOException.

IOException is a checked exception.


### a. Classification Based on Data Type

```
                          java.io
                             |
              +--------------+--------------+
              |                             |
       Binary Data Streams          Character Data Streams
          (Byte Streams)                 (Char Streams)
              |                             |
       +------+------+               +------+------+
       |             |               |             |
  InputStream   OutputStream       Reader        Writer
```


---

## 7. Binary Data Streams (Byte Streams)

Binary data streams transfer data in the form of bytes.

- One byte contains 8 bits.
- Used for binary files.
- Suitable for images, audio, video, PDF and serialized objects.
- Can also transfer raw bytes of text files.


### a. Binary Stream Hierarchy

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
    +-- FilterInputStream
            |
            +-- BufferedInputStream
            |
            +-- DataInputStream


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

This diagram shows the important classes, not every
class in the complete hierarchy.


### b. Important Binary Stream Classes

| Purpose | Binary Input Stream | Binary Output Stream |
|---|---|---|
| File | FileInputStream | FileOutputStream |
| Memory | ByteArrayInputStream | ByteArrayOutputStream |
| Pipe | PipedInputStream | PipedOutputStream |
| Buffer | BufferedInputStream | BufferedOutputStream |
| Primitive Data | DataInputStream | DataOutputStream |
| Object | ObjectInputStream | ObjectOutputStream |


### c. InputStream Class

InputStream is an abstract superclass of binary input streams.

Important methods:

| Method | Description |
|---|---|
| int read() | Reads one byte, returns 0 to 255 or -1 at EOF |
| int read(byte[] b) | Reads bytes into an array |
| int read(byte[] b, int off, int len) | Reads up to len bytes |
| long skip(long n) | Attempts to skip n bytes |
| int available() | Estimates bytes readable without blocking |
| void close() | Closes the stream |
| void mark(int limit) | Marks the current position if supported |
| void reset() | Returns to a marked position if supported |
| boolean markSupported() | Checks mark/reset support |


### d. Why Does read() Return int Instead of byte?

A byte in Java has a range from -128 to 127.

InputStream.read() must represent:

- All 256 possible byte values (0 to 255).
- The special value -1 for EOF.

Therefore, read() returns int.


### e. OutputStream Class

OutputStream is an abstract superclass of binary output streams.

| Method | Description |
|---|---|
| void write(int b) | Writes the lowest 8 bits |
| void write(byte[] b) | Writes the entire byte array |
| void write(byte[] b, int off, int len) | Writes len bytes from offset |
| void flush() | Flushes pending output |
| void close() | Closes the stream |


### f. FileInputStream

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


### g. FileOutputStream

Used to write binary data into a file.

Constructors:

```java
FileOutputStream(String fileName);

FileOutputStream(String fileName, boolean append);

FileOutputStream(File file);

FileOutputStream(File file, boolean append);

FileOutputStream(FileDescriptor fdObj);
```

Example:

```java
FileOutputStream out =
        new FileOutputStream("data.bin");
```

- Creates the file if it does not exist.
- Truncates an existing file.

```java
FileOutputStream out =
        new FileOutputStream("data.bin", true);
```

- Creates the file if it does not exist.
- Appends data to an existing file.


### h. BufferedInputStream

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


### i. BufferedOutputStream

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

write(byte[] b, int off, int len):

Writes len bytes from the specified byte array,
starting at the given offset.

write(int b):

Writes the lowest 8 bits of the specified value
to the buffered output stream.

Both methods work with binary data.


### j. Memory Stream Constructors and Methods

| Class | Constructor | Important Methods |
|---|---|---|
| ByteArrayInputStream | ByteArrayInputStream(byte[] b) | read(), reset(), available() |
| ByteArrayInputStream | ByteArrayInputStream(byte[] b, int off, int len) | read(), skip() |
| ByteArrayOutputStream | ByteArrayOutputStream() | write(), toByteArray(), size() |
| ByteArrayOutputStream | ByteArrayOutputStream(int size) | reset(), writeTo(), toString() |


### k. Example: Copying a Binary File

```java
import java.io.*;
import java.util.Scanner;

public class CopyBinaryFile {

    public static void main(String[] args) {

        try (Scanner sc = new Scanner(System.in)) {

            System.out.println("Enter source file name:");

            String srcFile = sc.nextLine();

            System.out.println("Enter destination file name:");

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


### l. Chain of Binary I/O Streams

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


### m. Why Use out.write(buffer, 0, count)?

The last read operation may fill only part of the array.

Example:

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

The incorrect approach can write unused or previously
stored bytes from the buffer.


---

## 8. Character Data Streams

Character streams transfer data in the form of characters.

- Used for text data.
- Handle character encoding and decoding.
- Suitable for TXT, CSV, JSON, XML and source code files.
- Java char represents a 16-bit UTF-16 code unit.
- Some Unicode characters require two char values.


### a. Character Stream Hierarchy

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
```


### b. Important Character Stream Classes

| Purpose | Character Input | Character Output |
|---|---|---|
| File | FileReader | FileWriter |
| Memory | CharArrayReader | CharArrayWriter |
| String | StringReader | StringWriter |
| Pipe | PipedReader | PipedWriter |
| Buffer | BufferedReader | BufferedWriter |
| Formatted Output | - | PrintWriter |
| Conversion | InputStreamReader | OutputStreamWriter |


### c. Reader Class

Reader is an abstract superclass of character input streams.

| Method | Description |
|---|---|
| int read() | Reads one UTF-16 code unit or returns -1 |
| int read(char[] cbuf) | Reads characters into an array |
| int read(char[] cbuf, int off, int len) | Reads characters into a specified portion |
| boolean ready() | Checks whether reading can proceed without blocking |
| long skip(long n) | Skips characters |
| void close() | Closes the reader |
| void mark(int limit) | Marks a position if supported |
| void reset() | Resets to marked position if supported |


### d. Writer Class

Writer is an abstract superclass of character output streams.

| Method | Description |
|---|---|
| void write(int c) | Writes one character |
| void write(char[] cbuf) | Writes character array |
| void write(char[] cbuf, int off, int len) | Writes part of an array |
| void write(String str) | Writes a string |
| void write(String str, int off, int len) | Writes part of a string |
| Writer append(CharSequence csq) | Appends characters |
| void flush() | Flushes pending output |
| void close() | Closes the writer |


### e. FileReader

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

Java 11 introduced additional FileReader constructors
that accept an explicit Charset.


### f. FileWriter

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

Example:

```java
FileWriter fw = new FileWriter("data.txt");
```

Overwrites the existing file.

```java
FileWriter fw = new FileWriter("data.txt", true);
```

Appends data to the existing file.


### g. BufferedReader

Used to read character data in a buffered manner.

Constructors:

```java
BufferedReader(Reader r);

BufferedReader(Reader r, int size);
```

BufferedReader can wrap any compatible Reader.

Example:

```java
BufferedReader br =
        new BufferedReader(new FileReader("data.txt"));
```

Important methods:

| Method | Description |
|---|---|
| int read() | Reads one character |
| int read(char[] cbuf, int off, int len) | Reads multiple characters |
| String readLine() | Reads one line without its line separator |
| Stream<String> lines() | Returns a functional stream of lines |
| boolean ready() | Checks readiness |
| void mark(int limit) | Marks current position |
| void reset() | Resets to marked position |
| void close() | Closes the reader |


#### readLine()

```java
public String readLine() throws IOException
```

- Reads data line by line.
- Does not include the line termination characters.
- Returns null when EOF is reached.


#### lines()

```java
public Stream<String> lines()
```

- Introduced in Java 8.
- Returns a functional stream of strings.
- Each element represents one line.
- Supports filter(), map(), forEach(), etc.
- Reads lines lazily.
- The BufferedReader must remain open during processing.


### h. BufferedWriter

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


### i. PrintWriter

Used to write character data in a convenient and
formatted manner.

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


### j. Character Conversion Stream Constructors

```java
InputStreamReader(InputStream in);

InputStreamReader(InputStream in, Charset cs);

InputStreamReader(InputStream in, String charsetName);

OutputStreamWriter(OutputStream out);

OutputStreamWriter(OutputStream out, Charset cs);

OutputStreamWriter(OutputStream out, String charsetName);
```

Example with UTF-8 encoding:

```java
BufferedReader br = new BufferedReader(
        new InputStreamReader(
            new FileInputStream("data.txt"),
            StandardCharsets.UTF_8));
```

Explicit encoding is useful when reading files created
on different operating systems.


### k. Binary Stream vs Character Stream

| Feature | Binary Stream | Character Stream |
|---|---|---|
| Data unit | Byte | UTF-16 code unit |
| Size | 8 bits | 16 bits per char |
| Base input class | InputStream | Reader |
| Base output class | OutputStream | Writer |
| File type | Any raw file | Text files |
| Encoding | No automatic text conversion | Encoding and decoding supported |
| EOF using read() | -1 | -1 |
| Examples | FileInputStream | FileReader |


---

## 9. File Class

java.io.File represents a file or directory pathname.

It does not directly read or write the contents of a file.

Constructors:

```java
File(String pathname);

File(String parent, String child);

File(File parent, String child);
```

Important methods:

| Method | Description |
|---|---|
| exists() | Checks whether path exists |
| isFile() | Checks whether it is a regular file |
| isDirectory() | Checks whether it is a directory |
| canRead() | Checks read permission |
| canWrite() | Checks write permission |
| getName() | Returns file or directory name |
| getPath() | Returns pathname |
| getAbsolutePath() | Returns absolute pathname |
| length() | Returns file size in bytes |
| createNewFile() | Creates an empty file if absent |
| mkdir() | Creates one directory |
| mkdirs() | Creates directory and missing parents |
| delete() | Deletes a file or empty directory |
| list() | Returns directory entry names |
| listFiles() | Returns directory entries as File objects |
| renameTo(File dest) | Attempts to rename or move a file |


### Example: File Validation

```java
File file = new File(fileName);

if (file.exists() && file.isFile() && file.canRead()) {

    System.out.println("Valid readable file");

} else {

    System.out.println("Invalid file");
}
```

This validation is used in restoreProductDetails()
later in the Product example.


---

## 10. Chaining of I/O Streams

Chaining means connecting multiple I/O streams together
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

Internal object creation:

```
BufferedReader Object
          |
          | holds reference
          v
FileReader Object
          |
          v
      Text File
```

FileReader is responsible for accessing the file.

BufferedReader adds buffering and line-based reading.


### c. Advantages of Chaining

- Improves performance.
- Provides data conversion.
- Provides formatted output.
- Supports primitive and object storage.
- Allows reusable combinations of streams.


---

## 11. Read Data from a Text File Using Buffering

Objective:

Read data from a text file using buffering until EOF
(End of File) and display it.


### a. Chain of I/O Streams

```
                  Text File
                      |
                      v
          FileReader(String fileName)
                      |
                      | Node Stream
                      |
                      v
            Unbuffered Character Data
                      |
                      v
          BufferedReader(Reader r)
                      |
                      | Buffering Stream
                      |
                      v
              Java Application
                      |
                      v
               Console Output
```


### b. Example Using readLine()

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

**data.txt:**

```
Hello Java
Welcome to File Handling
Java I/O Streams
```

**Input:**

```
data.txt
```

**Output:**

```
Hello Java
Welcome to File Handling
Java I/O Streams
Data read over
Main over...!
```


### c. Internal Working of while Loop

```java
while ((line = br.readLine()) != null) {

    System.out.println(line);
}
```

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


### d. Same Example Using Functional Stream

Instead of writing a while loop, we can use the lines()
method of BufferedReader.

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


### e. Traditional Approach vs Functional Approach

Traditional approach:

```java
String line = null;

while ((line = br.readLine()) != null) {

    System.out.println(line);
}
```

Functional approach:

```java
br.lines().forEach(System.out::println);
```

Both approaches read and display the lines of a text file.


---

## 12. Try-With-Resources

Most standard Java I/O stream classes implement Closeable.

Closeable extends AutoCloseable.

```
          AutoCloseable
                |
            Closeable
                |
      +---------+---------+
      |         |         |
 InputStream  Reader    Writer
      |
 OutputStream also implements Closeable
```

Try-with-resources was introduced in Java 7.

It automatically closes resources after execution of
the try block, including when an exception occurs.

Example:

```java
try (BufferedReader br =
        new BufferedReader(new FileReader("data.txt"))) {

    System.out.println(br.readLine());

} catch (IOException e) {

    e.printStackTrace();
}
```

No separate finally block is required to close br.

Closing the outer BufferedReader also closes its
underlying FileReader.

Multiple resources are closed in reverse order of
their initialization.

Note:

Closing a Scanner wrapping System.in also closes
System.in. Avoid doing this if console input is
required again elsewhere in the application.


---

## 13. Read and Write Character Data

### Objective: Copy a Text File Using Buffering

Read data from a source text file and write it into
a destination text file.


### a. Chain of I/O Streams

```
                 Source Text File
                         |
                         v
             FileReader(String fileName)
                         |
                         | Node Stream
                         v
             BufferedReader(Reader r)
                         |
                         | Buffering Stream
                         v
                 Java Application
                         |
                         v
               PrintWriter(Writer w)
                         |
                         v
        FileWriter(String fileName, boolean append)
                         |
                         | Node Stream
                         v
               Destination Text File
```


### b. Example Using BufferedReader and PrintWriter

```java
import java.io.BufferedReader;
import java.io.FileReader;
import java.io.FileWriter;
import java.io.PrintWriter;
import java.util.Scanner;

public class CopyTextFile {

    public static void main(String[] args) {

        try (Scanner sc = new Scanner(System.in)) {

            System.out.println("Enter source file name:");

            String srcFile = sc.nextLine();

            System.out.println("Enter destination file name:");

            String destFile = sc.nextLine();

            try (BufferedReader br =
                    new BufferedReader(
                        new FileReader(srcFile));

                 PrintWriter pw =
                    new PrintWriter(
                        new FileWriter(destFile, true))) {

                br.lines()
                  .forEach(s -> pw.println(s));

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

**Source File: source.txt**

```
Hello Java
File Handling
Core Java
```

**Input:**

```
Enter source file name:
source.txt

Enter destination file name:
destination.txt
```

**Output:**

```
Data copy over
```

**Destination File: destination.txt**

```
Hello Java
File Handling
Core Java
```

The above output assumes the destination file was empty.


### c. Important Points

```java
new FileWriter(destFile, true)
```

true means append mode.

```java
new FileWriter(destFile)
```

Default mode overwrites the existing file.

The original handwritten expression:

```java
br.lines().forEach(s -> pw.print(s));
```

Writes all lines without adding line separators.

To preserve separate lines, use:

```java
br.lines().forEach(s -> pw.println(s));
```

Using method reference:

```java
br.lines().forEach(pw::println);
```

This is a line-based text copy, not an exact byte-for-byte
copy. It may change line endings or add a final newline.

Always ensure that the source and destination are
different files.


---

## 14. Why PrintWriter Instead of BufferedWriter?

PrintWriter provides additional methods for writing
primitive values, strings and objects conveniently.


### a. BufferedWriter vs PrintWriter

| Feature | BufferedWriter | PrintWriter |
|---|---|---|
| Constructor | BufferedWriter(Writer w) | PrintWriter(Writer w) |
| Custom buffer size | Supported | Not directly supported |
| write() | Supported | Supported |
| print() | Not supported | Supported |
| println() | Not supported | Supported |
| printf() | Not supported | Supported |
| newLine() | Supported | Not supported |
| Wrap Writer | Yes | Yes |
| Wrap OutputStream directly | No | Yes |
| Auto-flushing option | No | Yes |
| IOException from writing | Propagates IOException | Records error internally |
| Error checking | try-catch | checkError() |
| Main purpose | Efficient character buffering | Convenient formatted output |


### b. Difference in Writing Primitive Values

BufferedWriter:

```java
BufferedWriter bw =
        new BufferedWriter(new FileWriter("data.txt"));

bw.write(String.valueOf(100));

bw.newLine();

bw.write(String.valueOf(99.50));

bw.close();
```

PrintWriter:

```java
PrintWriter pw =
        new PrintWriter(new FileWriter("data.txt"));

pw.println(100);

pw.println(99.50);

pw.close();
```

PrintWriter automatically converts primitive values
into their string representations.


### c. Important Difference Between write() and print()

```java
pw.write(65);
```

Writes character A.

```java
pw.print(65);
```

Writes the string representation 65.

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

**File Content:**

```
Product ID : 101
Name       : Laptop
Price      : 55000.00
```


### e. Auto-Flushing

```java
PrintWriter pw = new PrintWriter(writer, true);
```

Or:

```java
PrintWriter pw = new PrintWriter(outputStream, true);
```

When autoFlush is true, flushing occurs when println(),
printf() or format() is called.

Calling print() or write() does not automatically
trigger auto-flushing.


### f. Can We Use BufferedWriter and PrintWriter Together?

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

PrintWriter provides convenient output methods.

BufferedWriter provides explicit buffering.

PrintWriter does not always add its own buffering
when wrapping an existing Writer.


---

## 15. Read and Write Binary Data

### Objective

Write a Java application to store product details
(Map<Integer, Product>) in a binary file in a
buffered manner.


### a. Product Class Structure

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


### b. Initial Chain of I/O Streams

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

Problem:

BufferedOutputStream accepts binary data.

However, Product contains different types of data:

- int
- String
- Category
- LocalDate
- double

BufferedOutputStream does not provide methods such as
writeInt(), writeDouble() or writeUTF().

The programmer would have to manually convert these
values into a suitable binary representation.


### c. Need for Conversion Stream

To avoid manual conversion of primitive values and
strings into binary data, Java provides DataOutputStream.


### d. Updated Chain of I/O Streams

```
            Java Application
                    |
                    | Product Details
                    |
                    v
            DataOutputStream
                    |
                    | Conversion into Binary
                    |
                    v
            BufferedOutputStream
                    |
                    | Buffered Binary Data
                    |
                    v
             FileOutputStream
                    |
                    v
                Binary File
```

Memory Trick:

```
DOS --> Conversion

BOS --> Buffering

FOS --> Device Handling
```


---

## 16. DataOutputStream

java.io.DataOutputStream is a binary processing stream.

It extends FilterOutputStream and implements DataOutput.

```
OutputStream
      |
FilterOutputStream
      |
DataOutputStream
      |
      +-- implements DataOutput
```

Used to write primitive data types and strings in
a machine-independent binary representation.


### a. Constructor

```java
DataOutputStream(OutputStream out);
```


### b. Important Methods

| Method | Description | Size |
|---|---|---|
| writeBoolean(boolean v) | Writes boolean | 1 byte |
| writeByte(int v) | Writes byte | 1 byte |
| writeShort(int v) | Writes short | 2 bytes |
| writeChar(int v) | Writes char | 2 bytes |
| writeInt(int v) | Writes int | 4 bytes |
| writeLong(long v) | Writes long | 8 bytes |
| writeFloat(float v) | Writes float | 4 bytes |
| writeDouble(double v) | Writes double | 8 bytes |
| writeUTF(String s) | Writes modified UTF-8 string | Variable |
| writeChars(String s) | Writes each char | 2 bytes per char |
| writeBytes(String s) | Writes low 8 bits of each char | 1 byte per char |
| size() | Returns number of bytes written, capped at Integer.MAX_VALUE | - |
| flush() | Flushes output | - |
| close() | Closes stream | - |


### c. writeUTF() vs writeChars() vs writeBytes()

| Method | Description |
|---|---|
| writeUTF() | Writes length followed by modified UTF-8 encoded data |
| writeChars() | Writes each UTF-16 code unit as two bytes |
| writeBytes() | Writes only the lowest eight bits of each char |

writeUTF() supports readUTF() for restoring the string.

The encoded string length must not exceed 65,535 bytes.

writeBytes() may lose information for non-ASCII text.


### d. Internal Binary Representation

```java
out.writeInt(101);
```

101 is written as four bytes in big-endian order.

```
Decimal Value = 101

Binary Representation:

00000000  00000000  00000000  01100101

 Byte 1    Byte 2    Byte 3    Byte 4
```

This is different from writing the text "101".


---

## 17. DataInputStream

java.io.DataInputStream is a binary processing stream.

It extends FilterInputStream and implements DataInput.

```
InputStream
      |
FilterInputStream
      |
DataInputStream
      |
      +-- implements DataInput
```

Used to read primitive data types and strings stored
in a compatible binary format.


### a. Constructor

```java
DataInputStream(InputStream in);
```


### b. Important Methods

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


### c. Chain of I/O Streams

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
                     |
                     v
             Java Application
```


### d. Important Rule

Data must be read in the same order and compatible
data types in which it was written.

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

Changing the order can produce incorrect data or
exceptions.


### e. EOFException

DataInputStream methods such as readInt(), readDouble()
and readUTF() throw EOFException if the stream ends
before a complete value can be read.

```
IOException
     |
     +-- EOFException
```

EOFException is a checked exception.

Do not use available() as a general EOF detection method.


---

## 18. Complete Example: Store and Restore Product Details

### Objective

1. Store product details in a binary file.
2. Use DataOutputStream for writing.
3. Use DataInputStream for reading.
4. Use buffering streams to improve performance.
5. Store products in Map<Integer, Product>.


### a. Design Steps

```
1. Core Classes
       |
       +-- Category.java
       |
       +-- Product.java

2. Collection Utilities
       |
       +-- CollectionUtils.java

3. I/O Utilities
       |
       +-- IOUtils.java

4. Tester Classes
       |
       +-- StoreProductDetails.java
       |
       +-- RestoreProductDetails.java
```


### b. Project Structure

```
ProductManagement/
    |
    +-- src/
          |
          +-- com/
                |
                +-- app/
                |     |
                |     +-- core/
                |           |
                |           +-- Category.java
                |           |
                |           +-- Product.java
                |
                +-- utils/
                |     |
                |     +-- CollectionUtils.java
                |     |
                |     +-- IOUtils.java
                |
                +-- tester/
                      |
                      +-- StoreProductDetails.java
                      |
                      +-- RestoreProductDetails.java
```

Package names, enum constants and sample product data
are added to complete the handwritten example.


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
package com.utils;

import java.time.LocalDate;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

import com.app.core.Category;
import com.app.core.Product;

public class CollectionUtils {

    public static List<Product> populateData() {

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


    public static Map<Integer, Product> populateMapFromList(
            List<Product> list) {

        Map<Integer, Product> map = new HashMap<>();

        list.forEach(p -> map.put(p.getId(), p));

        return map;
    }
}
```


### f. IOUtils.java — Storing Product Details

The original handwritten example uses map.forEach()
with DataOutputStream.

```java
package com.utils;

import java.io.*;
import java.util.Map;

import com.app.core.Product;

public class IOUtils {

    public static void storeProductDetails(
            Map<Integer, Product> map,
            String fileName) throws IOException {

        // Java App -> DOS -> BOS -> FOS -> Binary File

        try (DataOutputStream out =
                new DataOutputStream(
                    new BufferedOutputStream(
                        new FileOutputStream(fileName)))) {

            map.forEach((k, v) -> {

                try {

                    out.writeInt(v.getId());

                    out.writeUTF(v.getName());

                    out.writeUTF(
                        v.getProductCategory().toString());

                    out.writeUTF(
                        v.getManufactureDate().toString());

                    out.writeDouble(v.getPrice());

                } catch (IOException e) {

                    throw new UncheckedIOException(
                            "Error in writing", e);
                }
            });

        } catch (UncheckedIOException e) {

            throw e.getCause();
        }
    }
}
```


### g. Why Is try-catch Required Inside Lambda Expression?

```java
map.forEach((k, v) -> {

    out.writeInt(v.getId());
});
```

The above code gives a compilation error.

Map.forEach() accepts BiConsumer.

BiConsumer contains the following SAM:

```java
void accept(T t, U u);
```

The accept() method does not declare IOException.

However, writeInt() and other DataOutputStream methods
can throw IOException, which is a checked exception.

Therefore, we must handle it inside the lambda.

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

The handwritten notes use:

```java
catch (IOException e) {

    System.out.println("Error in writing " + e);
}
```

This can allow processing to continue after a failed
write, leaving incomplete binary data.

The completed example uses UncheckedIOException to stop
processing and propagate the error to the caller.


### h. StoreProductDetails.java

```java
package com.tester;

import java.util.Scanner;

import static com.utils.CollectionUtils.*;
import static com.utils.IOUtils.*;

public class StoreProductDetails {

    public static void main(String[] args) {

        try (Scanner sc = new Scanner(System.in)) {

            System.out.println("Enter binary file name:");

            storeProductDetails(
                populateMapFromList(populateData()),
                sc.nextLine());

            System.out.println("Products stored");

        } catch (Exception e) {

            e.printStackTrace();
        }
    }
}
```

**Input:**

```
Enter binary file name:
products.bin
```

**Output:**

```
Products stored
```


### i. Internal Working of Product Storage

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
          |     +-- toString() -> writeUTF()
          |
          +-- manufactureDate
          |     |
          |     +-- toString() -> writeUTF()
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

The binary file contains the product fields, not
serialized Product objects.


### j. Binary File Record Structure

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


### k. Restoring Product Details Using DataInputStream

Objective:

Read product details from a binary file and display them.

The following method must be added to the same IOUtils class.

Additional imports:

```java
import java.time.LocalDate;
import java.util.HashMap;

import com.app.core.Category;
```

Method:

```java
public static Map<Integer, Product> restoreProductDetails(
        String fileName) throws IOException {

    // Validation

    File file = new File(fileName);

    if (file.exists() && file.isFile() && file.canRead()) {

        Map<Integer, Product> map = new HashMap<>();

        // Java App <- DIS <- BIS <- FIS <- Binary File

        try (DataInputStream in =
                new DataInputStream(
                    new BufferedInputStream(
                        new FileInputStream(fileName)))) {

            while (true) {

                int id;

                try {

                    id = in.readInt();

                } catch (EOFException e) {

                    System.out.println("Data read complete...");

                    break;
                }

                map.put(id, new Product(
                        id,
                        in.readUTF(),
                        Category.valueOf(in.readUTF()),
                        LocalDate.parse(in.readUTF()),
                        in.readDouble()));
            }
        }

        return map;

    } else {

        return new HashMap<>();
    }
}
```

This preserves the original File validation, while(true),
EOFException, HashMap and Product reconstruction logic.

EOFException is caught while reading the next ID so
that errors in the remaining fields are not silently
treated as normal completion.

A partially written final ID can still be mistaken for
normal EOF. A record count or explicit record framing
is recommended for a more robust file format.


### l. RestoreProductDetails.java

```java
package com.tester;

import java.util.Map;
import java.util.Scanner;

import com.app.core.Product;

import static com.utils.IOUtils.*;

public class RestoreProductDetails {

    public static void main(String[] args) {

        try (Scanner sc = new Scanner(System.in)) {

            System.out.println("Enter file name:");

            Map<Integer, Product> map =
                    restoreProductDetails(sc.nextLine());

            System.out.println("Restored product details:");

            map.forEach((k, v) -> System.out.println(v));

        } catch (Exception e) {

            e.printStackTrace();
        }
    }
}
```

**Input:**

```
Enter file name:
products.bin
```

**Possible Output:**

```
Data read complete...

Restored product details:

Product [id=101, name=Laptop, productCategory=ELECTRONICS, manufactureDate=2025-01-10, price=55000.0]

Product [id=102, name=Shirt, productCategory=CLOTHING, manufactureDate=2025-02-15, price=1500.0]

Product [id=103, name=Notebook, productCategory=STATIONERY, manufactureDate=2025-03-20, price=100.0]
```

HashMap does not guarantee the order of products.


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


### n. Alternative Approach Using Record Count

Instead of relying on EOFException, store the number
of products at the beginning of the file.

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
- No need to use EOFException for normal termination.
- Incomplete records can be detected.
- Easier to validate the file structure.

Both writing and reading methods must use the same format.


---

## 19. Limitations of DataInputStream and DataOutputStream

While storing Product details, we manually write
every field.

```java
out.writeInt(v.getId());

out.writeUTF(v.getName());

out.writeUTF(v.getProductCategory().toString());

out.writeUTF(v.getManufactureDate().toString());

out.writeDouble(v.getPrice());
```

While restoring Product details, we manually read
every field and create a new Product object.

```java
new Product(
        id,
        in.readUTF(),
        Category.valueOf(in.readUTF()),
        LocalDate.parse(in.readUTF()),
        in.readDouble());
```

Problems:

- Every field must be handled manually.
- Reading and writing order must match.
- Additional code is required for object reconstruction.
- Adding new fields requires updating both methods.
- Complex object relationships are difficult to manage.
- Cannot directly write the complete Product map as an object.


### Solution

Use:

- ObjectOutputStream
- ObjectInputStream
- Serialization
- Deserialization


---

## 20. Serialization and Deserialization

### a. Serialization

Serialization is the process of converting the state
of a Java object into its equivalent binary representation.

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

Serialized bytes can also be stored in a database
binary column using JDBC.


### d. Why Do We Need Serialization?

To achieve persistence.

Persistence means saving the state of an object so
that it can be restored later, even after the Java
application terminates.

Without object serialization, the programmer must
manually convert each field into binary data and
reconstruct the object.

Serialization can automatically handle the supported
object graph.


### e. What Is the State of an Object?

The state of an object is represented by its instance
data members.

By default, Java serialization stores:

- Non-static instance fields.
- Non-transient instance fields.
- Referenced serializable objects.

Static fields belong to the class, not an individual object.

Transient fields are excluded from default serialization.


### f. Object State Example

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

## 21. ObjectOutputStream

ObjectOutputStream performs serialization.

It extends OutputStream and implements ObjectOutput.

ObjectOutput extends DataOutput.

```
OutputStream
      |
ObjectOutputStream
      |
      +-- implements ObjectOutput
                           |
                           +-- extends DataOutput
```


### a. Constructor

```java
ObjectOutputStream(OutputStream out);
```

out represents the destination binary output stream.


### b. Important Methods

| Method | Description |
|---|---|
| writeObject(Object obj) | Serializes an object |
| writeInt(int v) | Writes integer |
| writeDouble(double v) | Writes double |
| writeFloat(float v) | Writes float |
| writeUTF(String s) | Writes string |
| writeBoolean(boolean v) | Writes boolean |
| reset() | Resets object reference tracking |
| flush() | Flushes output |
| close() | Closes stream |


### c. Chain of I/O Streams

```
Java Application
        |
        | Java Object
        v
ObjectOutputStream
        |
        | Serialization
        |
        | Serialized Binary Stream
        v
FileOutputStream
        |
        v
    Binary File
```

ObjectOutputStream acts as a serializer.


### d. Adding Buffering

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


---

## 22. ObjectInputStream

ObjectInputStream performs deserialization.

It extends InputStream and implements ObjectInput.

ObjectInput extends DataInput.


### a. Constructor

```java
ObjectInputStream(InputStream in);
```


### b. Important Methods

| Method | Description |
|---|---|
| readObject() | Reads and reconstructs an object |
| readInt() | Reads integer |
| readDouble() | Reads double |
| readFloat() | Reads float |
| readUTF() | Reads string |
| readBoolean() | Reads boolean |
| close() | Closes stream |


### c. readObject()

```java
public final Object readObject()
        throws IOException, ClassNotFoundException
```

The return type is Object.

Type casting is generally required to restore the
original reference type.


### d. Chain of I/O Streams

```
       Binary File
            |
            v
     FileInputStream
            |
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

ObjectInputStream acts as a deserializer.


---

## 23. Serializable Interface

Serializable is a marker interface available in
the java.io package.

```java
public interface Serializable {
}
```

It does not contain any methods.

It marks a class as eligible for Java object serialization.


### a. Why Do We Need Serializable?

At runtime, Java serialization checks whether an object
supports serialization.

If the object is not serializable, Java throws
NotSerializableException.


### b. Internal Working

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
    Check Referenced Objects
            |
            v
      Write Binary Data
```

All reachable objects that are included in default
serialization must also support serialization.


### c. Making Product Serializable

Modify the existing Product class.

```java
import java.io.Serializable;

public class Product implements Serializable {

    private static final long serialVersionUID = 1L;

    // Existing fields, constructor, getters and toString()
}
```

No additional interface methods need to be implemented.


### d. Which Java Classes Are Serializable?

Common examples:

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

Not every Java class or collection implementation
is necessarily serializable.

A serializable collection can still fail serialization
if it contains non-serializable elements.


### e. Why Is Object Class Not Serializable?

If Object implemented Serializable, all Java classes
would automatically inherit that capability.

However, not every object is suitable for serialization.

Examples:

- Threads
- Open file handles
- Network sockets
- Database connections
- Runtime-specific resources

Java therefore allows classes to explicitly opt in
to serialization.

This also helps developers control which object state
can be persisted.

Serializable is not an encryption or security mechanism.


### f. Is a Child Class Serializable If Its Parent Is Serializable?

Yes.

```java
class Parent implements Serializable {
}

class Child extends Parent {
}
```

Child automatically inherits the Serializable interface.

However, all included object references must still
support serialization.


### g. What If Parent Is Not Serializable?

```java
class Parent {
}

class Child extends Parent implements Serializable {
}
```

Child can be serialized.

The fields declared by the non-serializable parent
are not restored through default serialization.

During deserialization, the accessible no-argument
constructor of the first non-serializable superclass
is invoked.

If that constructor is not available, deserialization
can fail with InvalidClassException.


---

## 24. Product Serialization Example

### Objective

Store the entire Map<Integer, Product> in a binary file
using ObjectOutputStream.

The existing Category, Product and CollectionUtils
classes are reused.

Product must implement Serializable.


### a. Updated Product.java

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


### b. IOUtils.java — Serialization

The following method is the object-stream version of
storeProductDetails() from the handwritten notes.

Replace the previous data-stream version when using
this example, or keep it in a separate project.

```java
package com.utils;

import java.io.*;
import java.util.Map;

import com.app.core.Product;

public class IOUtils {

    public static void storeProductDetails(
            Map<Integer, Product> map,
            String fileName) throws IOException {

        // Java App -> OOS -> FOS -> Binary File

        try (ObjectOutputStream out =
                new ObjectOutputStream(
                    new FileOutputStream(fileName))) {

            out.writeObject(map);
        }
    }
}
```

Serialization takes place at:

```java
out.writeObject(map);
```

There is no need to manually iterate over the map
and write each Product field.


### c. StoreProductDetails.java

```java
package com.tester;

import java.util.Scanner;

import static com.utils.CollectionUtils.*;
import static com.utils.IOUtils.*;

public class StoreProductDetails {

    public static void main(String[] args) {

        try (Scanner sc = new Scanner(System.in)) {

            System.out.println("Enter file name:");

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

**Input:**

```
Enter file name:
products.ser
```

**Output:**

```
Products stored...
```


### d. Internal Memory Representation

```
STACK                         HEAP

map -----------------------> HashMap Object
                                  |
                                  |
                  +---------------+---------------+
                  |               |               |
                Entry           Entry           Entry
                  |               |               |
             Key = 101       Key = 102       Key = 103
                  |               |               |
                  v               v               v
              Product         Product         Product
               Object          Object          Object
                  |               |               |
                Laptop          Shirt          Notebook
```


### e. Internal Working of Serialization

```
Map<Integer, Product>
          |
          | out.writeObject(map)
          v
ObjectOutputStream
          |
          +-- Checks HashMap serializability
          |
          +-- Processes map entries
          |
          +-- Processes Integer keys
          |
          +-- Processes Product objects
          |
          +-- Processes included object fields
          |
          +-- Tracks object references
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

ObjectOutputStream processes the reachable object graph
according to Java serialization rules.

Shared references and cyclic relationships can be
represented without endlessly serializing the same object.


---

## 25. Product Deserialization Example

### Objective

Restore the complete Map<Integer, Product> from a
serialized binary file.

This completes the object-stream example from the notes.


### a. IOUtils.java — Deserialization

Add the following method to the object-stream version
of IOUtils.

```java
@SuppressWarnings("unchecked")
public static Map<Integer, Product> restoreProductDetails(
        String fileName)
        throws IOException, ClassNotFoundException {

    File file = new File(fileName);

    if (file.exists() && file.isFile() && file.canRead()) {

        try (ObjectInputStream in =
                new ObjectInputStream(
                    new FileInputStream(fileName))) {

            return (Map<Integer, Product>) in.readObject();
        }
    }

    return new java.util.HashMap<>();
}
```

Deserialization takes place at:

```java
in.readObject();
```

Type casting is required because readObject()
returns Object.

@SuppressWarnings("unchecked") suppresses the generic
cast warning; it does not perform type validation.

Only deserialize files created by trusted applications.
For external or untrusted data, prefer safer formats
such as JSON with appropriate validation.


### b. RestoreProductDetails.java

```java
package com.tester;

import java.util.Map;
import java.util.Scanner;

import com.app.core.Product;

import static com.utils.IOUtils.*;

public class RestoreProductDetails {

    public static void main(String[] args) {

        try (Scanner sc = new Scanner(System.in)) {

            System.out.println("Enter file name:");

            Map<Integer, Product> map =
                    restoreProductDetails(sc.nextLine());

            System.out.println("Restored product details:");

            map.forEach((k, v) -> System.out.println(v));

        } catch (Exception e) {

            e.printStackTrace();
        }
    }
}
```

**Input:**

```
Enter file name:
products.ser
```

**Possible Output:**

```
Restored product details:

Product [id=101, name=Laptop, productCategory=ELECTRONICS, manufactureDate=2025-01-10, price=55000.0]

Product [id=102, name=Shirt, productCategory=CLOTHING, manufactureDate=2025-02-15, price=1500.0]

Product [id=103, name=Notebook, productCategory=STATIONERY, manufactureDate=2025-03-20, price=100.0]
```


### c. Internal Working of Deserialization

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

## 26. serialVersionUID

serialVersionUID is a version identifier associated
with a serializable class.

```java
private static final long serialVersionUID = 1L;
```

It is used during deserialization to check compatibility
between the serialized class descriptor and the currently
loaded class.

If the serialVersionUID values do not match,
InvalidClassException is thrown.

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

If serialVersionUID is not explicitly declared,
Java computes a default value.

It is recommended to declare it explicitly.

Matching serialVersionUID values alone do not guarantee
that every class change is compatible.


---

## 27. transient Keyword

The transient keyword is used to exclude an instance
field from default serialization.

Example:

```java
private transient String password;
```

During default deserialization, transient fields receive
their default values unless explicitly restored.


### a. Example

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

**Output:**

```
Suraj
null
XYZ
```


### b. Explanation

username:

Serialized and restored.

password:

Not serialized because it is transient.

company:

Not serialized because it is static.

It retains the current class-level value.


### c. Default Values of Transient Fields

| Data Type | Default Value |
|---|---|
| byte | 0 |
| short | 0 |
| int | 0 |
| long | 0 |
| float | 0.0 |
| double | 0.0 |
| boolean | false |
| char | Unicode null character |
| Object reference | null |

transient is not a substitute for proper password
hashing, encryption or secure credential management.


---

## 28. Data Streams vs Object Streams

| Feature | Data Streams | Object Streams |
|---|---|---|
| Output class | DataOutputStream | ObjectOutputStream |
| Input class | DataInputStream | ObjectInputStream |
| Primitive data | Supported | Supported |
| Strings | Supported | Supported |
| Complete objects | Not directly | Supported |
| Collections | Manual processing | Supported if serializable |
| Conversion | Field by field | Object graph |
| Serialization | No Java object serialization | Yes |
| Serializable required | No | Yes for ordinary objects |
| Object reconstruction | Manual | Automatic |
| Metadata | Minimal application-defined format | Serialization metadata |
| File size | Often smaller | Often larger |
| Portability | Defined binary primitive format | Java serialization format |


### a. DataOutputStream Approach

```java
map.forEach((k, v) -> {

    // Handle IOException

    out.writeInt(v.getId());

    out.writeUTF(v.getName());

    out.writeUTF(v.getProductCategory().toString());

    out.writeUTF(v.getManufactureDate().toString());

    out.writeDouble(v.getPrice());
});
```

The above is a conceptual snippet showing the fields.
The complete exception-handling code is in Section 18.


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

Object streams reduce manual field conversion and
object reconstruction.


---

## 29. Important I/O Exceptions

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
           +-- ClassNotFoundException
           |
           +-- RuntimeException
                  |
                  +-- UncheckedIOException
                  |
                  +-- ClassCastException
```

| Exception | Reason |
|---|---|
| IOException | General input/output failure |
| FileNotFoundException | File missing or cannot be opened |
| EOFException | End of stream reached before complete data is read |
| NotSerializableException | Object does not support serialization |
| InvalidClassException | Serialization class compatibility problem |
| StreamCorruptedException | Invalid object stream format |
| ClassNotFoundException | Required class unavailable during deserialization |
| UncheckedIOException | IOException wrapped as an unchecked exception |
| ClassCastException | Invalid object type casting |


---

## 30. Additional Important Points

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

RandomAccessFile allows reading and writing data at
specific positions within a file.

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
| rws | Read/write with synchronous content and metadata updates |
| rwd | Read/write with synchronous content updates |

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

**Output:**

```
20
```


### d. Modern File Handling Using NIO.2

Introduced in Java 7.

Important classes:

- Path
- Paths
- Files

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

Files.lines() returns a resource-backed functional stream.

It should be closed using try-with-resources.


### e. Can We Append Serialized Objects Using FileOutputStream?

```java
new FileOutputStream("products.ser", true);
```

Simply creating a new ObjectOutputStream in append mode
can write an additional serialization stream header.

This can cause StreamCorruptedException during reading.

For simple applications:

- Restore the existing collection.
- Modify the collection.
- Serialize the updated collection again.

For large or frequently updated datasets, use an
appropriate database or structured file format.


### f. Does Deserialization Call the Constructor?

For ordinary Serializable classes, their constructors
are not executed during normal deserialization.

The accessible no-argument constructor of the first
non-serializable superclass is executed.

Externalizable classes follow different rules and
require a public no-argument constructor.


### g. Serializable vs Externalizable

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


---

## 31. Important Interview Questions

### Q1. What is a stream in Java I/O?

A stream is a data transfer medium between a Java
application and a data source or data destination.


### Q2. What are the types of I/O streams?

Based on functionality:

- Node streams
- Buffering streams
- Conversion and other processing streams

Based on data type:

- Binary streams
- Character streams


### Q3. What is a node stream?

A stream directly connected to a data source or
destination is called a node stream.


### Q4. How do node streams act as device handlers?

They provide access to:

1. Disk storage devices.
2. Memory as a device.
3. Network interfaces through sockets.


### Q5. What is a buffering stream?

A processing stream that temporarily stores data
in an internal buffer to improve I/O performance.


### Q6. What is a pipe?

A communication channel that allows two threads
to transfer data through connected streams.


### Q7. Why does InputStream.read() return int?

To represent all 256 byte values and -1 for EOF.


### Q8. What is EOF?

EOF stands for End of File or end of the input stream.


### Q9. What does BufferedReader.readLine() return at EOF?

null.


### Q10. What does InputStream.read() return at EOF?

-1.


### Q11. What is the purpose of BufferedReader.lines()?

It returns a functional Stream<String> containing
the lines read from BufferedReader.


### Q12. What is stream chaining?

Connecting multiple streams to provide buffering,
conversion or other additional functionality.


### Q13. Why use PrintWriter instead of BufferedWriter?

PrintWriter supports print(), println(), printf(),
automatic conversion to text and optional auto-flushing.


### Q14. Does PrintWriter propagate IOException during writing?

Normally no. It records I/O errors internally.

Use checkError() to detect them.


### Q15. What is the difference between flush() and close()?

flush() transfers pending buffered output.

close() releases resources and prevents further
normal use of the stream.


### Q16. What is DataOutputStream?

A processing stream used to write primitive values
and strings in a binary format.


### Q17. What is DataInputStream?

A processing stream used to read primitive values
and strings from a compatible binary format.


### Q18. Why must reading and writing order match?

Binary data is interpreted according to the type
and order of the read operations.


### Q19. What is EOFException?

A checked exception indicating that the input stream
ended before a required value could be fully read.


### Q20. Why is try-catch required inside map.forEach()?

BiConsumer.accept() does not declare checked exceptions,
but DataOutputStream methods can throw IOException.


### Q21. What is serialization?

Conversion of a Java object into its equivalent
serialized binary representation.


### Q22. What is deserialization?

Reconstruction of a Java object from its serialized
binary representation.


### Q23. What is persistence?

Saving object state or application data so that
it can be restored later.


### Q24. Which class performs serialization?

ObjectOutputStream.


### Q25. Which class performs deserialization?

ObjectInputStream.


### Q26. What is Serializable?

A marker interface that marks a class as eligible
for Java serialization.


### Q27. Why is Serializable a marker interface?

It does not contain any methods. It provides type
information used by the serialization mechanism.


### Q28. What happens if Product does not implement Serializable?

Writing a map containing such Product objects using
writeObject() normally throws NotSerializableException.


### Q29. Are static fields serialized?

No. Static fields belong to the class.


### Q30. Are transient fields serialized?

Not by default.


### Q31. What is serialVersionUID?

A version identifier used to check serialization
class compatibility during deserialization.


### Q32. Can an entire HashMap be serialized?

Yes, provided the map and the included keys and
values support serialization.


### Q33. Why is Object class not Serializable?

Not all Java objects are suitable for serialization.
Classes explicitly opt in to serialization.


### Q34. Does File class read or write file contents?

No. It represents file and directory pathnames.


### Q35. Can a binary file be read using FileReader?

FileReader attempts to decode bytes as text.
It is unsuitable for arbitrary binary data.


### Q36. Can a functional stream be reused?

No. A stream cannot be reused after it has been consumed.


### Q37. Is available() used to detect EOF?

No. It estimates bytes that can be read without blocking.


### Q38. Can ObjectOutputStream write primitive data?

Yes. It also supports DataOutput methods.


### Q39. What is the difference between writeUTF() and writeObject()?

writeUTF() writes a string in modified UTF-8 format.

writeObject() writes a serialized object representation.


### Q40. Is serialization secure by default?

No. Serialization does not encrypt data.

Deserializing untrusted data can introduce serious
security vulnerabilities.


---

## 32. Quick Revision Table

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
| Exclude field from serialization | transient |
| Serialization version | serialVersionUID |
| File validation | File |
| Byte-to-character conversion | InputStreamReader |
| Character-to-byte conversion | OutputStreamWriter |
| Thread communication | Piped Streams |
| Functional processing of file lines | BufferedReader.lines() |
| Modern file handling | Files and Path |


---

## 33. Complete Stream Chaining Summary

### Reading Text Data

```
Text File
    |
FileReader
    |
BufferedReader
    |
Java Application
```


### Writing Text Data

```
Java Application
    |
PrintWriter
    |
FileWriter
    |
Text File
```


### Writing Primitive Binary Data

```
Java Application
    |
DataOutputStream
    |
BufferedOutputStream
    |
FileOutputStream
    |
Binary File
```


### Reading Primitive Binary Data

```
Binary File
    |
FileInputStream
    |
BufferedInputStream
    |
DataInputStream
    |
Java Application
```


### Serialization

```
Java Object
    |
ObjectOutputStream
    |
BufferedOutputStream (Optional)
    |
FileOutputStream
    |
Serialized Binary File
```


### Deserialization

```
Serialized Binary File
    |
FileInputStream
    |
BufferedInputStream (Optional)
    |
ObjectInputStream
    |
Java Object
```


---

## 34. Learning Outcomes

After completing Day 17, we understand:

- Functional streams and stream pipelines.
- Difference between functional streams and I/O streams.
- File handling using java.io.
- Node streams and device handling.
- Disk, memory and network-based streams.
- Buffering and conversion streams.
- Inter-thread communication using pipes.
- Binary and character stream hierarchies.
- Important constructors and methods.
- Chaining of I/O streams.
- Reading and copying text files.
- BufferedReader and functional streams.
- PrintWriter vs BufferedWriter.
- DataInputStream and DataOutputStream.
- Storing and restoring Product details.
- Serialization and deserialization.
- Serializable marker interface.
- transient and serialVersionUID.
- Automatic resource management.
- Important I/O exceptions.
- Modern file handling using NIO.2.

