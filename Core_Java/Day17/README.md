
# Day 17 – Core Java (Functional Streams and File Handling)

## Topics Covered

1. Functional Stream
2. File Handling
3. File Stream vs Functional Stream
4. Types of I/O Streams
   - Input Stream and Output Stream
   - Node Stream
   - Buffering Stream
   - Filtering / Processing Stream
   - Conversion Stream
5. java.io Package
   - Binary Data Streams
   - Character Data Streams
   - Classes, Constructors and Methods
6. File Class
7. Chaining of I/O Streams
8. Try-with-Resources
9. Reading and Writing Text Files
10. PrintWriter vs BufferedWriter
11. Reading and Writing Binary Files
12. DataOutputStream and DataInputStream
13. Serialization and Deserialization
14. Serializable Marker Interface
15. transient Keyword
16. serialVersionUID
17. Object Graph
18. Serialization with Inheritance
19. Externalizable Interface
20. Java NIO File Handling
21. Important Interview Questions


# 1. Functional Stream

A functional stream is a sequence of elements that
supports various operations to process data in a
declarative and functional programming style.

- Introduced in Java 8.
- Available in the java.util.stream package.
- Works with lambda expressions and method references.
- Does not store data.
- Processes data from a source.
- Supports sequential and parallel processing.
- A stream cannot be reused after a terminal operation.
- Stream operations generally do not modify the source
  unless explicitly programmed to do so.


## a. Sources of Functional Streams

- Collection
- Array
- File
- Generated values
- Range of numbers

Examples:

```java
list.stream();

list.parallelStream();

Arrays.stream(arr);

Stream.of(10, 20, 30);

Stream.generate(() -> 100);

Stream.iterate(1, n -> n + 1);

IntStream.range(1, 10);

Files.lines(Paths.get("data.txt"));
```


## b. Stream Pipeline

```
              Data Source
          Collection / Array / File
                    |
                    |
                    v
             Stream Creation
                 stream()
                    |
                    |
                    v
         Intermediate Operations
          filter(), map(), sorted()
                    |
                    |
                    v
           Terminal Operation
       collect(), forEach(), reduce()
                    |
                    |
                    v
                  Result
```


## c. Types of Stream Operations

### Intermediate Operations

- Return another stream.
- Can be chained together.
- Generally execute lazily.
- Processing begins when a terminal operation is called.

| Method | Purpose |
|---|---|
| filter() | Select matching elements |
| map() | Transform elements |
| flatMap() | Flatten nested streams |
| sorted() | Sort elements |
| distinct() | Remove duplicate elements |
| limit() | Restrict number of elements |
| skip() | Skip specified elements |
| peek() | Observe elements during processing |
| mapToInt() | Convert to IntStream |
| mapToDouble() | Convert to DoubleStream |
| mapToLong() | Convert to LongStream |


### Terminal Operations

- Produce a result or perform an action.
- Consume the stream.
- After a terminal operation, the same stream
  cannot be reused.

| Method | Purpose |
|---|---|
| forEach() | Perform action on each element |
| forEachOrdered() | Process in encounter order |
| collect() | Collect elements into a result |
| reduce() | Combine elements |
| count() | Count elements |
| min() | Find minimum |
| max() | Find maximum |
| findFirst() | Find first element |
| findAny() | Find any element |
| anyMatch() | Check if any element matches |
| allMatch() | Check if all elements match |
| noneMatch() | Check if no element matches |
| toArray() | Convert stream into array |


## d. Example of Functional Stream

File: FunctionalStreamDemo.java

```java
import java.util.*;
import java.util.stream.Collectors;

public class FunctionalStreamDemo {

    public static void main(String[] args) {

        List<Integer> numbers =
                Arrays.asList(10, 15, 20, 25, 30);

        List<Integer> result = numbers.stream()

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


## e. Internal Working

```
Original List

10       15       20       25       30

                   |
                   v

filter(n -> n % 2 == 0)

10                20                30

                   |
                   v

map(n -> n * n)

100               400               900

                   |
                   v

collect(Collectors.toList())

[100, 400, 900]
```

The above diagram represents the logical transformation.

Internally, stateless operations such as filter() and map()
can process each element through the pipeline without
creating a separate intermediate collection.


## f. Primitive Streams

| Stream | Data Type |
|---|---|
| Stream<T> | Reference types |
| IntStream | int |
| LongStream | long |
| DoubleStream | double |

Example:

```java
import java.util.stream.IntStream;

public class PrimitiveStreamDemo {

    public static void main(String[] args) {

        int sum = IntStream.rangeClosed(1, 5).sum();

        double average = IntStream.rangeClosed(1, 5)

                .average()

                .orElse(0.0);

        System.out.println(sum);

        System.out.println(average);
    }
}
```

Output:

```
15
3.0
```

Primitive streams provide additional methods:

- sum()
- average()
- min()
- max()
- summaryStatistics()

They also reduce unnecessary boxing and unboxing.


# 2. File Handling

File handling is the process of creating, reading,
writing, updating and deleting files using a Java
application.

Java provides various APIs to communicate with
external data sources and destinations.

Packages:

- java.io
- java.nio
- java.nio.file


## a. Why Do We Need File Handling?

Normally, objects created during program execution
are stored in memory.

When the application terminates, its in-memory data
is no longer available.

To retain application data after termination,
we can store it in persistent storage.

Examples:

- Text files
- Binary files
- Databases

This concept is known as persistence.


## b. Persistence

Persistence means storing application data so that
it remains available after the application terminates.

```
              Java Application
                     |
                     v
               Java Objects
                 (Heap)
                     |
                     v
              Store Object Data
                     |
                     v
              Persistent Storage
              File / Database
                     |
                     v
            Application Terminates
                     |
                     v
              Data Still Exists
```


## c. What Is an I/O Stream?

An I/O stream is a medium through which data is
transferred between a Java application and a data
source or destination.

I/O = Input / Output


### Input Stream

Transfers data from a source to a Java application.

```
Data Source  -------- Input Stream -------> Java Application
```


### Output Stream

Transfers data from a Java application to a destination.

```
Java Application ------ Output Stream ----> Data Destination
```

Data source:

- File
- Keyboard
- Memory
- Network connection
- Pipe

Data destination (Data Sink):

- File
- Console
- Memory
- Network connection
- Pipe


## d. Different Devices Supported by Java I/O

```
                       Java Application
                              |
                              |
       +----------------------+----------------------+
       |                      |                      |
       v                      v                      v

   Console I/O            File I/O              Network I/O

 System.in              Text Files              Socket Streams
 System.out             Binary Files
 System.err

       +----------------------+----------------------+
       |                      |                      |
       v                      v                      v

   Memory Streams         Piped Streams         Other Sources

 Byte Arrays             Communication          Custom Streams
 Character Arrays        Between Threads       External Devices
```


# 3. File Stream vs Functional Stream

| Feature | File / I/O Stream | Functional Stream |
|---|---|---|
| Package | java.io | java.util.stream |
| Purpose | Data transfer | Data processing |
| Introduced | Java 1.0 | Java 8 |
| Data | Bytes or characters | Elements |
| Source | File, network, memory, console | Collection, array, file, generated values |
| Main operations | read(), write() | filter(), map(), collect() |
| Direction | Input or output | Processing pipeline |
| Buffering | Supported using wrapper streams | Not its primary purpose |
| Parallel processing | Not a general stream feature | Supports parallel streams |
| Lambda expressions | Not required | Commonly used |
| Resource closing | Usually required for external resources | Required for resource-backed streams |
| Example | FileInputStream | Stream<Integer> |


## Relationship Between I/O and Functional Streams

Both types of streams can work together.

BufferedReader provides the lines() method, which
returns a functional Stream<String>.

```java
BufferedReader br =
        new BufferedReader(new FileReader("data.txt"));

Stream<String> stream = br.lines();
```

Flow:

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
                  lines()
                     |
                     v
               Stream<String>
                     |
                     v
            filter(), map(), sorted()
                     |
                     v
                  forEach()
```

I/O streams transfer the file data.

Functional streams process the transferred data.


# 4. Types of I/O Streams

I/O streams can be classified based on different
characteristics.


## a. Based on Direction

```
                     I/O Streams
                          |
             +------------+------------+
             |                         |
             v                         v
        Input Stream              Output Stream

        Read Data                 Write Data
```


## b. Based on Data Transfer Unit

```
                     I/O Streams
                          |
             +------------+------------+
             |                         |
             v                         v
       Binary Streams            Character Streams

       Byte-oriented             Character-oriented
```


## c. Based on Responsibility

```
                       I/O Streams
                            |
              +-------------+-------------+
              |                           |
              v                           v
         Node Streams              Processing Streams
                                          |
                       +------------------+------------------+
                       |                  |                  |
                       v                  v                  v
                  Buffering          Conversion         Other Processing
                   Streams            Streams              Streams
```

These classifications can overlap.

For example, BufferedInputStream is:

- An input stream
- A binary stream
- A buffering stream
- A processing stream


## d. Node Stream

A node stream directly connects a Java application
to a data source or destination.

It is also known as a device-handling stream.

Examples:

| Device | Input Stream | Output Stream |
|---|---|---|
| Binary file | FileInputStream | FileOutputStream |
| Text file | FileReader | FileWriter |
| Byte array | ByteArrayInputStream | ByteArrayOutputStream |
| Character array | CharArrayReader | CharArrayWriter |
| Pipe | PipedInputStream | PipedOutputStream |
| Character pipe | PipedReader | PipedWriter |
| Network | Socket.getInputStream() | Socket.getOutputStream() |

Flow:

```
Java Application <---- Node Stream ----> Data Source / Sink
```

Example:

```java
FileInputStream in =
        new FileInputStream("data.bin");
```

FileInputStream directly reads bytes from the file.


## e. Processing / Filtering Stream

A processing stream wraps another stream and provides
additional functionality.

Examples:

- Buffering
- Primitive data conversion
- Object serialization
- Formatted output
- Compression

```
Java Application
       |
       v
Processing Stream
       |
       v
   Node Stream
       |
       v
      File
```

Examples:

- BufferedInputStream
- BufferedOutputStream
- DataInputStream
- DataOutputStream
- ObjectInputStream
- ObjectOutputStream
- BufferedReader
- BufferedWriter
- PrintWriter

This wrapping mechanism follows the idea of the
Decorator Design Pattern.

Important:

Processing streams are a broad conceptual category.

Not every processing stream extends FilterInputStream
or FilterOutputStream.


## f. Buffering Stream

A buffering stream temporarily stores data in an
internal memory buffer.

It reduces the number of calls made to the
underlying stream.

### Why Do We Need Buffering?

Without buffering, repeatedly reading or writing
one byte at a time may result in many expensive
underlying I/O operations.

Buffering transfers larger blocks of data whenever
possible.


### Without Buffering

```
Java Application

write('A') ---------> File

write('B') ---------> File

write('C') ---------> File

write('D') ---------> File
```


### With Buffering

```
Java Application
       |
       | write('A')
       | write('B')
       | write('C')
       | write('D')
       v

+---------------------------+
| A | B | C | D |           |
+---------------------------+
       Memory Buffer
             |
             | Block transfer
             v
            File
```

The buffer is normally emptied when:

- It becomes full.
- flush() is called.
- The stream is closed.

Some implementations can also write large blocks
directly to the underlying stream.


### Buffering Stream Classes

| Data Type | Input | Output |
|---|---|---|
| Binary | BufferedInputStream | BufferedOutputStream |
| Character | BufferedReader | BufferedWriter |

Advantages:

- Improves I/O performance.
- Reduces underlying read/write calls.
- Useful for large files.
- Supports efficient sequential data transfer.

The commonly used OpenJDK default buffer size is
8192 bytes or characters, depending on the class.

This size is an implementation detail, not a universal
Java API guarantee.


## g. Conversion Streams

Conversion streams convert data between different
representations.


### 1. Byte-to-Character Conversion

InputStreamReader

```
Binary Data
     |
     v
InputStreamReader
     |
     v
Character Data
```

It decodes bytes using a character encoding.


### 2. Character-to-Byte Conversion

OutputStreamWriter

```
Character Data
      |
      v
OutputStreamWriter
      |
      v
Binary Data
```

It encodes characters into bytes.


### 3. Primitive Data Conversion

DataOutputStream converts primitive values and
specially encoded strings into binary data.

DataInputStream reconstructs those values.


### 4. Object Conversion

ObjectOutputStream converts serializable objects
into a serialized byte stream.

ObjectInputStream reconstructs objects from that stream.


# 5. java.io Package

The java.io package provides classes and interfaces
for input and output operations.

It mainly contains two stream families.

```
                         java.io
                            |
              +-------------+-------------+
              |                           |
              v                           v
       Binary Data Streams       Character Data Streams
              |                           |
        +-----+-----+               +-----+-----+
        |           |               |           |
        v           v               v           v

   InputStream  OutputStream      Reader       Writer
```


