# Day 10 – Core Java

## Topics Covered

### 1. Wrapper Classes in Java

A **wrapper class** is the class equivalent of a primitive type. Each primitive type has a matching wrapper class in the `java.lang` package.

#### a. Need of Wrapper Classes

1. To add primitive values to growable data structures (collections such as `LinkedList` and `ArrayList`), which store only objects.
2. Wrapper classes contain useful APIs, for example `parseInt()`, `parseFloat()`, `isDigit()` and `isWhitespace()`.

#### b. Inheritance Hierarchy

```text
                    java.lang.Object
                           |
        +------------------+--------------------+
        |                  |                    |
 java.lang.Boolean   java.lang.Character   java.lang.Number (abstract)
     (boolean)            (char)                  |
                                 +-------+-------+-------+-------+--------+
                                 |       |       |       |       |        |
                               Byte    Short  Integer   Long   Float   Double
                              (byte)  (short)  (int)   (long)  (float) (double)
```

- `Boolean` and `Character` extend `Object` directly.
- `Number` is an abstract superclass of all numeric wrapper classes.
- `Byte`, `Short`, `Integer`, `Long`, `Float` and `Double` extend `Number`.

#### c. Boxing and Unboxing

| Term | Meaning | Example |
|---|---|---|
| **Boxing** | Conversion from primitive type to wrapper type | `Integer ref = Integer.valueOf(1234);` |
| **Unboxing** | Conversion from wrapper type to primitive type | `int data = ref.intValue();` |
| **Auto boxing** | Primitive to wrapper, done automatically by `javac` when required (from JDK 1.5) | `Integer i1 = 100;` |
| **Auto unboxing** | Wrapper to primitive, done automatically by `javac` when required | `int data = i1;` |

**Example:**

```java
Integer i1 = new Integer(100);   // boxing using constructor
int data = i1.intValue();        // unboxing

Integer i2 = 100;                // auto boxing (no error from JDK 1.5)
int data2 = i2;                  // auto unboxing
```

> **Note:** Wrapper class constructors such as `new Integer(100)` are deprecated in newer JDK versions. Prefer `Integer.valueOf(100)` or auto boxing in new code.

#### d. Widening vs Auto Boxing

```java
public class Test2 {

    public static void main(String[] args) {

        int i1 = 123;
        double d1 = i1;                // int --> double : widening (auto promotion) by javac

        // Double d2 = 1234;           // int --> Integer (auto boxing), NOT Double : compile error
        Double d2 = (double) 1234;     // double --> Double : auto boxing

        d1 = 23.45f;                   // float --> double : widening

        // d2 = 23.45f;                // float --> Float, NOT Double : compile error
        d2 = (double) 23.45f;

        Number n1 = 123.456f;          // auto boxing (float --> Float) --> upcasting --> Number
        n1 = 1234;                     // int --> Integer --> Number
        n1 = 12.34567;                 // double --> Double --> Number

        Object o = false;              // auto boxing (boolean --> Boolean) --> upcasting --> Object
        o = 123.45;
        o = 12345;
        o = 12345678990L;
    }
}
```

**Important Points:**

- Auto boxing converts a primitive to its **own** wrapper type only. An `int` becomes `Integer`, never `Double`.
- Widening (such as `int` to `double`) is done first as a primitive conversion. Boxing happens after the value has the correct primitive type.
- After boxing, a wrapper object can be upcast to `Number` or `Object`.
- Is Java 100% object oriented? **No**, because primitive types are not objects.

Practiced boxing, unboxing, auto boxing, auto unboxing, widening conversions and upcasting of wrapper objects to `Number` and `Object`.

---

### 2. Nested Classes in Java

A **nested class** is a class embedded within another class, a method, or a single statement.

Types of nested classes:

1. Non-static nested class (inner class)
2. Static nested class
3. Method local inner class
4. Anonymous inner class

#### a. Non-static Nested Class (Inner Class)

**Important Points:**

- Can access all members of the outer class directly, **including private members**.
- Can have any access specifier.
- Represents tight coupling with the outer class.
- An inner class object can be created only with an outer class instance.
- Traditionally, an inner class cannot contain static members, because it is tied to an outer class instance. (This restriction was relaxed in Java 16.)
- Compiled to `Outer$Inner.class`.

#### b. Static Nested Class

**Important Points:**

- Declared using the `static` keyword inside the outer class.
- Can contain both static and non-static members.
- Can directly access the outer class's **static** members, without an outer class instance.
- Treated as a top-level static member of the outer class.

#### c. Method Local Inner Class

**Important Points:**

- The entire class definition is embedded within a method.
- Can be used only inside the same method, after the class declaration.

#### d. Anonymous Inner Class

**Important Points:**

