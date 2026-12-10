
# Day 16 – Core Java (Java 8 Features)

## Topics Covered

1. Default Keyword in Interface
2. Static Methods in Interface
3. Functional Interface
4. Marker Interface
5. Lambda Expression
   - Functional Programming
   - Passing Functionality as a Method Argument
   - Higher-Order Functions
   - Predefined Functional Interfaces
   - Important Higher-Order Methods
   - Custom Sorting Using Lambda Expression
6. Function Literal
7. Method Reference
8. Interview Questions


# Java 8 Features

Java 8 was released in March 2014.

Java 8 introduced functional programming features into Java
while continuing to support Object-Oriented Programming.

## Important Features of Java 8

| Feature | Purpose |
|---|---|
| Default Methods | Add implemented methods to interfaces |
| Static Methods in Interface | Define interface-specific utility methods |
| Functional Interface | Represents a single abstract operation |
| Lambda Expression | Provides a concise implementation of a functional interface |
| Method Reference | Refers to an existing method or constructor |
| Stream API | Processes data in a declarative manner |
| Optional Class | Represents the presence or absence of a value |
| Date and Time API | Improved date and time handling |
| CompletableFuture | Supports asynchronous programming |
| Base64 API | Encoding and decoding data |
| Collection and Map Enhancements | Simplifies collection operations |
| Repeating Annotations | Allows repeated annotations |


## 1. Default Keyword in Interface

- Introduced in Java 8.
- Used to define a method with implementation inside an interface.
- A default method is implicitly public.
- Implementing classes inherit default methods unless they are overridden.
- Implementing classes are not required to override default methods.
- Default methods are instance methods.
- Default methods support runtime polymorphism.

### a. Why Do We Need Default Methods?

Before Java 8, interfaces could declare abstract methods,
but could not provide default method implementations.

Consider the Iterable interface.

Before Java 8:

```java
public interface Iterable<T> {

    Iterator<T> iterator();
}
```

Many collection classes indirectly implement Iterable.

```
                         Iterable<T>
                              |
                              |
                        Collection<E>
                              |
          +-------------------+-------------------+
          |                   |                   |
        List<E>             Set<E>             Queue<E>
          |                   |                   |
     +----+-----+        +----+-----+         PriorityQueue
     |          |        |          |
 ArrayList  LinkedList HashSet    TreeSet
     |
   (Other List implementations include Vector)
```

In Java 8, developers wanted to introduce a new method,
forEach(), into the Iterable interface.

If forEach() were introduced as an abstract method:

```java
public interface Iterable<T> {

    Iterator<T> iterator();

    void forEach(Consumer<? super T> action);
}
```

Every existing concrete implementing class would need
to provide or inherit an implementation of forEach().

Otherwise, recompiling those classes could produce
a compilation error.

This would affect existing applications and libraries.

### Solution: Default Method

Java 8 introduced the default keyword to allow interfaces
to provide method implementations.

Simplified implementation of Iterable:

```java
public interface Iterable<T> {

    Iterator<T> iterator();

    default void forEach(Consumer<? super T> action) {

        Objects.requireNonNull(action);

        for (T element : this) {

            action.accept(element);
        }
    }
}
```

Now existing implementing classes can inherit forEach()
without implementing it themselves.

### Advantages

- Supports backward-compatible interface evolution.
- Reduces duplicate code.
- Provides reusable implementations.
- Allows implementing classes to customize behavior.
- Helps extend existing APIs.


### b. Example of Default Method

File: DefaultMethodDemo.java

```java
interface Formula {

    double calculate(double a);

    default double sqrt(double a, double b) {

        return Math.sqrt(a + b);
    }
}

class MyFormula implements Formula {

    @Override
    public double calculate(double a) {

        return a * a;
    }
}

public class DefaultMethodDemo {

    public static void main(String[] args) {

        Formula formula = new MyFormula();

        System.out.println(formula.calculate(5));

        System.out.println(formula.sqrt(16, 9));
    }
}
```

Output:

```
25.0
5.0
```

Explanation:

- calculate() is an abstract method.
- MyFormula must implement calculate().
- sqrt() is a default method.
- MyFormula inherits sqrt() automatically.


### c. Can We Override a Default Method?

Yes.

```java
interface Vehicle {

    default void start() {

        System.out.println("Vehicle started");
    }
}

class Car implements Vehicle {

    @Override
    public void start() {

        System.out.println("Car started");
    }
}

public class DefaultOverrideDemo {

    public static void main(String[] args) {

        Vehicle vehicle = new Car();

        vehicle.start();
    }
}
```

Output:

```
Car started
```

The overridden method is selected at runtime.


### d. Diamond Problem with Default Methods

Consider two unrelated interfaces containing default
methods with the same signature.

```
       Interface A             Interface B

       default show()          default show()
             |                       |
             |                       |
             +-----------+-----------+
                         |
                       Class C
                         |
                   Which show()?
```

```java
interface A {

    default void show() {

        System.out.println("Interface A");
    }
}

interface B {

    default void show() {

        System.out.println("Interface B");
    }
}

// Compilation error
class C implements A, B {

}
```

The compiler cannot decide which default implementation
should be inherited.

### Solution

The implementing class must override the conflicting method.

```java
interface A {

    default void show() {

        System.out.println("Interface A");
    }
}

interface B {

    default void show() {

        System.out.println("Interface B");
    }
}

class C implements A, B {

    @Override
    public void show() {

        A.super.show();

        B.super.show();

        System.out.println("Class C");
    }
}

public class DiamondProblemDemo {

    public static void main(String[] args) {

        C obj = new C();

        obj.show();
    }
}
```

Output:

```
Interface A
Interface B
Class C
```

Syntax for calling a parent interface's default method:

```java
InterfaceName.super.methodName();
```


### e. Default Method Resolution Rules

Java follows these rules when resolving default methods.

1. Class wins over interface.

   An inherited concrete superclass method takes priority
   over an interface default method.

2. More specific interface wins.

   If a child interface overrides its parent interface's
   default method, the child interface method is selected.

3. Unrelated interface conflict.

   If two unrelated interfaces provide conflicting default
   methods, the implementing class must override the method.


### f. Important Points

- A default method must have a body.
- It cannot be declared abstract.
- It cannot be declared static.
- It cannot be declared final.
- It cannot be declared protected or private.
- An interface cannot declare a default method equivalent
  to a non-private method of the Object class, such as
  equals(), hashCode() or toString().
- Default methods are different from default access
  (package-private access).
- Private interface methods were introduced in Java 9,
  not Java 8.


## 2. Static Methods in Interface

- Introduced in Java 8.
- A static method belongs to the interface itself.
- It must have a method body.
- It is implicitly public in Java 8.
- It is called using the interface name.
- Static interface methods are not inherited by
  implementing classes or subinterfaces.
- They cannot be overridden.
- They are mainly used to define utility methods.


### a. Why Static Methods in Interface?

Before Java 8, utility methods related to an interface
were often placed in a separate utility class.

Java 8 allows related utility methods to be placed
inside the interface itself.

Examples:

```java
Comparator.comparing();

Comparator.naturalOrder();

Comparator.reverseOrder();

Stream.of();

Predicate.isEqual();
```


### b. Example

File: StaticMethodDemo.java

```java
interface Formula {

    static void show() {

        System.out.println("Static method in interface");
    }
}

class MyFormula implements Formula {

    static void show() {

        System.out.println("Static method in class");
    }
}

public class StaticMethodDemo {

    public static void main(String[] args) {

        Formula.show();

        MyFormula.show();
    }
}
```

Output:

```
Static method in interface
Static method in class
```

Explanation:

- Formula.show() belongs to the interface.
- MyFormula.show() belongs to the class.
- Both methods are independent.
- The class method is not overriding or hiding an
  inherited interface method, because the interface
  static method is not inherited.


### c. Valid and Invalid Calls

```java
Formula.show();           // Valid

MyFormula.show();         // Valid if declared in MyFormula
```

```java
Formula f = new MyFormula();

f.show();                 // Compilation error
```

Interface static methods must be called using
the declaring interface name.


### d. Default Method vs Static Method vs Abstract Method

| Feature | Abstract Method | Default Method | Static Method |
|---|---|---|---|
| Method body | No | Yes | Yes |
| Keyword | abstract (optional) | default | static |
| Access in Java 8 | public | public | public |
| Belongs to | Instance contract | Instance | Interface |
| Inherited | Yes | Yes | No |
| Overriding | Yes | Yes | No |
| Implementation required | Yes, for concrete classes unless inherited | No | No |
| Calling | Object reference | Object reference | Interface name |
| Introduced | Java 1.0 | Java 8 | Java 8 |


## 3. Functional Interface

A functional interface is an interface containing exactly
one abstract method, after applying Java's functional
interface rules.

It is also known as a SAM interface.

SAM = Single Abstract Method

A functional interface is the foundation of functional
programming in Java.


### a. Important Points

- Contains exactly one effective abstract method.
- Can contain multiple default methods.
- Can contain multiple static methods.
- Can contain constants.
- Can extend other interfaces if the resulting interface
  still has one effective abstract method.
- Supports lambda expressions.
- Supports method references.
- @FunctionalInterface annotation is optional but recommended.
- Functional interfaces existed before Java 8, but Java 8
  introduced lambda support, the annotation and new APIs.


### b. @FunctionalInterface Annotation

It is a type-level annotation available in java.lang.

It instructs the compiler to verify that the interface
satisfies the functional interface rules.