# 5.1 Binary Data Streams

Binary streams are also known as byte streams.

- Transfer data in the form of bytes.
- One byte consists of 8 bits.
- Suitable for raw binary data.
- Can also transfer the encoded bytes of text files.
- Do not automatically decode bytes into characters.

Examples:

- Images
- Audio
- Video
- PDF
- ZIP files
- Serialized objects
- Binary data files


## a. Binary Input Stream Hierarchy

```
Object
  |
  +-- InputStream (abstract)
        |
        +-- FileInputStream
        |
        +-- ByteArrayInputStream
        |
        +-- PipedInputStream
        |
        +-- SequenceInputStream
        |
        +-- ObjectInputStream
        |
        +-- FilterInputStream
              |
              +-- BufferedInputStream
              |
              +-- DataInputStream
              |
              +-- PushbackInputStream
```


## b. Binary Output Stream Hierarchy

```
Object
  |
  +-- OutputStream (abstract)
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


## c. InputStream Class

InputStream is an abstract base class for
byte-oriented input streams.

```java
public abstract class InputStream
        implements Closeable
```

Important methods:

| Method | Return Type | Purpose |
|---|---|---|
| read() | int | Read one byte |
| read(byte[] b) | int | Read bytes into array |
| read(byte[] b, int off, int len) | int | Read specified number of bytes |
| skip(long n) | long | Skip bytes |
| available() | int | Estimate bytes readable without blocking |
| mark(int readlimit) | void | Mark current position if supported |
| reset() | void | Return to marked position if supported |
| markSupported() | boolean | Check mark/reset support |
| close() | void | Close stream |


### Why Does read() Return int Instead of byte?

A byte can represent 256 different bit patterns.

InputStream.read() must also represent EOF.

Therefore, it returns an int.

```
0 to 255  --> Valid byte values

-1        --> End of File (EOF)
```

Example:

```java
int data;

while ((data = in.read()) != -1) {

    System.out.println(data);
}
```

Do not store the result directly in a byte before
checking for EOF.


## d. OutputStream Class

OutputStream is an abstract base class for
byte-oriented output streams.

```java
public abstract class OutputStream
        implements Closeable, Flushable
```

Important methods:

| Method | Purpose |
|---|---|
| write(int b) | Write lowest 8 bits of integer |
| write(byte[] b) | Write complete byte array |
| write(byte[] b, int off, int len) | Write selected bytes |
| flush() | Flush buffered output |
| close() | Close stream |


## e. FileInputStream

Used to read raw bytes from a file.

Constructors:

```java
FileInputStream(String fileName)

FileInputStream(File file)

FileInputStream(FileDescriptor fdObj)
```

Important methods:

```java
int read()

int read(byte[] b)

int read(byte[] b, int off, int len)

long skip(long n)

int available()

void close()

FileChannel getChannel()
```

Opening a missing or inaccessible file can throw
FileNotFoundException.


### Example: Reading Bytes from a File

Suppose data.txt contains:

```
ABC
```

Program:

```java
import java.io.*;

public class FileInputDemo {

    public static void main(String[] args)
            throws IOException {

        try (FileInputStream in =
                     new FileInputStream("data.txt")) {

            int data;

            while ((data = in.read()) != -1) {

                System.out.println(data);
            }
        }
    }
}
```

Output, assuming ASCII-compatible encoding and
no trailing newline:

```
65
66
67
```

These are the byte values of A, B and C.

For general text reading, use a character stream
instead of casting individual bytes to char.


## f. FileOutputStream

Used to write raw bytes into a file.

Constructors:

```java
FileOutputStream(String fileName)

FileOutputStream(String fileName, boolean append)

FileOutputStream(File file)

FileOutputStream(File file, boolean append)

FileOutputStream(FileDescriptor fdObj)
```

Important methods:

```java
void write(int b)

void write(byte[] b)

void write(byte[] b, int off, int len)

void flush()

void close()

FileChannel getChannel()
```


### Overwrite Mode

```java
FileOutputStream out =
        new FileOutputStream("data.txt");
```

- Creates the file if it does not exist.
- Truncates existing file contents.


### Append Mode

```java
FileOutputStream out =
        new FileOutputStream("data.txt", true);
```

- Creates the file if necessary.
- Writes new data at the end of the file.


### Example

```java
import java.io.*;
import java.nio.charset.StandardCharsets;

public class FileOutputDemo {

    public static void main(String[] args)
            throws IOException {

        try (FileOutputStream out =
                     new FileOutputStream("data.txt")) {

            String message = "Hello Java";

            out.write(
                    message.getBytes(StandardCharsets.UTF_8)
            );
        }

        System.out.println("Data written successfully");
    }
}
```

File contents:

```
Hello Java
```


## g. BufferedInputStream

Used to read binary data in a buffered manner.

Constructors:

```java
BufferedInputStream(InputStream in)

BufferedInputStream(InputStream in, int size)
```

Important methods:

```java
int read()

int read(byte[] b, int off, int len)

long skip(long n)

int available()

void mark(int readlimit)

void reset()

boolean markSupported()

void close()
```

Example:

```java
BufferedInputStream in =
        new BufferedInputStream(
                new FileInputStream("image.jpg")
        );
```

Flow:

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
Java Application
```


## h. BufferedOutputStream

Used to write binary data in a buffered manner.

Constructors:

```java
BufferedOutputStream(OutputStream out)

BufferedOutputStream(OutputStream out, int size)
```

Important methods:

```java
void write(int b)

void write(byte[] b)

void write(byte[] b, int off, int len)

void flush()

void close()
```

Example:

```java
BufferedOutputStream out =
        new BufferedOutputStream(
                new FileOutputStream("data.bin")
        );
```

Flow:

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


## i. ByteArrayInputStream

Treats a byte array in memory as an input source.

Constructors:

```java
ByteArrayInputStream(byte[] buf)

ByteArrayInputStream(byte[] buf, int offset, int length)
```

Important methods:

- read()
- read(byte[], int, int)
- available()
- skip()
- mark()
- reset()
- close()

Example:

```java
byte[] data = {65, 66, 67};

ByteArrayInputStream in =
        new ByteArrayInputStream(data);

int value;

while ((value = in.read()) != -1) {

    System.out.print((char) value);
}
```

Output:

```
ABC
```


## j. ByteArrayOutputStream

Stores output data in an expandable byte array
in memory instead of a physical file.

Constructors:

```java
ByteArrayOutputStream()

ByteArrayOutputStream(int size)
```

Important methods:

- write()
- toByteArray()
- toString()
- writeTo(OutputStream out)
- size()
- reset()
- close()

Example:

```java
ByteArrayOutputStream out =
        new ByteArrayOutputStream();

out.write(65);
out.write(66);
out.write(67);

System.out.println(out.toString("UTF-8"));

System.out.println(out.size());
```

Output:

```
ABC
3
```

Closing ByteArrayInputStream or ByteArrayOutputStream
has no effect on their normal operation.


## k. Other Important Binary Streams

| Class | Important Constructors | Purpose |
|---|---|---|
| PipedInputStream | PipedInputStream(), PipedInputStream(PipedOutputStream) | Receive bytes from connected pipe |
| PipedOutputStream | PipedOutputStream(), PipedOutputStream(PipedInputStream) | Send bytes through pipe |
| SequenceInputStream | SequenceInputStream(InputStream, InputStream) | Read multiple streams sequentially |
| PushbackInputStream | PushbackInputStream(InputStream), PushbackInputStream(InputStream, int) | Push previously read bytes back |
| PrintStream | PrintStream(OutputStream), PrintStream(OutputStream, boolean) | Formatted output |
| DataInputStream | DataInputStream(InputStream) | Read primitive data |
| DataOutputStream | DataOutputStream(OutputStream) | Write primitive data |
| ObjectInputStream | ObjectInputStream(InputStream) | Deserialize objects |
| ObjectOutputStream | ObjectOutputStream(OutputStream) | Serialize objects |

Important methods:

- Piped streams: connect(), read(), write(), close()
- SequenceInputStream: read(), close()
- PushbackInputStream: unread(), read()
- PrintStream: print(), println(), printf(), checkError()


# 5.2 Character Data Streams

Character streams are designed for reading and
writing text data.

- Transfer data as Java characters.
- Handle character encoding and decoding.
- Suitable for human-readable text.
- Reader and Writer are abstract base classes.

Examples:

- .txt
- .csv
- .json
- .xml
- .html
- .java

A Java char is a 16-bit UTF-16 code unit.

However, this does not mean every character occupies
two bytes in a text file.

The number of bytes depends on the encoding.


## a. Character Input Stream Hierarchy

```
Object
  |
  +-- Reader (abstract)
        |
        +-- BufferedReader
        |     |
        |     +-- LineNumberReader
        |
        +-- InputStreamReader
        |     |
        |     +-- FileReader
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


## b. Character Output Stream Hierarchy

```
Object
  |
  +-- Writer (abstract)
        |
        +-- BufferedWriter
        |
        +-- OutputStreamWriter
        |     |
        |     +-- FileWriter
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


## c. Reader Class

Abstract base class for character input streams.

```java
public abstract class Reader
        implements Readable, Closeable
```

Important methods:

| Method | Purpose |
|---|---|
| read() | Read one UTF-16 code unit or -1 |
| read(char[] cbuf) | Read characters into array |
| read(char[] cbuf, int off, int len) | Read selected characters |
| skip(long n) | Skip characters |
| ready() | Check whether reading is ready |
| mark(int readAheadLimit) | Mark position if supported |
| reset() | Reset position if supported |
| markSupported() | Check mark support |
| close() | Close reader |


## d. Writer Class

Abstract base class for character output streams.

```java
public abstract class Writer
        implements Appendable, Closeable, Flushable
```

Important methods:

```java
void write(int c)

void write(char[] cbuf)

void write(char[] cbuf, int off, int len)

void write(String str)

void write(String str, int off, int len)

Writer append(char c)

Writer append(CharSequence csq)

void flush()

void close()
```


## e. FileReader

Used to read characters from a text file.

Constructors in Java 8:

```java
FileReader(String fileName)

FileReader(File file)

FileReader(FileDescriptor fd)
```

Important methods:

- read()
- read(char[])
- read(char[], int, int)
- ready()
- getEncoding()
- close()

FileReader uses the platform's default charset
in Java 8.

For explicit character encoding, use InputStreamReader.


### Example

```java
import java.io.*;

public class FileReaderDemo {

    public static void main(String[] args)
            throws IOException {

        try (FileReader reader =
                     new FileReader("data.txt")) {

            int ch;

            while ((ch = reader.read()) != -1) {

                System.out.print((char) ch);
            }
        }
    }
}
```

Output, if data.txt contains Hello Java:

```
Hello Java
```


## f. FileWriter

Used to write character data into a text file.

Constructors in Java 8:

```java
FileWriter(String fileName)

FileWriter(String fileName, boolean append)

FileWriter(File file)

FileWriter(File file, boolean append)

FileWriter(FileDescriptor fd)
```

Important methods:

- write(int)
- write(char[])
- write(String)
- write(String, int, int)
- append()
- flush()
- getEncoding()
- close()

Example:

```java
import java.io.*;

public class FileWriterDemo {

    public static void main(String[] args)
            throws IOException {

        try (FileWriter writer =
                     new FileWriter("data.txt")) {

            writer.write("Hello Java");

            writer.write(System.lineSeparator());

            writer.write("File Handling");
        }
    }
}
```

File contents:

```
Hello Java
File Handling
```


## g. BufferedReader

Used to read character data in a buffered manner.

Constructors:

```java
BufferedReader(Reader in)

BufferedReader(Reader in, int size)
```

Important methods:

| Method | Return Type | Purpose |
|---|---|---|
| read() | int | Read one character |
| read(char[], int, int) | int | Read multiple characters |
| readLine() | String | Read one line |
| lines() | Stream<String> | Return functional stream of lines |
| ready() | boolean | Check reading readiness |
| skip(long n) | long | Skip characters |
| mark(int limit) | void | Mark position |
| reset() | void | Reset position |
| close() | void | Close reader |

### readLine()

```java
public String readLine() throws IOException
```

- Reads one complete line.
- Removes the line termination characters.
- Returns null when EOF is reached.
- Returns an empty string for an empty line.

Important:

```
read()       --> -1 at EOF

readLine()   --> null at EOF
```

### lines()

```java
public Stream<String> lines()
```

- Introduced in Java 8.
- Returns a lazily populated functional stream.
- Each stream element represents one line.
- I/O errors during stream processing are wrapped
  in UncheckedIOException.

The BufferedReader should remain open while the
functional stream is being processed.


## h. BufferedWriter

Used to write characters in a buffered manner.