- A nameless inner class (the name is assigned by `javac`).
- The entire class definition is embedded within a single Java statement.
- Usually created from an interface or a class.

**Example:**

```java
interface Greeting {

    void greet();
}

class Outer {

    private int x = 10;
    static int y = 20;

    // 1. Non-static nested (inner) class
    class Inner {

        void show() {
            System.out.println("Inner: x = " + x);          // private member accessed directly
        }
    }

    // 2. Static nested class
    static class Nested {

        void show() {
            System.out.println("Static Nested: y = " + y);  // only static members of Outer
        }
    }

    // 3. Method local inner class
    void test() {

        class Local {

            void display() {
                System.out.println("Local: x = " + x);
            }
        }

        Local l = new Local();                              // usable only inside this method
        l.display();
    }
}

public class Main {

    public static void main(String[] args) {

        Outer outer = new Outer();

        Outer.Inner in = outer.new Inner();                 // needs an outer class instance
        in.show();

        Outer.Nested nested = new Outer.Nested();           // no outer instance needed
        nested.show();

        outer.test();

        // 4. Anonymous inner class
        Greeting g = new Greeting() {

            @Override
            public void greet() {
                System.out.println("Anonymous: Hello");
            }
        };
        g.greet();
    }
}
```

**Output:**

```text
Inner: x = 10
Static Nested: y = 20
Local: x = 10
Anonymous: Hello
```

#### Comparison of Nested Class Types

| Type | Needs outer instance | Access to outer members | Scope |
|---|---|---|---|
| Inner class | Yes | All members, including private | Entire outer class |
| Static nested class | No | Static members only (directly) | Entire outer class |
| Method local inner class | Yes (declared in an instance method) | Members of the outer class | Only the declaring method |
| Anonymous inner class | Depends on the enclosing context | Members of the enclosing class | Single statement |

Practiced creating inner, static nested, method local and anonymous inner classes, and understood how `javac` names the generated `.class` files.

---

### 3. Association in Java

**Association** is a relationship between two separate classes, established using object references. It represents a **HAS-A** relationship.

**Why use association:** code reusability.

Association can be:

- One-to-one
- One-to-many
- Many-to-one
- Many-to-many

**Composition** and **Aggregation** are the two forms of association.

Example of association: `Owner HAS-A Pet`. The owner feeds the pet and the pet plays with the owner.

#### a. Aggregation

Aggregation is a HAS-A relationship where the **child can exist independently** of the parent.

Examples: `Class` and `Student`, `Bank` and `Customer`.

#### b. Composition

Composition is a stronger HAS-A relationship where the **child cannot exist without the parent**. When the parent object is destroyed, its parts are destroyed with it.

Example: `Car` and `Engine`.

**Example (Aggregation, one-to-many):**

```java
class Customer {

    private String name;

    public Customer(String name) {
        this.name = name;
    }

    public String getName() {
        return name;
    }
}

class Bank {

    private String name;
    private String ifsc;
    private String address;

    // one to many : a Bank has many customers
    private Customer[] customers;
    private int count;

    public Bank(String name, String ifsc, String address, int size) {
        this.name = name;
        this.ifsc = ifsc;
        this.address = address;
        this.customers = new Customer[size];
    }

    public void addCustomer(Customer c) {
        if (count < customers.length) {
            customers[count++] = c;
        }
    }

    public void display() {
        System.out.println("Bank: " + name + " (" + ifsc + ")");
        for (int i = 0; i < count; i++) {
            System.out.println("Customer: " + customers[i].getName());
        }
    }
}

public class Main {

    public static void main(String[] args) {

        Customer c1 = new Customer("Amit");     // Customer exists independently of Bank
        Customer c2 = new Customer("Neha");

        Bank bank = new Bank("ABC Bank", "ABCD0001", "Pune", 5);
        bank.addCustomer(c1);
        bank.addCustomer(c2);

        bank.display();
    }
}
```

**Output:**

```text
Bank: ABC Bank (ABCD0001)
Customer: Amit
Customer: Neha
```

**Example (Composition):**

```java
class Engine {

    void start() {
        System.out.println("Engine started");
    }
}

class Car {

    private Engine engine = new Engine();   // Engine is created and owned by Car

    void drive() {
        engine.start();
        System.out.println("Car is moving");
    }
}
```

#### Aggregation vs Composition

| Aggregation | Composition |
|---|---|
| Weak HAS-A relationship | Strong HAS-A relationship |
| Child can exist independently | Child cannot exist without the parent |
| Child object is usually created outside and passed in | Child object is usually created inside the parent |
| Example: `Bank` has `Customer` | Example: `Car` has `Engine` |

Practiced association using object references, one-to-many association using an array of objects, and the difference between aggregation and composition.

---