```java
@FunctionalInterface
interface Computable {

    double compute(double a, double b);
}
```

Invalid functional interface:

```java
@FunctionalInterface
interface Computable {

    double add(double a, double b);

    double subtract(double a, double b);
}
```

Compilation error:

```
Unexpected @FunctionalInterface annotation
Multiple non-overriding abstract methods found
```

Without the annotation, the second interface is a valid
ordinary interface, but it cannot be used as a lambda target.


### c. Functional Interface with Multiple Methods

```java
@FunctionalInterface
interface Calculator {

    int calculate(int a, int b);

    default void display() {

        System.out.println("Default method");
    }

    static void show() {

        System.out.println("Static method");
    }
}
```

This is a valid functional interface because it contains
only one abstract method.


### d. Object Class Methods in Functional Interface

Abstract declarations matching public methods of Object
do not count towards the SAM requirement.

```java
@FunctionalInterface
interface Test {

    void show();

    boolean equals(Object obj);

    int hashCode();

    String toString();
}
```

This is a valid functional interface.

The effective SAM is show().

However, an interface containing only these Object method
declarations is not a functional interface.


### e. Existing Functional Interfaces Before Java 8

| Interface | Package | Abstract Method |
|---|---|---|
| Runnable | java.lang | void run() |
| Comparable<T> | java.lang | int compareTo(T o) |
| Comparator<T> | java.util | int compare(T o1, T o2) |
| Callable<V> | java.util.concurrent | V call() |
| ActionListener | java.awt.event | void actionPerformed(ActionEvent e) |
| FileFilter | java.io | boolean accept(File file) |
| FilenameFilter | java.io | boolean accept(File dir, String name) |


### f. Predefined Functional Interfaces in Java 8

Java 8 introduced the java.util.function package.

This package contains commonly used functional interfaces.

There are four fundamental categories.

```
                  Functional Interfaces
                            |
          +-----------------+-----------------+
          |                 |                 |
      Predicate          Consumer          Function
          |                 |                 |
     Input -> boolean   Input -> void    Input -> Output

                            |
                         Supplier
                            |
                     No input -> Output
```

| Interface | Input | Return Type | SAM |
|---|---|---|---|
| Predicate<T> | T | boolean | test(T t) |
| Consumer<T> | T | void | accept(T t) |
| Function<T,R> | T | R | apply(T t) |
| Supplier<T> | No input | T | get() |
| BiPredicate<T,U> | T, U | boolean | test(T t, U u) |
| BiConsumer<T,U> | T, U | void | accept(T t, U u) |
| BiFunction<T,U,R> | T, U | R | apply(T t, U u) |
| UnaryOperator<T> | T | T | apply(T t) |
| BinaryOperator<T> | T, T | T | apply(T t1, T t2) |


### g. Predicate<T>

Used to check a condition.

```java
@FunctionalInterface
public interface Predicate<T> {

    boolean test(T t);
}
```

Example:

```java
import java.util.function.Predicate;

public class PredicateDemo {

    public static void main(String[] args) {

        Predicate<Integer> isEven = n -> n % 2 == 0;

        System.out.println(isEven.test(10));

        System.out.println(isEven.test(15));
    }
}
```

Output:

```
true
false
```

Important methods:

| Method | Purpose |
|---|---|
| test(T t) | Evaluates the condition |
| and(Predicate other) | Logical AND |
| or(Predicate other) | Logical OR |
| negate() | Logical NOT |
| isEqual(Object target) | Creates an equality predicate |

Example:

```java
Predicate<Integer> isEven = n -> n % 2 == 0;

Predicate<Integer> greaterThanTen = n -> n > 10;

Predicate<Integer> condition =
        isEven.and(greaterThanTen);

System.out.println(condition.test(20));
System.out.println(condition.test(8));
```

Output:

```
true
false
```


### h. Consumer<T>

Accepts an input and performs an operation without
returning a result.

```java
@FunctionalInterface
public interface Consumer<T> {

    void accept(T t);
}
```

Example:

```java
import java.util.function.Consumer;

public class ConsumerDemo {

    public static void main(String[] args) {

        Consumer<String> print =
                name -> System.out.println(name);

        print.accept("Suraj");

        print.accept("Java");
    }
}
```

Output:

```
Suraj
Java
```

Important methods:

| Method | Purpose |
|---|---|
| accept(T t) | Performs an operation |
| andThen(Consumer after) | Executes another consumer afterwards |


### i. Function<T,R>

Accepts an input and returns a result.

T = Input type

R = Result type

```java
@FunctionalInterface
public interface Function<T, R> {

    R apply(T t);
}
```

Example:

```java
import java.util.function.Function;

public class FunctionDemo {

    public static void main(String[] args) {

        Function<String, Integer> length =
                str -> str.length();

        Function<Integer, Integer> square =
                n -> n * n;

        System.out.println(length.apply("Java"));

        System.out.println(square.apply(5));
    }
}
```

Output:

```
4
25
```

Important methods:

| Method | Purpose |
|---|---|
| apply(T t) | Applies the function |
| andThen(Function after) | Executes current function, then another |
| compose(Function before) | Executes another function before current |
| identity() | Returns a function that returns its input |


Example of Function Composition:

```java
Function<Integer, Integer> multiply = n -> n * 2;

Function<Integer, Integer> add = n -> n + 5;

System.out.println(multiply.andThen(add).apply(10));

System.out.println(multiply.compose(add).apply(10));
```

Output:

```
25
30
```

Internal flow:

```
andThen():

10 --> multiply --> 20 --> add --> 25


compose():

10 --> add --> 15 --> multiply --> 30
```


### j. Supplier<T>

Does not accept any input but returns a result.

```java
@FunctionalInterface
public interface Supplier<T> {

    T get();
}
```

Example:

```java
import java.util.function.Supplier;

public class SupplierDemo {

    public static void main(String[] args) {

        Supplier<String> message = () -> "Hello Java";

        Supplier<Integer> number = () -> 100;

        System.out.println(message.get());

        System.out.println(number.get());
    }
}
```

Output:

```
Hello Java
100
```


### k. BiPredicate, BiConsumer and BiFunction

Bi means two input arguments.

```java
import java.util.function.*;

public class BiInterfaceDemo {

    public static void main(String[] args) {

        BiPredicate<Integer, Integer> greater =
                (a, b) -> a > b;

        BiConsumer<Integer, String> display =
                (id, name) -> System.out.println(id + " " + name);

        BiFunction<Integer, Integer, Integer> addition =
                (a, b) -> a + b;

        System.out.println(greater.test(20, 10));

        display.accept(101, "Suraj");

        System.out.println(addition.apply(10, 20));
    }
}
```

Output:

```
true
101 Suraj
30
```


### l. UnaryOperator and BinaryOperator

UnaryOperator extends Function.

```java
public interface UnaryOperator<T>
        extends Function<T, T> {

}
```

BinaryOperator extends BiFunction.

```java
public interface BinaryOperator<T>
        extends BiFunction<T, T, T> {

}
```

Example:

```java
import java.util.function.*;

public class OperatorDemo {

    public static void main(String[] args) {

        UnaryOperator<Integer> square = n -> n * n;

        BinaryOperator<Integer> addition = (a, b) -> a + b;

        System.out.println(square.apply(5));

        System.out.println(addition.apply(10, 20));
    }
}
```

Output:

```
25
30
```

Difference:

| Interface | Input | Output |
|---|---|---|
| Function<T,R> | One input | Same or different type |
| UnaryOperator<T> | One input | Same type |
| BiFunction<T,U,R> | Two inputs | Same or different type |
| BinaryOperator<T> | Two inputs of same type | Same type |


### m. Primitive Functional Interfaces

Generic functional interfaces use reference types.

For example:

```java
Predicate<Integer> p = n -> n > 10;
```

This may involve autoboxing and unboxing.

Java provides specialized functional interfaces to work
directly with primitive types.

| Interface | SAM |
|---|---|
| IntPredicate | boolean test(int value) |
| LongPredicate | boolean test(long value) |
| DoublePredicate | boolean test(double value) |
| IntConsumer | void accept(int value) |
| LongConsumer | void accept(long value) |
| DoubleConsumer | void accept(double value) |
| IntSupplier | int getAsInt() |
| LongSupplier | long getAsLong() |
| DoubleSupplier | double getAsDouble() |
| BooleanSupplier | boolean getAsBoolean() |
| IntFunction<R> | R apply(int value) |
| LongFunction<R> | R apply(long value) |
| DoubleFunction<R> | R apply(double value) |
| ToIntFunction<T> | int applyAsInt(T value) |
| ToLongFunction<T> | long applyAsLong(T value) |
| ToDoubleFunction<T> | double applyAsDouble(T value) |
| IntUnaryOperator | int applyAsInt(int operand) |
| IntBinaryOperator | int applyAsInt(int left, int right) |
| ToIntBiFunction<T,U> | int applyAsInt(T t, U u) |
| ObjIntConsumer<T> | void accept(T t, int value) |

Similar specialized interfaces exist for long and double.

Example:

```java
IntPredicate isEven = n -> n % 2 == 0;

IntUnaryOperator square = n -> n * n;

IntBinaryOperator sum = (a, b) -> a + b;

System.out.println(isEven.test(10));

System.out.println(square.applyAsInt(5));

System.out.println(sum.applyAsInt(10, 20));
```

Output:

```
true
25
30
```


## 4. Marker Interface