Constructors:

```java
BufferedWriter(Writer out)

BufferedWriter(Writer out, int size)
```

Important methods:

- write(int)
- write(char[], int, int)
- write(String, int, int)
- newLine()
- append()
- flush()
- close()

Example:

```java
import java.io.*;

public class BufferedWriterDemo {

    public static void main(String[] args)
            throws IOException {

        try (BufferedWriter writer =
                     new BufferedWriter(
                             new FileWriter("data.txt")
                     )) {

            writer.write("Core Java");

            writer.newLine();

            writer.write("File Handling");
        }
    }
}
```

File contents:

```
Core Java
File Handling
```

newLine() writes the platform-specific line separator.


## i. PrintWriter

Used to write formatted and human-readable text.

Constructors:

```java
PrintWriter(Writer out)

PrintWriter(Writer out, boolean autoFlush)

PrintWriter(OutputStream out)

PrintWriter(OutputStream out, boolean autoFlush)

PrintWriter(String fileName)

PrintWriter(String fileName, String charsetName)

PrintWriter(File file)

PrintWriter(File file, String charsetName)
```

Important methods:

| Method | Purpose |
|---|---|
| print() | Print value without new line |
| println() | Print value followed by new line |
| printf() | Print formatted output |
| format() | Format output |
| write() | Write characters |
| append() | Append characters |
| flush() | Flush output |
| checkError() | Check whether output error occurred |
| close() | Close writer |

Example:

```java
import java.io.*;
import java.util.Locale;

public class PrintWriterDemo {

    public static void main(String[] args)
            throws IOException {

        try (PrintWriter pw =
                     new PrintWriter(
                             new FileWriter("student.txt")
                     )) {

            pw.println("Student Details");

            pw.println(101);

            pw.println("Suraj");

            pw.printf(
                    Locale.ROOT,
                    "Marks: %.2f%n",
                    85.567
            );

            if (pw.checkError()) {

                throw new IOException("Writing failed");
            }
        }
    }
}
```

File contents:

```
Student Details
101
Suraj
Marks: 85.57
```


## j. InputStreamReader

Acts as a bridge between byte streams and
character streams.

Converts bytes into characters using a charset.

Constructors:

```java
InputStreamReader(InputStream in)

InputStreamReader(InputStream in, String charsetName)

InputStreamReader(InputStream in, Charset cs)

InputStreamReader(InputStream in, CharsetDecoder dec)
```

Important methods:

- read()
- read(char[], int, int)
- getEncoding()
- ready()
- close()

Example:

```java
BufferedReader br =
        new BufferedReader(
                new InputStreamReader(
                        System.in,
                        StandardCharsets.UTF_8
                )
        );
```

Flow:

```
Keyboard / Input Source
           |
           v
       System.in
           |
           | Bytes
           v
   InputStreamReader
           |
           | Characters
           v
     BufferedReader
           |
           v
     Java Application
```


## k. OutputStreamWriter

Acts as a bridge between character streams and
byte streams.

Converts characters into bytes using a charset.

Constructors:

```java
OutputStreamWriter(OutputStream out)

OutputStreamWriter(OutputStream out, String charsetName)

OutputStreamWriter(OutputStream out, Charset cs)

OutputStreamWriter(OutputStream out, CharsetEncoder enc)
```

Important methods:

- write()
- getEncoding()
- append()
- flush()
- close()

Example:

```java
BufferedWriter writer =
        new BufferedWriter(
                new OutputStreamWriter(
                        new FileOutputStream("data.txt"),
                        StandardCharsets.UTF_8
                )
        );
```

Flow:

```
Java Application
       |
       | Characters
       v
BufferedWriter
       |
       v
OutputStreamWriter
       |
       | Encoded Bytes
       v
FileOutputStream
       |
       v
Text File
```


## l. Other Important Character Streams

| Class | Important Constructors | Purpose |
|---|---|---|
| CharArrayReader | CharArrayReader(char[]) | Read from character array |
| CharArrayWriter | CharArrayWriter(), CharArrayWriter(int) | Write into character array |
| StringReader | StringReader(String) | Read characters from string |
| StringWriter | StringWriter(), StringWriter(int) | Write characters into memory |
| PipedReader | PipedReader(), PipedReader(PipedWriter) | Receive characters from pipe |
| PipedWriter | PipedWriter(), PipedWriter(PipedReader) | Send characters through pipe |
| LineNumberReader | LineNumberReader(Reader) | Read and track line numbers |
| PushbackReader | PushbackReader(Reader), PushbackReader(Reader, int) | Push characters back |

Important methods:

- CharArrayWriter: toCharArray(), size(), reset()
- StringWriter: toString(), getBuffer()
- LineNumberReader: readLine(), getLineNumber()
- PushbackReader: unread()
- PipedReader / PipedWriter: connect(), close()


## m. Byte Stream vs Character Stream

| Feature | Byte Stream | Character Stream |
|---|---|---|
| Base input class | InputStream | Reader |
| Base output class | OutputStream | Writer |
| Transfer unit | 8-bit byte | UTF-16 code unit |
| Encoding conversion | Not automatic | Supported |
| Suitable for | Binary data | Text data |
| File input | FileInputStream | FileReader |
| File output | FileOutputStream | FileWriter |
| Buffered input | BufferedInputStream | BufferedReader |
| Buffered output | BufferedOutputStream | BufferedWriter |
| EOF using read() | -1 | -1 |


# 6. File Class

The java.io.File class represents a file or
directory pathname.

It does not directly read or write file contents.

```java
public class File
        implements Serializable, Comparable<File>
```

Creating a File object does not automatically
create a physical file.


## a. Constructors

```java
File(String pathname)

File(String parent, String child)

File(File parent, String child)

File(URI uri)
```


## b. Important Methods

| Method | Return Type | Purpose |
|---|---|---|
| exists() | boolean | Check existence |
| isFile() | boolean | Check regular file |
| isDirectory() | boolean | Check directory |
| canRead() | boolean | Check read permission |
| canWrite() | boolean | Check write permission |
| canExecute() | boolean | Check execute permission |
| createNewFile() | boolean | Create empty file |
| mkdir() | boolean | Create directory |
| mkdirs() | boolean | Create parent directories also |
| delete() | boolean | Delete file or empty directory |
| renameTo(File dest) | boolean | Attempt rename or move |
| getName() | String | Return file name |
| getPath() | String | Return pathname |
| getAbsolutePath() | String | Return absolute pathname |
| getCanonicalPath() | String | Return canonical pathname |
| getParent() | String | Return parent pathname |
| length() | long | Return file size in bytes |
| lastModified() | long | Return last modified time |
| list() | String[] | List directory entry names |
| listFiles() | File[] | List directory entries |
| isHidden() | boolean | Check hidden status |
| toPath() | Path | Convert to NIO Path |


## c. File Validation Example

```java
import java.io.File;

public class FileValidationDemo {

    public static void main(String[] args) {

        File file = new File("data.txt");

        if (file.exists()
                && file.isFile()
                && file.canRead()) {

            System.out.println("Valid file");

            System.out.println(file.getName());

            System.out.println(file.getAbsolutePath());

            System.out.println(file.length());

        } else {

            System.out.println("Invalid or unreadable file");
        }
    }
}
```

These checks are useful before opening a stream.

However, the file may change between validation and
opening, so IOException must still be handled.


## d. Creating a File and Directory

```java
import java.io.*;

public class CreateFileDemo {

    public static void main(String[] args)
            throws IOException {

        File directory = new File("documents");

        if (!directory.exists() && !directory.mkdirs()) {

            throw new IOException(
                    "Unable to create directory"
            );
        }

        File file = new File(directory, "student.txt");

        if (file.createNewFile()) {

            System.out.println("File created");

        } else {

            System.out.println("File already exists");
        }
    }
}
```


## e. Absolute Path vs Relative Path

Absolute path:

```java
File file = new File("D:\\CDAC\\data.txt");
```

Relative path:

```java
File file = new File("data.txt");
```

An absolute path identifies a location from the
filesystem root.

A relative path is resolved relative to the
application's working directory.

Portable path construction:

```java
File file = new File("documents", "data.txt");
```


# 7. Chaining of I/O Streams

Stream chaining means connecting multiple I/O
streams to provide additional functionality.

Each wrapper performs a particular responsibility.


## a. Binary Output Stream Chain

```
Java Application
       |
       | Primitive Data
       v
DataOutputStream
       |
       | Binary Data
       v
BufferedOutputStream
       |
       | Buffered Bytes
       v
FileOutputStream
       |
       v
Binary File
```

Code:

```java
DataOutputStream out =
        new DataOutputStream(
                new BufferedOutputStream(
                        new FileOutputStream("data.bin")
                )
        );
```


## b. Binary Input Stream Chain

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
     | Primitive Data
     v
Java Application
```

Code:

```java
DataInputStream in =
        new DataInputStream(
                new BufferedInputStream(
                        new FileInputStream("data.bin")
                )
        );
```


## c. Character Input Stream Chain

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

Code:

```java
BufferedReader br =
        new BufferedReader(
                new FileReader("data.txt")
        );
```


## d. Character Output Stream Chain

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

Code:

```java
PrintWriter pw =
        new PrintWriter(
                new BufferedWriter(
                        new FileWriter("data.txt")
                )
        );
```

PrintWriter can also wrap FileWriter directly.

An explicit BufferedWriter is useful when we want
to control buffering ourselves.


## e. Why Do We Use Stream Chaining?

Instead of creating one class containing every
possible I/O feature, Java provides separate
classes for separate responsibilities.

For example:

```
FileOutputStream

    Responsibility:
    Write raw bytes to a file.


BufferedOutputStream

    Responsibility:
    Buffer data for efficient writing.


DataOutputStream

    Responsibility:
    Convert primitive values into binary format.
```

Combining them provides:

- File handling
- Buffering
- Primitive data conversion

This improves modularity and reusability.


# 8. Try-with-Resources

Introduced in Java 7.

Try-with-resources automatically closes resources
after execution of the try block.

The resource must implement AutoCloseable.


## a. Interface Hierarchy

```
AutoCloseable
      |
      +-- Closeable
             |
             +-- InputStream
             |
             +-- OutputStream
             |
             +-- Reader
             |
             +-- Writer
```

Flushable is a separate interface implemented
by OutputStream and Writer.


## b. Before Java 7

```java
FileReader reader = null;

try {

    reader = new FileReader("data.txt");

    // Read data

} finally {

    if (reader != null) {

        reader.close();
    }
}
```


## c. Using Try-with-Resources

```java
try (FileReader reader =
             new FileReader("data.txt")) {

    // Read data
}
```

Advantages:

- Automatically closes resources.
- Reduces boilerplate code.
- Helps prevent resource leaks.
- Closes resources even if an exception occurs.


## d. Multiple Resources

```java
try (
    FileInputStream fis =
            new FileInputStream("source.bin");

    BufferedInputStream bis =
            new BufferedInputStream(fis);

    FileOutputStream fos =
            new FileOutputStream("destination.bin");

    BufferedOutputStream bos =
            new BufferedOutputStream(fos)
) {

    // Read and write data
}
```

Resources are initialized from left to right.

They are closed in reverse order.

```
Opening Order:

FIS --> BIS --> FOS --> BOS


Closing Order:

BOS --> FOS --> BIS --> FIS
```

Declaring individual resources also protects
already-opened streams if a later constructor fails.


## e. Does Closing the Outer Stream Close Inner Streams?

Normally, yes, for the standard wrapper streams.

Example:

```java
BufferedReader br =
        new BufferedReader(
                new FileReader("data.txt")
        );

br.close();
```

Closing BufferedReader also closes its underlying
FileReader.


## f. Suppressed Exceptions

If an exception occurs inside the try block and
another exception occurs while closing the resource,
the closing exception is generally suppressed.

It can be accessed using:

```java
exception.getSuppressed();
```


## g. flush() vs close()

| flush() | close() |
|---|---|
| Sends buffered output downstream | Releases stream resources |
| Stream remains open | Stream is normally unusable afterward |
| Can be called multiple times | Normally called at end of usage |
| Does not necessarily guarantee disk persistence | May flush pending output before closing |

flush() does not guarantee that data has physically
reached permanent storage.

For stronger disk synchronization, APIs such as
FileDescriptor.sync() and FileChannel.force()
can be used when appropriate.


# 9. Reading and Writing Text Files

## Example 1: Read Text File Line by Line

Objective:

Read data from a text file using buffering until EOF
and display it.


### Stream Chain

```
              Text File
                  |
                  v
             FileReader
             Node Stream
                  |
                  v
           BufferedReader
           Buffering Stream
                  |
                  v
            Java Application
```


### Complete Program

File: ReadTextFile.java

```java
import java.io.*;
import java.util.Scanner;

public class ReadTextFile {