### 4. Generics in Java

**Generics** allow a class, interface or method to work with a type that is specified later, using a **type parameter**.

**Benefits:**

1. Type-safe code. Type mismatch errors (`ClassCastException`) are detected at **compile time**.
2. No need for explicit type casting, because all casts are automatic and implicit.

A **generic class** is a class whose declaration includes a type parameter.

**Syntax:**

```java
class MyGeneric<T> {

    private T ref;
}

class MyGeneric2<T, U> { ... }      // multiple type parameters
```

- `T`, `U` are type parameters and stand for reference types.
- Example from the Java API: `ArrayList<Emp>`.

#### Why Generics? Holder Class Example

Problem: create a `Holder` class that can hold **any** data type (primitive or reference type).

##### a. Non-generic Version (using `Object`)

```java
package non_generic;

public class Holder {

    // Object is the superclass of all classes, so it can refer to any object type
    private Object reference;

    // Primitives are auto boxed to wrapper objects, which are upcast to Object
    public Holder(Object reference) {
        super();
        this.reference = reference;
    }

    public Object getReference() {
        return reference;
    }
}
```

```java
package non_generic;

public class Test {

    public static void main(String[] args) {

        // int --> Integer (auto boxing) --> Number --> Object (upcasting)
        // 2 objects are created : Integer object and Holder object
        Holder intHolder = new Holder(12345);

        // downcasting Object --> Integer, then auto unboxing
        int data = (Integer) intHolder.getReference();

        Holder stringHolder = new Holder("hello");    // String --> Object : upcasting
        String s = (String) stringHolder.getReference();

        intHolder = stringHolder;                     // compiles, both are of type Holder
        data = (Integer) intHolder.getReference();    // RUNTIME ERROR : ClassCastException
        System.out.println(data);
    }
}
```

**Problems with the non-generic version:**

- An explicit cast is required every time a value is read.
- The compiler cannot detect a wrong type. The error appears only at **runtime** as `ClassCastException`.

##### b. Generic Version

```java
package generic;

public class Holder<T> {

    private T reference;

    public Holder(T reference) {
        super();
        this.reference = reference;
    }

    public T getReference() {
        return reference;
    }
}
```

```java
package generic;

public class Test {

    // generics support only reference types
    public static void main(String[] args) {

        // Use the wrapper class Integer instead of int
        // 12345 is implicitly converted to an Integer object (auto boxing)
        Holder<Integer> intHolder = new Holder<Integer>(12345);

        // return type of getReference() is Integer --> auto unboxing : Integer --> int
        int data = intHolder.getReference();

        Holder<String> stringHolder = new Holder<>("hello");   // diamond operator
        String s = stringHolder.getReference();                // no cast needed
        System.out.println(s);

        // intHolder = stringHolder;   // compile time error : incompatible types

        System.out.println(data);
    }
}
```

**Output:**

```text
hello
12345
```

#### Non-generic vs Generic

| Non-generic (`Object`) | Generic (`<T>`) |
|---|---|
| Explicit type casting required | No explicit casting required |
| Type mismatch found at **runtime** (`ClassCastException`) | Type mismatch found at **compile time** |
| Can hold any object, so it is not type safe | Holds only the specified type, so it is type safe |
| Accepts primitives through auto boxing | Type argument must be a reference type (`Integer`, not `int`) |

#### Important Points

- Generics work only with **reference types**. Use wrapper classes for primitives, for example `Holder<Integer>`.
- Auto boxing and auto unboxing work together with generics.
- `Holder<Integer>` and `Holder<String>` are different types, so one cannot be assigned to the other.
- The diamond operator `<>` lets the compiler infer the type argument on the right side.

Practiced creating generic classes, comparing them with the `Object`-based approach, and using auto boxing and unboxing with generic types.

---

## Learning Outcomes

- Understood why wrapper classes are needed and their inheritance hierarchy.
- Learned boxing, unboxing, auto boxing and auto unboxing.
- Understood the difference between widening conversion and auto boxing.
- Learned how wrapper objects can be upcast to `Number` and `Object`.
- Understood the four types of nested classes and when to use each.
- Learned how inner classes access private members of the outer class.
- Understood association as a HAS-A relationship, with its one-to-one, one-to-many, many-to-one and many-to-many forms.
- Learned the difference between aggregation and composition.
- Understood how generics provide compile-time type safety and remove explicit casting.
- Practiced creating generic classes and comparing them with the `Object`-based approach.

## Repository Contents

- Wrapper class programs (boxing, unboxing, widening vs auto boxing).
- Nested class programs (inner, static nested, method local, anonymous).
- Association programs (aggregation and composition examples).
- Generics programs (non-generic and generic `Holder` classes).
- Class notes and supporting learning materials.