A marker interface is an interface that does not declare
any methods or fields.

It is also known as a tagged interface.

It marks a class as having a particular capability
or property.

Marker interfaces existed before Java 8.


### a. Examples

| Interface | Package | Purpose |
|---|---|---|
| Serializable | java.io | Marks objects as eligible for serialization |
| Cloneable | java.lang | Indicates support for Object.clone() |
| RandomAccess | java.util | Indicates efficient random access |
| Remote | java.rmi | Marks interfaces for remote invocation |
| EventListener | java.util | Common marker for event listener interfaces |


### b. Example of Serializable

```java
import java.io.Serializable;

class Employee implements Serializable {

    private static final long serialVersionUID = 1L;

    private int id;

    private String name;

    public Employee(int id, String name) {

        this.id = id;

        this.name = name;
    }
}
```

Employee does not need to override any method.

The Serializable interface indicates that Employee
objects can participate in Java serialization, subject
to serialization rules.


### c. Custom Marker Interface

File: MarkerInterfaceDemo.java

```java
interface Eligible {

}

class Student implements Eligible {

}

class Employee {

}

public class MarkerInterfaceDemo {

    public static void main(String[] args) {

        Object student = new Student();

        Object employee = new Employee();

        System.out.println(student instanceof Eligible);

        System.out.println(employee instanceof Eligible);
    }
}
```

Output:

```
true
false
```

A custom marker interface does not automatically provide
special JVM behavior.

The application or framework must check and interpret it.


### d. Marker Interface vs Functional Interface

| Feature | Marker Interface | Functional Interface |
|---|---|---|
| Abstract methods | Zero | Exactly one effective SAM |
| Purpose | Marks a capability | Represents behavior |
| Lambda support | No | Yes |
| Implementation required | No methods to implement | SAM implementation required |
| Example | Serializable | Predicate |
| Example | Cloneable | Consumer |
| Example | RandomAccess | Comparator |


### e. Marker Interface vs Annotation

| Marker Interface | Annotation |
|---|---|
| Defines a type | Provides metadata |
| Supports instanceof | Can be inspected through reflection if retained at runtime |
| Can be used as a method parameter type | Can target classes, methods, fields and other elements |
| Example: Serializable | Example: @Deprecated |


## 5. Lambda Expression

A lambda expression is a concise way of providing an
implementation of a functional interface.

It represents anonymous behavior without explicitly
declaring a named implementation class.

Introduced in Java 8.


### a. Why Do We Need Lambda Expressions?

Before Java 8, behavior was commonly passed using:

1. Named implementation classes.
2. Anonymous inner classes.

This required more code.

For example, implementing Comparator using an
anonymous inner class:

```java
Comparator<Integer> comp = new Comparator<Integer>() {

    @Override
    public int compare(Integer a, Integer b) {

        return Integer.compare(a, b);
    }
};
```

Using lambda expression:

```java
Comparator<Integer> comp =
        (a, b) -> Integer.compare(a, b);
```

Both represent the same comparison behavior.


### b. Functional Programming

Functional programming is a programming style that
focuses on expressing computation through functions
and composing behavior.

Java supports functional-style programming using:

- Functional interfaces
- Lambda expressions
- Method references
- Higher-order functions
- Stream API

Important concepts:

- Passing behavior as a method argument.
- Returning behavior from a method.
- Combining functions.
- Preferring pure functions where practical.
- Avoiding unnecessary mutable state.
- Declarative programming.

Java is a multi-paradigm language.

It supports both object-oriented and functional-style
programming.


### c. Syntax of Lambda Expression

```java
(parameters) -> expression
```

OR

```java
(parameters) -> {

    // Statements

    return result;
}
```

Lambda expression consists of:

```
      (a, b)          ->           a + b
         |             |              |
     Parameters    Arrow operator    Body
```

- Lambda expressions do not have a method name.
- Parameter types can usually be inferred.
- Return type is determined from the target functional
  interface and lambda body.
- The lambda body can be an expression or a block.


### d. Different Forms of Lambda Expression

1. Lambda with explicit parameter types.

```java
BinaryOperator<Integer> add =
        (Integer a, Integer b) -> {

            return a + b;
        };
```

2. Lambda with expression body.

```java
BinaryOperator<Integer> add =
        (Integer a, Integer b) -> a + b;
```

3. Lambda with inferred parameter types.

```java
BinaryOperator<Integer> add =
        (a, b) -> a + b;
```

4. Lambda without parameters.

```java
Runnable task =
        () -> System.out.println("Hello World");
```

5. Lambda with one parameter.

```java
Consumer<String> print =
        s -> System.out.println(s);
```

6. Lambda returning an integer.

```java
Supplier<Integer> number = () -> 42;
```

7. Lambda returning a double.

```java
Supplier<Double> pi = () -> 3.1415;
```

8. Lambda with multiple statements.

```java
Consumer<Integer> display = n -> {

    int square = n * n;

    System.out.println(square);
};
```


### e. Rules of Lambda Expression

- Parentheses are mandatory for zero parameters.
- Parentheses are optional for one inferred parameter.
- Parentheses are mandatory for multiple parameters.
- Explicit parameter types require parentheses.
- All parameters must use consistent typing.
- Curly braces are optional for a single expression body.
- For a value-returning expression body, return is implicit.
- A value-returning block body must explicitly return
  a compatible value on every normal completion path.
- A lambda requires a functional interface target type.

Valid:

```java
(a, b) -> a + b

a -> a * a

() -> 100

(int a, int b) -> a + b
```

Invalid:

```java
(int a, b) -> a + b

a, b -> a + b

() -> { return; }  // Invalid for Supplier<Integer>
```


### f. Can We Pass a Function as a Method Argument?

Yes.

Java allows behavior to be passed using functional
interface references and lambda expressions.

Java does not provide standalone function types like
some other programming languages.

Instead, a lambda is associated with a functional
interface target type.


### g. Custom Functional Interface with Lambda Expression

File: Tester.java

```java
@FunctionalInterface
interface Computable {

    double compute(double a, double b);
}

class ComputationalUtils {

    public static double anyOperation(
            double a,
            double b,
            Computable operation) {

        return operation.compute(a, b);
    }
}

public class Tester {

    public static void main(String[] args) {

        // Before Java 8 style: Anonymous inner class

        double result1 = ComputationalUtils.anyOperation(
                15,
                12,
                new Computable() {

                    @Override
                    public double compute(double a, double b) {

                        return a + b;
                    }
                }
        );

        System.out.println("Addition: " + result1);


        // Using lambda with explicit parameter types

        double result2 = ComputationalUtils.anyOperation(
                15,
                25,
                (double a, double b) -> {

                    return a / b;
                }
        );

        System.out.println("Division: " + result2);


        // Using simplified lambda expression

        double result3 = ComputationalUtils.anyOperation(
                15,
                20,
                (a, b) -> a / b
        );

        System.out.println("Division: " + result3);


        // Passing different operations

        System.out.println(
                ComputationalUtils.anyOperation(
                        10, 20, (a, b) -> a + b)
        );

        System.out.println(
                ComputationalUtils.anyOperation(
                        20, 10, (a, b) -> a - b)
        );

        System.out.println(
                ComputationalUtils.anyOperation(
                        10, 20, (a, b) -> a * b)
        );
    }
}
```

Output:

```
Addition: 27.0
Division: 0.6
Division: 0.75
30.0
10.0
200.0
```


### h. Internal Working of Lambda Expression

Consider:

```java
Computable operation = (a, b) -> a + b;

double result = operation.compute(10, 20);
```

Conceptual flow:

```
             Java Source Code
                     |
                     v
      Computable operation = (a, b) -> a + b
                     |
                     v
               Java Compiler
                     |
                     v
      Identifies target functional interface
                     |
                     v
        Identifies SAM: compute(double, double)
                     |
                     v
        Checks parameters and return type
                     |
                     v
          Generates lambda-related bytecode
                     |
                     v
             Runtime lambda linkage
                     |
                     v
        Functional interface instance
                     |
                     v
          operation.compute(10, 20)
                     |
                     v
                Lambda body
                     |
                     v
                    30.0
```

In the usual javac implementation:

- The compiler commonly uses the invokedynamic instruction.
- LambdaMetafactory helps link the lambda at runtime.
- The resulting instance implements the target
  functional interface.
- Calling the SAM executes the associated behavior.
- A new object is not necessarily created every time
  a lambda expression is evaluated.
- Non-capturing lambda instances may be reused.

Lambda expressions are not simply anonymous inner classes
converted into shorter syntax internally.


### i. Conceptual Memory Representation

```java
Computable operation = (a, b) -> a + b;
```

```
STACK                           HEAP

main() frame
+----------------+             +----------------------+
| operation      | ----------> | Functional interface |
| reference      |             | instance             |
+----------------+             |                      |
                               | Implements compute() |
                               +----------+-----------+
                                          |
                                          v
                                  Associated behavior
                                      a + b
```

This is a conceptual representation.

The exact object allocation and implementation depend
on the JVM and its optimizations.


### j. Variable Capturing in Lambda Expression

A lambda can access:

- Local variables that are final or effectively final.
- Instance variables.
- Static variables.

Effectively final means a local variable is not
reassigned after initialization.

```java
public class CaptureDemo {

    public static void main(String[] args) {

        int factor = 10;

        Function<Integer, Integer> multiply =
                n -> n * factor;

        System.out.println(multiply.apply(5));
    }
}
```

Output:

```
50
```