    public static void main(String[] args) {

        try (Scanner sc = new Scanner(System.in)) {

            System.out.println("Enter file name:");

            String fileName = sc.nextLine();

            try (BufferedReader br =
                         new BufferedReader(
                                 new FileReader(fileName)
                         )) {

                String line;

                while ((line = br.readLine()) != null) {

                    System.out.println(line);
                }

                System.out.println("Data reading completed");
            }

        } catch (IOException e) {

            e.printStackTrace();
        }
    }
}
```

Suppose student.txt contains:

```
101 Suraj Java
102 Rahul SQL
103 Amit Spring Boot
```

Input:

```
student.txt
```

Output:

```
101 Suraj Java
102 Rahul SQL
103 Amit Spring Boot
Data reading completed
```


### Internal Working

```
                  Start
                    |
                    v
              Open Text File
                    |
                    v
                readLine()
                    |
                    v
              Is line null?
                /       \
              Yes        No
               |          |
               v          v
          Close File   Display Line
               |          |
               v          |
              End         |
                          |
                          +--> readLine()
```


## Example 2: Read Text File Using Functional Stream

Instead of:

```java
String line;

while ((line = br.readLine()) != null) {

    System.out.println(line);
}
```

We can use:

```java
br.lines().forEach(System.out::println);
```


### Complete Program

```java
import java.io.*;

public class FunctionalFileRead {

    public static void main(String[] args)
            throws IOException {

        try (BufferedReader br =
                     new BufferedReader(
                             new FileReader("student.txt")
                     )) {

            br.lines()

              .forEach(System.out::println);
        }
    }
}
```


## Example 3: Copy Text File Using I/O Stream Chain

Objective:

Read data from a source text file and write it into
a destination text file.


### Stream Chain

```
              Source Text File
                      |
                      v
                 FileReader
                      |
                      v
               BufferedReader
                      |
                      v
               Java Application
                      |
                      v
                 PrintWriter
                      |
                      v
                 FileWriter
                      |
                      v
            Destination Text File
```


### Complete Program

```java
import java.io.*;

public class CopyTextFile {

    public static void main(String[] args)
            throws IOException {

        try (
            BufferedReader br =
                    new BufferedReader(
                            new FileReader("source.txt")
                    );

            PrintWriter pw =
                    new PrintWriter(
                            new FileWriter("destination.txt")
                    )
        ) {

            String line;

            while ((line = br.readLine()) != null) {

                pw.println(line);
            }

            if (pw.checkError()) {

                throw new IOException("File writing failed");
            }
        }

        System.out.println("File copied successfully");
    }
}
```

Using functional programming:

```java
br.lines().forEach(line -> pw.println(line));
```

Using method reference:

```java
br.lines().forEach(pw::println);
```

Important:

readLine() removes the original line separators.

println() inserts the platform-specific line separator.

Therefore, this is a logical text copy, not necessarily
an exact byte-for-byte copy.

Also, source and destination must be different files.


## Example 4: Filter File Data Using Functional Stream

Suppose students.txt contains:

```
Suraj,85
Rahul,45
Amit,75
Neha,35
```

Requirement:

Display students having marks greater than or equal
to 60.


### Program

```java
import java.io.*;

public class FilterStudentFile {

    public static void main(String[] args)
            throws IOException {

        try (BufferedReader br =
                     new BufferedReader(
                             new FileReader("students.txt")
                     )) {

            br.lines()

              .map(line -> line.split(","))

              .filter(data ->
                      Integer.parseInt(data[1]) >= 60)

              .forEach(data ->
                      System.out.println(
                              data[0] + " " + data[1]
                      ));
        }
    }
}
```

Output:

```
Suraj 85
Amit 75
```

This example assumes that each input line contains
a valid name and integer marks value.


## Example 5: Count Lines, Words and Characters

```java
import java.io.*;

public class FileStatistics {

    public static void main(String[] args)
            throws IOException {

        int lines = 0;

        int words = 0;

        int characters = 0;

        try (BufferedReader br =
                     new BufferedReader(
                             new FileReader("data.txt")
                     )) {

            String line;

            while ((line = br.readLine()) != null) {

                lines++;

                characters += line.length();

                if (!line.trim().isEmpty()) {

                    words += line.trim()
                                 .split("\\s+")
                                 .length;
                }
            }
        }

        System.out.println("Lines: " + lines);

        System.out.println("Words: " + words);

        System.out.println("Characters: " + characters);
    }
}
```

Input file:

```
Hello Java
File Handling
```

Output:

```
Lines: 2
Words: 4
Characters: 23
```

Character count excludes line separators and counts
UTF-16 code units.


# 10. Why PrintWriter Instead of BufferedWriter?

Both classes are used for writing character data.

However, PrintWriter provides additional convenience
methods for formatted and human-readable output.


## a. BufferedWriter

```java
BufferedWriter bw =
        new BufferedWriter(
                new FileWriter("data.txt")
        );

bw.write("Student ID: ");

bw.write(String.valueOf(101));

bw.newLine();

bw.write("Marks: ");

bw.write(String.valueOf(85.50));

bw.close();
```


## b. PrintWriter

```java
PrintWriter pw =
        new PrintWriter(
                new FileWriter("data.txt")
        );

pw.println("Student ID: " + 101);

pw.printf("Marks: %.2f%n", 85.50);

pw.close();
```


## c. PrintWriter vs BufferedWriter

| Feature | BufferedWriter | PrintWriter |
|---|---|---|
| Main purpose | Efficient character buffering | Convenient formatted text output |
| Buffer size customization | Supported | No direct constructor parameter |
| write() | Supported | Supported |
| print() | Not supported | Supported |
| println() | Not supported | Supported |
| printf() | Not supported | Supported |
| newLine() | Supported | Use println() |
| Primitive values | Manual conversion for text representation | Direct print methods |
| Wrap Writer | Yes | Yes |
| Wrap OutputStream directly | No | Yes |
| Automatic flushing option | No | Yes |
| IOException during writing | Propagated | Normally recorded internally |
| Error checking | try-catch | checkError() |


## d. Important Difference: write(int) vs print(int)

```java
bw.write(65);
```

Writes the character A.

```java
pw.print(65);
```

Writes the text 65.

```java
pw.write(65);
```

Writes the character A.

Therefore, write(int) and print(int) have
different meanings.


## e. Auto-Flushing in PrintWriter

```java
PrintWriter pw =
        new PrintWriter(
                new FileWriter("data.txt"),
                true
        );
```

When autoFlush is true, flushing occurs after:

- println()
- printf()
- format()

Auto-flushing does not occur merely because print()
or write() writes a newline character.


## f. Exception Handling in PrintWriter

PrintWriter normally does not propagate IOExceptions
from its writing methods.

Instead, it records an internal error state.

```java
if (pw.checkError()) {

    System.out.println("Error occurred while writing");
}
```

checkError() also flushes the stream if it is open.

Constructors can still throw exceptions.


## g. Which One Should We Use?

Use PrintWriter when:

- Writing reports.
- Writing formatted text.
- Printing primitive values.
- Using println() and printf().

Use BufferedWriter when:

- Writing large amounts of raw character data.
- Custom buffer size is required.
- Direct IOException propagation is important.

Both can be combined:

```java
PrintWriter pw =
        new PrintWriter(
                new BufferedWriter(
                        new FileWriter("data.txt"),
                        16384
                )
        );
```

PrintWriter is more convenient for formatted output,
but it is not universally better or faster than
BufferedWriter.


# 11. Reading and Writing Binary Files

Binary files contain data represented as bytes.

Examples:

- Images
- Audio files
- Video files
- PDF files
- Serialized objects
- Primitive binary records


## Example 1: Copy an Image Using Buffered Streams

### Stream Chain

```
              Source Image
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
            Destination Image
```


### Complete Program

```java
import java.io.*;

public class BinaryFileCopy {

    public static void main(String[] args)
            throws IOException {

        try (
            BufferedInputStream in =
                    new BufferedInputStream(
                            new FileInputStream("source.jpg")
                    );

            BufferedOutputStream out =
                    new BufferedOutputStream(
                            new FileOutputStream("copy.jpg")
                    )
        ) {

            byte[] buffer = new byte[8192];

            int bytesRead;

            while ((bytesRead = in.read(buffer)) != -1) {

                out.write(buffer, 0, bytesRead);
            }
        }

        System.out.println("Image copied successfully");
    }
}
```


### Why Use bytesRead in write()?

Suppose the buffer size is 8192 bytes.

The final read operation may read only 100 bytes.

```java
out.write(buffer);
```

This would write all 8192 bytes, including unwanted
old data remaining in the buffer.

Correct:

```java
out.write(buffer, 0, bytesRead);
```

Only the valid bytes are written.


## Example 2: Write Binary Values Directly

```java
import java.io.*;

public class BinaryWriteDemo {

    public static void main(String[] args)
            throws IOException {

        try (FileOutputStream out =
                     new FileOutputStream("data.bin")) {

            out.write(65);

            out.write(66);

            out.write(67);
        }
    }
}
```

Binary representation:

```
65 --> 01000001

66 --> 01000010

67 --> 01000011
```

Important:

```java
out.write(300);
```

Writes only the lowest 8 bits of 300.

```
300 % 256 = 44
```

It does not write the complete four-byte integer.

To write complete primitive values, use
DataOutputStream.


# 12. DataOutputStream and DataInputStream

Suppose a Product object contains:

```java
private int id;

private String name;

private Category productCategory;

private LocalDate manufactureDate;

private double price;
```

FileOutputStream directly accepts bytes.

To store these values in a binary file, we need
a way to convert primitive data and strings into
a defined binary representation.

Java provides:

- DataOutputStream
- DataInputStream


# 12.1 DataOutputStream

DataOutputStream is used to write Java primitive
data types and specially encoded strings into
a binary stream.

```java
public class DataOutputStream
        extends FilterOutputStream
        implements DataOutput
```


## a. Constructor

```java
DataOutputStream(OutputStream out)
```


## b. Important Methods

| Method | Data Written |
|---|---|
| writeBoolean(boolean v) | Boolean |
| writeByte(int v) | 1 byte |
| writeShort(int v) | 2 bytes |
| writeChar(int v) | 2-byte UTF-16 code unit |
| writeInt(int v) | 4 bytes |
| writeLong(long v) | 8 bytes |
| writeFloat(float v) | 4 bytes |
| writeDouble(double v) | 8 bytes |
| writeUTF(String s) | Modified UTF-8 string |
| writeBytes(String s) | Low 8 bits of each character |
| writeChars(String s) | Two bytes per UTF-16 code unit |
| write(byte[] b) | Raw bytes |
| size() | Number of bytes written, capped at Integer.MAX_VALUE |
| flush() | Flush output |
| close() | Close stream |


## c. Stream Chain

```
Java Application
       |
       | int, double, boolean, String
       v
DataOutputStream
       |
       | Binary Representation
       v
BufferedOutputStream
       |
       v
FileOutputStream
       |
       v
Binary File
```


## d. Example

```java
import java.io.*;

public class DataOutputDemo {

    public static void main(String[] args)
            throws IOException {

        try (DataOutputStream out =
                     new DataOutputStream(
                             new BufferedOutputStream(
                                     new FileOutputStream(
                                             "student.bin"
                                     )
                             )
                     )) {

            out.writeInt(101);

            out.writeUTF("Suraj");

            out.writeDouble(85.50);

            out.writeBoolean(true);
        }

        System.out.println("Student data stored");
    }
}
```


## e. Internal Binary Representation

```java
out.writeInt(101);
```

Writes four bytes in big-endian order.

```
Decimal Value:

101


Binary Representation:

00000000  00000000  00000000  01100101


Hexadecimal Representation:

00        00        00        65
```

writeInt() stores the complete integer, unlike
OutputStream.write(int).


# 12.2 DataInputStream

DataInputStream is used to read primitive data types
and specially encoded strings from a binary stream.

```java
public class DataInputStream
        extends FilterInputStream
        implements DataInput
```


## a. Constructor

```java
DataInputStream(InputStream in)
```


## b. Important Methods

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

readFully() attempts to fill the entire requested
array or throws EOFException if insufficient data
is available.


## c. Stream Chain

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
     | int, double, boolean, String
     v
Java Application
```


## d. Example

```java
import java.io.*;

public class DataInputDemo {

    public static void main(String[] args)
            throws IOException {

        try (DataInputStream in =
                     new DataInputStream(
                             new BufferedInputStream(
                                     new FileInputStream(
                                             "student.bin"
                                     )
                             )
                     )) {

            int id = in.readInt();

            String name = in.readUTF();

            double marks = in.readDouble();

            boolean passed = in.readBoolean();

            System.out.println(id);

            System.out.println(name);

            System.out.println(marks);

            System.out.println(passed);
        }
    }
}
```

Output:

```
101
Suraj
85.5
true
```


## e. Important Rule: Reading and Writing Order

The order and data types used while reading must
match the order and data types used while writing.

```
Writing Order                 Reading Order

writeInt()       ---------->  readInt()

writeUTF()       ---------->  readUTF()

writeDouble()    ---------->  readDouble()

writeBoolean()   ---------->  readBoolean()
```

Incorrect order can produce:

- Incorrect values
- EOFException
- UTFDataFormatException
- Invalid reconstructed records


## f. writeUTF() vs writeChars() vs writeBytes()

| Method | Representation |
|---|---|
| writeUTF() | Modified UTF-8 with length prefix |
| writeChars() | Two bytes per UTF-16 code unit |
| writeBytes() | Lowest 8 bits of each UTF-16 code unit |

writeUTF() uses a two-byte encoded-length prefix.

Its encoded string length cannot exceed 65535 bytes.

It uses modified UTF-8, which differs from standard
UTF-8 in some cases.

For large strings or standard UTF-8 formats, use
explicit encoding and store the required length.


# 12.3 Practical Example: Product Management Using Binary Files

Objective:

1. Create Product objects.
2. Store Product objects in a Map.
3. Write product fields using DataOutputStream.
4. Restore products using DataInputStream.
5. Display restored product details.


## Project Structure

```
ProductManagement/
    |
    +-- src/
          |
          +-- com/
          |     |
          |     +-- app/
          |           |
          |           +-- core/
          |                 |
          |                 +-- Category.java
          |                 |
          |                 +-- Product.java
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


## Step 1: Category.java

```java
package com.app.core;

public enum Category {

    ELECTRONICS,

    CLOTHING,

    GROCERY,

    STATIONERY
}
```


## Step 2: Product.java

```java
package com.app.core;

import java.time.LocalDate;

public class Product {

    private int id;

    private String name;

    private Category productCategory;

    private LocalDate manufactureDate;

    private double price;

    public Product(
            int id,
            String name,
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

        return id + " " + name + " "
                + productCategory + " "
                + manufactureDate + " "
                + price;
    }
}
```


## Step 3: CollectionUtils.java

```java
package utils;

import java.time.LocalDate;
import java.util.*;

import com.app.core.Category;
import com.app.core.Product;

public interface CollectionUtils {

    static List<Product> populateData() {

        return Arrays.asList(

                new Product(
                        101,
                        "Laptop",
                        Category.ELECTRONICS,
                        LocalDate.parse("2025-01-10"),
                        55000
                ),

                new Product(
                        102,
                        "Shirt",
                        Category.CLOTHING,
                        LocalDate.parse("2025-02-15"),
                        1200
                ),

                new Product(
                        103,
                        "Notebook",
                        Category.STATIONERY,
                        LocalDate.parse("2025-03-20"),
                        100
                )
        );
    }

    static Map<Integer, Product> populateMapFromList(
            List<Product> products) {

        Map<Integer, Product> map =
                new LinkedHashMap<>();

        products.forEach(
                product -> map.put(
                        product.getId(),
                        product
                )
        );

        return map;
    }
}
```


## Step 4: IOUtils.java

```java
package utils;

import java.io.*;
import java.time.LocalDate;
import java.util.*;

import com.app.core.Category;
import com.app.core.Product;

public interface IOUtils {

    static void storeProductDetails(
            Map<Integer, Product> map,
            String fileName) throws IOException {

        try (DataOutputStream out =
                     new DataOutputStream(
                             new BufferedOutputStream(
                                     new FileOutputStream(
                                             fileName
                                     )
                             )
                     )) {

            // Store number of product records

            out.writeInt(map.size());

            for (Product product : map.values()) {

                out.writeInt(product.getId());

                out.writeUTF(product.getName());

                out.writeUTF(
                        product.getProductCategory().name()
                );

                out.writeUTF(
                        product.getManufactureDate()
                               .toString()
                );

                out.writeDouble(product.getPrice());
            }
        }
    }

    static Map<Integer, Product> restoreProductDetails(
            String fileName) throws IOException {

        File file = new File(fileName);

        if (!file.exists()
                || !file.isFile()
                || !file.canRead()) {

            throw new IOException(
                    "Invalid or unreadable file"
            );
        }

        Map<Integer, Product> map =
                new LinkedHashMap<>();

        try (DataInputStream in =
                     new DataInputStream(
                             new BufferedInputStream(
                                     new FileInputStream(file)
                             )
                     )) {

            int count = in.readInt();

            if (count < 0) {

                throw new IOException(
                        "Invalid product count"
                );
            }

            for (int i = 0; i < count; i++) {

                int id = in.readInt();

                String name = in.readUTF();

                Category category =
                        Category.valueOf(in.readUTF());

                LocalDate date =
                        LocalDate.parse(in.readUTF());

                double price = in.readDouble();

                Product product = new Product(
                        id, name, category, date, price
                );

                map.put(id, product);
            }
        }

        return map;
    }
}
```


## Step 5: StoreProductDetails.java

```java
package tester;

import java.io.IOException;
import java.util.Scanner;

import static utils.CollectionUtils.*;
import static utils.IOUtils.*;

public class StoreProductDetails {

    public static void main(String[] args) {

        try (Scanner sc = new Scanner(System.in)) {

            System.out.println("Enter binary file name:");

            String fileName = sc.nextLine();

            storeProductDetails(
                    populateMapFromList(populateData()),
                    fileName
            );

            System.out.println(
                    "Products stored successfully"
            );

        } catch (IOException e) {

            e.printStackTrace();
        }
    }
}
```

Input:

```
products.bin
```

Output:

```
Products stored successfully
```


## Step 6: RestoreProductDetails.java

```java
package tester;

import java.io.IOException;
import java.util.*;

import com.app.core.Product;

import static utils.IOUtils.restoreProductDetails;

public class RestoreProductDetails {

    public static void main(String[] args) {

        try (Scanner sc = new Scanner(System.in)) {

            System.out.println("Enter binary file name:");

            Map<Integer, Product> map =
                    restoreProductDetails(sc.nextLine());

            System.out.println("Restored product details:");

            map.forEach(
                    (key, value) -> System.out.println(value)
            );

        } catch (IOException e) {

            e.printStackTrace();
        }
    }
}
```

Output:

```
Restored product details:

101 Laptop ELECTRONICS 2025-01-10 55000.0
102 Shirt CLOTHING 2025-02-15 1200.0
103 Notebook STATIONERY 2025-03-20 100.0
```


## Step 7: Binary File Structure

```
+----------------------------------+
| Number of Products = 3           |
+----------------------------------+
| Product 1                        |
|                                  |
| id                               |
| name                             |
| category                         |
| manufactureDate                  |
| price                            |
+----------------------------------+
| Product 2                        |
|                                  |
| id                               |
| name                             |
| category                         |
| manufactureDate                  |
| price                            |
+----------------------------------+
| Product 3                        |
|                                  |
| id                               |
| name                             |
| category                         |
| manufactureDate                  |
| price                            |
+----------------------------------+
```

We store the record count first so that the reader
knows exactly how many products must be restored.

If EOF occurs before all records are read, the file
may be incomplete or corrupted.


## Alternative: Reading Records Until EOFException

The classroom example reads records using a
while(true) loop until EOFException occurs.

Example for a file containing records without
a count header:

```java
while (true) {

    int id;

    try {

        id = in.readInt();

    } catch (EOFException e) {

        break;
    }

    Product product = new Product(

            id,

            in.readUTF(),

            Category.valueOf(in.readUTF()),

            LocalDate.parse(in.readUTF()),

            in.readDouble()
    );

    map.put(id, product);
}
```

Important:

Catching EOFException around the entire record
can accidentally hide a partially written record.

Even catching it around readInt() cannot distinguish
clean EOF from an incomplete final integer.

Therefore, storing the number of records is a
better approach for this example.

Do not mix the count-based file format with the
EOF-based file format.


## Why Not Use map.forEach() While Writing?

The classroom example uses:

```java
map.forEach((key, product) -> {

    try {

        out.writeInt(product.getId());

        out.writeUTF(product.getName());

    } catch (IOException e) {

        throw new UncheckedIOException(e);
    }
});
```

Map.forEach() accepts BiConsumer.

BiConsumer.accept() does not declare IOException.

Therefore, checked exceptions must be handled
inside the lambda or wrapped appropriately.

A normal enhanced for loop allows IOException
to propagate directly.

For file writing, this can be simpler and avoids
silently continuing after a failed write.


# 13. Serialization and Deserialization

Using DataOutputStream, we manually write every
field of an object.

Using DataInputStream, we manually read every
field and reconstruct the object.

For complex objects, this becomes repetitive.

Java provides object streams to automatically
handle object serialization and deserialization.


## a. Serialization

Serialization is the process of converting the
state of a Java object into a serialized byte stream.

It is performed using ObjectOutputStream.

The resulting data can be:

- Stored in a file.
- Stored in memory.
- Stored in a database as binary data.
- Transferred through a network.


## b. Deserialization

Deserialization is the process of reconstructing
Java objects from a serialized byte stream.

It is performed using ObjectInputStream.


## c. Serialization and Deserialization Diagram

```
                    Java Object
                         |
                         |
                         v
                  Serialization
                ObjectOutputStream
                         |
                         v
                   Byte Stream
                         |
                         v
                    Binary File
                         |
                         v
                   Byte Stream
                         |
                         v
                 Deserialization
                ObjectInputStream
                         |
                         v
                Restored Java Object
```


## d. Need for Object Streams

Without object streams:

```java
out.writeInt(product.getId());

out.writeUTF(product.getName());

out.writeUTF(product.getProductCategory().name());

out.writeUTF(product.getManufactureDate().toString());

out.writeDouble(product.getPrice());
```

With object streams:

```java
out.writeObject(product);
```

For an entire Map:

```java
out.writeObject(map);
```

Object streams handle:

- Serializable instance fields.
- Class information.
- Referenced objects.
- Object relationships.
- Shared references.
- Circular references.


# 13.1 ObjectOutputStream

ObjectOutputStream is used to serialize Java objects.

```java
public class ObjectOutputStream
        extends OutputStream
        implements ObjectOutput, ObjectStreamConstants
```

ObjectOutput extends DataOutput and AutoCloseable.


## a. Constructor

```java
ObjectOutputStream(OutputStream out)
```


## b. Important Methods

| Method | Purpose |
|---|---|
| writeObject(Object obj) | Serialize object |
| writeUnshared(Object obj) | Write root object as unshared |
| writeInt(int val) | Write integer |
| writeDouble(double val) | Write double |
| writeFloat(float val) | Write float |
| writeBoolean(boolean val) | Write boolean |
| writeUTF(String str) | Write string |
| defaultWriteObject() | Write default serializable fields inside custom writeObject |
| reset() | Clear remembered object handles |
| flush() | Flush output |
| close() | Close stream |


## c. Stream Chain

```
Java Application
       |
       | Object / Object Graph
       v
ObjectOutputStream
       |
       | Serialized Bytes
       v
BufferedOutputStream
       |
       v
FileOutputStream
       |
       v
Binary File
```


# 13.2 ObjectInputStream

ObjectInputStream is used to deserialize Java objects.

```java
public class ObjectInputStream
        extends InputStream
        implements ObjectInput, ObjectStreamConstants
```

ObjectInput extends DataInput and AutoCloseable.


## a. Constructor

```java
ObjectInputStream(InputStream in)
```


## b. Important Methods

| Method | Purpose |
|---|---|
| readObject() | Deserialize object |
| readUnshared() | Read an unshared object |
| readInt() | Read integer |
| readDouble() | Read double |
| readBoolean() | Read boolean |
| readUTF() | Read string |
| defaultReadObject() | Restore default fields inside custom readObject |
| close() | Close stream |

readObject() can throw:

- IOException
- ClassNotFoundException


## c. Stream Chain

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
ObjectInputStream
     |
     | Restored Java Object
     v
Java Application
```


# 14. Serializable Marker Interface

Serializable is a marker interface available in
the java.io package.

```java
public interface Serializable {

}
```

It does not declare methods or fields.

It indicates that instances of a class are eligible
for Java object serialization.


## a. Why Do We Implement Serializable?

ObjectOutputStream checks whether an object is
serializable.

If a required object does not support serialization,
NotSerializableException can occur.


## b. Example

```java
class Student implements Serializable {

    private int id;

    private String name;
}
```


## c. Complete Serialization and Deserialization Program

File: SerializationDemo.java