Invalid example:

```java
int factor = 10;

Function<Integer, Integer> multiply =
        n -> n * factor;

factor = 20;   // Causes compilation error
```

The local variable is no longer effectively final.

However, the contents of a referenced mutable object
can be changed.

```java
List<Integer> result = new ArrayList<>();

List<Integer> numbers = Arrays.asList(10, 20, 30);

numbers.forEach(n -> result.add(n * 2));

System.out.println(result);
```

Output:

```
[20, 40, 60]
```

The result reference is effectively final even though
the list contents are modified.


### k. Lambda Expression vs Anonymous Inner Class

| Feature | Lambda Expression | Anonymous Inner Class |
|---|---|---|
| Introduced | Java 8 | Before Java 8 |
| Code size | Short | Longer |
| Target | Functional interface | Interface or class |
| Multiple abstract methods | Not supported | Can implement multiple methods |
| this keyword | Refers to enclosing instance | Refers to anonymous class instance |
| Scope | Shares enclosing lexical scope | Has its own class scope |
| Constructor | Not applicable | No explicit constructor |
| Implementation | Commonly uses invokedynamic | Usually generates a separate class |
| Local variable capture | Final or effectively final | Final or effectively final in Java 8 |


### l. Exception Handling in Lambda Expression

A lambda can throw checked exceptions only if permitted
by the target functional interface method.

For example:

```java
Callable<String> task = () -> {

    throw new IOException("File not found");
};
```

This is valid because Callable.call() declares Exception.

However, Consumer.accept() does not declare checked
exceptions.

Such exceptions must be handled inside the lambda
or adapted using a suitable functional interface.


## Important Higher-Order Functions

A higher-order function is a function that:

1. Accepts another function as an argument.

                  OR

2. Returns another function.

In Java, higher-order methods work with functional
interface references.


### a. Example of Higher-Order Method Accepting Behavior

```java
public static double anyOperation(
        double a,
        double b,
        Computable operation) {

    return operation.compute(a, b);
}
```

anyOperation() is a higher-order method because
it accepts Computable behavior as an argument.


### b. Example of Higher-Order Method Returning Behavior

```java
import java.util.function.Function;

public class HigherOrderDemo {

    public static Function<Integer, Integer> multiplier(
            int factor) {

        return number -> number * factor;
    }

    public static void main(String[] args) {

        Function<Integer, Integer> doubleValue =
                multiplier(2);

        Function<Integer, Integer> tripleValue =
                multiplier(3);

        System.out.println(doubleValue.apply(10));

        System.out.println(tripleValue.apply(10));
    }
}
```

Output:

```
20
30
```

Here multiplier() returns a function.


### c. Important Higher-Order Methods in Java

#### Collection Framework

| Method | Defined In | Functional Interface |
|---|---|---|
| forEach() | Iterable | Consumer<T> |
| removeIf() | Collection | Predicate<T> |
| replaceAll() | List | UnaryOperator<T> |
| sort() | List | Comparator<T> |
| sort() | Collections | Comparator<T> |
| max() | Collections | Comparator<T> |
| min() | Collections | Comparator<T> |
| forEach() | Map | BiConsumer<K,V> |
| replaceAll() | Map | BiFunction<K,V,V> |
| compute() | Map | BiFunction<K,V,V> |
| computeIfAbsent() | Map | Function<K,V> |
| computeIfPresent() | Map | BiFunction<K,V,V> |
| merge() | Map | BiFunction<V,V,V> |

#### Stream API

| Method | Functional Interface |
|---|---|
| filter() | Predicate<T> |
| map() | Function<T,R> |
| flatMap() | Function<T,Stream<R>> |
| mapToInt() | ToIntFunction<T> |
| mapToLong() | ToLongFunction<T> |
| mapToDouble() | ToDoubleFunction<T> |
| sorted(Comparator) | Comparator<T> |
| peek() | Consumer<T> |
| forEach() | Consumer<T> |
| forEachOrdered() | Consumer<T> |
| anyMatch() | Predicate<T> |
| allMatch() | Predicate<T> |
| noneMatch() | Predicate<T> |
| reduce() | BinaryOperator<T> |
| min() | Comparator<T> |
| max() | Comparator<T> |
| collect() | Collector or Supplier and BiConsumer |
| generate() | Supplier<T> |
| iterate() | UnaryOperator<T> |

#### Arrays Class

| Method | Functional Interface |
|---|---|
| sort(T[], Comparator) | Comparator<T> |
| parallelSort(T[], Comparator) | Comparator<T> |
| setAll(T[], generator) | IntFunction<T> |
| setAll(int[], generator) | IntUnaryOperator |
| parallelSetAll() | Index-based generator |
| parallelPrefix() | BinaryOperator or primitive equivalent |

#### Optional Class

| Method | Functional Interface |
|---|---|
| ifPresent() | Consumer<T> |
| filter() | Predicate<T> |
| map() | Function<T,R> |
| flatMap() | Function<T,Optional<R>> |
| orElseGet() | Supplier<T> |
| orElseThrow() | Supplier<X> |

#### Function Composition and Comparator Methods

| Method | Functional Interface |
|---|---|
| Predicate.and() | Predicate<T> |
| Predicate.or() | Predicate<T> |
| Predicate.negate() | Returns Predicate<T> |
| Consumer.andThen() | Consumer<T> |
| BiConsumer.andThen() | BiConsumer<T,U> |
| Function.compose() | Function<V,T> |
| Function.andThen() | Function<R,V> |
| BiFunction.andThen() | Function<R,V> |
| Comparator.comparing() | Function<T,U> |
| Comparator.comparingInt() | ToIntFunction<T> |
| Comparator.comparingLong() | ToLongFunction<T> |
| Comparator.comparingDouble() | ToDoubleFunction<T> |
| Comparator.thenComparing() | Comparator or Function |
| Comparator.reversed() | Returns Comparator<T> |
| Comparator.nullsFirst() | Comparator<T> |
| Comparator.nullsLast() | Comparator<T> |

#### Asynchronous Programming

| Method | Functional Interface |
|---|---|
| CompletableFuture.runAsync() | Runnable |
| CompletableFuture.supplyAsync() | Supplier<T> |
| CompletableFuture.thenApply() | Function<T,R> |
| CompletableFuture.thenAccept() | Consumer<T> |
| CompletableFuture.thenRun() | Runnable |
| CompletableFuture.thenCompose() | Function<T,CompletionStage<R>> |
| CompletableFuture.thenCombine() | BiFunction<T,U,R> |
| CompletableFuture.exceptionally() | Function<Throwable,T> |
| CompletableFuture.handle() | BiFunction<T,Throwable,R> |
| CompletableFuture.whenComplete() | BiConsumer<T,Throwable> |

Note:

The tables cover the commonly used Java 8 higher-order
APIs relevant to collections, streams, functional
programming and interviews.

Generic signatures are simplified in the tables.
Important exact signatures are explained below.


### d. forEach() Method of Iterable Interface

Method signature:

```java
default void forEach(Consumer<? super T> action)
```

Functional interface:

```java
Consumer<T>
```

SAM:

```java
void accept(T t);
```

Purpose:

Performs the given action for each element.


#### Before Java 8 Style

```java
import java.util.*;
import java.util.function.Consumer;

public class ForEachDemo {

    public static void main(String[] args) {

        List<Integer> ints =
                Arrays.asList(10, 20, 30, 40, 50, 60, 70);

        ints.forEach(new Consumer<Integer>() {

            @Override
            public void accept(Integer value) {

                System.out.print(value + " ");
            }
        });
    }
}
```

#### Using Lambda Expression

```java
List<Integer> ints =
        Arrays.asList(10, 20, 30, 40, 50, 60, 70);

ints.forEach(i -> System.out.print(i + " "));
```

Output:

```
10 20 30 40 50 60 70
```


#### Internal Working

```
            List<Integer>
                  |
                  v
              forEach()
                  |
                  v
        Get the next element
                  |
                  v
        Consumer.accept(element)
                  |
                  v
           Execute lambda
                  |
                  v
         More elements available?
             /            \
           Yes             No
            |               |
       Next element        End
```


### e. External Iteration vs Internal Iteration

External iteration:

```java
for (Integer n : ints) {

    System.out.println(n);
}
```

Internal iteration:

```java
ints.forEach(n -> System.out.println(n));
```

| External Iteration | Internal Iteration |
|---|---|
| Programmer controls iteration | API controls iteration |
| for loop or Iterator | forEach() or Stream API |
| Supports break and continue | Lambda cannot break the enclosing iteration |
| Focuses on how to iterate | Focuses on what action to perform |


### f. removeIf() Method of Collection Interface

Method signature:

```java
default boolean removeIf(Predicate<? super E> filter)
```

Functional interface:

```java
Predicate<T>
```

SAM:

```java
boolean test(T t);
```

Purpose:

Removes elements satisfying the given condition.

- Predicate returns true: Element is removed.
- Predicate returns false: Element is retained.
- removeIf() returns true if any element was removed.

Example:

```java
import java.util.*;

public class RemoveIfDemo {

    public static void main(String[] args) {

        List<Integer> list = new ArrayList<>(
                Arrays.asList(10, 20, 30, 40, 50, 60, 70)
        );

        System.out.println("Before: " + list);

        boolean result = list.removeIf(i -> i > 40);

        System.out.println("After: " + list);

        System.out.println("Removed: " + result);
    }
}
```

Output:

```
Before: [10, 20, 30, 40, 50, 60, 70]
After: [10, 20, 30, 40]
Removed: true
```


#### Internal Working

The default Collection implementation works conceptually
as follows:

```java
default boolean removeIf(Predicate<? super E> filter) {

    Objects.requireNonNull(filter);

    boolean removed = false;

    Iterator<E> iterator = iterator();

    while (iterator.hasNext()) {

        E element = iterator.next();

        if (filter.test(element)) {

            iterator.remove();

            removed = true;
        }
    }

    return removed;
}
```

Some collection classes, such as ArrayList, provide
optimized implementations.


#### Flowchart

```
                   Start
                     |
                     v
             Get next element
                     |
                     v
           Predicate.test(element)
                     |
              +------+------+
              |             |
            true          false
              |             |
        Remove element   Keep element
              |             |
              +------+------+
                     |
                     v
             More elements?
              /          \
            Yes           No
             |             |
        Next element    Return result
```

Important:

```java
List<Integer> list = Arrays.asList(10, 20, 30);

list.removeIf(n -> n > 10);
```

This throws UnsupportedOperationException when removal
is attempted because Arrays.asList() is fixed-size.

Use:

```java
List<Integer> list = new ArrayList<>(
        Arrays.asList(10, 20, 30)
);
```


### g. forEach() Method of Map Interface

Map does not extend Iterable.

Therefore, Map provides its own forEach() method.

Method signature:

```java
default void forEach(
        BiConsumer<? super K, ? super V> action)
```

Functional interface:

```java
BiConsumer<T, U>
```

SAM:

```java
void accept(T t, U u);
```

Example:

```java
import java.util.*;

public class MapForEachDemo {

    public static void main(String[] args) {

        Map<Integer, String> map = new LinkedHashMap<>();

        map.put(101, "Suraj");

        map.put(102, "Rahul");

        map.put(103, "Amit");

        map.forEach((key, value) ->

                System.out.println(key + " : " + value)
        );
    }
}
```

Output:

```
101 : Suraj
102 : Rahul
103 : Amit
```

LinkedHashMap is used here to provide predictable
insertion-order output.

HashMap does not guarantee iteration order.


### h. Iterable.forEach() vs Map.forEach()

| Feature | Iterable.forEach() | Map.forEach() |
|---|---|---|
| Functional interface | Consumer | BiConsumer |
| Arguments | One | Two |
| Input | Element | Key and value |
| SAM | accept(T t) | accept(T t, U u) |
| Return type | void | void |
| Example | list.forEach(e -> ...) | map.forEach((k,v) -> ...) |


### i. replaceAll() Method of List Interface

Method signature:

```java
default void replaceAll(UnaryOperator<E> operator)
```

Purpose:

Replaces every element with the result of the given
operation.

Example:

```java
List<Integer> list = new ArrayList<>(
        Arrays.asList(10, 20, 30, 40)
);

list.replaceAll(n -> n * 2);

System.out.println(list);
```

Output:

```
[20, 40, 60, 80]
```

Unlike Stream.map(), List.replaceAll() modifies the
original list.


### j. sort() Method of List Interface

Method signature:

```java
default void sort(Comparator<? super E> c)
```

Example:

```java
List<Integer> list = new ArrayList<>(
        Arrays.asList(40, 10, 30, 20)
);

list.sort((a, b) -> Integer.compare(a, b));

System.out.println(list);

list.sort((a, b) -> Integer.compare(b, a));

System.out.println(list);
```

Output:

```
[10, 20, 30, 40]
[40, 30, 20, 10]
```

Natural ordering:

```java
list.sort(null);
```

OR

```java
list.sort(Comparator.naturalOrder());
```


### k. replaceAll() Method of Map Interface

Method signature:

```java
default void replaceAll(
        BiFunction<? super K, ? super V, ? extends V> function)
```

Purpose:

Updates each value using its key and existing value.

Example:

```java
Map<String, Integer> salary = new LinkedHashMap<>();

salary.put("Suraj", 20000);

salary.put("Rahul", 30000);

salary.replaceAll((name, amount) -> amount + 5000);

System.out.println(salary);
```

Output:

```
{Suraj=25000, Rahul=35000}
```


### l. computeIfAbsent() Method of Map

Method signature:

```java
default V computeIfAbsent(
        K key,
        Function<? super K, ? extends V> mappingFunction)
```

Purpose:

Computes a value if the key is absent or mapped to null.

Example:

```java
Map<Integer, String> map = new LinkedHashMap<>();

map.put(101, "Suraj");

map.computeIfAbsent(102, key -> "Employee " + key);

map.computeIfAbsent(101, key -> "Amit");

System.out.println(map);
```

Output:

```
{101=Suraj, 102=Employee 102}
```

The existing non-null value for key 101 is not changed.

If the function returns null, no new non-null mapping
is inserted.


#### Practical Example: Grouping Data

```java
Map<String, List<String>> groups = new LinkedHashMap<>();

groups.computeIfAbsent(
        "Java", key -> new ArrayList<>()
).add("Suraj");

groups.computeIfAbsent(
        "Java", key -> new ArrayList<>()
).add("Rahul");

groups.computeIfAbsent(
        "SQL", key -> new ArrayList<>()
).add("Amit");

System.out.println(groups);
```

Output:

```
{Java=[Suraj, Rahul], SQL=[Amit]}
```


### m. computeIfPresent() Method of Map

Method signature:

```java
default V computeIfPresent(
        K key,
        BiFunction<? super K, ? super V, ? extends V> function)
```

Purpose:

Updates a mapping only when the key has an existing
non-null value.

Example:

```java
Map<Integer, Integer> map = new LinkedHashMap<>();

map.put(101, 1000);

map.computeIfPresent(101, (key, value) -> value + 500);

map.computeIfPresent(102, (key, value) -> value + 500);

System.out.println(map);
```

Output:

```
{101=1500}
```

If the remapping function returns null, the existing
mapping is removed.


### n. compute() Method of Map

Method signature:

```java
default V compute(
        K key,
        BiFunction<? super K, ? super V, ? extends V> function)
```

Purpose:

Computes a new mapping whether the key exists or not.

Example:

```java
Map<String, Integer> map = new LinkedHashMap<>();

map.put("Java", 10);

map.compute("Java",
        (key, value) -> value == null ? 1 : value + 1);

map.compute("SQL",
        (key, value) -> value == null ? 1 : value + 1);

System.out.println(map);
```

Output:

```
{Java=11, SQL=1}
```

If the function returns null, the mapping is removed
or remains absent.


### o. merge() Method of Map

Method signature:

```java
default V merge(
        K key,
        V value,
        BiFunction<? super V, ? super V, ? extends V> function)
```

Purpose:

- Inserts the supplied non-null value if the key is absent
  or mapped to null.
- Combines the old value and new value otherwise.
- Removes the mapping if the combining function returns null.

Example: Word Frequency

```java
Map<String, Integer> frequency = new TreeMap<>();

String[] words = {"java", "sql", "java", "html", "sql"};

for (String word : words) {

    frequency.merge(word, 1, (oldValue, newValue) ->

            oldValue + newValue
    );
}

System.out.println(frequency);
```

Output:

```
{html=1, java=2, sql=2}
```


### p. Comparison of Important Map Methods

| Method | Existing Non-null Value | Absent Key / Null Value |
|---|---|---|
| put() | Replaces value | Inserts value |
| putIfAbsent() | Retains value | Inserts supplied value |
| computeIfAbsent() | Retains value | Computes value |
| computeIfPresent() | Computes new value | Does nothing |
| compute() | Computes new value | Computes value |
| merge() | Combines values | Inserts supplied value |
| replaceAll() | Updates existing mappings | Does not create new keys |

Note:

compute(), computeIfPresent() and merge() can remove
a mapping when the remapping function returns null.

The default Map methods do not generally guarantee
atomic execution. ConcurrentHashMap provides stronger
concurrency guarantees for its implementations.


### q. Important Stream Higher-Order Methods

Stream API processes data using a pipeline.

```
         Collection / Array
                  |
                  v
               stream()
                  |
                  v
        Intermediate Operations
        filter(), map(), sorted()
                  |
                  v
          Terminal Operation
        collect(), forEach(), reduce()
                  |
                  v
                Result
```

Example:

```java
import java.util.*;
import java.util.stream.Collectors;

public class StreamHigherOrderDemo {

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

Internal flow:

```
Original data:

10     15     20     25     30

              |
              v

filter(n -> n % 2 == 0)

10            20            30

              |
              v

map(n -> n * n)

100           400           900

              |
              v

collect(Collectors.toList())

[100, 400, 900]
```

Important examples:

```java
// filter(): Select matching elements

numbers.stream()
       .filter(n -> n > 20)
       .forEach(System.out::println);


// map(): Transform elements

numbers.stream()
       .map(n -> n * 2)
       .forEach(System.out::println);


// sorted(): Custom sorting

numbers.stream()
       .sorted((a, b) -> Integer.compare(b, a))
       .forEach(System.out::println);


// reduce(): Combine elements

int sum = numbers.stream()
                 .reduce(0, (a, b) -> a + b);

System.out.println(sum);


// anyMatch(): At least one matching element

boolean any = numbers.stream()
                     .anyMatch(n -> n > 25);


// allMatch(): Every element matches

boolean all = numbers.stream()
                     .allMatch(n -> n > 0);


// noneMatch(): No element matches

boolean none = numbers.stream()
                      .noneMatch(n -> n < 0);