```java
import java.io.*;

class Student implements Serializable {

    private static final long serialVersionUID = 1L;

    private int id;

    private String name;

    private double marks;

    public Student(int id, String name, double marks) {

        this.id = id;

        this.name = name;

        this.marks = marks;
    }

    @Override
    public String toString() {

        return id + " " + name + " " + marks;
    }
}

public class SerializationDemo {

    public static void main(String[] args)
            throws IOException, ClassNotFoundException {

        Student student =
                new Student(101, "Suraj", 85.50);


        // Serialization

        try (ObjectOutputStream out =
                     new ObjectOutputStream(
                             new FileOutputStream(
                                     "student.ser"
                             )
                     )) {

            out.writeObject(student);
        }

        System.out.println("Serialization completed");


        // Deserialization

        try (ObjectInputStream in =
                     new ObjectInputStream(
                             new FileInputStream(
                                     "student.ser"
                             )
                     )) {

            Student restored =
                    (Student) in.readObject();

            System.out.println(restored);
        }
    }
}
```

Output:

```
Serialization completed
101 Suraj 85.5
```


## d. Internal Working of Serialization

```
                 writeObject(student)
                          |
                          v
             Check Serializable Support
                          |
                   +------+------+
                   |             |
                  Yes            No
                   |             |
                   v             v
           Examine Object    NotSerializable
               State            Exception
                   |
                   v
         Traverse Required References
                   |
                   v
          Generate Serialized Format
                   |
                   v
              Write Byte Stream
                   |
                   v
                Binary File
```


## e. Memory Representation

Before serialization:

```
STACK                          HEAP

main() frame
+--------------+              +-------------------+
| student      | -----------> | Student Object    |
| reference    |              |                   |
+--------------+              | id = 101          |
                              | name = "Suraj"    |
                              | marks = 85.5      |
                              +-------------------+
                                       |
                                       v
                               ObjectOutputStream
                                       |
                                       v
                                student.ser
```

After deserialization:

```
student.ser
     |
     v
ObjectInputStream
     |
     v

STACK                          HEAP

+--------------+              +-------------------+
| restored     | -----------> | Restored Student  |
| reference    |              |                   |
+--------------+              | id = 101          |
                              | name = "Suraj"    |
                              | marks = 85.5      |
                              +-------------------+
```

For an ordinary serializable object, deserialization
reconstructs an object with the saved state.

It does not restore the original memory address.

Some special serialization mechanisms, such as
readResolve(), can return an existing object instead.


# 15. transient Keyword

The transient keyword is used to exclude an instance
field from default Java serialization.


## a. Syntax

```java
private transient String password;
```

Transient fields are skipped during default
serialization.

During ordinary deserialization, these fields
normally contain their default values.

| Data Type | Default Value |
|---|---|
| int | 0 |
| long | 0 |
| double | 0.0 |
| boolean | false |
| char | '\u0000' |
| Reference type | null |


## b. Example

```java
import java.io.*;

class User implements Serializable {

    private static final long serialVersionUID = 1L;

    private int id;

    private String username;

    private transient String password;

    private transient int otp;

    public User(
            int id,
            String username,
            String password,
            int otp) {

        this.id = id;

        this.username = username;

        this.password = password;

        this.otp = otp;
    }

    @Override
    public String toString() {

        return id + " " + username + " "
                + password + " " + otp;
    }
}

public class TransientDemo {

    public static void main(String[] args)
            throws IOException, ClassNotFoundException {

        User user =
                new User(101, "Suraj", "demoPassword", 1234);

        try (ObjectOutputStream out =
                     new ObjectOutputStream(
                             new FileOutputStream("user.ser")
                     )) {

            out.writeObject(user);
        }

        try (ObjectInputStream in =
                     new ObjectInputStream(
                             new FileInputStream("user.ser")
                     )) {

            User restored = (User) in.readObject();

            System.out.println(restored);
        }
    }
}
```

Output:

```
101 Suraj null 0
```


## c. Internal Working

```
Original Object

+----------------------------+
| id = 101                   |
| username = "Suraj"         |
| password = "demoPassword"  |  transient
| otp = 1234                 |  transient
+----------------------------+
              |
              v
       Serialization
              |
              v
+----------------------------+
| id = 101                   |
| username = "Suraj"         |
+----------------------------+
              |
              v
       Deserialization
              |
              v
+----------------------------+
| id = 101                   |
| username = "Suraj"         |
| password = null            |
| otp = 0                    |
+----------------------------+
```

Important:

transient is not encryption.

It does not protect sensitive information in memory
or prevent custom serialization code from writing it.

Real passwords should not be stored as plain text.


## d. Static Variables and Serialization

Static variables belong to the class, not an
individual object.

Therefore, static fields are not included in
default object serialization.

Example:

```java
class Employee implements Serializable {

    private static final long serialVersionUID = 1L;

    static String company = "ABC";

    int id;

    transient double temporarySalary;
}
```

Serialized:

```
id
```

Not serialized by default:

```
company
temporarySalary
```

After deserialization:

- id contains its saved value.
- temporarySalary normally contains 0.0.
- company contains the current class-level value.

Static variables are not automatically reset to
default values during deserialization.


## e. Which Fields Are Serialized?

| Field Type | Default Serialization |
|---|---|
| Normal instance field | Yes |
| Private instance field | Yes |
| Public instance field | Yes |
| Protected instance field | Yes |
| Final instance field | Yes |
| Static field | No |
| Transient field | No |
| Serializable reference | Yes, object graph is traversed |
| Non-serializable reference | Can cause exception unless excluded or specially handled |


# 16. serialVersionUID

serialVersionUID is a version identifier used
by Java serialization to check class compatibility.


## a. Syntax

```java
private static final long serialVersionUID = 1L;
```

Recommended declaration:

- private
- static
- final
- long


## b. Why Do We Need serialVersionUID?

During serialization, class information and its
serialVersionUID are recorded in the serialized data.

During deserialization, Java compares the stored
identifier with the identifier of the local class.

```
Serialized File
serialVersionUID = 1L

           |
           v

Local Java Class
serialVersionUID = 1L

           |
           v

Version Check Passed
```


## c. Version Mismatch

```
Serialized File
serialVersionUID = 1L

           |
           v

Local Java Class
serialVersionUID = 2L

           |
           v

InvalidClassException
```

If serialVersionUID is not explicitly declared,
Java computes one using class details.

Changes to the class may change the computed value.


## d. Important Points

- Explicit serialVersionUID is recommended.
- Matching IDs do not guarantee that all class
  changes are compatible.
- Compatible changes may allow old files to be read.
- Newly added fields normally receive default values
  when reading older serialized data.
- Incompatible changes can still cause errors.
- Changing serialVersionUID intentionally can reject
  older serialized versions.


# 17. Object Graph

An object graph represents an object and the
objects referenced directly or indirectly by it.

Example:

```java
Map<Integer, Product> map = new HashMap<>();
```

Memory representation:

```
                  HashMap Object
                        |
          +-------------+-------------+
          |                           |
          v                           v
      Entry 101                   Entry 102
          |                           |
          v                           v
      Product A                   Product B
          |                           |
    +-----+------+              +-----+------+
    |     |      |              |     |      |
    v     v      v              v     v      v

 String  Enum  LocalDate      String Enum  LocalDate
```

When we execute:

```java
out.writeObject(map);
```

Java serializes the required reachable object graph.

HashMap being Serializable is not sufficient.

Its keys, values and required referenced objects
must also support serialization.


## a. Non-Serializable Referenced Object

```java
class Address {

    String city;
}

class Employee implements Serializable {

    private static final long serialVersionUID = 1L;

    int id;

    Address address = new Address();
}
```

Serializing Employee can throw:

```
java.io.NotSerializableException: Address
```


## b. Solution 1: Implement Serializable

```java
class Address implements Serializable {

    private static final long serialVersionUID = 1L;

    String city;
}
```


## c. Solution 2: Mark Reference as transient

```java
class Employee implements Serializable {

    private static final long serialVersionUID = 1L;

    int id;

    transient Address address;
}
```

Now Address is excluded from default serialization.

After deserialization, address will normally be null.


## d. Shared References

Suppose two objects reference the same Address.

```
Employee A -------+
                  |
                  +-----> Address Object
                  |
Employee B -------+
```

When serialized together using the same object stream,
Java normally preserves the shared reference relationship.

It uses internal object handles to avoid repeatedly
serializing the same object.


## e. Circular References

Java serialization can also handle circular references.

```
Object A ----------> Object B
    ^                    |
    |                    |
    +--------------------+
```

Both objects must support serialization.

The object stream tracks previously encountered
objects instead of recursively writing them forever.


## f. Writing the Same Object Multiple Times

```java
out.writeObject(product);

product.setPrice(5000);

out.writeObject(product);
```

Assuming Product has a setPrice() method, the second
write may use the previously stored object handle
instead of writing the updated state.

To clear remembered handles:

```java
out.writeObject(product);

product.setPrice(5000);

out.reset();

out.writeObject(product);
```


# 18. Practical Example: Serialize Entire Product Map

In the earlier DataOutputStream example, every
product field was written manually.

Now we will store the complete Map using
ObjectOutputStream.


## Project Structure

```
ProductManagement/
    |
    +-- src/
          |
          +-- com/app/core/
          |       |
          |       +-- Category.java
          |       |
          |       +-- Product.java
          |
          +-- utils/
          |     |
          |     +-- CollectionUtils.java
          |     |
          |     +-- SerIOUtils.java
          |
          +-- tester/
                |
                +-- SerializeProducts.java
                |
                +-- DeserializeProducts.java
```


## Step 1: Update Product.java

Use the Product class from the previous example.

Add Serializable and serialVersionUID.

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

    public Product(
            int id,
            String name,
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

        return id + " " + name + " "
                + productCategory + " "
                + manufactureDate + " "
                + price;
    }
}
```

String, Integer, LocalDate and enum constants support
serialization.

LinkedHashMap also supports serialization.

Therefore, this product map can be serialized.

Category.java and CollectionUtils.java remain
unchanged.


## Step 2: SerIOUtils.java

```java
package utils;

import java.io.*;
import java.util.*;

import com.app.core.Product;

public interface SerIOUtils {

    static void storeProductDetails(
            Map<Integer, Product> map,
            String fileName) throws IOException {

        try (ObjectOutputStream out =
                     new ObjectOutputStream(
                             new BufferedOutputStream(
                                     new FileOutputStream(
                                             fileName
                                     )
                             )
                     )) {

            out.writeObject(map);
        }
    }

    static Map<Integer, Product> restoreProductDetails(
            String fileName)
            throws IOException, ClassNotFoundException {

        File file = new File(fileName);

        if (!file.exists()
                || !file.isFile()
                || !file.canRead()) {

            throw new IOException(
                    "Invalid or unreadable file"
            );
        }

        try (ObjectInputStream in =
                     new ObjectInputStream(
                             new BufferedInputStream(
                                     new FileInputStream(file)
                             )
                     )) {

            Object data = in.readObject();

            if (!(data instanceof Map)) {

                throw new IOException("Invalid map data");
            }

            Map<?, ?> restored = (Map<?, ?>) data;

            Map<Integer, Product> result =
                    new LinkedHashMap<>();

            for (Map.Entry<?, ?> entry :
                    restored.entrySet()) {

                if (!(entry.getKey() instanceof Integer)
                        || !(entry.getValue()
                             instanceof Product)) {

                    throw new IOException(
                            "Invalid product entry"
                    );
                }

                result.put(
                        (Integer) entry.getKey(),
                        (Product) entry.getValue()
                );
            }

            return result;
        }
    }
}
```


## Step 3: SerializeProducts.java

```java
package tester;

import java.util.Scanner;
import java.io.IOException;

import static utils.CollectionUtils.*;
import static utils.SerIOUtils.storeProductDetails;

public class SerializeProducts {

    public static void main(String[] args) {

        try (Scanner sc = new Scanner(System.in)) {

            System.out.println("Enter file name:");

            storeProductDetails(
                    populateMapFromList(populateData()),
                    sc.nextLine()
            );

            System.out.println("Products serialized");

        } catch (IOException e) {

            e.printStackTrace();
        }
    }
}
```


## Step 4: DeserializeProducts.java

```java
package tester;

import java.io.IOException;
import java.util.*;

import com.app.core.Product;

import static utils.SerIOUtils.restoreProductDetails;

public class DeserializeProducts {

    public static void main(String[] args) {

        try (Scanner sc = new Scanner(System.in)) {

            System.out.println("Enter file name:");

            Map<Integer, Product> map =
                    restoreProductDetails(sc.nextLine());

            System.out.println("Restored products:");

            map.values().forEach(System.out::println);

        } catch (IOException | ClassNotFoundException e) {

            e.printStackTrace();
        }
    }
}
```

Input:

```
products.ser
```

Output:

```
Restored products:

101 Laptop ELECTRONICS 2025-01-10 55000.0
102 Shirt CLOTHING 2025-02-15 1200.0
103 Notebook STATIONERY 2025-03-20 100.0
```


## Data Streams vs Object Streams

| Feature | Data Streams | Object Streams |
|---|---|---|
| Output class | DataOutputStream | ObjectOutputStream |
| Input class | DataInputStream | ObjectInputStream |
| Primitive data | Supported | Supported |
| Complete object | Manual field conversion | Supported |
| Object graph | Manual handling | Automatic handling |
| Serializable required | No | Yes, for ordinary serialized objects |
| Reading order | Must match written fields | Must match written objects and values |
| Class metadata | Not automatically included | Included |
| Format control | More explicit control | Java serialization format |
| Typical use | Custom binary records | Java object persistence |


# 19. Serialization with Inheritance

## Case 1: Parent Class Is Serializable

If the parent class implements Serializable,
its subclasses are automatically serializable.

```java
class Parent implements Serializable {

    private static final long serialVersionUID = 1L;

    int a = 10;
}

class Child extends Parent {

    private static final long serialVersionUID = 1L;

    int b = 20;
}
```

Both a and b are eligible for default serialization.


## Case 2: Parent Is Not Serializable

```java
class Parent {

    int a = 10;

    public Parent() {

        System.out.println("Parent constructor");
    }
}

class Child extends Parent implements Serializable {

    private static final long serialVersionUID = 1L;

    int b = 20;
}
```

During serialization:

- Child's serializable fields are saved.
- Parent's fields are not saved by default.

During deserialization:

- The first non-serializable superclass must have
  an accessible no-argument constructor.
- That constructor is invoked.
- The serializable subclass constructor is normally
  not invoked.
- Serializable fields are restored from the stream.


## Case 3: Complete Constructor Example

```java
import java.io.*;

class Parent {

    int a = 10;

    public Parent() {

        System.out.println("Parent constructor");
    }
}

class Child extends Parent implements Serializable {

    private static final long serialVersionUID = 1L;

    int b = 20;

    public Child() {

        System.out.println("Child constructor");
    }
}

public class InheritanceSerializationDemo {