// mapToInt(): Convert to primitive stream

int total = numbers.stream()
                   .mapToInt(n -> n)
                   .sum();
```

Results:

```
filter: 25, 30

map: 20, 30, 40, 50, 60

sorted: 30, 25, 20, 15, 10

reduce: 100

anyMatch: true

allMatch: true

noneMatch: true

mapToInt sum: 100
```


#### flatMap()

Converts nested structures into a single stream.

```java
List<List<Integer>> nested = Arrays.asList(

        Arrays.asList(10, 20),

        Arrays.asList(30, 40)
);

List<Integer> result = nested.stream()

        .flatMap(list -> list.stream())

        .collect(Collectors.toList());

System.out.println(result);
```

Output:

```
[10, 20, 30, 40]
```


#### generate() and iterate()

```java
Stream.generate(() -> "Java")

      .limit(3)

      .forEach(System.out::println);
```

Output:

```
Java
Java
Java
```

```java
Stream.iterate(1, n -> n + 1)

      .limit(5)

      .forEach(System.out::println);
```

Output:

```
1
2
3
4
5
```

generate() and iterate() can produce infinite streams.

Use limit() when only a fixed number of elements
is required.


### r. Arrays Higher-Order Methods

```java
import java.util.Arrays;

public class ArraysDemo {

    public static void main(String[] args) {

        int[] arr = new int[5];

        Arrays.setAll(arr, index -> (index + 1) * 10);

        System.out.println(Arrays.toString(arr));

        Arrays.parallelPrefix(arr, (a, b) -> a + b);

        System.out.println(Arrays.toString(arr));
    }
}
```

Output:

```
[10, 20, 30, 40, 50]
[10, 30, 60, 100, 150]
```

parallelPrefix() performs a cumulative operation.

The supplied operation should be associative and
side-effect-free.


### s. Optional Higher-Order Methods

```java
import java.util.Optional;

public class OptionalDemo {

    public static void main(String[] args) {

        Optional<String> name = Optional.of("Suraj");

        name.ifPresent(n -> System.out.println(n));

        String result = name

                .filter(n -> n.length() > 3)

                .map(n -> n.toUpperCase())

                .orElseGet(() -> "Not Found");

        System.out.println(result);

        String emptyResult = Optional.<String>empty()

                .orElseGet(() -> "Default Value");

        System.out.println(emptyResult);
    }
}
```

Output:

```
Suraj
SURAJ
Default Value
```

orElseGet() accepts a Supplier.

The supplier is executed only when the Optional
does not contain a value.


### t. CompletableFuture Higher-Order Methods

```java
import java.util.concurrent.CompletableFuture;

public class AsyncDemo {

    public static void main(String[] args) {

        CompletableFuture<Integer> future =

                CompletableFuture.supplyAsync(() -> 10)

                        .thenApply(n -> n * 2)

                        .thenApply(n -> n + 5);

        System.out.println(future.join());
    }
}
```

Output:

```
25
```

- supplyAsync() accepts Supplier.
- thenApply() accepts Function.
- thenAccept() accepts Consumer.
- thenRun() accepts Runnable.
- join() waits for and retrieves the result.


## Custom Sorting Using Lambda Expression

Custom sorting is achieved using the Comparator interface.

Comparator is a functional interface.

```java
@FunctionalInterface
public interface Comparator<T> {

    int compare(T o1, T o2);
}
```

The compare() method returns:

| Return Value | Meaning |
|---|---|
| Negative | First object comes before second object |
| Zero | Both objects are equal in sorting order |
| Positive | First object comes after second object |


### a. Sorting BankAccount Objects from HashMap

A Map cannot be passed directly to Collections.sort()
because Collections.sort() accepts a List.

Solution:

1. Get the values from the Map.
2. Convert the values into an ArrayList.
3. Sort the list using a Comparator.
4. Display the sorted objects.


#### Complete Program

File: BankSortingDemo.java

```java
import java.util.*;

class BankAccount {

    private int accountNo;

    private String name;

    private double balance;

    public BankAccount(
            int accountNo,
            String name,
            double balance) {

        this.accountNo = accountNo;

        this.name = name;

        this.balance = balance;
    }

    public int getAccountNo() {

        return accountNo;
    }

    public String getName() {

        return name;
    }

    public double getBalance() {

        return balance;
    }

    @Override
    public String toString() {

        return accountNo + " " + name + " " + balance;
    }
}

class BankUtils {

    public static Map<Integer, BankAccount> populateMap() {

        Map<Integer, BankAccount> map = new HashMap<>();

        map.put(101, new BankAccount(101, "Suraj", 25000));

        map.put(102, new BankAccount(102, "Rahul", 15000));

        map.put(103, new BankAccount(103, "Amit", 35000));

        map.put(104, new BankAccount(104, "Neha", 20000));

        return map;
    }

    public static ArrayList<BankAccount> populateList(
            Map<Integer, BankAccount> map) {

        ArrayList<BankAccount> list = new ArrayList<>();

        map.forEach((key, value) -> list.add(value));

        return list;
    }
}

public class BankSortingDemo {

    public static void main(String[] args) {

        Map<Integer, BankAccount> map =
                BankUtils.populateMap();

        ArrayList<BankAccount> accountList =
                BankUtils.populateList(map);


        // Sort by balance in ascending order

        Collections.sort(accountList,

                (a1, a2) -> Double.compare(
                        a1.getBalance(),
                        a2.getBalance())
        );

        System.out.println("Ascending order:");

        accountList.forEach(System.out::println);


        // Sort by balance in descending order

        accountList.sort(

                (a1, a2) -> Double.compare(
                        a2.getBalance(),
                        a1.getBalance())
        );

        System.out.println("\nDescending order:");

        accountList.forEach(System.out::println);


        // Sort by account holder name

        accountList.sort(

                (a1, a2) -> a1.getName()
                              .compareTo(a2.getName())
        );

        System.out.println("\nSorted by name:");

        accountList.forEach(System.out::println);
    }
}
```

Output:

```
Ascending order:
102 Rahul 15000.0
104 Neha 20000.0
101 Suraj 25000.0
103 Amit 35000.0

Descending order:
103 Amit 35000.0
101 Suraj 25000.0
104 Neha 20000.0
102 Rahul 15000.0

Sorted by name:
103 Amit 35000.0
104 Neha 20000.0
102 Rahul 15000.0
101 Suraj 25000.0
```

A shorter way to convert Map values into a List:

```java
List<BankAccount> accountList =
        new ArrayList<>(map.values());
```


### b. Internal Working of Custom Sorting

```
              HashMap<Integer, BankAccount>
                           |
                           v
                       values()
                           |
                           v
                 ArrayList<BankAccount>
                           |
                           v
                  Collections.sort()
                           |
                           v
                    Comparator.compare()
                           |
                           v
                 Compare account balances
                           |
                           v
                      Sorted List
```

Conceptual memory representation:

```
HashMap

101 -----> BankAccount A
102 -----> BankAccount B
103 -----> BankAccount C
104 -----> BankAccount D


ArrayList before sorting

[ Ref A | Ref B | Ref C | Ref D ]


ArrayList after sorting by balance

[ Ref B | Ref D | Ref A | Ref C ]
```

The ArrayList contains references to the same BankAccount
objects stored in the Map.

Sorting changes the order of references in the list.

It does not rearrange the original HashMap or create
copies of the BankAccount objects.


### c. Different Ways of Writing Comparator

Using anonymous inner class:

```java
Comparator<BankAccount> comp =
        new Comparator<BankAccount>() {

            @Override
            public int compare(
                    BankAccount a1,
                    BankAccount a2) {

                return Double.compare(
                        a1.getBalance(),
                        a2.getBalance());
            }
        };
```

Using lambda:

```java
Comparator<BankAccount> comp =

        (a1, a2) -> Double.compare(
                a1.getBalance(),
                a2.getBalance());
```

Using Comparator.comparingDouble():

```java
Comparator<BankAccount> comp =

        Comparator.comparingDouble(a -> a.getBalance());
```

Using method reference:

```java
Comparator<BankAccount> comp =

        Comparator.comparingDouble(BankAccount::getBalance);
```

All four represent ascending balance comparison.


### d. Important Comparator Methods

| Method | Purpose |
|---|---|
| comparing() | Compares extracted Comparable keys |
| comparingInt() | Compares extracted int keys |
| comparingLong() | Compares extracted long keys |
| comparingDouble() | Compares extracted double keys |
| reversed() | Reverses the comparison order |
| thenComparing() | Secondary sorting criteria |
| thenComparingInt() | Secondary int comparison |
| naturalOrder() | Natural ascending order |
| reverseOrder() | Reverse natural order |
| nullsFirst() | Places null elements first |
| nullsLast() | Places null elements last |


### e. Sorting by Multiple Criteria

Sort by balance, and if balances are equal,
sort by account holder name.

```java
accountList.sort(

        Comparator.comparingDouble(BankAccount::getBalance)

                  .thenComparing(BankAccount::getName)
);
```

Sort by descending balance and ascending name:

```java
accountList.sort(

        Comparator.comparingDouble(BankAccount::getBalance)

                  .reversed()

                  .thenComparing(BankAccount::getName)
);
```

Avoid writing:

```java
(a, b) -> a.getAccountNo() - b.getAccountNo()
```

Integer subtraction can overflow.

Prefer:

```java
(a, b) -> Integer.compare(
        a.getAccountNo(),
        b.getAccountNo()
);
```

For double values, prefer Double.compare() rather than
casting the difference to int.


### f. Collections.sort() vs List.sort() vs Stream.sorted()

| Feature | Collections.sort() | List.sort() | Stream.sorted() |
|---|---|---|---|
| Defined in | Collections | List | Stream |
| Method type | Static | Default | Intermediate operation |
| Modifies original list | Yes | Yes | No |
| Return type | void | void | Stream<T> |
| Custom Comparator | Yes | Yes | Yes |
| Execution | Immediate | Immediate | Lazy until terminal operation |


## 6. Function Literal

A literal is a value written directly in source code.

Examples:

```java
int number = 12;