    public static void main(String[] args)
            throws IOException, ClassNotFoundException {

        Child child = new Child();

        child.a = 100;

        child.b = 200;

        try (ObjectOutputStream out =
                     new ObjectOutputStream(
                             new FileOutputStream("child.ser")
                     )) {

            out.writeObject(child);
        }

        System.out.println("Deserialization started");

        try (ObjectInputStream in =
                     new ObjectInputStream(
                             new FileInputStream("child.ser")
                     )) {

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
Deserialization started
Parent constructor
10
200
```

Explanation:

- Parent.a was changed to 100.
- Parent is not Serializable.
- Its value was not saved.
- During deserialization, Parent constructor runs.
- Therefore, a is initialized to 10.
- Child.b was serialized and restored as 200.


# 20. Custom Serialization

Java allows us to customize serialization using
special methods.


## a. Method Signatures

```java
private void writeObject(ObjectOutputStream out)
        throws IOException
```

```java
private void readObject(ObjectInputStream in)
        throws IOException, ClassNotFoundException
```

These methods are recognized by the serialization
mechanism.

They are not methods declared by Serializable.


## b. Example

```java
import java.io.*;

class Account implements Serializable {

    private static final long serialVersionUID = 1L;

    private int id;

    private transient String note;

    public Account(int id, String note) {

        this.id = id;

        this.note = note;
    }

    private void writeObject(ObjectOutputStream out)
            throws IOException {

        out.defaultWriteObject();

        out.writeObject(note);
    }

    private void readObject(ObjectInputStream in)
            throws IOException, ClassNotFoundException {

        in.defaultReadObject();

        note = (String) in.readObject();
    }
}
```

Even though note is transient, custom serialization
explicitly writes and restores it.

This demonstrates that transient only excludes
a field from default serialization.


# 21. Externalizable Interface

Externalizable provides complete control over
object serialization and deserialization.

```java
public interface Externalizable extends Serializable {

    void writeExternal(ObjectOutput out)
            throws IOException;

    void readExternal(ObjectInput in)
            throws IOException, ClassNotFoundException;
}
```


## a. Important Points

- Externalizable extends Serializable.
- It is not a marker interface.
- The programmer decides which fields are stored.
- A public no-argument constructor is required.
- The public no-argument constructor is called
  during deserialization.
- writeExternal() and readExternal() must use
  compatible data formats.


## b. Example

```java
import java.io.*;

public class ExternalizableDemo {

    public static class Employee
            implements Externalizable {

        private static final long serialVersionUID = 1L;

        private int id;

        private String name;

        private double salary;

        public Employee() {

            System.out.println("No-argument constructor");
        }

        public Employee(
                int id,
                String name,
                double salary) {

            this.id = id;

            this.name = name;

            this.salary = salary;
        }

        @Override
        public void writeExternal(ObjectOutput out)
                throws IOException {

            out.writeInt(id);

            out.writeUTF(name);
        }

        @Override
        public void readExternal(ObjectInput in)
                throws IOException {

            id = in.readInt();

            name = in.readUTF();
        }

        @Override
        public String toString() {

            return id + " " + name + " " + salary;
        }
    }

    public static void main(String[] args)
            throws IOException, ClassNotFoundException {

        Employee emp =
                new Employee(101, "Suraj", 25000);

        try (ObjectOutputStream out =
                     new ObjectOutputStream(
                             new FileOutputStream("emp.ser")
                     )) {

            out.writeObject(emp);
        }

        try (ObjectInputStream in =
                     new ObjectInputStream(
                             new FileInputStream("emp.ser")
                     )) {

            Employee restored =
                    (Employee) in.readObject();

            System.out.println(restored);
        }
    }
}
```

Output:

```
No-argument constructor
101 Suraj 0.0
```

salary was not written by writeExternal().

Therefore, it retains its default value.


## c. Serializable vs Externalizable

| Feature | Serializable | Externalizable |
|---|---|---|
| Interface type | Marker interface | Normal interface |
| Methods declared | None | Two |
| Serialization | Automatic by default | Programmer-controlled |
| Customization | writeObject(), readObject() | writeExternal(), readExternal() |
| Public no-arg constructor | Not required for serializable class | Required |
| Constructor during deserialization | Serializable class constructor normally skipped | Public no-arg constructor invoked |
| transient | Excluded by default | Programmer decides what to write |
| Complexity | Lower | Higher |


# 22. Important Serialization Exceptions

| Exception | Reason |
|---|---|
| NotSerializableException | Required object is not serializable |
| InvalidClassException | Incompatible class or invalid serialization requirements |
| ClassNotFoundException | Required class unavailable during deserialization |
| StreamCorruptedException | Invalid object stream format or header |
| EOFException | Unexpected end of stream |
| OptionalDataException | Primitive data encountered when reading an object, or end of custom object data |
| InvalidObjectException | Object validation failure |
| WriteAbortedException | Previous serialization operation failed |


## a. NotSerializableException

```java
class Product {

    int id;
}
```

```java
out.writeObject(new Product());
```

Exception:

```
java.io.NotSerializableException: Product
```

Solution:

```java
class Product implements Serializable {

    private static final long serialVersionUID = 1L;

    int id;
}
```


## b. ClassNotFoundException

Occurs when the class required to reconstruct
the object is not available.

For example, the serialized file contains:

```
com.app.core.Product
```

But the Product class is missing from the
application's classpath.

Solution:

- Include the required class.
- Include the appropriate JAR dependency.
- Maintain compatible class and package names.


## c. InvalidClassException

Possible reasons:

- serialVersionUID mismatch.
- Incompatible class definition.
- Missing accessible no-argument constructor
  in the first non-serializable superclass.


## d. StreamCorruptedException

Can occur when:

- Reading a non-serialized file using ObjectInputStream.
- The serialized file contains an invalid header.
- The file contains corrupted serialization data.
- Multiple object stream headers were appended
  incorrectly.


# 23. Can We Append Objects to a Serialized File?

Consider:

```java
ObjectOutputStream out =
        new ObjectOutputStream(
                new FileOutputStream("products.ser", true)
        );
```

Every new ObjectOutputStream normally writes
a serialization stream header.

Appending multiple headers to the same logical
object stream can cause StreamCorruptedException
during normal sequential reading.


## Recommended Approach for Small Applications

1. Restore the existing collection.
2. Add or update objects.
3. Serialize the complete updated collection.
4. Replace the old file.

For advanced applications, custom stream handling,
framed records or a database may be more suitable.


# 24. Important File Handling Exceptions

```
Throwable
    |
    +-- Exception
          |
          +-- IOException
          |     |
          |     +-- FileNotFoundException
          |     |
          |     +-- EOFException
          |     |
          |     +-- UTFDataFormatException
          |     |
          |     +-- ObjectStreamException
          |           |
          |           +-- NotSerializableException
          |           |
          |           +-- InvalidClassException
          |           |
          |           +-- StreamCorruptedException
          |
          +-- ReflectiveOperationException
          |     |
          |     +-- ClassNotFoundException
          |
          +-- RuntimeException
                |
                +-- UncheckedIOException
                |
                +-- SecurityException
```

Most traditional I/O methods declare IOException,
which is a checked exception.

It must be handled using try-catch or declared
using throws.


# 25. Character Encoding

Character encoding defines how characters are
represented as bytes.

Common encodings:

- ASCII
- UTF-8
- UTF-16
- ISO-8859-1


## a. Why Is Character Encoding Important?

Suppose a file contains English, Marathi or Hindi
characters.

If the file is written using UTF-8 but read using
an incompatible encoding, incorrect characters
may be displayed.

```
Characters
     |
     v
Encoding (UTF-8)
     |
     v
Bytes Stored in File
     |
     v
Decoding (UTF-8)
     |
     v
Original Characters
```


## b. Write Text Using UTF-8

```java
import java.io.*;
import java.nio.charset.StandardCharsets;

public class UTF8WriteDemo {

    public static void main(String[] args)
            throws IOException {

        try (BufferedWriter writer =
                     new BufferedWriter(
                             new OutputStreamWriter(
                                     new FileOutputStream(
                                             "message.txt"
                                     ),
                                     StandardCharsets.UTF_8
                             )
                     )) {

            writer.write("Hello Java");

            writer.newLine();

            writer.write("नमस्कार");
        }
    }
}
```


## c. Read Text Using UTF-8

```java
import java.io.*;
import java.nio.charset.StandardCharsets;

public class UTF8ReadDemo {

    public static void main(String[] args)
            throws IOException {

        try (BufferedReader reader =
                     new BufferedReader(
                             new InputStreamReader(
                                     new FileInputStream(
                                             "message.txt"
                                     ),
                                     StandardCharsets.UTF_8
                             )
                     )) {

            reader.lines().forEach(System.out::println);
        }
    }
}
```

Output:

```
Hello Java
नमस्कार
```

Using an explicit charset makes the application
more portable across different operating systems.


# 26. RandomAccessFile

RandomAccessFile allows reading and writing data
at different positions within a file.

Unlike ordinary sequential streams, it maintains
a file pointer that can be repositioned.

```java
public class RandomAccessFile
        implements DataOutput, DataInput, Closeable
```

It does not extend InputStream or OutputStream.


## a. Constructors

```java
RandomAccessFile(String name, String mode)

RandomAccessFile(File file, String mode)
```


## b. File Modes

| Mode | Purpose |
|---|---|
| r | Read only |
| rw | Read and write |
| rws | Read/write with synchronous content and metadata updates |
| rwd | Read/write with synchronous content updates |


## c. Important Methods

- seek(long position)
- getFilePointer()
- length()
- setLength(long length)
- readInt()
- writeInt()
- readUTF()
- writeUTF()
- close()


## d. Example

```java
import java.io.*;

public class RandomAccessDemo {

    public static void main(String[] args)
            throws IOException {

        try (RandomAccessFile file =
                     new RandomAccessFile(
                             "numbers.bin", "rw"
                     )) {

            file.setLength(0);

            file.writeInt(10);

            file.writeInt(20);

            file.writeInt(30);

            file.seek(4);

            file.writeInt(99);

            file.seek(0);

            System.out.println(file.readInt());

            System.out.println(file.readInt());

            System.out.println(file.readInt());
        }
    }
}
```

Output:

```
10
99
30
```

Memory representation:

```
Byte Position

0          4          8          12
|          |          |          |
+----------+----------+----------+
|    10    |    20    |    30    |
+----------+----------+----------+
                ^
                |
             seek(4)

After writeInt(99):

+----------+----------+----------+
|    10    |    99    |    30    |
+----------+----------+----------+
```

Each int occupies four bytes.


# 27. Java NIO File Handling

NIO = New Input / Output.

Java NIO was introduced in Java 1.4.

NIO.2 introduced the java.nio.file package
in Java 7.

Important components:

- Path
- Paths
- Files
- FileChannel
- ByteBuffer


## a. File vs Path

```java
File file = new File("data.txt");
```

```java
Path path = Paths.get("data.txt");
```

Path represents a filesystem path.

Files provides static methods to perform
filesystem operations.


## b. Important Files Methods

| Method | Purpose |
|---|---|
| exists() | Check existence |
| isRegularFile() | Check regular file |
| isDirectory() | Check directory |
| isReadable() | Check readability |
| isWritable() | Check writability |
| createFile() | Create file |
| createDirectory() | Create directory |
| createDirectories() | Create parent directories |
| delete() | Delete file |
| deleteIfExists() | Delete if present |
| copy() | Copy file |
| move() | Move file |
| size() | Get file size |
| readAllBytes() | Read complete file into byte array |
| readAllLines() | Read all lines into List |
| write() | Write bytes or lines |
| lines() | Return functional stream of lines |
| list() | List directory entries |
| walk() | Traverse directory tree |
| newBufferedReader() | Create buffered reader |
| newBufferedWriter() | Create buffered writer |


## c. Write and Read File Using Files Class

```java
import java.nio.file.*;
import java.nio.charset.StandardCharsets;
import java.util.*;
import java.io.IOException;

public class NIOFileDemo {

    public static void main(String[] args)
            throws IOException {

        Path path = Paths.get("data.txt");

        List<String> lines = Arrays.asList(

                "Core Java",

                "Spring Boot",

                "MySQL"
        );

        Files.write(
                path,
                lines,
                StandardCharsets.UTF_8
        );

        List<String> result =
                Files.readAllLines(
                        path,
                        StandardCharsets.UTF_8
                );

        result.forEach(System.out::println);
    }
}
```

Output:

```
Core Java
Spring Boot
MySQL
```

readAllLines() and readAllBytes() load the complete
file into memory.

For large files, prefer buffered reading or
Files.lines().


## d. Copy File Using NIO

```java
import java.nio.file.*;
import java.io.IOException;

public class NIOCopyDemo {

    public static void main(String[] args)
            throws IOException {

        Files.copy(

                Paths.get("source.jpg"),

                Paths.get("destination.jpg"),

                StandardCopyOption.REPLACE_EXISTING
        );

        System.out.println("File copied");
    }
}
```


## e. Read File Using Functional Stream

```java
import java.nio.file.*;
import java.nio.charset.StandardCharsets;
import java.util.stream.Stream;
import java.io.IOException;

public class NIOStreamDemo {

    public static void main(String[] args)
            throws IOException {

        try (Stream<String> lines =
                     Files.lines(
                             Paths.get("data.txt"),
                             StandardCharsets.UTF_8
                     )) {

            lines.filter(line -> line.contains("Java"))

                 .forEach(System.out::println);
        }
    }
}
```

Files.lines() opens a file-backed stream.

Therefore, it must be closed using try-with-resources.


## f. Append Text Using NIO

```java
Files.write(

        Paths.get("data.txt"),

        Arrays.asList("Hibernate"),

        StandardCharsets.UTF_8,

        StandardOpenOption.CREATE,

        StandardOpenOption.APPEND
);
```


## g. List Files in a Directory

```java
import java.nio.file.*;
import java.util.stream.Stream;
import java.io.IOException;

public class DirectoryDemo {

    public static void main(String[] args)
            throws IOException {

        try (Stream<Path> paths =
                     Files.list(Paths.get("."))) {

            paths.filter(Files::isRegularFile)

                 .forEach(System.out::println);
        }
    }
}
```


# 28. Important Best Practices

1. Use byte streams for binary files.

2. Use character streams for text files.

3. Use buffering for efficient sequential I/O.

4. Use try-with-resources to close resources.

5. Specify character encoding explicitly.

6. Do not use available() to detect EOF.

7. Check read() against -1.

8. Check readLine() against null.

9. Write only the valid number of bytes returned
   by read(byte[]).

10. Maintain the same reading and writing order
    when using data streams.

11. Validate files before reading, but still handle
    opening and reading exceptions.

12. Use serialVersionUID for serializable classes.

13. Ensure required referenced objects support
    serialization.

14. Use transient to exclude fields from default
    serialization.

15. Do not silently ignore IOException.

16. Check PrintWriter errors using checkError().

17. Do not copy a file onto itself.

18. Do not blindly append ObjectOutputStream data.

19. Never deserialize untrusted or unknown Java
    serialized data.

20. Prefer explicit formats such as JSON for many
    modern data exchange requirements.

21. Use a database for application data that
    requires querying, concurrent updates or
    transaction management.

22. Avoid closing System.in or System.out if the
    application still needs them.

23. Prefer java.nio.file.Files for simple modern
    filesystem operations.


# 29. Important Interview Questions

## 1. What is an I/O stream?

An I/O stream is a medium used to transfer data
between a Java application and a data source
or destination.


## 2. What is the difference between an I/O stream
## and a functional stream?

An I/O stream transfers bytes or characters.

A functional stream processes elements using
operations such as filter(), map() and collect().


## 3. What is a node stream?

A stream that directly connects an application
to a data source or destination.

Example: FileInputStream.


## 4. What is a processing stream?

A stream that wraps another stream to provide
additional functionality.

Example: BufferedInputStream.


## 5. Why do we need buffering?

To reduce underlying I/O calls and improve
data transfer efficiency.


## 6. What is the difference between byte and
## character streams?

Byte streams transfer raw bytes.

Character streams handle text as Java characters
and support encoding conversion.


## 7. What are the four abstract base stream classes?

- InputStream
- OutputStream
- Reader
- Writer


## 8. Why does read() return int?

To represent all valid byte or character values
and the EOF indicator -1.


## 9. What does readLine() return at EOF?

null.


## 10. What does read() return at EOF?

-1.


## 11. Can available() be used to check EOF?

No.

available() estimates how many bytes can be read
without blocking. Zero does not necessarily mean EOF.


## 12. What is stream chaining?

Wrapping multiple streams to combine different
I/O responsibilities.


## 13. Which design pattern is associated with
## stream chaining?

Decorator Design Pattern.


## 14. What is the difference between FileReader
## and BufferedReader?

FileReader reads text from a file.

BufferedReader wraps a Reader and provides
buffering and line-based reading.


## 15. What is the difference between BufferedWriter
## and PrintWriter?

BufferedWriter provides efficient character buffering.

PrintWriter provides convenient printing and
formatted output methods.


## 16. Does PrintWriter throw IOException while writing?

Its ordinary writing methods generally record
I/O errors internally instead of propagating them.

Use checkError() to check the error state.


## 17. What is autoFlush?

Automatic flushing of output after specified
operations.

For PrintWriter, these are println(), printf()
and format() when autoFlush is enabled.


## 18. What is the difference between flush() and close()?

flush() sends buffered output downstream.

close() releases stream resources and normally
makes the stream unusable.


## 19. What is try-with-resources?

A Java feature that automatically closes resources
implementing AutoCloseable.


## 20. In which order are resources closed?

Reverse order of initialization.


## 21. What is the purpose of InputStreamReader?

To decode bytes into characters.


## 22. What is the purpose of OutputStreamWriter?

To encode characters into bytes.


## 23. What is DataOutputStream?

A stream used to write primitive values and
specially encoded strings in binary format.


## 24. What is DataInputStream?

A stream used to reconstruct primitive values
and specially encoded strings from binary data.


## 25. Why must reading and writing order match?

Data streams do not automatically identify the
meaning of each stored field.

The reader must follow the same binary format
used by the writer.


## 26. What is serialization?

Conversion of a Java object's state into a
serialized byte stream.


## 27. What is deserialization?

Reconstruction of Java objects from a serialized
byte stream.


## 28. Which classes perform serialization and
## deserialization?

ObjectOutputStream and ObjectInputStream.


## 29. Why is Serializable called a marker interface?

It does not declare any methods or fields.

It indicates that a class supports serialization.


## 30. Why does Object not implement Serializable?

Not every Java object is suitable for serialization.

Java requires classes to opt into ordinary
serialization support.

If Object implemented Serializable, all subclasses
would inherit that capability automatically.


## 31. Can we serialize a private variable?

Yes.

Access modifiers do not prevent default
serialization of eligible instance fields.


## 32. Can we serialize a static variable?

Static fields are not included in default
object serialization because they belong
to the class.


## 33. What is the transient keyword?

It excludes an instance field from default
serialization.


## 34. Can a transient field be serialized?

Yes, if custom serialization code explicitly
writes it.


## 35. What is serialVersionUID?

A version identifier used to check serialization
compatibility between stored data and a local class.


## 36. Is serialVersionUID mandatory?

No.

However, explicitly declaring it is recommended.


## 37. What happens if serialVersionUID does not match?

InvalidClassException can occur.


## 38. What is an object graph?

A collection of objects connected through
direct or indirect references.


## 39. Can we serialize a HashMap?

Yes, provided its required keys, values and
referenced objects support serialization.


## 40. Are all collection implementations Serializable?

No.

Many standard implementations such as ArrayList,
HashMap and LinkedHashMap are serializable.

The Collection interface itself does not extend
Serializable.


## 41. What happens if a serializable object contains
## a non-serializable reference?

NotSerializableException can occur unless the
reference is excluded or specially handled.


## 42. Is a constructor called during deserialization?

For ordinary Serializable objects, constructors
of serializable classes are normally not called.

The accessible no-argument constructor of the
first non-serializable superclass is called.


## 43. What happens if the parent class is Serializable?

The subclass automatically inherits Serializable
support.


## 44. What is Externalizable?

An interface that provides programmer-controlled
serialization through writeExternal() and
readExternal().


## 45. Does Externalizable require a constructor?

Yes.

It requires a public no-argument constructor
for deserialization.


## 46. Can serialized data be transferred through
## a network?

Yes.

Serialized bytes can be transferred through
network streams.

However, untrusted serialized data must not be
deserialized blindly.


## 47. What is the difference between File and
## FileInputStream?

File represents a file or directory pathname.

FileInputStream reads raw bytes from a file.


## 48. Does creating a File object create a file?

No.

Use createNewFile() or an appropriate output API
to create the physical file.


## 49. What is RandomAccessFile?

A class that allows reading and writing at
different positions using a file pointer.


## 50. What is the difference between java.io
## and java.nio?

java.io primarily provides traditional stream-based
I/O.

java.nio provides additional buffer, channel and
filesystem APIs.

Both can be used together.


## 51. What is the difference between readAllLines()
## and Files.lines()?

readAllLines() loads all lines into a List.

Files.lines() provides a lazily processed,
file-backed functional stream.


## 52. Why should we not deserialize untrusted data?

Java deserialization can invoke class-specific
serialization logic and reconstruct complex
object graphs.

Untrusted serialized data can create serious
security vulnerabilities.


# 30. Quick Revision

| Requirement | Recommended Class / Method |
|---|---|
| Read raw binary file | FileInputStream |
| Write raw binary file | FileOutputStream |
| Buffered binary reading | BufferedInputStream |
| Buffered binary writing | BufferedOutputStream |
| Read text file | FileReader |
| Write text file | FileWriter |
| Read line by line | BufferedReader |
| Buffered text writing | BufferedWriter |
| Formatted text output | PrintWriter |
| Convert bytes to characters | InputStreamReader |
| Convert characters to bytes | OutputStreamWriter |
| Write primitive binary data | DataOutputStream |
| Read primitive binary data | DataInputStream |
| Serialize objects | ObjectOutputStream |
| Deserialize objects | ObjectInputStream |
| Enable serialization | Serializable |
| Exclude field from default serialization | transient |
| Serialization version identifier | serialVersionUID |
| Custom serialization | writeObject(), readObject() |
| Complete serialization control | Externalizable |
| Validate file | File / Files |
| Random file access | RandomAccessFile |
| Automatically close resources | Try-with-resources |
| Process file lines functionally | BufferedReader.lines() |
| Modern file handling | Path, Paths, Files |


# Learning Outcomes

- Understood functional streams and stream pipelines.
- Understood the difference between functional and I/O streams.
- Learned node, buffering, processing and conversion streams.
- Understood binary and character stream hierarchies.
- Learned important constructors and methods of I/O classes.
- Understood file validation using the File class.
- Learned stream chaining and the Decorator Design Pattern.
- Understood try-with-resources and automatic resource closing.
- Read and copied text files using buffered streams.
- Combined functional streams with file handling.
- Understood PrintWriter and BufferedWriter differences.
- Copied binary files using buffered byte streams.
- Stored primitive data using DataOutputStream.
- Restored primitive data using DataInputStream.
- Implemented binary file-based Product Management.
- Understood serialization and deserialization.
- Serialized complete collections and object graphs.
- Learned transient and serialVersionUID.
- Understood serialization with inheritance.
- Learned custom serialization and Externalizable.
- Understood character encoding.
- Learned RandomAccessFile and Java NIO.
- Prepared important file handling interview questions.