String name = "Hello";

double pi = 3.1415;

boolean flag = true;
```

In functional programming, an anonymous function written
directly in source code is sometimes called a function
literal.

In Java, the official language term is lambda expression.

Java does not have an independent function-literal type.

A lambda expression must have a compatible functional
interface target type.


### a. Assigning Behavior to a Variable

```java
Predicate<Integer> isEven = n -> n % 2 == 0;

Consumer<String> print = s -> System.out.println(s);

Function<Integer, Integer> square = n -> n * n;

Supplier<Integer> number = () -> 100;
```

Here the variables hold references to functional
interface instances representing behavior.


### b. Function Literal vs Direct Lambda Argument

Direct lambda argument:

```java
list.sort((a, b) -> Integer.compare(a, b));
```

Assigning lambda to a variable:

```java
Comparator<Integer> comp =
        (a, b) -> Integer.compare(a, b);

list.sort(comp);
```

Advantages of assigning behavior to a variable:

- Reusability.
- Improved readability.
- Easy function composition.
- Can be passed to multiple methods.
- Can be returned from a method.


### c. Practical Example: Customer Management

Requirement:

1. Remove customers belonging to a specified plan
   and born after a specified date.

2. Sort customers by date of birth.

3. Store the sorting behavior in a Comparator variable.


#### Complete Program

File: CustomerDemo.java

```java
import java.time.LocalDate;
import java.util.*;
import java.util.function.Predicate;

enum CustomerPlan {

    SILVER,

    GOLD,

    DIAMOND,

    PLATINUM
}

class Customer {

    private int id;

    private String name;

    private CustomerPlan plan;

    private LocalDate dob;

    public Customer(
            int id,
            String name,
            CustomerPlan plan,
            LocalDate dob) {

        this.id = id;

        this.name = name;

        this.plan = plan;

        this.dob = dob;
    }

    public CustomerPlan getPlan() {

        return plan;
    }

    public LocalDate getDob() {

        return dob;
    }

    @Override
    public String toString() {

        return id + " " + name + " " + plan + " " + dob;
    }
}

public class CustomerDemo {

    public static void main(String[] args) {

        List<Customer> customers = new ArrayList<>();

        customers.add(new Customer(
                101, "Suraj", CustomerPlan.GOLD,
                LocalDate.parse("2000-05-10")));

        customers.add(new Customer(
                102, "Rahul", CustomerPlan.SILVER,
                LocalDate.parse("1998-08-20")));

        customers.add(new Customer(
                103, "Amit", CustomerPlan.GOLD,
                LocalDate.parse("2002-04-15")));

        customers.add(new Customer(
                104, "Neha", CustomerPlan.DIAMOND,
                LocalDate.parse("1999-06-25")));

        try (Scanner sc = new Scanner(System.in)) {

            System.out.println("Enter customer plan:");

            CustomerPlan plan = CustomerPlan.valueOf(
                    sc.next().toUpperCase(Locale.ROOT)
            );

            System.out.println("Enter date (yyyy-MM-dd):");

            LocalDate date = LocalDate.parse(sc.next());


            // Store removal behavior in a Predicate

            Predicate<Customer> condition =

                    c -> c.getPlan() == plan

                         && c.getDob().isAfter(date);


            // Remove matching customers

            customers.removeIf(condition);


            // Store sorting behavior in a Comparator

            Comparator<Customer> comp =

                    (c1, c2) -> c1.getDob()
                                  .compareTo(c2.getDob());


            // Sort using stored behavior

            Collections.sort(customers, comp);


            // Display remaining customers

            customers.forEach(System.out::println);
        }
    }
}
```

Sample Input:

```
GOLD
2001-01-01
```

Output:

```
102 Rahul SILVER 1998-08-20
104 Neha DIAMOND 1999-06-25
101 Suraj GOLD 2000-05-10
```

Explanation:

- Amit belongs to GOLD and was born after 2001-01-01.
- Therefore, Amit is removed.
- Suraj belongs to GOLD but was born before the date.
- Therefore, Suraj is retained.
- Remaining customers are sorted by date of birth.
- isAfter() does not include the specified date itself.

Input validation for invalid enum names and date formats
can be added using exception handling.


## 7. Method Reference

Method reference is a Java 8 feature that provides
a concise way to refer to an existing method or constructor.

It is commonly used as a shorter alternative to a lambda
that delegates directly to an existing method.

Symbol:

```
::
```

It separates the class or object reference from
the method name.


### a. Lambda Expression vs Method Reference

Lambda expression:

```java
Consumer<String> print =
        s -> System.out.println(s);
```

Method reference:

```java
Consumer<String> print =
        System.out::println;
```

Calling:

```java
print.accept("Hello Java");
```

Output:

```
Hello Java
```

Important:

- Method reference does not immediately call the method.
- It represents behavior that can be invoked later.
- It requires a compatible functional interface.
- Parameter and return types must be compatible with
  the target functional interface.


### b. Types of Method References

```
                      Method Reference
                              |
         +--------------------+--------------------+
         |                    |                    |
    Static Method       Instance Method       Constructor
         |                    |                    |
 Class::staticMethod          |                Class::new
                              |
                +-------------+-------------+
                |                           |
         Particular Object           Arbitrary Object
                |                           |
     object::instanceMethod      Class::instanceMethod
```

There are four main types.

| Type | Syntax |
|---|---|
| Instance method of a particular object | object::instanceMethod |
| Static method of a class | ClassName::staticMethod |
| Instance method of an arbitrary object of a type | ClassName::instanceMethod |
| Constructor reference | ClassName::new |


### c. Type 1: Instance Method of a Particular Object

Syntax:

```java
objectReference::instanceMethod
```

Example:

```java
import java.util.function.Consumer;

public class InstanceReferenceDemo {

    public void display(String message) {

        System.out.println(message);
    }

    public static void main(String[] args) {

        InstanceReferenceDemo obj =
                new InstanceReferenceDemo();

        Consumer<String> c1 =
                s -> obj.display(s);

        Consumer<String> c2 =
                obj::display;

        c1.accept("Using Lambda");

        c2.accept("Using Method Reference");
    }
}
```

Output:

```
Using Lambda
Using Method Reference
```

Common example:

```java
list.forEach(System.out::println);
```

System.out is an existing PrintStream object.

println is its instance method.


### d. Type 2: Static Method Reference

Syntax:

```java
ClassName::staticMethod
```

Example:

```java
import java.util.function.BinaryOperator;

public class StaticReferenceDemo {

    public static int add(int a, int b) {

        return a + b;
    }

    public static void main(String[] args) {

        BinaryOperator<Integer> op1 =
                (a, b) -> StaticReferenceDemo.add(a, b);

        BinaryOperator<Integer> op2 =
                StaticReferenceDemo::add;

        System.out.println(op1.apply(10, 20));

        System.out.println(op2.apply(10, 20));
    }
}
```

Output:

```
30
30
```

Other examples:

```java
Function<String, Integer> parser =
        Integer::parseInt;

BinaryOperator<Integer> sum =
        Integer::sum;

DoubleUnaryOperator sqrt =
        Math::sqrt;
```


### e. Type 3: Instance Method of an Arbitrary Object

Syntax:

```java
ClassName::instanceMethod
```

Unlike a particular object reference, the receiver
object is supplied when the functional interface
method is invoked.

Example:

```java
import java.util.function.Function;

public class ArbitraryReferenceDemo {

    public static void main(String[] args) {

        Function<String, String> upper1 =
                s -> s.toUpperCase();

        Function<String, String> upper2 =
                String::toUpperCase;

        System.out.println(upper1.apply("java"));

        System.out.println(upper2.apply("suraj"));
    }
}
```

Output:

```
JAVA
SURAJ
```

Internal mapping:

```
Function<String, String> f = String::toUpperCase;

                       |
                       v

f.apply("java")

                       |
                       v

"java".toUpperCase()

                       |
                       v

"JAVA"
```

Another example:

```java
Comparator<String> comp = String::compareTo;
```

Equivalent lambda:

```java
Comparator<String> comp =
        (s1, s2) -> s1.compareTo(s2);
```

Here s1 becomes the receiver object and s2 becomes
the method argument.


### f. Type 4: Constructor Reference

Syntax:

```java
ClassName::new
```

A constructor reference creates an object when the
functional interface method is invoked.

Example with no-argument constructor:

```java
import java.util.*;
import java.util.function.Supplier;

public class ConstructorReferenceDemo {

    public static void main(String[] args) {

        Supplier<ArrayList<Integer>> s1 =
                () -> new ArrayList<>();

        Supplier<ArrayList<Integer>> s2 =
                ArrayList::new;

        ArrayList<Integer> list = s2.get();

        list.add(10);

        list.add(20);

        System.out.println(list);
    }
}
```

Output:

```
[10, 20]
```


#### Parameterized Constructor Reference

```java
import java.util.function.Function;
import java.util.function.BiFunction;

class Student {

    private int id;

    private String name;

    public Student(String name) {

        this.name = name;
    }

    public Student(int id, String name) {

        this.id = id;

        this.name = name;
    }

    @Override
    public String toString() {

        return id + " " + name;
    }
}

public class StudentReferenceDemo {

    public static void main(String[] args) {

        Function<String, Student> f1 =
                Student::new;

        BiFunction<Integer, String, Student> f2 =
                Student::new;

        Student s1 = f1.apply("Suraj");

        Student s2 = f2.apply(101, "Rahul");

        System.out.println(s1);

        System.out.println(s2);
    }
}
```

Output:

```
0 Suraj
101 Rahul
```

The target functional interface determines which
compatible constructor is selected.


### g. Array Constructor Reference

Java also supports array constructor references.

```java
IntFunction<int[]> generator = int[]::new;

int[] arr = generator.apply(5);

System.out.println(arr.length);
```

Output:

```
5
```


### h. When Can Lambda Be Replaced by Method Reference?

A lambda can usually be replaced by a method reference
when it delegates directly to an existing compatible
method or constructor.

Possible:

```java
s -> System.out.println(s)
```

Equivalent:

```java
System.out::println
```

Possible:

```java
(a, b) -> Integer.compare(a, b)
```

Equivalent:

```java
Integer::compare
```

Possible:

```java
s -> s.length()
```

Equivalent:

```java
String::length
```

Not directly possible:

```java
i -> System.out.print(i + " ")
```

Because the argument is modified before passing it
to print().

Not directly possible:

```java
n -> n * n
```

Because the lambda performs a calculation rather
than directly invoking an existing method.

Not directly possible:

```java
(a, b) -> Integer.compare(b, a)
```

Because the argument order is changed.

A separate compatible helper method can be created
and referenced if required.


### i. Common Lambda to Method Reference Conversions

| Lambda Expression | Method Reference |
|---|---|
| s -> System.out.println(s) | System.out::println |
| s -> s.length() | String::length |
| s -> s.toUpperCase() | String::toUpperCase |
| s -> s.toLowerCase() | String::toLowerCase |
| s -> s.trim() | String::trim |
| s -> s.isEmpty() | String::isEmpty |
| s -> Integer.parseInt(s) | Integer::parseInt |
| n -> Math.abs(n) | Math::abs |
| n -> Math.sqrt(n) | Math::sqrt |
| (a,b) -> Integer.sum(a,b) | Integer::sum |
| (a,b) -> Integer.compare(a,b) | Integer::compare |
| (a,b) -> a.compareTo(b) | String::compareTo (for strings) |
| a -> a.getBalance() | BankAccount::getBalance |
| c -> c.getDob() | Customer::getDob |
| () -> new ArrayList<>() | ArrayList::new |
| name -> new Student(name) | Student::new |
| n -> new int[n] | int[]::new |


### j. Lambda Expression vs Method Reference

| Lambda Expression | Method Reference |
|---|---|
| Uses -> operator | Uses :: operator |
| Can define new behavior | Refers to existing behavior |
| Can contain multiple statements | Refers to one method or constructor |
| Can modify arguments | Direct argument mapping |
| Can contain calculations | Delegates to referenced method |
| More flexible | More concise when applicable |
| Requires functional interface | Requires functional interface |


## 8. Interview Questions

### 1. Why were default methods introduced in Java 8?

To allow interfaces to evolve by adding implemented
methods without requiring every existing implementing
class to implement those methods.


### 2. Can we override a default method?

Yes. Implementing classes can override default methods.


### 3. How does Java resolve conflicting default methods?

An implementing class must override conflicting default
methods inherited from unrelated interfaces.

It can use InterfaceName.super.methodName() to call
a specific default implementation.


### 4. Can we override static methods of an interface?

No. Interface static methods are not inherited by
implementing classes.


### 5. What is a functional interface?

An interface with exactly one effective abstract method.
It can contain default and static methods.


### 6. Is @FunctionalInterface mandatory?

No. It is optional but recommended for compile-time
validation.


### 7. Can a functional interface contain multiple default methods?

Yes. Only the effective abstract method count is restricted.


### 8. What is a marker interface?

An interface that declares no methods or fields and marks
a type with a capability or property.

Examples: Serializable, Cloneable and RandomAccess.


### 9. Can we use lambda with a marker interface?

No. A lambda requires a functional interface containing
one effective abstract method.


### 10. What is a lambda expression?

A concise expression that provides an implementation
of a functional interface.


### 11. Can we pass a function as a method argument?

Yes. Java passes behavior using functional interface
references, lambda expressions and method references.


### 12. What is a higher-order function?

A function or method that accepts behavior as an argument
or returns behavior.


### 13. What is the difference between Predicate and Consumer?

Predicate accepts input and returns boolean.

Consumer accepts input and returns nothing.


### 14. What is the difference between Function and Supplier?

Function accepts an input and returns a result.

Supplier accepts no input and returns a result.


### 15. What is the difference between Function and UnaryOperator?

Function can have different input and output types.

UnaryOperator has the same input and output type.


### 16. Which functional interface is used by removeIf()?

Predicate.


### 17. Which functional interface is used by Iterable.forEach()?

Consumer.


### 18. Which functional interface is used by Map.forEach()?

BiConsumer.


### 19. Which functional interface is used for custom sorting?

Comparator.


### 20. Can we sort a HashMap directly using Collections.sort()?

No. Collections.sort() requires a List.

Convert the Map values or entries into a List and sort it.


### 21. What is an effectively final variable?

A local variable whose value is not reassigned after
initialization.


### 22. Can a lambda modify a captured local variable?

No. Captured local variables must be final or effectively
final.

However, a lambda may modify the state of a referenced
mutable object.


### 23. What is invokedynamic?

A JVM bytecode instruction commonly used by javac
to support runtime linkage of lambda expressions
and method references.


### 24. Does a lambda always create a new object?

No. Java does not guarantee a new instance for every
lambda evaluation. Instances may be reused.


### 25. What is a method reference?

A concise way to refer to an existing method or constructor
using the :: operator.


### 26. What are the four types of method references?

1. Instance method of a particular object.
2. Static method of a class.
3. Instance method of an arbitrary object of a type.
4. Constructor reference.


### 27. Can every lambda be replaced by a method reference?

No. A direct replacement requires a compatible existing
method or constructor and suitable argument mapping.


### 28. What is the difference between filter() and removeIf()?

filter() creates a stream containing matching elements
without directly modifying the source collection.

removeIf() removes matching elements from the original
collection.


### 29. What is the difference between map() and replaceAll()?

Stream.map() transforms elements into a new stream.

List.replaceAll() modifies elements of the existing list.


### 30. What is the difference between computeIfAbsent() and putIfAbsent()?

putIfAbsent() accepts a value.

computeIfAbsent() accepts a function that computes
the value only when needed.


### 31. What is the difference between forEach() and map()?

forEach() performs an action using Consumer.

map() transforms elements using Function.


### 32. What is the difference between lambda and anonymous inner class?

A lambda targets a functional interface and uses
the enclosing lexical scope.

An anonymous inner class can implement interfaces
or extend classes and has its own class scope.


### 33. Is Java a purely functional programming language?

No. Java is a multi-paradigm language that supports
object-oriented, imperative and functional-style
programming.


### 34. What is function composition?

Combining two or more functions to produce new behavior.

Examples: Function.andThen() and Function.compose().


### 35. Why are primitive functional interfaces used?

To work directly with primitive values and reduce
unnecessary boxing and unboxing.


## Quick Revision

| Requirement | Functional Interface / Method |
|---|---|
| Check condition | Predicate |
| Perform action | Consumer |
| Transform data | Function |
| Generate value | Supplier |
| Process two inputs | BiFunction |
| Perform action on two inputs | BiConsumer |
| Check two inputs | BiPredicate |
| Transform same type | UnaryOperator |
| Combine same type values | BinaryOperator |
| Custom sorting | Comparator |
| Execute a task | Runnable |
| Execute a task and return result | Callable |
| Traverse collection | forEach() |
| Remove matching elements | removeIf() |
| Update list elements | replaceAll() |
| Select stream elements | filter() |
| Transform stream elements | map() |
| Combine stream elements | reduce() |
| Refer to existing method | Method Reference |


## Learning Outcomes

- Understood the important features introduced in Java 8.
- Understood why default methods were introduced.
- Resolved default method conflicts between interfaces.
- Learned static methods in interfaces.
- Understood functional interfaces and marker interfaces.
- Learned predefined functional interfaces.
- Understood lambda expressions and their internal working.
- Learned effectively final variables and lambda capturing.
- Passed behavior as a method argument.
- Returned behavior from higher-order methods.
- Used important Collection, List and Map higher-order methods.
- Learned commonly used Stream higher-order methods.
- Performed custom sorting using lambda expressions.
- Stored reusable behavior in functional interface variables.
- Understood all four types of method references.
- Learned important Java 8 interview questions.


## Repository Contents

- Default method programs.
- Static interface method programs.
- Diamond problem resolution programs.
- Functional interface programs.
- Marker interface programs.
- Lambda expression programs.
- Higher-order function programs.
- Predefined functional interface programs.
- Collection and Map operations using lambda.
- BankAccount custom sorting programs.
- Customer management programs.
- Function literal examples.
- Method reference programs.
- Class notes and supporting learning materials.
